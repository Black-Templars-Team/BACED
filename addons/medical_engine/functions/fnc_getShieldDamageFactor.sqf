#include "..\script_component.hpp"
/*
 * Author: JCalebBR
 * Returns how much of a direct hit gets through a shield worn in the NVG slot.
 * NVG proxies have no fire geometry, so the shot is traced from its source to the hit selection;
 * if the shield's bounding box lies between them, rounds that do not get through the plate do nothing and rounds that do are scaled by their leftover penetration.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Selection <STRING>
 * 2: Ammo <STRING>
 * 3: Source of damage <OBJECT>
 * 4: Person who caused damage <OBJECT>
 * 5: Real damage (before armor) <NUMBER>
 *
 * Return Value:
 * Damage multiplier, 0 (stopped) to 1 (unaffected) <NUMBER>
 *
 * Example:
 * [player, "spine3", "B_65x39_Caseless", cursorObject, cursorObject, 1] call ace_medical_engine_fnc_getShieldDamageFactor
 *
 * Public: No
 */

// Shield material, ref Shield_Plate.bisurf (Thickness = 200, bulletPenetrability = 15)
// RHA has bulletPenetrability 15, the baseline of ammo "caliber" (see medical_damage fnc_getAmmoData)
#define SHIELD_THICKNESS 200
#define SHIELD_PENETRABILITY 15
#define RHA_PENETRABILITY 15
#define SHIELD_RHA_THICKNESS (SHIELD_THICKNESS * SHIELD_PENETRABILITY / RHA_PENETRABILITY)

#define NVG_PROXY "proxy:\a3\characters_f\proxies\hmd.001"
#define FALLBACK_SELECTION "head"
#define FALLBACK_LOD "Memory" // also where skeleton bones are found on the live unit
#define RESOLUTION_LOD 1
#define PARALLEL_EPSILON 1e-6

params ["_unit", "_selection", "_ammo", "_shooter", "_instigator", "_realDamage"];

// HandleDamage is a hot path, so the cheap checks come first
private _nvg = hmd _unit;
if (_nvg == "") exitWith {1};

private _bounds = [_nvg] call FUNC(getShieldBounds);
if (_bounds isEqualTo []) exitWith {1};

// Index 1 is the box of the model shown while the NVG is off
(_bounds select (currentVisionMode _unit == 0)) params ["_boxMin", "_boxMax"];

private _source = [_instigator, _shooter] select (isNull _instigator);
if (isNull _source || {_source == _unit}) exitWith {1};

// Everything below is in the unit's model space (simulation, not visual, to match selectionPosition)
private _sourcePosASL = [aimPos _source, eyePos _source] select (_source isKindOf "CAManBase");
private _rayStart = _unit worldToModel ASLToAGL _sourcePosASL;
private _rayEnd = if (_selection == "") then {
    _unit worldToModel ASLToAGL aimPos _unit
} else {
    _unit selectionPosition [_selection, "HitPoints"]
};

// Shield frame. A rigged shield is modelled in the character's rest pose and follows one bone:
// map points from the bone's current pose back to its rest pose, where the box is.
// Otherwise the shield sits on the NVG proxy (only found in the resolution LOD), or on the head memory point.
private _restPose = [_unit, _bounds select 2] call FUNC(getShieldRestPose);
private _framePos = [0, 0, 0];
private _frameDirUp = [[0, 1, 0], [0, 0, 1]];
if (_restPose isEqualTo []) then {
    _framePos = _unit selectionPosition [NVG_PROXY, RESOLUTION_LOD];
    if (_framePos isEqualTo [0, 0, 0]) then {
        _framePos = _unit selectionPosition [FALLBACK_SELECTION, FALLBACK_LOD];
    } else {
        _frameDirUp = _unit selectionVectorDirAndUp [NVG_PROXY, RESOLUTION_LOD];
    };
} else {
    private _bone = _restPose select 0;
    _framePos = _unit selectionPosition [_bone, FALLBACK_LOD];
    _frameDirUp = _unit selectionVectorDirAndUp [_bone, FALLBACK_LOD];
};
_frameDirUp params ["_frameDir", "_frameUp"];
private _frameSide = _frameDir vectorCrossProduct _frameUp;

private _fnc_toShieldSpace = {
    private _offset = _this vectorDiff _framePos;
    private _local = [_offset vectorDotProduct _frameSide, _offset vectorDotProduct _frameDir, _offset vectorDotProduct _frameUp];
    if (_restPose isEqualTo []) exitWith {_local};

    _restPose params ["", "_restPos", "_restSide", "_restDir", "_restUp"];
    _local params ["_localX", "_localY", "_localZ"];
    _restPos
        vectorAdd (_restSide vectorMultiply _localX)
        vectorAdd (_restDir vectorMultiply _localY)
        vectorAdd (_restUp vectorMultiply _localZ)
};
private _start = _rayStart call _fnc_toShieldSpace;
private _delta = (_rayEnd call _fnc_toShieldSpace) vectorDiff _start;

// The box is much thicker than the plate and can contain the head or the shield hand, so the plate is taken
// as the box face away from the body: the face opposite the axis on which the torso lies furthest outside the box
private _torso = (_unit worldToModel ASLToAGL aimPos _unit) call _fnc_toShieldSpace;
private _plateAxis = -1;
private _plateValue = 0;
private _torsoDistance = 0;
for "_axis" from 0 to 2 do {
    private _below = (_boxMin select _axis) - (_torso select _axis);
    private _above = (_torso select _axis) - (_boxMax select _axis);
    if ((_below max _above) > _torsoDistance) then {
        _torsoDistance = _below max _above;
        _plateAxis = _axis;
        _plateValue = [_boxMin select _axis, _boxMax select _axis] select (_below > _above);
    };
};

private _blocked = if (_plateAxis == -1) then {
    // Torso inside the box: the shot must pass fully through the box before reaching the selection
    private _tEnter = 0;
    private _tExit = 1;
    private _miss = false;
    for "_axis" from 0 to 2 do {
        private _origin1D = _start select _axis;
        private _delta1D = _delta select _axis;
        private _min = _boxMin select _axis;
        private _max = _boxMax select _axis;

        if (abs _delta1D < PARALLEL_EPSILON) then {
            if (_origin1D < _min || {_origin1D > _max}) then {
                _miss = true;
            };
        } else {
            private _t1 = (_min - _origin1D) / _delta1D;
            private _t2 = (_max - _origin1D) / _delta1D;
            _tEnter = _tEnter max (_t1 min _t2);
            _tExit = _tExit min (_t1 max _t2);
        };
        if (_miss || {_tEnter > _tExit}) exitWith {_miss = true};
    };
    !_miss && {_tEnter > 0} && {_tExit < 1}
} else {
    // The shot must cross the plate face, within its rectangle, before reaching the selection
    private _delta1D = _delta select _plateAxis;
    // A shot parallel to the plate never crosses it (-1 fails the check below)
    private _t = if (abs _delta1D < PARALLEL_EPSILON) then {-1} else {(_plateValue - (_start select _plateAxis)) / _delta1D};
    private _crossing = _start vectorAdd (_delta vectorMultiply _t);
    _t > 0 && {_t < 1} && {
        [0, 1, 2] findIf {
            _x != _plateAxis && {(_crossing select _x) < (_boxMin select _x) || {(_crossing select _x) > (_boxMax select _x)}}
        } == -1
    }
};

if (!_blocked) exitWith {
    TRACE_3("Shield not in the way",_selection,_restPose,_plateAxis);
    1
};

(_ammo call EFUNC(medical_damage,getAmmoData)) params ["_hit", "_penFactor", "_typicalSpeed"];
if (_hit <= 0) exitWith {1};

// Same derivation as medical_damage fnc_woundsHandlerArmorPenetration
private _impactSpeed = (_realDamage / _hit) * (_typicalSpeed max 1);
private _penDepth = _penFactor * _impactSpeed; // mm RHA

// Rounds that don't get through the plate do nothing; rounds that do keep the share of penetration left after it
private _factor = if (_penDepth <= SHIELD_RHA_THICKNESS) then {
    0
} else {
    (_penDepth - SHIELD_RHA_THICKNESS) / _penDepth
};
TRACE_5("Shield hit",_selection,_ammo,_impactSpeed,_penDepth,_factor);

_factor // return

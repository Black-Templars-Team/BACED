#include "..\script_component.hpp"
/*
 * Author: JCalebBR
 * Returns how much of a direct hit gets through a shield worn in the NVG slot.
 * The shield only counts while held (see fnc_isShieldWeaponReady).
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
 * [player, "spine3", "B_65x39_Caseless", cursorObject, cursorObject, 1] call baced_medical_fnc_getShieldDamageFactor
 *
 * Public: No
 */

// Shield material, ref Shield_Plate.bisurf (Thickness = 200, bulletPenetrability = 15)
// RHA has bulletPenetrability 15, the baseline of ammo "caliber" (see medical_damage fnc_getAmmoData)
#define SHIELD_THICKNESS 200
#define SHIELD_PENETRABILITY 15
#define RHA_PENETRABILITY 15
#define SHIELD_RHA_THICKNESS (SHIELD_THICKNESS * SHIELD_PENETRABILITY / RHA_PENETRABILITY)

#define FALLBACK_SELECTION "head"
#define FALLBACK_LOD "Memory" // also where skeleton bones are found on the live unit
#define PARALLEL_EPSILON 1e-6
#define RAY_T_LIMIT 1e10 // stands in for an unbounded ray parameter in the box test

params ["_unit", "_selection", "_ammo", "_shooter", "_instigator", "_realDamage"];

// HandleDamage is a hot path, so the cheap checks come first
private _nvg = hmd _unit;
if (_nvg == "") exitWith {1};

private _bounds = [_nvg] call FUNC(getShieldBounds);
if (_bounds isEqualTo []) exitWith {1};

// The shield only blocks while it is held: a shield weapon or the melee weapon in hand
if !([_unit] call FUNC(isShieldWeaponReady)) exitWith {1};

// Index 1 is the box of the model shown while the NVG is off
(_bounds select (currentVisionMode _unit == 0)) params ["_boxMin", "_boxMax"];

// The instigator's eyes stand in for the muzzle: on foot, and as crew, where sights sit by the gun (a vehicle's aimPos is near its middle).
// A shooter the instigator is not in (a UAV fired by its operator) is traced from the shooter instead.
private _useInstigator = !isNull _instigator && {
    isNull _shooter || {_shooter == _instigator} || {objectParent _instigator == _shooter}
};
private _source = [_shooter, _instigator] select _useInstigator;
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

// Where the shot's line enters and leaves the box, as t along source (0) -> hit selection (1)
private _tEnter = -RAY_T_LIMIT;
private _tExit = RAY_T_LIMIT;
for "_axis" from 0 to 2 do {
    private _origin1D = _start select _axis;
    private _delta1D = _delta select _axis;
    private _min = _boxMin select _axis;
    private _max = _boxMax select _axis;

    if (abs _delta1D < PARALLEL_EPSILON) then {
        if (_origin1D < _min || {_origin1D > _max}) then {
            _tEnter = RAY_T_LIMIT; // parallel and outside: never inside
        };
    } else {
        private _t1 = (_min - _origin1D) / _delta1D;
        private _t2 = (_max - _origin1D) / _delta1D;
        _tEnter = _tEnter max (_t1 min _t2);
        _tExit = _tExit min (_t1 max _t2);
    };
};

// Blocked if the shot enters the box after leaving its source and either passes through it before the selection,
// or, for a selection inside the box (the box is much thicker than the plate and can contain the head),
// crosses more of the box before the selection than lies beyond it; a shot from behind barely enters it
private _blocked = _tEnter <= _tExit && {_tEnter > 0} && {_tEnter < 1} && {
    _tExit < 1 || {(1 - _tEnter) > (_tExit - 1)}
};

if (!_blocked) exitWith {
    TRACE_4("Shield not in the way",_selection,_restPose,_tEnter,_tExit);
    1
};

(_ammo call ACEFUNC(medical_damage,getAmmoData)) params ["_hit", "_penFactor", "_typicalSpeed"];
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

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
#define FALLBACK_LOD "Memory"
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

// Shield frame: the NVG proxy (only found in the resolution LOD), or the head memory point,
// aligned with the unit, if the model has no such proxy
private _frameSelection = NVG_PROXY;
private _origin = _unit selectionPosition [NVG_PROXY, RESOLUTION_LOD];
private _dir = [0, 1, 0];
private _up = [0, 0, 1];
if (_origin isEqualTo [0, 0, 0]) then {
    _frameSelection = FALLBACK_SELECTION;
    _origin = _unit selectionPosition [FALLBACK_SELECTION, FALLBACK_LOD];
} else {
    (_unit selectionVectorDirAndUp [NVG_PROXY, RESOLUTION_LOD]) params ["_proxyDir", "_proxyUp"];
    _dir = _proxyDir;
    _up = _proxyUp;
};
private _side = _dir vectorCrossProduct _up;

private _fnc_toShieldSpace = {
    private _offset = _this vectorDiff _origin;
    [_offset vectorDotProduct _side, _offset vectorDotProduct _dir, _offset vectorDotProduct _up]
};
private _start = _rayStart call _fnc_toShieldSpace;
private _delta = (_rayEnd call _fnc_toShieldSpace) vectorDiff _start;

// Segment vs box slab test, t in [0, 1] from source to hit selection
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

// Protected only if the shot passes fully through the shield before reaching the selection;
// a selection inside the box (e.g. the hand holding it) is not covered
if (_miss || {_tEnter <= 0} || {_tExit >= 1}) exitWith {
    TRACE_4("Shield not in the way",_selection,_frameSelection,_tEnter,_tExit);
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

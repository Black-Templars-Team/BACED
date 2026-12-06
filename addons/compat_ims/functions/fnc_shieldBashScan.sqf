#include "..\script_component.hpp"
/*
 * Author: WebKnight, singularmeese
 * Looks for targets in the shield bash's contact box and hits the first one in reach (fnc_shieldBashHit).
 * Updates the charge state: "hitTargets", and on a connecting hit "impact" and "cancelled" (the basher is stopped),
 * plus "executed" when an IMS execution took over the basher.
 *
 * Arguments:
 * 0: Charge state, see fnc_shieldBashCharge <HASHMAP>
 *
 * Return Value:
 * Distance ahead to the nearest target in line (m), NO_CONTACT if none <NUMBER>
 *
 * Example:
 * [_charge] call baced_compat_ims_fnc_shieldBashScan
 *
 * Public: No
 */

#define NO_CONTACT 1e6
#define SCAN_RADIUS 4

// Contact box ahead of the basher (m), around CONTACT_REACH
#define CONTACT_LATE_EXTRA 0.05 // tier 3 only, does not change tier or duration
#define CONTACT_HALF_WIDTH 0.8
#define CONTACT_BEHIND 0.15
#define CONTACT_HEIGHT 1.2

// Moves of units dodging, rolling or in a creature fight, which the bash passes over (lowercase, compared with in)
#define DODGE_STATES ["star_wars_fight_dodge_left", "star_wars_fight_dodge_right", "star_wars_kaatirs_idle", "star_wars_kaatirs_runf", "starwars_landroll", "starwars_landroll_b", "star_wars_kaatirs_dodge"]

params ["_charge"];

private _unit = _charge get "unit";
if (_charge get "impact" || {!alive _unit} || {!local _unit} || {!simulationEnabled _unit} || {SKILL_INACTIVE(_unit)}) exitWith {NO_CONTACT};

private _forward = _charge get "forward";
private _sideways = _charge get "sideways";
private _hitTargets = _charge get "hitTargets";
private _origin = getPosASL _unit;
private _travel = CHARGE_TRAVEL(_unit,_charge get "startPos",_forward);
private _lateTier = _travel >= CHARGE_FULL_DISTANCE * TIER_3_AT;
private _reach = CONTACT_REACH + ([0, CONTACT_LATE_EXTRA] select _lateTier);
private _bashTier = 1 + parseNumber (_travel >= CHARGE_FULL_DISTANCE * TIER_2_AT) + parseNumber _lateTier;
private _approach = NO_CONTACT;

{
    if (
        !(_charge get "impact")
        && {alive _x}
        && {_x != _unit}
        && {isNil {_x getVariable "IMS_IsUnitInvicibleScripted"}}
        && {!(_x in _hitTargets)}
        && {[_unit, _x] call FUNC(isHostile)}
        && {!((toLowerANSI animationState _x) in DODGE_STATES)}
    ) then {
        private _delta = (getPosASL _x) vectorDiff _origin;
        private _ahead = _delta vectorDotProduct _forward;
        if (
            _ahead >= -CONTACT_BEHIND
            && {abs (_delta vectorDotProduct _sideways) <= CONTACT_HALF_WIDTH}
            && {abs (_delta select 2) <= CONTACT_HEIGHT}
            && {!lineIntersects [eyePos _unit, eyePos _x, _unit, _x]}
        ) then {
            _approach = _approach min _ahead;
            if (_ahead <= _reach) then {
                _hitTargets pushBack _x;
                private _outcome = [_unit, _x, _bashTier] call FUNC(shieldBashHit);
                if (_outcome != BASH_OUTCOME_NONE) then {
                    _charge set ["impact", true];
                    _charge set ["cancelled", true];
                    _charge set ["executed", _outcome == BASH_OUTCOME_EXECUTION];
                    _unit setVelocity [0, 0, (velocity _unit) select 2];
                };
            };
        };
    };
} forEach (nearestObjects [_unit, ["Man"], SCAN_RADIUS]);

_approach // return

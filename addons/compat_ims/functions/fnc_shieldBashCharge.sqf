#include "..\script_component.hpp"
/*
 * Author: WebKnight, singularmeese
 * Wind-up and charge of the shield bash, after IMS's SM_Skill_Shield.
 * Instead of IMS's single 39 m/s push, the charge is driven every tick so it brakes on contact,
 * and how far it got sets the tier of the hit (singularmeese's R12 tuning, tested on a 12.3 m reference).
 * Scheduled: called from fnc_shieldBashSkill, which IMS starts with spawn; the sleeps follow the SM_SKILL_Shield animation.
 *
 * Arguments:
 * 0: Unit doing the bash <OBJECT>
 *
 * Return Value:
 * An IMS execution took over the basher (it then manages the attack flags) <BOOL>
 *
 * Example:
 * [player] spawn baced_compat_ims_fnc_shieldBashCharge // must be scheduled
 *
 * Public: No
 */

// Wind-up, in step with the animation (s)
#define DRAW_TIME 0.15
#define RAISE_TIME 0.35
#define SLAM_TIME 0.2
#define BRACE_TIME 0.6

// Speed profile (s, m/s): accelerate, cruise, brake to a stop by CHARGE_END
#define CHARGE_TOP_SPEED 39
#define CHARGE_ACCELERATION 0.10
#define CHARGE_BRAKING 0.20
#define CHARGE_END 0.60
#define CHARGE_TICK 0.015
// The charge runs in steps of these lengths, with contact checks between (they add up to CHARGE_END)
#define CHARGE_STEP_SHORT 0.1
#define CHARGE_STEP_LONG 0.2
#define HOP_SPEED 1.7

// Braking toward a target: within APPROACH_BRAKE_DISTANCE m, reach contact over APPROACH_BRAKE_TIME s, never slower than APPROACH_MIN_SPEED m/s
#define APPROACH_BRAKE_DISTANCE 4
#define APPROACH_BRAKE_TIME 0.035
#define APPROACH_MIN_SPEED 4
// A late-tier charge this close to contact keeps at least LATE_FINISH_SPEED m/s to close the last centimetres
#define LATE_FINISH_WINDOW 0.35
#define LATE_FINISH_SPEED 2

// AI melee Space Marines this close roll away from the bash (m, and roll velocity)
#define DODGE_RADIUS 4.9
#define DODGE_SPEED 9
#define DODGE_LIFT 1.5

#define RECOVER_DELAY 0.2
#define IDLE_DELAY 0.3

// IMS's sound radius (m) and lifetime (s) for the wind-up
#define SKILL_SOUND_RADIUS 50
#define SKILL_SOUND_LIFETIME 5
#define RAISE_SOUND_RADIUS 70
#define SLAM_SOUND_RADIUS 90
#define SLAM_SOUND_LIFETIME 10

params ["_unit"];

PLAY_SOUND(_unit,"thunderHammer_Draw",SKILL_SOUND_RADIUS,SKILL_SOUND_LIFETIME);
sleep DRAW_TIME;
if (SKILL_INACTIVE(_unit)) exitWith {false};

PLAY_SOUND(_unit,"leg_soundeffect",RAISE_SOUND_RADIUS,SKILL_SOUND_LIFETIME);
sleep RAISE_TIME;
if (SKILL_INACTIVE(_unit)) exitWith {false};

PLAY_SOUND(_unit,selectRandom SHIELD_HIT_SOUNDS,SKILL_SOUND_RADIUS,SKILL_SOUND_LIFETIME);
[QGVAR(shieldBashEffects), [_unit]] call CBA_fnc_globalEvent;
sleep SLAM_TIME;
if (SKILL_INACTIVE(_unit)) exitWith {false};

PLAY_SOUND(_unit,"shield_skill",SLAM_SOUND_RADIUS,SLAM_SOUND_LIFETIME);
sleep BRACE_TIME;
if (SKILL_INACTIVE(_unit)) exitWith {false};

private _crack = createVehicle ["Land_RoadCrack_01_4x4_F", [0, 0, 0], [], 0, "CAN_COLLIDE"];
_crack attachTo [_unit, [-0.15, 1.6, 0]];
detach _crack;
_unit setVariable ["AI_CanTurn", 1];

// Charge state, passed to the helpers and fnc_shieldBashScan
private _chargeDir = getDir _unit;
private _charge = createHashMapFromArray [
    ["unit", _unit],
    ["start", time],
    ["dir", _chargeDir],
    ["startPos", getPosASL _unit],
    ["forward", [sin _chargeDir, cos _chargeDir, 0]],
    ["sideways", [cos _chargeDir, -sin _chargeDir, 0]],
    ["hitTargets", []],
    ["impact", false],
    ["cancelled", false],
    ["executed", false]
];

// Drives the charge for a duration, scanning for contact every tick
private _fnc_chargeFor = {
    params ["_charge", "_duration"];
    private _unit = _charge get "unit";
    private _chargeDir = _charge get "dir";
    private _deadline = time + _duration;
    while {time < _deadline} do {
        private _approach = [_charge] call FUNC(shieldBashScan);
        if (local _unit && {!(_charge get "cancelled")} && {alive _unit} && {simulationEnabled _unit} && {SKILL_ACTIVE(_unit)}) then {
            private _elapsed = (time - (_charge get "start")) max 0;
            // Smoothstep over the accelerate, cruise and brake phases
            private _ramp = (((_elapsed / CHARGE_ACCELERATION) min 1) min (((CHARGE_END - _elapsed) / CHARGE_BRAKING) max 0)) max 0;
            private _speed = CHARGE_TOP_SPEED * _ramp * _ramp * (3 - 2 * _ramp);
            if (_approach < APPROACH_BRAKE_DISTANCE) then {
                _speed = _speed min (((_approach - CONTACT_REACH) / APPROACH_BRAKE_TIME) max APPROACH_MIN_SPEED);
            };
            if (
                CHARGE_TRAVEL(_unit,_charge get "startPos",_charge get "forward") >= CHARGE_FULL_DISTANCE * TIER_3_AT
                && {_approach > CONTACT_REACH}
                && {_approach <= CONTACT_REACH + LATE_FINISH_WINDOW}
                && {_elapsed < CHARGE_END}
            ) then {
                _speed = _speed max LATE_FINISH_SPEED;
            };
            _unit setVelocity [_speed * sin _chargeDir, _speed * cos _chargeDir, (velocity _unit) select 2];
        };
        if (_charge get "impact" && {local _unit} && {alive _unit} && {SKILL_ACTIVE(_unit)}) then {
            _unit setVelocity [0, 0, (velocity _unit) select 2];
        };
        sleep CHARGE_TICK;
    };
};

_unit setVelocity [0, 0, HOP_SPEED];
PLAY_SOUND(_unit,"leg_punch",SKILL_SOUND_RADIUS,SKILL_SOUND_LIFETIME);

[_charge, CHARGE_STEP_SHORT] call _fnc_chargeFor;
[_charge] call FUNC(shieldBashScan);
if (SKILL_INACTIVE(_unit)) exitWith {_charge get "executed"};
[_charge, CHARGE_STEP_LONG] call _fnc_chargeFor;
if (SKILL_INACTIVE(_unit)) exitWith {_charge get "executed"};
[_charge, CHARGE_STEP_LONG] call _fnc_chargeFor;
if (SKILL_INACTIVE(_unit)) exitWith {_charge get "executed"};
[_charge, CHARGE_STEP_SHORT] call _fnc_chargeFor;
[_charge] call FUNC(shieldBashScan);
if (SKILL_INACTIVE(_unit)) exitWith {_charge get "executed"};

_charge set ["cancelled", true];
_unit setVelocityModelSpace [0, 0, 0];

// AI melee Space Marines the charge missed roll away from it
private _hitTargets = _charge get "hitTargets";
private _meleeWeapons = missionNamespace getVariable ["IMS_Melee_Weapons", []];
if (!(_charge get "impact") && {_meleeWeapons isEqualType []}) then {
    {
        if (
            !(_x in _hitTargets)
            && {alive _x}
            && {!isPlayer _x}
            && {handgunWeapon _x in _meleeWeapons}
            && {_x isKindOf SPACE_MARINE_BASE}
            && {lifeState _x != DOWNED_STATE}
            && {[_unit, _x] call FUNC(isHostile)}
        ) then {
            private _behind = ((_x worldToModel (_unit modelToWorld [0, 0, 0])) select 1) < 0;
            private _roll = [
                [[-DODGE_SPEED, -DODGE_SPEED, DODGE_LIFT], "starWars_landRoll_b"],
                [[DODGE_SPEED, DODGE_SPEED, DODGE_LIFT], "starWars_landRoll"]
            ] select _behind;
            [_x, _roll select 0, _roll select 1] remoteExec ["strafeFwrd_SW", _x];
        };
    } forEach (nearestObjects [_unit, ["Man"], DODGE_RADIUS]);
};

sleep RECOVER_DELAY;
if (SKILL_INACTIVE(_unit)) exitWith {_charge get "executed"};
[_unit, "melee_armed_idle"] remoteExec ["playMoveNow", 0];
sleep IDLE_DELAY;

if (animationState _unit == "melee_armed_idle") then {
    [_unit, "melee_armed_idle"] remoteExec ["switchMove", 0];
};

_charge get "executed" // return

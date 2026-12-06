#include "..\script_component.hpp"
/*
 * Author: WebKnight, singularmeese
 * Plays the shield bash's local particle effects: a spark on the shield hand, then dust, a ripple and debris as the charge starts.
 * Particle settings are IMS's own. Runs on every client through a CBA event, instead of IMS's remoteExec of spawn.
 *
 * Arguments:
 * 0: Unit doing the bash <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [player] call baced_compat_ims_fnc_shieldBashEffects
 *
 * Public: No
 */

#define SPARK_TIME 0.2
// From the spark to the charge, when the dust and ripple start
#define CHARGE_EFFECTS_DELAY 0.8
#define CHARGE_EFFECTS_TIME 1.1

params ["_unit"];

if (!hasInterface || {isNull _unit}) exitWith {};

private _spark = "#particlesource" createVehicleLocal getPosATL _unit;
_spark attachTo [_unit, [0, 0, 0.6], "LeftHand", true];
_spark setParticleCircle [0, [0, 0, 0]];
_spark setParticleRandom [0, [0, 0, 0], [0, 0, 0], 0, 0, [0, 0, 0, 0], 0, 0];
_spark setDropInterval 0.01;
_spark setParticleParams [["A3\data_f\blesk1", 1, 0, 1], "", "spaceObject", 0.4, 0.4, [0, 0, 0], [0, 0, 0], 0, 0.3, 0.233, 0, [0.01, 0.01, 0.01], [[1, 1, 1, 0.5], [1, 1, 1, 0.1]], [1], 0, 0, "", "", "", 0, true];
[{deleteVehicle _this}, _spark, SPARK_TIME] call CBA_fnc_waitAndExecute;

[{
    params ["_unit"];
    if (isNull _unit || {SKILL_INACTIVE(_unit)}) exitWith {};

    private _dust = "#particlesource" createVehicleLocal getPosATL _unit;
    _dust setParticleClass "HDustVTOL1";
    _dust attachTo [_unit, [0, 0, 0]];

    private _ripple = "#particlesource" createVehicleLocal getPosATL _unit;
    _ripple setParticleCircle [0, [0, 0, 0]];
    _ripple setParticleRandom [0, [0.25, 0.25, 0], [0.175, 0.175, 0], 0, 0.25, [0, 0, 0, 0.1], 0, 0];
    _ripple setParticleParams [["\A3\data_f\ParticleEffects\Universal\Refract.p3d", 1, 0, 1], "", "Billboard", 1, 0.5, [0, 0, 0], [0, 0, 0], 0, 10, 7.9, 0, [10, 10], [[1, 1, 1, 1], [1, 1, 1, 1]], [0.08], 1, 0, "", "", _unit];
    _ripple setDropInterval 0.01;
    _ripple attachTo [_unit, [0, 0, 0]];

    private _debris = "#particlesource" createVehicleLocal getPosATL _unit;
    _debris setParticleCircle [6, [-2, -2, 2]];
    _debris setParticleRandom [0, [0.25, 0.25, 0], [0.175, 0.175, 0], 0, 0.25, [0, 0, 0, 0.1], 0, 0];
    _debris setParticleParams [["\A3\data_f\cl_leaf3", 1, 0, 1], "", "SpaceObject", 1, 12.5, [0, 0, 0], [0, 0, 0.75], 2, 11, 7.9, 0.075, [6, 2, 4], [[0.1, 0.1, 0.1, 1], [0.15, 0.15, 0.15, 0.5], [0.5, 0.5, 0.5, 0]], [0.08], 1, 0, "", "", _unit];
    _debris setDropInterval 0.05;
    _debris attachTo [_unit, [0, 0, 0]];

    [{
        {deleteVehicle _x} forEach _this;
    }, [_dust, _ripple, _debris], CHARGE_EFFECTS_TIME] call CBA_fnc_waitAndExecute;
}, [_unit], CHARGE_EFFECTS_DELAY] call CBA_fnc_waitAndExecute;

#include "..\script_component.hpp"
/*
 * Author: JCalebBR
 * Stows a unit's NVG-slot shield in its inventory while the shield isn't held, and puts it back once it is (see fnc_isShieldWeaponReady).
 * Arma cannot hide a worn proxy, so the shield is unassigned instead; it is only stowed when it fits,
 * since unassignItem deletes an item that has no room. Safe to call repeatedly, including from its own slot changes.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [player] call baced_medical_fnc_updateShieldStowed
 *
 * Public: No
 */

params ["_unit"];

if (!local _unit || {!alive _unit} || {!isNull objectParent _unit}) exitWith {};

if ([_unit] call FUNC(isShieldWeaponReady)) then {
    private _stowed = _unit getVariable [QGVAR(stowedShield), ""];
    if (_stowed == "") exitWith {};

    // Cleared first: assignItem below triggers SlotItemChanged, which calls this again
    _unit setVariable [QGVAR(stowedShield), nil, true];
    // Not if the NVG slot was filled meanwhile or the shield left the inventory
    if (hmd _unit == "" && {_stowed in items _unit}) then {
        TRACE_2("Unstowing shield",_unit,_stowed);
        _unit assignItem _stowed;
    };
} else {
    private _shield = hmd _unit;
    if (_shield == "" || {!([_shield] call FUNC(isShield))} || {!(_unit canAdd _shield)}) exitWith {};

    TRACE_2("Stowing shield",_unit,_shield);
    _unit setVariable [QGVAR(stowedShield), _shield, true];
    _unit unassignItem _shield;
};

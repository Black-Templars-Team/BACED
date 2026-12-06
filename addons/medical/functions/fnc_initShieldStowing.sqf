#include "..\script_component.hpp"
/*
 * Author: JCalebBR
 * Adds the event handlers that stow and unstow a unit's NVG-slot shield as weapons and the NVG slot change (see fnc_updateShieldStowed).
 * Added on every machine; the update only acts where the unit is local. Handlers carry over to the respawned unit.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [player] call baced_medical_fnc_initShieldStowing
 *
 * Public: No
 */

// getSlotItemName id of the NVG (HMD) slot
#define HMD_SLOT 616

params ["_unit"];

// Fires on weapon and fire-mode switches, but not for players inside vehicles (see GetOutMan)
_unit addEventHandler ["WeaponChanged", {
    params ["_unit", "", "_newWeapon"];
    if (_newWeapon in HELD_ITEM_WEAPONS) exitWith {};
    [_unit] call FUNC(updateShieldStowed);
}];

// A shield put on while it can't be held is stowed straight away
_unit addEventHandler ["SlotItemChanged", {
    params ["_unit", "", "_slot"];
    if (_slot != HMD_SLOT) exitWith {};
    [_unit] call FUNC(updateShieldStowed);
}];

_unit addEventHandler ["GetOutMan", {
    params ["_unit"];
    [_unit] call FUNC(updateShieldStowed);
}];

// The loadout may not be complete when init runs
[LINKFUNC(updateShieldStowed), [_unit]] call CBA_fnc_execNextFrame;

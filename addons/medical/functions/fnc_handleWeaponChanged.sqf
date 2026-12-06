#include "..\script_component.hpp"
/*
 * Author: JCalebBR
 * WeaponChanged XEH: stows or unstows the unit's NVG-slot shield for the new weapon (see fnc_updateShieldStowed).
 * Selecting a grenade or explosive (Throw/Put, reported since Arma 2.22) leaves the shield as it is.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Previous weapon <STRING>
 * 2: New weapon <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * [player, "", "arifle_MX_F"] call baced_medical_fnc_handleWeaponChanged
 *
 * Public: No
 */

params ["_unit", "", "_newWeapon"];

if (_newWeapon in HELD_ITEM_WEAPONS) exitWith {};

[_unit] call FUNC(updateShieldStowed);

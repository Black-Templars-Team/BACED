#include "..\script_component.hpp"
/*
 * Author: WebKnight, singularmeese
 * Returns whether a unit is too heavy for a shield bash (IMS's own rule): very heavy body armor or a WBK monster.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * Immune <BOOL>
 *
 * Example:
 * [cursorObject] call baced_compat_ims_fnc_isBashImmune
 *
 * Public: No
 */

// HitBody armor of the unit's uniform above which IMS treats it as a dreadnought-class target
#define IMMUNE_ARMOR 6000

params ["_unit"];

private _uniformClass = getText (configFile >> "CfgWeapons" >> uniform _unit >> "ItemInfo" >> "uniformClass");
private _armor = getNumber (configFile >> "CfgVehicles" >> _uniformClass >> "HitPoints" >> "HitBody" >> "armor");

_armor > IMMUNE_ARMOR || {_unit isKindOf "WBK_DT_1"} || {_unit isKindOf "WBK_DT_Cont_1"}

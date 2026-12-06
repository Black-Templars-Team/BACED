#include "..\script_component.hpp"
/*
 * Author: JCalebBR
 * Returns whether an NVG-slot item is a shield.
 * Shields either set IMS_isShield = "true" in their CfgWeapons class, or are in IMS's own IMS_Sheilds list
 * (IMS's built-in shields and Steve's 30k shields, which have no IMS_isShield).
 *
 * Arguments:
 * 0: Item class <STRING>
 *
 * Return Value:
 * Shield <BOOL>
 *
 * Example:
 * ["Steve_30k_Combat_S_1_NVG"] call baced_medical_fnc_isShield
 *
 * Public: No
 */

params ["_class"];

toLowerANSI getText (configFile >> "CfgWeapons" >> _class >> "IMS_isShield") == "true"
    || {_class in (missionNamespace getVariable ["IMS_Sheilds", []])}

#include "..\script_component.hpp"
/*
 * Author: JCalebBR
 * SlotItemChanged XEH: a shield put in the NVG slot while it can't be held is stowed straight away (see fnc_updateShieldStowed).
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Item <STRING>
 * 2: Slot id, as getSlotItemName <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [player, "NVGoggles", 616] call baced_medical_fnc_handleSlotItemChanged
 *
 * Public: No
 */

// getSlotItemName id of the NVG (HMD) slot
#define HMD_SLOT 616

params ["_unit", "", "_slot"];

if (_slot != HMD_SLOT) exitWith {};

[_unit] call FUNC(updateShieldStowed);

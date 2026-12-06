#include "..\script_component.hpp"
/*
 * Author: singularmeese
 * Returns whether a shield bash from one unit may affect another: their sides must differ and not be friendly.
 *
 * Arguments:
 * 0: Unit doing the bash <OBJECT>
 * 1: Other unit <OBJECT>
 *
 * Return Value:
 * Hostile <BOOL>
 *
 * Example:
 * [player, cursorObject] call baced_compat_ims_fnc_isHostile
 *
 * Public: No
 */

params ["_unit", "_other"];

private _side = side group _unit;
private _otherSide = side group _other;

_side isNotEqualTo _otherSide && {(_side getFriend _otherSide) < FRIENDLY_THRESHOLD}

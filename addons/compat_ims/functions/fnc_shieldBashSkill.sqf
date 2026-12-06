#include "..\script_component.hpp"
/*
 * Author: WebKnight, singularmeese
 * Shield bash skill of IMS Space Marines. Replaces IMS's SM_Skill_Shield (see XEH_postInit).
 * Scheduled: IMS starts SM_Skill_Shield with spawn, and the charge's sleeps follow the SM_SKILL_Shield animation.
 *
 * Arguments:
 * Unit doing the bash, passed as _this the way IMS calls it <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * player spawn baced_compat_ims_fnc_shieldBashSkill
 *
 * Public: No
 */

#define SKILL_COOLDOWN 30

private _unit = _this;

if (!local _unit || {!alive _unit} || {!simulationEnabled _unit}) exitWith {};
if (!isNil {_unit getVariable "SM_CanUseSkill"}) exitWith {};
if ((_unit getVariable ["canMakeAttack", 0]) != 0 || {SKILL_ACTIVE(_unit)}) exitWith {};

_unit setVariable ["SM_CanUseSkill", 1];
[{
    _this setVariable ["SM_CanUseSkill", nil];
    if (isPlayer _this) then {
        systemChat LLSTRING(SkillReady);
    };
}, _unit, SKILL_COOLDOWN] call CBA_fnc_waitAndExecute;

_unit setVariable ["canMakeAttack", 1];
_unit setVariable ["actualSwordBlock", 1, true];
[_unit, SKILL_ANIM] remoteExec ["switchMove", 0];
_unit playActionNow "Disable_Gesture";

// The unit is invulnerable during the bash, as in IMS. IMS never turns damage back on afterwards,
// which under ACE left the unit immune to everything until its next melee action; restore what it had.
private _damageAllowed = isDamageAllowed _unit;
_unit allowDamage false;

private _executed = [_unit] call FUNC(shieldBashCharge);

_unit allowDamage _damageAllowed;

// Back to idle however the bash ended (completed, or interrupted by a hit or reaction), as IMS's hit reactions do;
// an IMS execution that took over the unit clears these itself when it ends
if (!_executed) then {
    _unit setVariable ["canMakeAttack", 0, true];
    _unit setVariable ["AI_CanTurn", 0, true];
    _unit setVariable ["actualSwordBlock", 0, true];
};

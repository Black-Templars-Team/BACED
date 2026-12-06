#include "..\script_component.hpp"
/*
 * Author: singularmeese
 * Plays a Space Marine's reaction to a shield bash where it is local: a block, a stagger or a knockdown.
 * The target is held in the reaction move for its length, then returned to an idle that fits its weapon.
 *
 * Arguments:
 * 0: Target <OBJECT>
 * 1: Unit doing the bash <OBJECT>
 * 2: Reaction tier, BASH_TIER_BLOCKED to BASH_TIER_KNOCKDOWN <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [cursorObject, player, 1] call baced_compat_ims_fnc_shieldBashReaction
 *
 * Public: No
 */

// Knockdown push away from the basher (m/s), repeated after KNOCK_REPUSH_TIME s while the move holds
#define KNOCK_SPEED 3
#define KNOCK_LIFT 0.5
#define KNOCK_RELIFT 0.7
#define KNOCK_REPUSH_TIME 0.2

// How long each reaction holds the target (s); a stagger or block may end early once its move is over
#define STAGGER_TIME 1.10
#define KNOCK_TIME 2.70
#define SHIELD_BLOCK_TIME 2.45
#define MIN_HOLD_TIME 0.15

#define KNOCK_ANIM "DT_Player_pushedBackwards"
#define SHIELD_BLOCK_ANIM "IMS_Shield_Hit_1"

params [["_target", objNull, [objNull]], ["_unit", objNull, [objNull]], ["_tier", -1, [0]]];

if (
    isNull _unit
    || {isNull _target}
    || {!local _target}
    || {!alive _target}
    || {!(_tier in [BASH_TIER_BLOCKED, BASH_TIER_STAGGER, BASH_TIER_KNOCKDOWN])}
    || {!(_target isKindOf SPACE_MARINE_BASE)}
    || {lifeState _target == DOWNED_STATE}
    || {_target getVariable ["ACE_isUnconscious", false]}
    || {!isNil {_target getVariable "IMS_IsUnitInvicibleScripted"}}
    || {!([_unit, _target] call FUNC(isHostile))}
    || {[_target] call FUNC(isBashImmune)}
) exitWith {};

private _moves = configFile >> getText (configOf _target >> "moves") >> "States";
private _blocked = _tier == BASH_TIER_BLOCKED;
private _shielded = hmd _target in IMS_Sheilds;
private _knock = _tier == BASH_TIER_KNOCKDOWN && {isClass (_moves >> KNOCK_ANIM)};

private _anim = ["starWars_lightsaber_hit_1", "starWars_lightsaber_hit_2"] select (_tier == BASH_TIER_KNOCKDOWN);
if (_blocked) then {
    private _weapon = handgunWeapon _target;
    _anim = "starWars_lightsaber_block_1";
    if (_weapon in IMS_Melee_Greatswords && {isClass (_moves >> "WBK_IMS_ZweiType_Block")}) then {
        _anim = "WBK_IMS_ZweiType_Block";
    };
    if (
        (_weapon in IMS_Melee_Heavy || {_weapon in IMS_Melee_Alebard} || {_weapon in IMS_Melee_HeavyWeapons_SPACEMARINES})
        && {isClass (_moves >> "starWars_lightsaber_block_heavy")}
    ) then {
        _anim = "starWars_lightsaber_block_heavy";
    };
    if (_shielded && {isClass (_moves >> SHIELD_BLOCK_ANIM)}) then {
        _anim = SHIELD_BLOCK_ANIM;
    };
};
if (_knock) then {
    _anim = KNOCK_ANIM;
};

private _sound = selectRandom ([LEG_HIT_SOUNDS, SHIELD_HIT_SOUNDS] select (_blocked && _shielded));
PLAY_SOUND(_target,_sound,IMPACT_SOUND_RADIUS,IMPACT_SOUND_LIFETIME);

// Without the reaction move, fall back to IMS's guard or flinch gesture
if (!isClass (_moves >> _anim)) exitWith {
    private _gesture = "WBK_Kulak_HitNonFists";
    if (_blocked) then {
        _gesture = ["twoHanded_block", "shield_block"] select _shielded;
    };
    _target playActionNow _gesture;
};

if (_target getVariable [QGVAR(reactionBusy), false]) exitWith {};
_target setVariable [QGVAR(reactionBusy), true];

// AI features to give back when the reaction ends. The attack flags are reset to idle instead, as IMS's hit reactions do:
// the bash interrupts whatever the target was doing, so earlier values (e.g. mid-bash) would leave it unable to attack
private _restore = [
    _target checkAIFeature "MOVE",
    _target checkAIFeature "FSM"
];
if (!isPlayer _target) then {
    _target disableAI "MOVE";
    _target disableAI "FSM";
};
_target setVariable ["canMakeAttack", 1, true];
_target setVariable ["AI_CanTurn", 1, true];
_target setVariable ["actualSwordBlock", 0, true];

private _toward = _target getDir _unit;
_target playActionNow "Disable_Gesture";
if (!_blocked) then {
    _target setDir _toward;
};
_target switchMove _anim;
if (_knock) then {
    _target setVelocity [-KNOCK_SPEED * sin _toward, -KNOCK_SPEED * cos _toward, KNOCK_LIFT];
} else {
    _target playMoveNow _anim;
};

private _duration = [STAGGER_TIME, KNOCK_TIME] select _knock;
if (_anim == SHIELD_BLOCK_ANIM) then {
    _duration = SHIELD_BLOCK_TIME;
};

[{
    params ["_args", "_handle"];
    _args params ["_target", "_anim", "_knock", "_toward", "_start", "_duration", "_restore", "_repushed"];

    private _elapsed = time - _start;
    private _safe = alive _target && {local _target} && {lifeState _target != DOWNED_STATE} && {!(_target getVariable ["ACE_isUnconscious", false])};
    private _active = (toLowerANSI animationState _target) == toLowerANSI _anim;

    if (_knock && {!_repushed} && {_elapsed >= KNOCK_REPUSH_TIME}) then {
        _args set [7, true];
        if (_safe && {_active}) then {
            _target setVelocity [-KNOCK_SPEED * sin _toward, -KNOCK_SPEED * cos _toward, KNOCK_RELIFT];
        };
    };

    if (_safe && {_elapsed < _duration} && {_knock || {_elapsed <= MIN_HOLD_TIME} || {_active}}) exitWith {};

    [_handle] call CBA_fnc_removePerFrameHandler;

    if (_safe) then {
        private _recover = "AmovPercMstpSnonWnonDnon";
        private _weapon = currentWeapon _target;
        if (_weapon != "") then {
            if (_weapon == primaryWeapon _target) then {
                _recover = "AmovPercMstpSrasWrflDnon";
            };
            if (_weapon == handgunWeapon _target) then {
                _recover = "AmovPercMstpSrasWpstDnon";
            };
            private _meleeWeapons = missionNamespace getVariable ["IMS_Melee_Weapons", []];
            if (_meleeWeapons isEqualType [] && {_weapon in _meleeWeapons}) then {
                _recover = "melee_armed_idle";
            };
        };
        private _state = toLowerANSI animationState _target;
        if (_state in [toLowerANSI _anim, "unconscious", "melee_armed_idle"] || {(_state find "unconsciousrevive") == 0}) then {
            _target switchMove _recover;
            _target playMoveNow _recover;
        };
    };

    // Also when the target changed owner meanwhile: the public flags can be set from any machine, and
    // enableAI here clears what disableAI stored on this machine (the new owner never had them disabled)
    _restore params ["_move", "_fsm"];
    if (!isPlayer _target) then {
        if (_move) then {_target enableAI "MOVE"};
        if (_fsm) then {_target enableAI "FSM"};
    };
    _target setVariable ["canMakeAttack", 0, true];
    _target setVariable ["AI_CanTurn", 0, true];
    _target setVariable ["actualSwordBlock", 0, true];
    _target setVariable [QGVAR(reactionBusy), nil];
}, 0, [_target, _anim, _knock, _toward, time, _duration, _restore, false]] call CBA_fnc_addPerFrameHandler;

#include "..\script_component.hpp"
/*
 * Author: WebKnight, singularmeese
 * Resolves a shield bash reaching a target.
 * The charge's reach gives a tier; a hit from behind raises it and a facing block lowers it.
 * Space Marines below the execution tier block, stagger or are knocked down (fnc_shieldBashReaction);
 * at it, and for any Space Marine without a melee weapon in hand, IMS's execution plays.
 * Infantry and downed units are killed as in IMS; bash-immune units stop the charge.
 *
 * Arguments:
 * 0: Unit doing the bash <OBJECT>
 * 1: Target <OBJECT>
 * 2: Tier the charge reached, 1 to 3 <NUMBER>
 *
 * Return Value:
 * BASH_OUTCOME_NONE (passed over), BASH_OUTCOME_STOP (connected, the charge stops)
 * or BASH_OUTCOME_EXECUTION (connected, an IMS execution takes over the basher) <NUMBER>
 *
 * Example:
 * [player, cursorObject, 2] call baced_compat_ims_fnc_shieldBashHit
 *
 * Public: No
 */

// Angle between the target's facing and the basher: within FACING_ANGLE it is facing the bash, beyond REAR_ANGLE hit from behind
#define FACING_ANGLE 60
#define REAR_ANGLE 120

// IMS's concentration drain on the basher when it runs into an immune target
#define IMMUNE_CONCENTRATION_DRAIN 228
#define IMMUNE_SOUND_RADIUS 30

// Push IMS gives infantry killed by the bash (m/s backwards, m/s up)
#define DEATH_PUSH_SPEED 5
#define DEATH_PUSH_LIFT 3

// Guard gestures and moves IMS uses for a block (lowercase, compared with in)
#define BLOCK_GESTURES ["fp_knife_block_2", "fp_knife_block_1", "fp_knife_block", "fp_rapier_block", "fp_rapier_block_2", "fp_rapier_block_1", "fp_twohanded_blocked_2", "fp_twohanded_blocked_1", "fp_onehanded_blocked_2", "fp_onehanded_blocked_1", "twohanded_sword_heavy_block", "star_wars_twohandblock", "shield_block", "twohanded_block", "starwars_lightsaber_block_loop", "star_wars_fight_alebarda_block_gesture"]
#define BLOCK_STATES ["wbk_ims_zweitype_block", "starwars_lightsaber_block_heavy", "starwars_lightsaber_block_1", "starwars_lightsaber_block_2", "starwars_lightsaber_block_3", "starwars_lightsaber_blockpursuit"]

params ["_unit", "_target", "_bashTier"];

private _downed = lifeState _target == DOWNED_STATE;
private _marine = _target isKindOf SPACE_MARINE_BASE;
private _infantry = !_marine && {getText (configOf _target >> "moves") == "CfgMovesMaleSdr"};

private _reactionTier = _bashTier;
if (!_downed) then {
    private _impactAngle = abs ((((_target getDir _unit) - getDir _target + 540) % 360) - 180);
    if (_impactAngle >= REAR_ANGLE) then {
        _reactionTier = _bashTier + 1;
    } else {
        private _blocking = (_target getVariable ["actualSwordBlock", 0]) == 1
            || {(toLowerANSI gestureState _target) in BLOCK_GESTURES}
            || {(toLowerANSI animationState _target) in BLOCK_STATES};
        if (_impactAngle <= FACING_ANGLE && {_blocking}) then {
            _reactionTier = _bashTier - 1;
        };
    };
};
_reactionTier = (_reactionTier max BASH_TIER_BLOCKED) min BASH_TIER_EXECUTE;

// The tier ladder is for Space Marines; infantry die to any bash, as in IMS
if (_infantry) then {
    _reactionTier = BASH_TIER_EXECUTE;
};

if ([_target] call FUNC(isBashImmune)) exitWith {
    PLAY_SOUND(_unit,selectRandom LEG_HIT_SOUNDS,IMMUNE_SOUND_RADIUS,IMPACT_SOUND_LIFETIME);
    PLAY_SOUND(_unit,"dobi_bones",IMMUNE_SOUND_RADIUS,IMPACT_SOUND_LIFETIME);
    [_unit, IMMUNE_CONCENTRATION_DRAIN, _target] remoteExec ["concentrationToZero", _unit];
    BASH_OUTCOME_STOP // return
};

// Other living movesets (animals, creatures) are passed through
if (!_downed && {!_marine} && {!_infantry}) exitWith {BASH_OUTCOME_NONE};

// A Space Marine without its melee weapon in hand cannot take the bash; IMS_Melee_Weapons may be missing on older IMS
if (_marine) then {
    private _meleeWeapons = missionNamespace getVariable ["IMS_Melee_Weapons", []];
    if (_meleeWeapons isEqualType [] && {_meleeWeapons isNotEqualTo []} && {!(currentWeapon _target in _meleeWeapons)}) then {
        _reactionTier = BASH_TIER_EXECUTE;
    };
};

// Below the execution tier a downed unit is passed over
if (_reactionTier < BASH_TIER_EXECUTE) exitWith {
    if (!_downed) then {
        [QGVAR(shieldBashReaction), [_target, _unit, _reactionTier], _target] call CBA_fnc_targetEvent;
    };
    [BASH_OUTCOME_STOP, BASH_OUTCOME_NONE] select _downed // return
};

if (_downed) exitWith {
    PLAY_SOUND(_target,selectRandom LEG_HIT_SOUNDS,IMPACT_SOUND_RADIUS,IMPACT_SOUND_LIFETIME);
    _target setDamage 1;
    BASH_OUTCOME_STOP // return
};

if (_infantry) exitWith {
    PLAY_SOUND(_target,selectRandom LEG_HIT_SOUNDS,IMPACT_SOUND_RADIUS,IMPACT_SOUND_LIFETIME);
    [_target, selectRandom ["lightsaber_death_6", "lightsaber_death_8"]] remoteExec ["switchMove", 0];
    private _targetDir = getDir _target;
    [_target, [-DEATH_PUSH_SPEED * sin _targetDir, -DEATH_PUSH_SPEED * cos _targetDir, DEATH_PUSH_LIFT]] remoteExec ["setVelocity", _target];
    _target setDamage 1;
    BASH_OUTCOME_STOP // return
};

[_unit, _target] spawn SM_Execution;
_unit setVelocityModelSpace [0, 0, 0];

BASH_OUTCOME_EXECUTION // return

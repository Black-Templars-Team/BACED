#include "..\script_component.hpp"
/*
 * Author: JCalebBR, singularmeese
 * Returns whether the weapon in a unit's hands lets its NVG-slot shield block.
 * The shield is held while the unit has its handgun-slot weapon out (where IMS puts melee weapons),
 * or a primary weapon made to be used with a shield: its displayName ends in "(Shield)",
 * or its handAnim is the 30k pistol-and-shield pose. Other primaries, launchers and empty hands lower the shield.
 * A grenade or explosive selected (Throw/Put) keeps the shield up.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * Shield raised <BOOL>
 *
 * Example:
 * [player] call baced_medical_fnc_isShieldWeaponReady
 *
 * Public: No
 */

// Suffix shield weapons carry in their displayName, e.g. "[BTA] Clementia Imperatoris (Shield)"
#define SHIELD_WEAPON_SUFFIX "(Shield)"
// Pistol-and-shield hand pose of Steve's 30k weapons (Phobos, Ryza, Tigrus, Volkite pistols), lowercase without a leading backslash
#define SHIELD_HAND_ANIM "steve_30k_weps3\anim\pands.rtm"

params ["_unit"];

private _weapon = currentWeapon _unit;

if (_weapon == "") exitWith {false};
if (_weapon == handgunWeapon _unit) exitWith {true};
if (_weapon in HELD_ITEM_WEAPONS) exitWith {true};
if (_weapon != primaryWeapon _unit) exitWith {false};

GVAR(shieldWeaponCache) getOrDefaultCall [_weapon, {
    TRACE_1("Cache miss",_weapon);
    private _weaponConfig = configFile >> "CfgWeapons" >> _weapon;

    private _displayName = getText (_weaponConfig >> "displayName");
    private _suffixLength = count SHIELD_WEAPON_SUFFIX;
    private _hasSuffix = count _displayName >= _suffixLength
        && {(_displayName select [count _displayName - _suffixLength]) == SHIELD_WEAPON_SUFFIX};

    _hasSuffix || {
        (getArray (_weaponConfig >> "handAnim")) findIf {
            _x isEqualType "" && {
                private _path = toLowerANSI _x;
                if (_path select [0, 1] == "\") then {
                    _path = _path select [1];
                };
                _path == SHIELD_HAND_ANIM
            }
        } != -1
    } // return
}, true]

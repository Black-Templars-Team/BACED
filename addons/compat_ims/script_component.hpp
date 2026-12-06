#define COMPONENT compat_ims
#define COMPONENT_BEAUTIFIED Improved Melee System Compatibility
#include "\z\baced\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#ifdef DEBUG_ENABLED_COMPAT_IMS
    #define DEBUG_MODE_FULL
#endif

#ifdef DEBUG_SETTINGS_COMPAT_IMS
    #define DEBUG_SETTINGS DEBUG_SETTINGS_COMPAT_IMS
#endif

#include "\z\baced\addons\main\script_macros.hpp"

// IMS's helper that plays a sound on a unit for everyone: [source, sound, radius (m), lifetime (s)]
#define IMS_SOUND_SCRIPT "\WebKnight_StarWars_Mechanic\createSoundGlobal.sqf"
#define PLAY_SOUND(source,sound,radius,lifetime) [source, sound, radius, lifetime] spawn GVAR(createSoundGlobal)

// Animation IMS plays for the whole shield bash
#define SKILL_ANIM "SM_SKILL_Shield"
#define SKILL_ACTIVE(unit) (animationState unit == SKILL_ANIM)
#define SKILL_INACTIVE(unit) (animationState unit != SKILL_ANIM)

#define SPACE_MARINE_BASE "TIOWSpaceMarine_Base"
#define DOWNED_STATE "INCAPACITATED"

// Sides at least this friendly are never bashed (IMS's own friendliness cut-off)
#define FRIENDLY_THRESHOLD 0.6

// Reaction tiers of a bashed target
#define BASH_TIER_BLOCKED 0
#define BASH_TIER_STAGGER 1
#define BASH_TIER_KNOCKDOWN 2
#define BASH_TIER_EXECUTE 3

#define LEG_HIT_SOUNDS ["leg_hit1", "leg_hit2", "leg_hit3"]
#define SHIELD_HIT_SOUNDS ["sword_on_wood_shield01", "sword_on_wood_shield02", "sword_on_wood_shield03"]

// IMS's sound radius (m) and lifetime (s) for impact sounds on the target
#define IMPACT_SOUND_RADIUS 60
#define IMPACT_SOUND_LIFETIME 5

// What a bash reaching a target did (fnc_shieldBashHit)
#define BASH_OUTCOME_NONE 0
#define BASH_OUTCOME_STOP 1
#define BASH_OUTCOME_EXECUTION 2 // an IMS execution took over the basher

// R12 tuning: a full charge covers CHARGE_FULL_DISTANCE m; tier 2 from TIER_2_AT and tier 3 from TIER_3_AT of it
#define CHARGE_FULL_DISTANCE 12.3
#define TIER_2_AT 0.35
#define TIER_3_AT 0.85
// Reach of the contact box ahead of the basher (m)
#define CONTACT_REACH 1.8

// Distance the charge has covered along its direction (m)
#define CHARGE_TRAVEL(unit,startPos,forward) ((((getPosASL unit) vectorDiff (startPos)) vectorDotProduct (forward)) max 0)

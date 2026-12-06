#define COMPONENT medical
#define COMPONENT_BEAUTIFIED Medical
#include "\z\baced\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#ifdef DEBUG_ENABLED_MEDICAL
    #define DEBUG_MODE_FULL
#endif

#ifdef DEBUG_SETTINGS_MEDICAL
    #define DEBUG_SETTINGS DEBUG_SETTINGS_MEDICAL
#endif

#include "\z\baced\addons\main\script_macros.hpp"

// NVG proxy of the character models, found in the resolution LOD; shields are worn on it
#define NVG_PROXY "proxy:\a3\characters_f\proxies\hmd.001"
#define RESOLUTION_LOD 1

// Pseudo-weapons current while a grenade or explosive is selected; they don't put the shield down
#define HELD_ITEM_WEAPONS ["Throw", "Put"]

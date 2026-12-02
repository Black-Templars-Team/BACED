#define COMPONENT compat_blacktemplars
#define COMPONENT_BEAUTIFIED Black Templars Armoury Compatibility

#include "\z\ace\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#include "\z\ace\addons\main\script_macros.hpp"

// Box of BT_BGShield1 (BlackTemplarArmoury\models\bg_shield.p3d, visual LOD), in model coordinates.
// Narthecium + shield (+ cape) models carry more than the plate, so their own box is far too large.
#define SHIELD_BOUNDS_BGSHIELD IMS_shieldBounds[] = {{0.74591, -0.45711, -0.43224}, {1.58717, 1.52092, 0.64808}}

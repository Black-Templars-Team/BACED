#include "script_component.hpp"

ADDON = false;

#include "XEH_PREP.hpp"

// Cache for bounding boxes of shields worn in the NVG slot
GVAR(shieldCache) = createHashMap;
// Cache for the rest pose of the bones rigged shields follow, per unit model
GVAR(shieldRestCache) = createHashMap;
// Cache of primary weapons a shield can be held with
GVAR(shieldWeaponCache) = createHashMap;

ADDON = true;

#include "script_component.hpp"

ADDON = false;

#include "XEH_PREP.hpp"

// Cache for bounding boxes of shields worn in the NVG slot
GVAR(shieldCache) = createHashMap;
// Cache for the rest pose of the bones rigged shields follow, per unit model
GVAR(shieldRestCache) = createHashMap;
// Cache of primary weapons a shield can be held with
GVAR(shieldWeaponCache) = createHashMap;

// Stow NVG-slot shields while they aren't held, on every unit (also those created before this ran)
["CAManBase", "init", LINKFUNC(initShieldStowing), true, [], true] call CBA_fnc_addClassEventHandler;

ADDON = true;

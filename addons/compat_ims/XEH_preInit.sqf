#include "script_component.hpp"

ADDON = false;

#include "XEH_PREP.hpp"

// IMS runs this file with execVM for every sound; compiled once here instead
GVAR(createSoundGlobal) = compileScript [IMS_SOUND_SCRIPT];

ADDON = true;

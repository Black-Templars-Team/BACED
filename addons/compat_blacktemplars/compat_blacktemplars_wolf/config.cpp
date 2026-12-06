#include "script_component.hpp"

class CfgPatches {
    class SUBADDON {
        name = COMPONENT_NAME;
        units[] = {};
        weapons[] = {};
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {
            "baced_medical",
            "BlackTemplarArmoury_TIOW",
            "BT_Armoury_Icywolf"
        };
        skipWhenMissingDependencies = 1;
        author = "BACED Team";
        authors[] = {"JCalebBR"};
        url = "https://github.com/Black-Templars-Team/BACED";
        VERSION_CONFIG;

        addonRootClass = QUOTE(ADDON);
    };
};

#include "CfgWeapons.hpp"

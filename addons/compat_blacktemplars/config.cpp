#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        units[] = {};
        weapons[] = {};
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {"baced_medical", "BlackTemplarArmoury_TIOW"};
        skipWhenMissingDependencies = 1;
        // With the Wolf addon loaded, it redefines these classes with other parents; the wolf subaddon patches them then
        skipWhenAnyAddonPresent[] = {"BT_Armoury_Icywolf"}; // requires 2.22
        author = "BACED Team";
        authors[] = {"JCalebBR"};
        url = "https://github.com/Black-Templars-Team/BACED";
        VERSION_CONFIG;
    };
};

#include "CfgWeapons.hpp"

#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        units[] = {};
        weapons[] = {};
        requiredVersion = REQUIRED_VERSION;
        // WBK_MeleeMechanics is IMS's core (WebKnight_StarWars_Mechanic), which defines SM_Skill_Shield
        requiredAddons[] = {"baced_main", "WBK_MeleeMechanics"};
        skipWhenMissingDependencies = 1;
        author = "BACED Team";
        authors[] = {"singularmeese", "JCalebBR"};
        url = "https://github.com/Black-Templars-Team/BACED";
        VERSION_CONFIG;
    };
};

#include "CfgEventHandlers.hpp"

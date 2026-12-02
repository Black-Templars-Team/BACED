#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        units[] = {};
        weapons[] = {};
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {"BlackTemplarArmoury_TIOW"};
        skipWhenMissingDependencies = 1;
        // With the Wolf addon loaded, it redefines these classes with other parents; the wolf subaddon patches them then
        skipWhenAnyAddonPresent[] = {"BT_Armoury_Icywolf"}; // requires 2.22
        author = ECSTRING(common,ACETeam);
        authors[] = {"JCalebBR"};
        url = ECSTRING(main,URL);
        VERSION_CONFIG;
    };
};

#include "CfgWeapons.hpp"

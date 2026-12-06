class Extended_PreStart_EventHandlers {
    class ADDON {
        init = QUOTE(call COMPILE_SCRIPT(XEH_preStart));
    };
    #define HOOK(comp) ACE_XEH_HOOK(comp,XEH_preStart)
    #include "ace_overrides.hpp"
    #undef HOOK
};

class Extended_PreInit_EventHandlers {
    class ADDON {
        init = QUOTE(call COMPILE_SCRIPT(XEH_preInit));
    };
    #define HOOK(comp) ACE_XEH_HOOK(comp,XEH_preInit)
    #include "ace_overrides.hpp"
    #undef HOOK
};

// Stow NVG-slot shields while they aren't held (fnc_updateShieldStowed), on every unit, AI included.
// CBA XEH also covers respawned units; the update only acts where the unit is local.
class Extended_InitPost_EventHandlers {
    class CAManBase {
        class ADDON {
            init = QUOTE(call FUNC(updateShieldStowed));
        };
    };
};

class Extended_Respawn_EventHandlers {
    class CAManBase {
        class ADDON {
            respawn = QUOTE(call FUNC(updateShieldStowed));
        };
    };
};

class Extended_WeaponChanged_EventHandlers {
    class CAManBase {
        class ADDON {
            weaponChanged = QUOTE(call FUNC(handleWeaponChanged));
        };
    };
};

class Extended_SlotItemChanged_EventHandlers {
    class CAManBase {
        class ADDON {
            slotItemChanged = QUOTE(call FUNC(handleSlotItemChanged));
        };
    };
};

// WeaponChanged doesn't fire for players inside vehicles
class Extended_GetOutMan_EventHandlers {
    class CAManBase {
        class ADDON {
            getOutMan = QUOTE(call FUNC(updateShieldStowed));
        };
    };
};

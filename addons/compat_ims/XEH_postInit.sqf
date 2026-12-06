#include "script_component.hpp"

// On every machine: reactions run where the bashed unit is local, effects on every client
[QGVAR(shieldBashReaction), LINKFUNC(shieldBashReaction)] call CBA_fnc_addEventHandler;
[QGVAR(shieldBashEffects), LINKFUNC(shieldBashEffects)] call CBA_fnc_addEventHandler;

// IMS defines SM_Skill_Shield in its preInit and starts it by name (_unit spawn SM_Skill_Shield), so replacing the global is enough
if (!isNil "SM_Skill_Shield" && {SM_Skill_Shield isEqualType {}}) then {
    SM_Skill_Shield = FUNC(shieldBashSkill);
} else {
    WARNING("IMS SM_Skill_Shield not found, shield bash left as is");
};

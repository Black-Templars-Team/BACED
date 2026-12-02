// Parents as BT_Armoury_Icywolf leaves them: it redefines Narth_LE_S, Narth_LE_T_S, Narth_RE_S and Narth_RE_T_S on Narth
class CfgWeapons {
    class Narth;
    class Narth_S;
    class Narth_CTS;
    class Narth_LE_C_T_S;
    class Narth_RE_C_T_S;
    class Narth_BRE_C_T_S;

    class Narth_TS: Narth {
        SHIELD_BOUNDS_BGSHIELD;
    };
    class Narth_LE_S: Narth {
        SHIELD_BOUNDS_BGSHIELD;
    };
    class Narth_LE_T_S: Narth {
        SHIELD_BOUNDS_BGSHIELD;
    };
    class Narth_RE_S: Narth {
        SHIELD_BOUNDS_BGSHIELD;
    };
    class Narth_RE_T_S: Narth {
        SHIELD_BOUNDS_BGSHIELD;
    };

    class Narth_S_AL: Narth_CTS {
        SHIELD_BOUNDS_BGSHIELD;
    };
    class B_Narth_S_AL: Narth_CTS {
        SHIELD_BOUNDS_BGSHIELD;
    };
    class B_Narth_S: Narth_S {
        SHIELD_BOUNDS_BGSHIELD;
    };
    class B_Narth_TS: Narth_TS {
        SHIELD_BOUNDS_BGSHIELD;
    };
    class Narth_LE_S_AL: Narth_LE_C_T_S {
        SHIELD_BOUNDS_BGSHIELD;
    };
    class Narth_BLE_CTS_AL: Narth_LE_C_T_S {
        SHIELD_BOUNDS_BGSHIELD;
    };
    class Narth_BLE_S: Narth_LE_S {
        SHIELD_BOUNDS_BGSHIELD;
    };
    class Narth_BLE_T_S: Narth_LE_T_S {
        SHIELD_BOUNDS_BGSHIELD;
    };
    class Narth_RE_S_AL: Narth_RE_C_T_S {
        SHIELD_BOUNDS_BGSHIELD;
    };
    class B_Narth_RE_S_AL: Narth_BRE_C_T_S {
        SHIELD_BOUNDS_BGSHIELD;
    };
    class Narth_BRE_S: Narth_RE_S {
        SHIELD_BOUNDS_BGSHIELD;
    };
    class Narth_BRE_T_S: Narth_RE_T_S {
        SHIELD_BOUNDS_BGSHIELD;
    };
};

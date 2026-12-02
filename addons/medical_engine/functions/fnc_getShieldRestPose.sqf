#include "..\script_component.hpp"
/*
 * Author: JCalebBR
 * Returns the rest pose of the skeleton bone a rigged shield follows, measured on an unanimated copy of the unit's model.
 * Rigged shields are modelled in the rest pose of the character, so their box is mapped from this pose to the bone's current one.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Selection names of the shield model <ARRAY of STRINGs>
 *
 * Return Value:
 * [Bone, rest position, rest side, rest dir, rest up] in the copy's model space; [] if the shield follows no bone of this model <ARRAY>
 *
 * Example:
 * [player, ["lefthand", "camo"]] call ace_medical_engine_fnc_getShieldRestPose
 *
 * Public: No
 */

#define NVG_PROXY "proxy:\a3\characters_f\proxies\hmd.001"
#define RESOLUTION_LOD 1

params ["_unit", "_selections"];

private _model = getModelInfo _unit select 1;

GVAR(shieldRestCache) getOrDefaultCall [[_model, _selections], {
    TRACE_2("Cache miss",_model,_selections);
    private _object = createSimpleObject [_model, [0, 0, 0], true];
    if (isNull _object) exitWith {[]};

    private _bone = _selections param [_selections findIf {(_object selectionPosition [_x, "Memory"]) isNotEqualTo [0, 0, 0]}, ""];
    private _result = [];

    if (_bone != "") then {
        // The unanimated copy is not turned the way the live unit is (it faces -y); its NVG proxy gives the turn
        (_object selectionVectorDirAndUp [NVG_PROXY, RESOLUTION_LOD]) params ["_restDir", "_restUp"];
        if (_restDir isEqualTo [0, 0, 0]) then {
            _restDir = [0, 1, 0];
            _restUp = [0, 0, 1];
        };
        _result = [_bone, _object selectionPosition [_bone, "Memory"], _restDir vectorCrossProduct _restUp, _restDir, _restUp];
    };

    deleteVehicle _object;
    _result // return
}, true]

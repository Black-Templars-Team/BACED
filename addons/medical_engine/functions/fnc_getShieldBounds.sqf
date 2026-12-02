#include "..\script_component.hpp"
/*
 * Author: JCalebBR
 * Returns the model-space bounding boxes of a shield worn in the NVG slot.
 * An item is a shield when its CfgWeapons class has IMS_isShield = "true"; IMS_shieldBounds[] and IMS_shieldBone optionally override the box and the bone it follows.
 *
 * Arguments:
 * 0: NVG Class <STRING>
 *
 * Return Value:
 * [Box with NVG on, Box with NVG off, Selection names], boxes [min, max] in the model's own coordinates; [] if the item is not a shield <ARRAY>
 *
 * Example:
 * ["NVGoggles"] call ace_medical_engine_fnc_getShieldBounds
 *
 * Public: No
 */

// Boxes smaller than this (in metres) mean the model failed to load
#define MIN_BOX_SIZE 0.01
#define CLIP_VISUAL 0

params ["_class"];

GVAR(shieldCache) getOrDefaultCall [_class, {
    TRACE_1("Cache miss",_class);
    private _itemConfig = configFile >> "CfgWeapons" >> _class;

    if (toLowerANSI getText (_itemConfig >> "IMS_isShield") != "true") exitWith {[]};

    private _selections = [];
    private _fnc_getBox = {
        params ["_model"];

        if (_model == "") exitWith {[]};

        // createSimpleObject wants the path without a leading backslash and with the extension
        if (_model select [0, 1] == "\") then {
            _model = _model select [1];
        };
        if (toLowerANSI (_model select [count _model - 4]) != ".p3d") then {
            _model = _model + ".p3d";
        };

        private _object = createSimpleObject [_model, [0, 0, 0], true];
        if (isNull _object) exitWith {[]};

        // Visual LOD: shield models may have no geometry LODs
        (CLIP_VISUAL boundingBoxReal _object) params ["_min", "_max"];
        // Rigged shields name the skeleton bone they follow
        _selections insert [-1, (selectionNames _object) apply {toLowerANSI _x}, true];
        deleteVehicle _object;

        if ((_min vectorDistance _max) < MIN_BOX_SIZE) exitWith {[]};

        [_min, _max] // return
    };

    private _itemInfo = _itemConfig >> "ItemInfo";
    private _boxOn = [getText (_itemInfo >> "uniformModel")] call _fnc_getBox;
    private _boxOff = [getText (_itemInfo >> "modelOff")] call _fnc_getBox;

    if (_boxOn isEqualTo []) then {
        _boxOn = _boxOff;
    };
    if (_boxOff isEqualTo []) then {
        _boxOff = _boxOn;
    };

    if (_boxOn isEqualTo []) exitWith {
        WARNING_1("Shield %1 has no usable model bounding box, it will not block hits",_class);
        [] // return
    };

    // Models that carry more than the shield (a narthecium, a cape) have a box far larger than the plate;
    // IMS_shieldBounds[] = {{minX, minY, minZ}, {maxX, maxY, maxZ}} replaces it, in the same model coordinates
    private _boundsOverride = getArray (_itemConfig >> "IMS_shieldBounds");
    if (_boundsOverride isNotEqualTo []) then {
        if (_boundsOverride isEqualTypeParams [[0, 0, 0], [0, 0, 0]] && {count _boundsOverride == 2}) then {
            _boxOn = _boundsOverride;
            _boxOff = _boundsOverride;
        } else {
            WARNING_1("Shield %1 has an invalid IMS_shieldBounds, using its model's box",_class);
        };
    };

    // Models weighted to several bones (shield, narthecium, cape) may list another bone first;
    // IMS_shieldBone names the one the plate follows
    private _boneOverride = toLowerANSI getText (_itemConfig >> "IMS_shieldBone");
    if (_boneOverride != "") then {
        _selections = [_boneOverride];
    };

    [_boxOn, _boxOff, _selections] // return
}, true]

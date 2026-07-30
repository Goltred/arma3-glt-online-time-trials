/*
    GLT_Trials_fnc_setEnabledClient
    Client: UX for master enable/disable.
    Params: [_enabled] (bool)
    Disable: close UIs, clear HUD, remove Draw3D/terminal actions, clear local course hide overrides
    (same idea as after a normal cancel). Keybind stays registered but no-ops when disabled.
*/

params [["_enabled", true, [true, 0]]];
if (!hasInterface) exitWith {};
if !(missionNamespace getVariable ["GLT_Trials_clientReady", false]) exitWith {};

if (_enabled isEqualType 0) then { _enabled = _enabled > 0; };
GLT_Trials_modEnabled = _enabled;

private _installTerminalActions = {
    {
        private _obj = _x;
        if (isNull _obj) then { continue };
        private _existing = _obj getVariable ["GLT_Trials_terminalActionId", -1];
        if (_existing >= 0) then { continue };

        private _id = _obj addAction [
            "Time Trials Terminal",
            {
                params ["_target", "_caller"];
                ["RECENT", _target, _caller] call GLT_Trials_fnc_openTerminalView;
            },
            [],
            1.5,
            false,
            true,
            "",
            "player distance _target <= 4"
        ];
        _obj setVariable ["GLT_Trials_terminalActionId", _id];
    } forEach (allMissionObjects "GLT_Trials_Terminal");
};

private _removeTerminalActions = {
    {
        private _obj = _x;
        if (isNull _obj) then { continue };
        private _existing = _obj getVariable ["GLT_Trials_terminalActionId", -1];
        if (_existing < 0) then { continue };
        _obj removeAction _existing;
        _obj setVariable ["GLT_Trials_terminalActionId", -1];
    } forEach (allMissionObjects "GLT_Trials_Terminal");
};

private _removeDraw3D = {
    if (!isNil "GLT_Trials_draw3D_eh" && { GLT_Trials_draw3D_eh >= 0 }) then {
        removeMissionEventHandler ["Draw3D", GLT_Trials_draw3D_eh];
        GLT_Trials_draw3D_eh = -1;
    };
};

if (!_enabled) then {
    private _hadTerminal = !isNull (findDisplay 88100);
    private _trialMenu = findDisplay 88000;
    private _hadTablet = !isNull _trialMenu;
    private _runIdN = if (isNil "GLT_Trials_clientRunId") then { -1 } else { parseNumber (str GLT_Trials_clientRunId) };
    private _inRun = (missionNamespace getVariable ["GLT_Trials_clientHudShown", false]) && { _runIdN >= 0 };
    private _notify = _hadTerminal || _hadTablet || _inRun;

    // Stop Draw3D first so syncCourseObjects3DWindow cannot re-apply hideObject false.
    call _removeDraw3D;
    call _removeTerminalActions;

    GLT_Trials_terminalViewToken = (missionNamespace getVariable ["GLT_Trials_terminalViewToken", 0]) + 1;
    GLT_Trials_terminalViewActive = false;
    if (_hadTerminal) then { closeDialog 0 };
    if (_hadTablet) then { _trialMenu closeDisplay 0 };

    [] call GLT_Trials_fnc_clearHoverZoneLights;
    [] call GLT_Trials_fnc_clearLandPointSmoke;
    [] call GLT_Trials_fnc_clearSlingPickupSmoke;
    [] call GLT_Trials_fnc_clearSlingDeliverSmoke;
    [] call GLT_Trials_fnc_clearDestroyTargetSmoke;
    [] call GLT_Trials_fnc_clearSlingDeliverVisuals;
    [] call GLT_Trials_fnc_clearClientRunHud;

    // After HUD clear: local hideObject true so server hideObjectGlobal is not defeated (BIKI).
    [] call GLT_Trials_fnc_hideAllCourseObjectsLocal;

    if (_notify) then {
        private _token = (missionNamespace getVariable ["GLT_Trials_disableHintToken", 0]) + 1;
        GLT_Trials_disableHintToken = _token;
        [_token] spawn {
            params ["_token"];
            uiSleep 0;
            if ((missionNamespace getVariable ["GLT_Trials_disableHintToken", 0]) isNotEqualTo _token) exitWith {};
            hintSilent "Time Trials: disabled by server settings.";
            uiSleep 4;
            if ((missionNamespace getVariable ["GLT_Trials_disableHintToken", 0]) isNotEqualTo _token) exitWith {};
            hintSilent "";
        };
    };

    [
        "CLIENT disabled terminal=%1 tablet=%2 inRun=%3 notified=%4",
        _hadTerminal,
        _hadTablet,
        _inRun,
        _notify
    ] call GLT_Trials_fnc_debugLog;
} else {
    ["CLIENT enabled"] call GLT_Trials_fnc_debugLog;
    // Drop any lingering disable notice from a prior toggle.
    GLT_Trials_disableHintToken = (missionNamespace getVariable ["GLT_Trials_disableHintToken", 0]) + 1;
    hintSilent "";
    call _installTerminalActions;
    if (missionNamespace getVariable ["GLT_Trials_trialsAvailable", false]) then {
        if (!isNil "GLT_Trials_draw3DInstaller") then {
            [] call GLT_Trials_draw3DInstaller;
        };
    };
};

true

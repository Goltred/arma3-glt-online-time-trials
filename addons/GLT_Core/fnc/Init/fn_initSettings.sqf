/*
    GLT_Trials_fnc_initSettings
    Registers CBA Addon Options for Online Time Trials (preInit).
    Server setting (isGlobal=1): runtime Addon Options.

    CBA invokes the change script as:  _value call _script
    (not [_setting, _value]). See CBA settings refreshSetting.
*/

[
    "GLT_Trials_enabled",
    "CHECKBOX",
    ["Enable Online Time Trials", "When disabled, active runs are cancelled (same as abort), course waypoints hide via the normal visibility path, and the trial tick loop stops."],
    "Online Time Trials",
    false,
    1,
    {
        // CBA: _this is the new value only (bool for CHECKBOX).
        private _value = _this;
        if (_value isEqualType 0) then { _value = _value > 0; };
        if !(_value isEqualType true) exitWith {
            ["CBA enabled change ignored — bad type %1", typeName _this] call GLT_Trials_fnc_debugLog;
        };

        ["CBA enabled → %1", _value] call GLT_Trials_fnc_debugLog;

        if (isServer) then {
            // setEnabled notifies clients (local + remoteExec).
            [_value] call GLT_Trials_fnc_setEnabled;
        } else {
            [_value] remoteExecCall ["GLT_Trials_fnc_setEnabled", 2];
            // Immediate local UX while waiting for server broadcast.
            if (hasInterface) then {
                [_value] call GLT_Trials_fnc_setEnabledClient;
            };
        };
    },
    false
] call CBA_fnc_addSetting;

[
    "GLT_Trials_debugLog",
    "CHECKBOX",
    ["Debug logging", "When enabled, writes extra one-off [GLT_Trials] lines to the RPT (register, enable/disable, start/cancel/abort run, tick loop start/stop). Does not log every server tick."],
    "Online Time Trials",
    false,
    1,
    {},
    false
] call CBA_fnc_addSetting;

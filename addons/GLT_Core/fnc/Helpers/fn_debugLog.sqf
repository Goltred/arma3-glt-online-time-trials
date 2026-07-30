/*
    GLT_Trials_fnc_debugLog
    Conditional RPT log when CBA setting GLT_Trials_debugLog is true.
    Params: format args — ["msg %1 %2", a, b]  or  "msg"
    Not for per-tick spam; use for one-off actions only.
*/

if !(missionNamespace getVariable ["GLT_Trials_debugLog", false]) exitWith {};

private _line = if (_this isEqualType []) then {
    if ((count _this) isEqualTo 0) then {
        ""
    } else {
        if ((count _this) isEqualTo 1) then {
            format ["%1", _this select 0]
        } else {
            format _this
        };
    };
} else {
    format ["%1", _this]
};

diag_log text ("[GLT_Trials] " + _line);

true

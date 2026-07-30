/*
    GLT_Trials_fnc_openTerminalView
    Opens the terminal Rsc window with fixed bottom buttons:
      Active, Recent (default), Leaderboards.

    Params: ["_mode", "_terminal", "_caller"]
*/

params ["_mode", "_terminal", "_caller"];
if (!hasInterface) exitWith {};
if (!(missionNamespace getVariable ["GLT_Trials_enabled", true])) exitWith {};
if (isNull _terminal) exitWith {};
if (isNil "_caller") exitWith {};
if (_caller isNotEqualTo player) exitWith {};

private _modeUpper = toUpper _mode;
if !(_modeUpper in ["LIVE", "RECENT", "LEADERBOARD"]) then { _modeUpper = "RECENT" };

if (isNil "GLT_Trials_terminalViewToken") then { GLT_Trials_terminalViewToken = 0 };
GLT_Trials_terminalViewToken = GLT_Trials_terminalViewToken + 1;
private _token = GLT_Trials_terminalViewToken;

missionNamespace setVariable ["GLT_Trials_terminalMode", "LEADERBOARD"];
missionNamespace setVariable ["GLT_Trials_terminalListPage", 0];
missionNamespace setVariable ["GLT_Trials_terminalLbContext", "RECENT"];
missionNamespace setVariable ["GLT_Trials_terminalLbTrialId", ""];
missionNamespace setVariable ["GLT_Trials_terminalTrialPickIdx", 0];
missionNamespace setVariable ["GLT_Trials_terminalTrialPickIdxLocal", -1];
missionNamespace setVariable ["GLT_Trials_terminalTrialPickPopulateLock", false];
missionNamespace setVariable ["GLT_Trials_terminalAdminUiToken", 0];
missionNamespace setVariable ["GLT_Trials_terminalLastBodyStr", ""];
missionNamespace setVariable ["GLT_Trials_terminalLastBodyHidden", false];
missionNamespace setVariable ["GLT_Trials_terminalLastLbCtx", "RECENT"];
missionNamespace setVariable ["GLT_Trials_terminalIsZeus", [player] call GLT_Trials_fnc_playerIsZeus];
missionNamespace setVariable ["GLT_Trials_terminalAdminPendingReturnToken", 0];
missionNamespace setVariable ["GLT_Trials_terminalObject", _terminal];
missionNamespace setVariable ["GLT_Trials_terminalServerTickSnapshot", [-1, -1]];
GLT_Trials_terminalViewActive = true;
hintSilent "";

if (!isNull findDisplay 88100) then { closeDialog 0 };
createDialog "RscDisplayGLT_Trials_Terminal";
private _disp = findDisplay 88100;
if (isNull _disp) exitWith { GLT_Trials_terminalViewActive = false; false };

if (isServer) then {
    private _cnt = if (isNil "GLT_Trials_serverTickCount") then { 0 } else { GLT_Trials_serverTickCount };
    private _first = if (isNil "GLT_Trials_serverTickFirstDiagTime") then { -1 } else { GLT_Trials_serverTickFirstDiagTime };
    private _gap = if (isNil "GLT_Trials_serverTickLastIntervalSec") then { 0 } else { GLT_Trials_serverTickLastIntervalSec };
    private _dur = if (isNil "GLT_Trials_serverTickLastExecDurSec") then { 0 } else { GLT_Trials_serverTickLastExecDurSec };
    missionNamespace setVariable ["GLT_Trials_terminalServerTickSnapshot", [_cnt, _first, _gap, _dur]];
} else {
    [player] remoteExecCall ["GLT_Trials_fnc_terminalRequestServerTickSnapshot", 2];
};

[_modeUpper] call GLT_Trials_fnc_terminalDialogButton;

[_disp] spawn {
    params ["_dOpen"];
    uiSleep 0;
    if (isNull _dOpen) exitWith {};
    private _d = findDisplay 88100;
    if (!isNull _d) then {
        [_d] call GLT_Trials_fnc_terminalCommitHintAngles;
    };
};

[_terminal, _token] spawn {
    params ["_termLocal", "_tokenLocal"];

    while {
        alive player
        && { missionNamespace getVariable ["GLT_Trials_enabled", true] }
        && { !isNull _termLocal }
        && { (player distance _termLocal) <= 4 }
        && { GLT_Trials_terminalViewToken isEqualTo _tokenLocal }
        && { !isNull findDisplay 88100 }
    } do {
        private _dispLocal = findDisplay 88100;
        [_dispLocal] call GLT_Trials_fnc_terminalApplyScreenContent;
        uiSleep 0.2;
    };

    if (GLT_Trials_terminalViewToken isEqualTo _tokenLocal) then {
        GLT_Trials_terminalViewActive = false;
        if (!isNull findDisplay 88100) then { closeDialog 0 };
    };
};

true


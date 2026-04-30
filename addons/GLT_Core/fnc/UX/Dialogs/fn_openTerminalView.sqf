/*
    GLT_Trials_fnc_openTerminalView
    Opens the terminal Rsc window with fixed bottom buttons:
      Active, Recent (default), Leaderboards.

    Params: ["_mode", "_terminal", "_caller"]
*/

params ["_mode", "_terminal", "_caller"];
if (!hasInterface) exitWith {};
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
missionNamespace setVariable ["GLT_Trials_terminalObject", _terminal];
GLT_Trials_terminalViewActive = true;
hintSilent "";

if (!isNull findDisplay 88100) then { closeDialog 0 };
createDialog "RscDisplayGLT_Trials_Terminal";
private _disp = findDisplay 88100;
if (isNull _disp) exitWith { GLT_Trials_terminalViewActive = false; false };

[_modeUpper] call GLT_Trials_fnc_terminalDialogButton;
[_disp, missionNamespace getVariable ["GLT_Trials_terminalMode", "LEADERBOARD"]] call GLT_Trials_fnc_terminalApplyModeVisuals;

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
        && { !isNull _termLocal }
        && { (player distance _termLocal) <= 4 }
        && { GLT_Trials_terminalViewToken isEqualTo _tokenLocal }
        && { !isNull findDisplay 88100 }
    } do {
        private _dispLocal = findDisplay 88100;
        private _modeLocal = missionNamespace getVariable ["GLT_Trials_terminalMode", "LEADERBOARD"];
        private _content = [_modeLocal] call GLT_Trials_fnc_updateTerminalScreens;
        private _title = _content select 0;
        private _body = _content select 1;
        private _page = _content select 2;
        private _totalPages = _content select 3;

        (_dispLocal displayCtrl 1100) ctrlSetText _title;
        (_dispLocal displayCtrl 1101) ctrlSetStructuredText parseText _body;
        (_dispLocal displayCtrl 1102) ctrlSetText format ["Page %1 / %2", _page + 1, _totalPages];
        private _btnPrev = _dispLocal displayCtrl 1605;
        private _btnNext = _dispLocal displayCtrl 1606;
        private _canPage = _totalPages > 1;
        _btnPrev ctrlEnable (_canPage && { _page > 0 });
        _btnNext ctrlEnable (_canPage && { _page < (_totalPages - 1) });
        [_dispLocal, _modeLocal] call GLT_Trials_fnc_terminalApplyModeVisuals;
        uiSleep 0.2;
    };

    if (GLT_Trials_terminalViewToken isEqualTo _tokenLocal) then {
        GLT_Trials_terminalViewActive = false;
        if (!isNull findDisplay 88100) then { closeDialog 0 };
    };
};

true


/*
    GLT_Trials_fnc_terminalDialogButton
    Handles tab/close buttons for the terminal Rsc window.
    Params: [_action] where action is "LIVE", "LEADERBOARD", "PREV", "NEXT", or "CLOSE".
*/

params ["_action"];
if (!hasInterface) exitWith {};

private _act = toUpper _action;
if (_act isEqualTo "CLOSE") exitWith {
    GLT_Trials_terminalViewActive = false;
    closeDialog 0;
};

private _mode = missionNamespace getVariable ["GLT_Trials_terminalMode", "LIVE"];
private _page = missionNamespace getVariable ["GLT_Trials_terminalListPage", 0];
if !(_act in ["LIVE", "LEADERBOARD", "PREV", "NEXT"]) exitWith {};

if (_act in ["LIVE", "LEADERBOARD"]) then {
    _mode = _act;
    _page = 0;
};

private _disp = findDisplay 88100;
if (isNull _disp) exitWith {};

private _btnLive = _disp displayCtrl 1602;
private _btnLb = _disp displayCtrl 1603;
private _btnPrev = _disp displayCtrl 1605;
private _btnNext = _disp displayCtrl 1606;

private _rowsPerPage = if (_mode isEqualTo "LIVE") then { 5 } else { 12 };
private _rowsCount = if (_mode isEqualTo "LIVE") then {
    if (isNil "GLT_Trials_activeRunsPublic") then { 0 } else { count GLT_Trials_activeRunsPublic };
} else {
    if (isNil "GLT_Trials_recentRunsPublic") then { 0 } else { count GLT_Trials_recentRunsPublic };
};
private _totalPages = if (_rowsCount <= 0) then { 1 } else { ceil (_rowsCount / _rowsPerPage) };
if (_totalPages < 1) then { _totalPages = 1; };

if (_act isEqualTo "PREV") then { _page = _page - 1; };
if (_act isEqualTo "NEXT") then { _page = _page + 1; };
if (_page < 0) then { _page = 0; };
if (_page >= _totalPages) then { _page = _totalPages - 1; };

missionNamespace setVariable ["GLT_Trials_terminalMode", _mode];
missionNamespace setVariable ["GLT_Trials_terminalListPage", _page];

if (_mode isEqualTo "LIVE") then {
    _btnLive ctrlSetTextColor [0.2, 0.9, 1, 1];
    _btnLb ctrlSetTextColor [1, 1, 1, 1];
} else {
    _btnLive ctrlSetTextColor [1, 1, 1, 1];
    _btnLb ctrlSetTextColor [0.2, 0.9, 1, 1];
};

private _canPage = _rowsCount > _rowsPerPage;
_btnPrev ctrlEnable (_canPage && { _page > 0 });
_btnNext ctrlEnable (_canPage && { _page < (_totalPages - 1) });

true

/*
    GLT_Trials_fnc_terminalDialogButton
    Handles tab/close buttons for the terminal Rsc window.
    Params: [_action] where action is:
      "LIVE", "RECENT", "LEADERBOARD", "PREV", "NEXT", "SELECT_TRIAL",
      "ADMIN", "ADMIN_CLEAR", "ADMIN_CONFIRM_YES", "ADMIN_CONFIRM_NO", or "CLOSE".
    Bottom soft keys are fixed:
      Active -> LIVE
      Recent -> LEADERBOARD/RECENT
      Leaderboards -> LEADERBOARD/TRIAL_PICK
    Trial selection happens via clickable rows in listbox (1501).
*/

params ["_action"];
if (!hasInterface) exitWith {};

private _act = toUpper _action;
if (_act isEqualTo "CLOSE") exitWith {
    GLT_Trials_terminalViewActive = false;
    closeDialog 0;
};

private _mode = missionNamespace getVariable ["GLT_Trials_terminalMode", "LEADERBOARD"];
private _page = missionNamespace getVariable ["GLT_Trials_terminalListPage", 0];
private _lbContext = missionNamespace getVariable ["GLT_Trials_terminalLbContext", "RECENT"];
private _lbTrialId = missionNamespace getVariable ["GLT_Trials_terminalLbTrialId", ""];
private _pickIdx = missionNamespace getVariable ["GLT_Trials_terminalTrialPickIdx", 0];
private _isZeus = missionNamespace getVariable ["GLT_Trials_terminalIsZeus", false];
if !(_act in ["LIVE", "RECENT", "LEADERBOARD", "PREV", "NEXT", "SELECT_TRIAL", "ADMIN", "ADMIN_CLEAR", "ADMIN_CONFIRM_YES", "ADMIN_CONFIRM_NO"]) exitWith {};

private _trialList = [] call GLT_Trials_fnc_terminalBuildTrialList;
private _trialCount = count _trialList;
if (_trialCount > 0 && { _lbTrialId isEqualTo "" }) then {
    _lbTrialId = (_trialList select 0) select 0;
};
private _foundIdx = _trialList findIf { (_x select 0) isEqualTo _lbTrialId };
if (_trialCount > 0 && { _foundIdx < 0 }) then {
    _lbTrialId = (_trialList select 0) select 0;
    _foundIdx = 0;
};
if (_pickIdx < 0) then { _pickIdx = 0; };
if (_trialCount > 0 && { _pickIdx >= _trialCount }) then { _pickIdx = _trialCount - 1; };

if (_act isEqualTo "LIVE") then {
    _mode = "LIVE";
    _page = 0;
};

if (_act isEqualTo "RECENT") then {
    _mode = "LEADERBOARD";
    _lbContext = "RECENT";
    _page = 0;
};

if (_act isEqualTo "LEADERBOARD") then {
    _mode = "LEADERBOARD";
    _lbContext = "TRIAL_PICK";
    if (_trialCount > 0 && { _foundIdx >= 0 }) then {
        _pickIdx = _foundIdx;
    };
    _page = 0;
};

if (_act isEqualTo "ADMIN") then {
    if (_isZeus) then {
        _mode = "LEADERBOARD";
        _lbContext = "ADMIN";
        _page = 0;
    };
};

if (_act isEqualTo "SELECT_TRIAL") then {
    if ((_mode isEqualTo "LEADERBOARD") && { _lbContext isEqualTo "TRIAL_PICK" } && { _trialCount > 0 }) then {
        private _rowsPerPagePick = ["LEADERBOARD_TRIAL_PICK"] call GLT_Trials_fnc_terminalRowsPerPage;
        if (_rowsPerPagePick < 1) then { _rowsPerPagePick = 1; };
        private _localIdx = missionNamespace getVariable ["GLT_Trials_terminalTrialPickIdxLocal", -1];
        if (_localIdx >= 0) then {
            _pickIdx = ((_page * _rowsPerPagePick) + _localIdx) min (_trialCount - 1);
        };
        private _sel = _trialList select _pickIdx;
        _lbTrialId = _sel select 0;
        _lbContext = "PER_TRIAL";
        _page = 0;
        missionNamespace setVariable ["GLT_Trials_terminalTrialPickIdxLocal", -1];
    };
};

if (_act isEqualTo "ADMIN_CLEAR") then {
    if (_isZeus) then {
        _mode = "LEADERBOARD";
        _lbContext = "ADMIN_CONFIRM";
        _page = 0;
    };
};

if (_act isEqualTo "ADMIN_CONFIRM_NO") then {
    if (_isZeus) then {
        _mode = "LEADERBOARD";
        _lbContext = "ADMIN";
        _page = 0;
    };
};

if (_act isEqualTo "ADMIN_CONFIRM_YES") then {
    if (_isZeus) then {
        if (isMultiplayer && {!isServer}) then {
            [] remoteExecCall ["GLT_Trials_fnc_clearStoredTrialLeaderboard", 2];
        } else {
            [] call GLT_Trials_fnc_clearStoredTrialLeaderboard;
        };
        _mode = "LEADERBOARD";
        _lbContext = "ADMIN_RESULT";
        _page = 0;

        private _retToken = (missionNamespace getVariable ["GLT_Trials_terminalAdminPendingReturnToken", 0]) + 1;
        missionNamespace setVariable ["GLT_Trials_terminalAdminPendingReturnToken", _retToken];
        [_retToken] spawn {
            params ["_tokenLocal"];
            uiSleep 5;
            if (!((missionNamespace getVariable ["GLT_Trials_terminalAdminPendingReturnToken", -1]) isEqualTo _tokenLocal)) exitWith {};
            if (isNull (findDisplay 88100)) exitWith {};
            if (!((missionNamespace getVariable ["GLT_Trials_terminalLbContext", "RECENT"]) isEqualTo "ADMIN_RESULT")) exitWith {};
            missionNamespace setVariable ["GLT_Trials_terminalLbContext", "ADMIN"];
            missionNamespace setVariable ["GLT_Trials_terminalListPage", 0];
            [findDisplay 88100] call GLT_Trials_fnc_terminalApplyScreenContent;
        };
    };
};

private _disp = findDisplay 88100;
if (isNull _disp) exitWith {};

private _btnPrev = _disp displayCtrl 1605;
private _btnNext = _disp displayCtrl 1606;
private _trialListCtrl = _disp displayCtrl 1501;

private _rowsPerPage = ["LIVE"] call GLT_Trials_fnc_terminalRowsPerPage;
private _rowsCount = if (_mode isEqualTo "LIVE") then {
    if (isNil "GLT_Trials_activeRunsPublic") then { 0 } else { count GLT_Trials_activeRunsPublic };
} else {
    switch (_lbContext) do {
        case "RECENT": {
            _rowsPerPage = ["LEADERBOARD_RECENT"] call GLT_Trials_fnc_terminalRowsPerPage;
            if (isNil "GLT_Trials_recentRunsPublic") then { 0 } else { count GLT_Trials_recentRunsPublic };
        };
        case "PER_TRIAL": {
            _rowsPerPage = ["LEADERBOARD_PER_TRIAL"] call GLT_Trials_fnc_terminalRowsPerPage;
            if (isNil "GLT_Trials_perTrialRunsPublic") then {
                0
            } else {
                count (GLT_Trials_perTrialRunsPublic getOrDefault [_lbTrialId, []])
            };
        };
        case "TRIAL_PICK": {
            _rowsPerPage = ["LEADERBOARD_TRIAL_PICK"] call GLT_Trials_fnc_terminalRowsPerPage;
            _trialCount
        };
        case "ADMIN": {
            _rowsPerPage = 1;
            1
        };
        case "ADMIN_CONFIRM": {
            _rowsPerPage = 1;
            1
        };
        case "ADMIN_RESULT": {
            _rowsPerPage = 1;
            1
        };
        default {
            _lbContext = "RECENT";
            _rowsPerPage = ["LEADERBOARD_RECENT"] call GLT_Trials_fnc_terminalRowsPerPage;
            if (isNil "GLT_Trials_recentRunsPublic") then { 0 } else { count GLT_Trials_recentRunsPublic };
        };
    };
};

if (_rowsPerPage < 1) then { _rowsPerPage = 1; };
private _totalPages = if (_rowsCount <= 0) then { 1 } else { ceil (_rowsCount / _rowsPerPage) };
if (_totalPages < 1) then { _totalPages = 1; };

if (_act isEqualTo "PREV") then { _page = _page - 1; };
if (_act isEqualTo "NEXT") then { _page = _page + 1; };
if (_page < 0) then { _page = 0; };
if (_page >= _totalPages) then { _page = _totalPages - 1; };

if ((_mode isEqualTo "LEADERBOARD") && { _lbContext isEqualTo "TRIAL_PICK" } && { _trialCount > 0 }) then {
    // Keep selected trial index within the currently shown picker page.
    private _start = _page * _rowsPerPage;
    private _endExclusive = (_start + _rowsPerPage) min _trialCount;
    if ((_pickIdx < _start) || { _pickIdx >= _endExclusive }) then {
        _pickIdx = _start;
    };
};

if (_lbContext in ["ADMIN", "ADMIN_CONFIRM", "ADMIN_RESULT"]) then {
    _page = 0;
};

missionNamespace setVariable ["GLT_Trials_terminalMode", _mode];
missionNamespace setVariable ["GLT_Trials_terminalListPage", _page];
missionNamespace setVariable ["GLT_Trials_terminalLbContext", _lbContext];
missionNamespace setVariable ["GLT_Trials_terminalLbTrialId", _lbTrialId];
missionNamespace setVariable ["GLT_Trials_terminalTrialPickIdx", _pickIdx];

private _showTrialList = (_mode isEqualTo "LEADERBOARD") && { _lbContext isEqualTo "TRIAL_PICK" };
if (!isNull _trialListCtrl) then {
    _trialListCtrl ctrlShow _showTrialList;
    _trialListCtrl ctrlEnable _showTrialList;
    if (_showTrialList) then {
        lbClear _trialListCtrl;
        private _rowsPerPagePick = ["LEADERBOARD_TRIAL_PICK"] call GLT_Trials_fnc_terminalRowsPerPage;
        if (_rowsPerPagePick < 1) then { _rowsPerPagePick = 1; };
        private _start = _page * _rowsPerPagePick;
        private _endExclusive = (_start + _rowsPerPagePick) min _trialCount;
        missionNamespace setVariable ["GLT_Trials_terminalTrialPickPopulateLock", true];
        for "_i" from _start to (_endExclusive - 1) do {
            private _row = _trialList select _i;
            private _name = _row select 1;
            private _trialId = _row select 0;
            private _idx = _trialListCtrl lbAdd _name;
            _trialListCtrl lbSetData [_idx, _trialId];
        };
        private _selLocal = _pickIdx - _start;
        if (_selLocal < 0) then { _selLocal = 0; };
        if (_selLocal < (_endExclusive - _start)) then {
            _trialListCtrl lbSetCurSel _selLocal;
        } else {
            _trialListCtrl lbSetCurSel -1;
        };
        missionNamespace setVariable ["GLT_Trials_terminalTrialPickPopulateLock", false];
    };
};

[_disp] call GLT_Trials_fnc_terminalApplyScreenContent;

true

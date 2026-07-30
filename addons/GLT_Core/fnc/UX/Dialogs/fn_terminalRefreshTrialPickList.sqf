/*
    GLT_Trials_fnc_terminalRefreshTrialPickList
    Client (88100): sync TrialSelectList (1501) with missionNamespace paging state.

    Must run after fn_updateTerminalScreens when Body (1101) is updated — repainting the
    structured-text layer can clear the stacked listbox until it is rebuilt.

    Params: [_display]
*/

params [["_disp", displayNull]];
if (!hasInterface) exitWith {};
if (isNull _disp) exitWith {};

private _trialListCtrl = _disp displayCtrl 1501;
if (isNull _trialListCtrl) exitWith {};

private _mode = missionNamespace getVariable ["GLT_Trials_terminalMode", "LEADERBOARD"];
private _lbContext = missionNamespace getVariable ["GLT_Trials_terminalLbContext", "RECENT"];
private _showTrialList = (_mode isEqualTo "LEADERBOARD") && { _lbContext isEqualTo "TRIAL_PICK" };

if (!_showTrialList) exitWith {
    _trialListCtrl ctrlShow false;
    _trialListCtrl ctrlEnable false;
};

private _trialList = [] call GLT_Trials_fnc_terminalBuildTrialList;
private _trialCount = count _trialList;
private _page = missionNamespace getVariable ["GLT_Trials_terminalListPage", 0];
private _pickIdx = missionNamespace getVariable ["GLT_Trials_terminalTrialPickIdx", 0];

_trialListCtrl ctrlShow true;
_trialListCtrl ctrlEnable true;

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
private _rowCountOnPage = _endExclusive - _start;
if (_rowCountOnPage > 0 && { _selLocal < _rowCountOnPage }) then {
    _trialListCtrl lbSetCurSel _selLocal;
} else {
    _trialListCtrl lbSetCurSel -1;
};
missionNamespace setVariable ["GLT_Trials_terminalTrialPickPopulateLock", false];

true

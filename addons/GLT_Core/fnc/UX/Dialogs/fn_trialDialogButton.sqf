/*
    GLT_Trials_fnc_trialDialogButton
    Handles OK / CANCEL / STOP / PAGE actions from the trial selection display (88000).
    Params: [_mode] where _mode is "OK", "CANCEL", "STOP", "PAGE_UP", or "PAGE_DOWN".
*/

params ["_mode"];
if (!hasInterface) exitWith {};

// SP / non-networked: always call (reliable return). MP dedicated client: remoteExecCall.
// Note: UI button context can misreport isServer; isMultiplayer && {!isServer} is the reliable client check.
private _startRunLocal = {
    params ["_v", "_tid", "_pl"];
    private _r = -1;
    if (isMultiplayer && {!isServer}) then {
        _r = [_v, _tid, _pl] remoteExecCall ["GLT_Trials_fnc_startRun", 2];
    } else {
        _r = [_v, _tid, _pl] call GLT_Trials_fnc_startRun;
    };
    _r
};

private _requestCancelLocal = {
    params ["_pl"];
    if (isMultiplayer && {!isServer}) then {
        [_pl] remoteExecCall ["GLT_Trials_fnc_requestCancelRun", 2];
    } else {
        [_pl] call GLT_Trials_fnc_requestCancelRun;
    };
};

private _coerceRunId = {
    params ["_raw"];
    if (isNil "_raw") exitWith { -1 };
    if (_raw isEqualType 0) exitWith { _raw };
    parseNumber (str _raw)
};

private _disp = findDisplay 88000;
if (isNull _disp) exitWith {};

private _renderPage = {
    params ["_dispLocal"];
    private _list = _dispLocal displayCtrl 1500;
    private _pageLabel = _dispLocal displayCtrl 1013;
    private _entries = missionNamespace getVariable ["GLT_Trials_trialMenuEligibleSorted", []];
    private _rowsPerPage = missionNamespace getVariable ["GLT_Trials_trialMenuRowsPerPage", 1];
    if (_rowsPerPage < 1) then { _rowsPerPage = 1; };
    private _page = missionNamespace getVariable ["GLT_Trials_trialMenuPageIdx", 0];
    private _total = count _entries;
    private _pages = if (_total <= 0) then { 1 } else { ceil (_total / _rowsPerPage) };
    if (_page < 0) then { _page = 0; };
    if (_page >= _pages) then { _page = _pages - 1; };
    missionNamespace setVariable ["GLT_Trials_trialMenuPageIdx", _page];

    lbClear _list;
    if (_total > 0) then {
        private _start = _page * _rowsPerPage;
        private _endExclusive = (_start + _rowsPerPage) min _total;
        for "_i" from _start to (_endExclusive - 1) do {
            private _entry = _entries select _i;
            private _trialId = _entry select 0;
            private _trialName = _entry select 1;
            private _idx = _list lbAdd _trialName;
            _list lbSetData [_idx, _trialId];
            [_list, _idx, _trialId, _trialName] call GLT_Trials_fnc_trialMenuStyleListRow;
        };
    };
    [_dispLocal, _list] call GLT_Trials_fnc_trialMenuRefreshRowIconOverlays;
    _list lbSetCurSel -1;
    missionNamespace setVariable ["GLT_Trials_trialMenuLastSelIdx", -1];
    private _hint = _dispLocal displayCtrl 1012;
    _hint ctrlSetText "Select a trial";
    _hint ctrlSetTextColor [1, 0.9, 0.25, 1];

    _pageLabel ctrlSetText format ["Page: %1 / %2", _page + 1, _pages];
};

if (_mode isEqualTo "CANCEL") exitWith {
    private _active = missionNamespace getVariable ["GLT_Trials_trialMenuActiveRow", []];
    if (count _active isEqualTo 0) then {
        [] call GLT_Trials_fnc_deleteTrialRouteMarkers;
    };
    _disp closeDisplay 0;
};

if (_mode isEqualTo "STOP") exitWith {
    private _veh = missionNamespace getVariable ["GLT_Trials_trialVehicle", objNull];
    if (isNull _veh) exitWith {
        hintSilent "Time Trials: vehicle no longer available.";
    };
    if !([player, _veh] call GLT_Trials_fnc_playerIsTrialVehicleController) exitWith {
        hintSilent "Time Trials: you must be the driver, or copilot when the pilot seat is empty.";
    };
    [player] call _requestCancelLocal;
    _disp closeDisplay 0;
};

if (_mode in ["PAGE_UP", "PAGE_DOWN"]) exitWith {
    private _active = missionNamespace getVariable ["GLT_Trials_trialMenuActiveRow", []];
    if ((count _active) > 0) exitWith {};
    private _entries = missionNamespace getVariable ["GLT_Trials_trialMenuEligibleSorted", []];
    if ((count _entries) <= 0) exitWith {};
    private _rowsPerPage = missionNamespace getVariable ["GLT_Trials_trialMenuRowsPerPage", 1];
    if (_rowsPerPage < 1) then { _rowsPerPage = 1; };
    private _page = missionNamespace getVariable ["GLT_Trials_trialMenuPageIdx", 0];
    private _pages = ceil ((count _entries) / _rowsPerPage);
    if (_pages < 1) then { _pages = 1; };
    if (_mode isEqualTo "PAGE_UP") then {
        _page = _page - 1;
        if (_page < 0) then { _page = _pages - 1; };
    } else {
        _page = _page + 1;
        if (_page >= _pages) then { _page = 0; };
    };
    missionNamespace setVariable ["GLT_Trials_trialMenuPageIdx", _page];
    [_disp] call _renderPage;
};

// OK button
private _ctrlList = _disp displayCtrl 1500;
private _sel = lbCurSel _ctrlList;
if (_sel < 0) exitWith {
    private _label = _disp displayCtrl 1012;
    _label ctrlSetText "No trial selected!";
    _label ctrlSetTextColor [1, 0.2, 0.2, 1];
};

private _trialId = _ctrlList lbData _sel;
if (_trialId isEqualTo "") exitWith {
    private _label = _disp displayCtrl 1012;
    _label ctrlSetText "No trial selected!";
    _label ctrlSetTextColor [1, 0.2, 0.2, 1];
};

private _veh = missionNamespace getVariable ["GLT_Trials_trialVehicle", objNull];
if (isNull _veh) exitWith {
    hintSilent "Time Trials: vehicle no longer available.";
};

// If we don't have the public trial summary yet, fall back to old behavior.
if (isNil "GLT_Trials_trials") exitWith {
    _disp closeDisplay 0;
    private _runId = [_veh, _trialId, player] call _startRunLocal;
    private _runIdN = [_runId] call _coerceRunId;
    if (_runIdN >= 0) then { [_runIdN] call GLT_Trials_fnc_updateHud } else { hintSilent "Time Trials: could not start run."; };
};

// Look up start position + radius for this trial (from public summary array).
private _trialRow = [_trialId] call GLT_Trials_fnc_findPublicTrialRowById;
private _startPos = _trialRow param [3, []];
private _startRadius = _trialRow param [4, 0];

// If we don't know start position/radius, fall back to old behavior.
if (!(_startPos isEqualType []) || { count _startPos < 3 }) exitWith {
    _disp closeDisplay 0;
    private _runId = [_veh, _trialId, player] call _startRunLocal;
    private _runIdN = [_runId] call _coerceRunId;
    if (_runIdN >= 0) then { [_runIdN] call GLT_Trials_fnc_updateHud } else { hintSilent "Time Trials: could not start run."; };
};

// Close the overlay display.
_disp closeDisplay 0;

// Full route on map; highlight first waypoint until server row arrives.
private _mapRoute = _trialRow param [7, []];
if ((count _mapRoute) isEqualTo 0) then {
    private _fp = if ((count _trialRow) > 0) then { _trialRow param [6, _startPos] } else { +_startPos };
    if (!(_fp isEqualType []) || { count _fp < 3 }) then { _fp = +_startPos };
    _mapRoute = [["CROSS_GATE", +_fp]];
};
[_mapRoute, 0] call GLT_Trials_fnc_updateTrialRouteMarkers;

// Start the run immediately; the server arms the timer when waypoint 1 (segment 0) completes.
private _runId = [_veh, _trialId, player] call _startRunLocal;
private _runIdN = [_runId] call _coerceRunId;
if (_runIdN >= 0) then {
    [_runIdN] call GLT_Trials_fnc_updateHud;
} else {
    hintSilent "Time Trials: run rejected.";
};

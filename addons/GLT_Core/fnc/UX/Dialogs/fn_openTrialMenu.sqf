/*
    GLT_Trials_fnc_openTrialMenu
    Client-side trial selection UI (non-modal display on mission display 46).
    Params: [_vehicle, _eligibleTrials, _activeRow]
        _vehicle: trial vehicle object
        _eligibleTrials: array of [trialId, trialName, hasMandatoryDestroy?, hasOptionalDestroy?] (indices 2–3 optional; from GLT_Trials_trials 11–12)
        _activeRow: optional public HUD row (see tickServer); non-empty => in-trial layout
*/

params ["_vehicle", "_eligible", ["_activeRow", []], ["_openAttempt", 0]];
if (!hasInterface) exitWith {};
if (isNull _vehicle) exitWith {};
if (isNil "_eligible") exitWith {};

private _activeMode = (count _activeRow) > 0;
if (!_activeMode && { count _eligible isEqualTo 0 }) exitWith {};

// createDialog blocks player movement; createDisplay on 46 does not (BIKI createDisplay / GUI Tutorial).
private _parent = findDisplay 46;
if (isNull _parent) exitWith {
    if (_openAttempt > 0) exitWith {
        hintSilent "Time Trials: trial menu needs the in-game display (try again from the mission).";
    };
    [_vehicle, _eligible, _activeRow, 1] spawn {
        uiSleep 0;
        params ["_v", "_e", "_a", "_at"];
        [_v, _e, _a, _at] call GLT_Trials_fnc_openTrialMenu;
    };
};

private _prev = findDisplay 88000;
if (!isNull _prev) then { _prev closeDisplay 0; };

missionNamespace setVariable ["GLT_Trials_trialVehicle", _vehicle];
missionNamespace setVariable ["GLT_Trials_trialEligible", _eligible];
missionNamespace setVariable ["GLT_Trials_trialMenuActiveRow", if (_activeMode) then { +_activeRow } else { [] }];

private _disp = _parent createDisplay "RscDisplayGLT_Trials_Selector";
if (isNull _disp) exitWith {
    if (_openAttempt > 0) exitWith {
        hintSilent "Time Trials: could not open trial menu.";
    };
    [_vehicle, _eligible, _activeRow, 1] spawn {
        uiSleep 0;
        params ["_v", "_e", "_a", "_at"];
        [_v, _e, _a, _at] call GLT_Trials_fnc_openTrialMenu;
    };
};

private _ctrlBackdrop = _disp displayCtrl 1010;
private _ctrlTitle = _disp displayCtrl 1000;
private _ctrlActionHint = _disp displayCtrl 1012;
private _ctrlPageLabel = _disp displayCtrl 1013;
private _ctrlSummaryGroup = _disp displayCtrl 1002;
private _ctrlSummary = _disp displayCtrl 1001;
private _ctrlList = _disp displayCtrl 1500;
private _ctrlTabletOk = _disp displayCtrl 1613;
_ctrlTabletOk ctrlSetTooltip "Confirm";

_ctrlBackdrop ctrlShow true;

if (_activeMode) then {
    private _trialName = _activeRow param [5, "Trial"];
    private _segmentDesc = _activeRow param [6, ""];
    private _elapsed = _activeRow param [7, 0];
    if (!(_elapsed isEqualType 0)) then { _elapsed = parseNumber (str _elapsed); };
    if (_elapsed < 0) then { _elapsed = 0; };
    private _elapsedStr = [_elapsed] call GLT_Trials_fnc_formatElapsedWithMs;
    private _body = format [
        "<t size='0.85' color='#00e5ff'>%1</t><br/><t size='0.85' color='#d0d0d0'>%2</t><br/><t size='0.85' color='#e8e8e8'>Elapsed: %3</t>",
        _trialName,
        _segmentDesc,
        _elapsedStr
    ];
    _ctrlTitle ctrlSetText format ["Trials — Active Run: %1", _trialName];
    _ctrlSummary ctrlSetStructuredText parseText _body;
    private _groupPos = ctrlPosition _ctrlSummaryGroup;
    private _summaryW = (_groupPos select 2) max 0.05;
    private _summaryH = ((ctrlTextHeight _ctrlSummary) + 0.02) max (_groupPos select 3);
    _ctrlSummary ctrlSetPosition [0, 0, _summaryW, _summaryH];
    _ctrlSummary ctrlCommit 0;
    _ctrlSummaryGroup ctrlSetScrollValues [0, 0];
    _ctrlSummaryGroup ctrlShow true;
    _ctrlActionHint ctrlSetText "Stop Trial?";
    _ctrlActionHint ctrlSetTextColor [0.35, 0.95, 0.98, 1];
    _ctrlPageLabel ctrlSetText "";
    _ctrlList ctrlShow false;
    _ctrlList ctrlEnable false;
} else {
    _ctrlTitle ctrlSetText "Trials";
    _ctrlSummary ctrlSetStructuredText parseText "";
    _ctrlSummaryGroup ctrlShow false;
    _ctrlActionHint ctrlSetText "Select a trial";
    _ctrlActionHint ctrlSetTextColor [1, 0.9, 0.25, 1];
    _ctrlList ctrlShow true;
    _ctrlList ctrlEnable true;
    private _eligibleSorted = [+_eligible, [], { toLower (_x select 1) }, "ASCEND"] call BIS_fnc_sortBy;
    missionNamespace setVariable ["GLT_Trials_trialMenuEligibleSorted", _eligibleSorted];
    missionNamespace setVariable ["GLT_Trials_trialMenuPageIdx", 0];
    missionNamespace setVariable ["GLT_Trials_trialMenuLastSelIdx", -1];
    missionNamespace setVariable ["GLT_Trials_trialMenuSelToggleLock", false];
    private _listPos = ctrlPosition _ctrlList;
    // Keep in sync with TrialList sizeEx in config.cpp (GLT_TRIALS_TERM_LISTBOX_SIZEEX).
    private _rowHeight = 25 * pixelH;
    private _rowsPerPage = (floor ((_listPos select 3) / (_rowHeight max 0.001))) max 1;
    missionNamespace setVariable ["GLT_Trials_trialMenuRowsPerPage", _rowsPerPage];
    missionNamespace setVariable ["GLT_Trials_trialMenuLbRowH", _rowHeight];

    lbClear _ctrlList;
    private _start = 0;
    private _endExclusive = (_rowsPerPage min (count _eligibleSorted));
    for "_i" from _start to (_endExclusive - 1) do {
        private _entry = _eligibleSorted select _i;
        private _trialId = _entry select 0;
        private _trialName = _entry select 1;
        private _idx = _ctrlList lbAdd _trialName;
        _ctrlList lbSetData [_idx, _trialId];
        [_ctrlList, _idx, _trialId, _trialName] call GLT_Trials_fnc_trialMenuStyleListRow;
    };
    [_disp, _ctrlList] call GLT_Trials_fnc_trialMenuRefreshRowIconOverlays;
    _ctrlList lbSetCurSel -1;
    private _pages = if ((count _eligibleSorted) <= 0) then { 1 } else { ceil ((count _eligibleSorted) / _rowsPerPage) };
    _ctrlPageLabel ctrlSetText format ["Page: %1 / %2", 1, _pages];
};

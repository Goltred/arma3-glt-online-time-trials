/*
    GLT_Trials_fnc_finishRun
    Server-side finalize logic for a finished run.
    Params: [_run, _now]
*/

params ["_run", "_now"];
if (!isServer) exitWith {};

[_run] call GLT_Trials_fnc_cleanupSlingCargo;
[_run] call GLT_Trials_fnc_cleanupDestroyTargets;

private _runId = _run get "runId";
private _trialId = _run get "trialId";
private _trialName = _run get "trialName";
private _pilotUID = _run get "pilotUID";
private _pilotName = _run get "pilotName";
if (_trialId isEqualTo "") then { _trialId = _trialName; };
if (_pilotUID isEqualTo "") then { _pilotUID = _pilotName; };

private _startTime = _run get "startTime";
private _totalTime = _now - _startTime;
if (_totalTime < 0) then { _totalTime = 0 };

// Real-world date/time on the server host (mission `date` is scenario fiction). ISO-like string sorts lexically by time.
private _d = systemTime;
private _pad2 = {
    params ["_n"];
    if (_n < 10) then { format ["0%1", _n] } else { str _n };
};
private _y = _d select 0;
private _mo = _d select 1;
private _day = _d select 2;
private _h = _d select 3;
private _mi = _d select 4;
private _sec = _d select 5;
private _dateStamp = format [
    "%1-%2-%3 %4:%5:%6",
    _y,
    [_mo] call _pad2,
    [_day] call _pad2,
    [_h] call _pad2,
    [_mi] call _pad2,
    [_sec] call _pad2
];

private _entryRecent = [_trialId, _trialName, _pilotUID, _pilotName, _totalTime, _dateStamp, _runId];
private _entryAttempt = [_pilotUID, _pilotName, _totalTime, _dateStamp, _runId];

GLT_Trials_recentRuns pushBack _entryRecent;

// Keep only last N completed runs (chronological completion order)
private _keep = GLT_Trials_leaderboardSize;
if (count GLT_Trials_recentRuns > _keep) then {
    private _toRemove = (count GLT_Trials_recentRuns) - _keep;
    for "_i" from 1 to _toRemove do {
        GLT_Trials_recentRuns deleteAt 0;
    };
};

// Recent public feed is newest first (chronological, not global-time ranked).
GLT_Trials_recentRunsPublic = +GLT_Trials_recentRuns;
reverse GLT_Trials_recentRunsPublic;

// Per-trial attempts: max 3 per player per trial. Replace worst only when improved.
private _byTrial = GLT_Trials_leaderboardByTrial getOrDefault [_trialId, createHashMap];
private _attempts = _byTrial getOrDefault [_pilotUID, []];
private _acceptAttempt = false;

if ((count _attempts) < 3) then {
    _attempts pushBack _entryAttempt;
    _acceptAttempt = true;
} else {
    private _worstIdx = 0;
    private _worstTime = (_attempts select 0) select 2;
    for "_i" from 1 to ((count _attempts) - 1) do {
        private _t = (_attempts select _i) select 2;
        if (_t > _worstTime) then {
            _worstTime = _t;
            _worstIdx = _i;
        };
    };
    if (_totalTime < _worstTime) then {
        _attempts set [_worstIdx, _entryAttempt];
        _acceptAttempt = true;
    };
};

if (_acceptAttempt) then {
    _attempts = [_attempts, [], { _x select 2 }, "ASCEND"] call BIS_fnc_sortBy;
    _byTrial set [_pilotUID, _attempts];
    GLT_Trials_leaderboardByTrial set [_trialId, _byTrial];
};

// Public projection by trial: flatten all accepted attempts for this trial and sort by time.
private _flat = [];
{
    private _rows = _byTrial getOrDefault [_x, []];
    {
        _flat pushBack _x;
    } forEach _rows;
} forEach (keys _byTrial);
_flat = [_flat, [], { _x select 2 }, "ASCEND"] call BIS_fnc_sortBy;
GLT_Trials_perTrialRunsPublic set [_trialId, _flat];

// Optional persistence save
if (GLT_Trials_persistenceMode > 0) then {
    ["default", GLT_Trials_persistenceMode] call GLT_Trials_fnc_saveLeaderboard;
};

GLT_Trials_recentRunsDirty = true;

// No return value.


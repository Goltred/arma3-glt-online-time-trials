/*
    GLT_Trials_fnc_tickServerProcessFinishedRun
    Server: finalize or cleanup a finished run and produce the run-end broadcast row.
    Params: [_run, _now]
    Returns: [_runId, _pilotUID, _completed, _elapsedShow] for GLT_Trials_runEndBroadcast
*/

params ["_run", "_now"];

[_run] call GLT_Trials_fnc_removeTrialRunGetOutEh;

private _finishNow = _run getOrDefault ["finishNow", -1];
private _effectiveNow = if (_finishNow >= 0) then { _finishNow } else { _now };

private _completed = (_run get "didFinish") isEqualTo true;
private _startTime = _run get "startTime";
private _elapsedShow = 0;
if (_startTime >= 0) then {
    _elapsedShow = _effectiveNow - _startTime;
    if (_elapsedShow < 0) then { _elapsedShow = 0 };
};

if (_completed) then {
    ["RUN END runId=%1 trialId=%2 completed=true elapsed=%3",
        _run getOrDefault ["runId", -1],
        _run getOrDefault ["trialId", ""],
        _elapsedShow
    ] call GLT_Trials_fnc_debugLog;
    [_run, _effectiveNow] call GLT_Trials_fnc_finishRun;
} else {
    ["RUN END runId=%1 trialId=%2 completed=false (discarded/cancelled) elapsed=%3",
        _run getOrDefault ["runId", -1],
        _run getOrDefault ["trialId", ""],
        _elapsedShow
    ] call GLT_Trials_fnc_debugLog;
    [_run] call GLT_Trials_fnc_cleanupSlingCargo;
    [_run] call GLT_Trials_fnc_cleanupDestroyTargets;
};

[
    _run get "runId",
    _run get "pilotUID",
    _completed,
    _elapsedShow
]

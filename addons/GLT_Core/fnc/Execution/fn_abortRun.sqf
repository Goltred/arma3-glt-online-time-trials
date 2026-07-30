/*
    GLT_Trials_fnc_abortRun
    Server-side cleanup for an aborted run.
    Params: [_run]
*/

params ["_run"];
if (!isServer) exitWith {};
if (isNil "_run") exitWith {};

["ABORT runId=%1 trialId=%2 pilot=%3",
    _run getOrDefault ["runId", -1],
    _run getOrDefault ["trialId", ""],
    _run getOrDefault ["pilotName", ""]
] call GLT_Trials_fnc_debugLog;

[_run] call GLT_Trials_fnc_removeTrialRunGetOutEh;

[_run] call GLT_Trials_fnc_cleanupSlingCargo;
[_run] call GLT_Trials_fnc_cleanupDestroyTargets;

private _runId = _run get "runId";
GLT_Trials_activeRunsPrivate = GLT_Trials_activeRunsPrivate select { (_x get "runId") isNotEqualTo _runId };

[] call GLT_Trials_fnc_syncCourseObjectVisibilityFull;

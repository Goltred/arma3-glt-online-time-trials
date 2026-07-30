/*
    GLT_Trials_fnc_tickServer
    Server tick for active runs.
    Params: [_now]
*/

params ["_now"];
if (!isServer) exitWith {};

// Master disable: do not count or process ticks (scheduled loop should also be stopped).
if (!(missionNamespace getVariable ["GLT_Trials_enabled", true])) exitWith {
    ["TICK tickServer called while CBA enabled=false — ignored"] call GLT_Trials_fnc_debugLog;
    true
};

private _tickStartDiag = diag_tickTime;

if (!(missionNamespace getVariable ["GLT_Trials_trialsAvailable", false]) && { (count GLT_Trials_activeRunsPrivate) isEqualTo 0 }) exitWith {
    true
};

// Always bump tick diagnostics while the loop is alive (admin terminal "tick increases" when idle).
GLT_Trials_serverTickCount = GLT_Trials_serverTickCount + 1;

if (isNil "GLT_Trials_serverTickPrevStartDiag") then {
    GLT_Trials_serverTickFirstDiagTime = _tickStartDiag;
    GLT_Trials_serverTickLastIntervalSec = 0;
} else {
    GLT_Trials_serverTickLastIntervalSec = _tickStartDiag - GLT_Trials_serverTickPrevStartDiag;
};
GLT_Trials_serverTickPrevStartDiag = _tickStartDiag;

if (isNil "GLT_Trials_lastBroadcastTime") then {
    GLT_Trials_lastBroadcastTime = 0;
};

private _broadcastInterval = 0.25;

// Idle: no active runs — keep tick counter alive, avoid rebuilding/PVing empty tables every wake.
if ((count GLT_Trials_activeRunsPrivate) isEqualTo 0) then {
    if ((count GLT_Trials_activeRunsPublic) > 0) then {
        GLT_Trials_activeRunsPublic = [];
    };
    [_now, _broadcastInterval] call GLT_Trials_fnc_tickServerMaybeBroadcast;
    [] call GLT_Trials_fnc_tickServerUpdateCourseVisDiff;
    GLT_Trials_serverTickLastExecDurSec = diag_tickTime - _tickStartDiag;
} else {
    private _activePublic = [];
    private _runEndSignals = [];

    // Iterate and keep only non-finished runs.
    private _remaining = [];
    {
        private _run = _x;
        private _finished = false;
        if (_run getOrDefault ["pilotCancelRequested", false]) then {
            _run set ["didFinish", false];
            _finished = true;
        } else {
            _finished = [_run, _now] call GLT_Trials_fnc_updateRunState;
        };

        if (_finished) then {
            // Finished run: finalize leaderboard and skip from active list.
            // updateRunState returns true also for abort cases (e.g., destroyed trial vehicle).
            // We only record leaderboard if this was a real finish (not an abort).
            _runEndSignals pushBack ([_run, _now] call GLT_Trials_fnc_tickServerProcessFinishedRun);
        } else {
            _remaining pushBack _run;

            // Build public run state for HUD.
            private _trial = GLT_Trials_trialsById getOrDefault [_run get "trialId", nil];
            if (!isNil "_trial") then {
                private _row = [_run, _now, _trial] call GLT_Trials_fnc_tickServerBuildActiveRunPublicRow;
                _activePublic pushBack _row;
            };
        };
    } forEach GLT_Trials_activeRunsPrivate;

    GLT_Trials_activeRunsPrivate = _remaining;
    GLT_Trials_activeRunsPublic = _activePublic;

    if ((count _runEndSignals) > 0) then {
        GLT_Trials_runEndBroadcast = _runEndSignals;
        publicVariable "GLT_Trials_runEndBroadcast";
    };

    [_now, _broadcastInterval] call GLT_Trials_fnc_tickServerMaybeBroadcast;

    [] call GLT_Trials_fnc_tickServerUpdateCourseVisDiff;

    GLT_Trials_serverTickLastExecDurSec = diag_tickTime - _tickStartDiag;
};

true

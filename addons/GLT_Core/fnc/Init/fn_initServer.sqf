/*
    GLT_Trials_fnc_initServer
    Server-side bootstrap for the time trial framework.
*/

if (!isServer) exitWith {};

// Server authoritative containers
GLT_Trials_trials = [];                   // public trial list: mask idx 9; reversed idx 10; mandatory/optional destroy idx 11–12 (registerTrial)
GLT_Trials_categoryMaskByTrialId = createHashMap; // trialId -> mask; broadcast for reliable client filtering (see resolveTrialCategoryMask)
GLT_Trials_trialsById = createHashMap;   // internal trial configs by id
GLT_Trials_activeRunsPrivate = [];       // internal run hashmaps
GLT_Trials_activeRunsPublic = [];        // for clients (HUD)
// Client HUD: [[runId, pilotUID, completedBool, elapsedSec], ...] for runs that ended this tick (success or discard)
GLT_Trials_runEndBroadcast = [];
GLT_Trials_recentRuns = [];              // completed recent runs (server internal, chronological)
GLT_Trials_recentRunsPublic = [];        // completed runs (client recent feed, newest first)
GLT_Trials_leaderboardByTrial = createHashMap; // trialId -> (pilotUID -> accepted attempts[<=3])
GLT_Trials_perTrialRunsPublic = createHashMap; // trialId -> flattened/sorted attempts for terminal
// True after leaderboard mutation; cleared when tickServer broadcasts recentRunsPublic.
GLT_Trials_recentRunsDirty = false;
// Last set of trialIds with an active run (for diff-based course visibility); [] after full sync.
GLT_Trials_courseVisLastActiveTids = [];
// True only when at least one trial is registered and CBA master enable is on.
GLT_Trials_trialsAvailable = false;
// Diagnostic tick metrics (fn_tickServer); terminal admin snapshot reads these.
GLT_Trials_serverTickCount = 0;
// setEnabled is safe only after containers + deferred registration have run.
GLT_Trials_serverReady = false;
// True while the server tick scheduler spawn is alive (must be false when mod disabled).
GLT_Trials_tickLoopActive = false;
// Server-broadcast enable flag for clients (CBA mission setting sync can lag behind).
GLT_Trials_modEnabled = missionNamespace getVariable ["GLT_Trials_enabled", true];
publicVariable "GLT_Trials_modEnabled";

// Persistence config
GLT_Trials_persistenceMode = 0;         // 0 = no persistence, 1 = profileNamespace
GLT_Trials_leaderboardSize = 15;        // max entries to keep
GLT_Trials_persistenceBackend = "profileNamespace"; // pluggable backend name

// Allow mission designer to override persistence mode via missionNamespace var
if (!isNil { missionNamespace getVariable "GLT_Trials_persistenceMode" }) then {
    GLT_Trials_persistenceMode = missionNamespace getVariable ["GLT_Trials_persistenceMode", 0];
};

// Eden master object can override persistence config
private _masters = allMissionObjects "GLT_Trials_Master";
if (count _masters > 0) then {
    // If multiple exist, last one wins.
    private _m = _masters select (count _masters - 1);
    GLT_Trials_persistenceMode = _m getVariable ["GLT_Trials_persistenceMode", GLT_Trials_persistenceMode];
    GLT_Trials_leaderboardSize = _m getVariable ["GLT_Trials_leaderboardSize", GLT_Trials_leaderboardSize];
    GLT_Trials_persistenceBackend = _m getVariable ["GLT_Trials_persistenceBackend", GLT_Trials_persistenceBackend];
};

// Always register (so enable at runtime has trial data). Apply CBA enable afterward.
// Tick loop is started only while enabled (see ensureTickLoop / setEnabled).
[] spawn {
    // CheckboxNumber / category flags can land a few ticks after Trial Id on some hosts; 0.1s was marginal.
    uiSleep 0.5;
    [] call GLT_Trials_fnc_registerTrial;

    GLT_Trials_serverReady = true;
    [
        "SERVER ready trials=%1 enabled=%2 debugLog=%3",
        count (missionNamespace getVariable ["GLT_Trials_trials", []]),
        missionNamespace getVariable ["GLT_Trials_enabled", true],
        missionNamespace getVariable ["GLT_Trials_debugLog", false]
    ] call GLT_Trials_fnc_debugLog;
    [missionNamespace getVariable ["GLT_Trials_enabled", true]] call GLT_Trials_fnc_setEnabled;
};

// Load leaderboard if persistence enabled
if (GLT_Trials_persistenceMode > 0) then {
    private _loaded = ["default", GLT_Trials_persistenceMode] call GLT_Trials_fnc_loadLeaderboard;
    if (_loaded isEqualType createHashMap) then {
        GLT_Trials_recentRuns = _loaded getOrDefault ["recent", []];
        GLT_Trials_leaderboardByTrial = _loaded getOrDefault ["byTrial", createHashMap];
        if !(GLT_Trials_leaderboardByTrial isEqualType createHashMap) then {
            GLT_Trials_leaderboardByTrial = createHashMap;
        };
    } else {
        GLT_Trials_recentRuns = [];
        GLT_Trials_leaderboardByTrial = createHashMap;
    };
};

// Clamp loaded data to current leaderboard size (keeps chronological tail).
if (count GLT_Trials_recentRuns > GLT_Trials_leaderboardSize) then {
    private _start = (count GLT_Trials_recentRuns) - GLT_Trials_leaderboardSize;
    GLT_Trials_recentRuns = GLT_Trials_recentRuns select [_start, GLT_Trials_leaderboardSize];
};

GLT_Trials_recentRunsPublic = +GLT_Trials_recentRuns;
reverse GLT_Trials_recentRunsPublic;

// Build public per-trial projection (trialId -> flat sorted attempts).
{
    private _trialId = _x;
    private _byPilot = GLT_Trials_leaderboardByTrial getOrDefault [_trialId, createHashMap];
    private _flat = [];
    {
        private _rows = _byPilot getOrDefault [_x, []];
        {
            _flat pushBack _x;
        } forEach _rows;
    } forEach (keys _byPilot);
    _flat = [_flat, [], { _x select 2 }, "ASCEND"] call BIS_fnc_sortBy;
    GLT_Trials_perTrialRunsPublic set [_trialId, _flat];
} forEach (keys GLT_Trials_leaderboardByTrial);

publicVariable "GLT_Trials_persistenceMode";
publicVariable "GLT_Trials_leaderboardSize";
publicVariable "GLT_Trials_persistenceBackend";

// GLT_Trials_trials is broadcast from GLT_Trials_fnc_registerTrial once the scan completes.
publicVariable "GLT_Trials_activeRunsPublic";
GLT_Trials_activeRunsPublicLastPv = +GLT_Trials_activeRunsPublic;
publicVariable "GLT_Trials_runEndBroadcast";
publicVariable "GLT_Trials_recentRunsPublic";
publicVariable "GLT_Trials_perTrialRunsPublic";
publicVariable "GLT_Trials_trialsAvailable";
publicVariable "GLT_Trials_categoryMaskByTrialId";

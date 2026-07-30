/*
    GLT_Trials_fnc_clearStoredTrialLeaderboard
    Server: wipes leaderboard memory (recent feed + per-trial attempts), writes empty state to the
    configured persistence backend when enabled, and publicVariables client-visible tables.
    Params: none
    Returns: true on server, false otherwise
*/

if (!isServer) exitWith { false };

GLT_Trials_recentRuns = [];
GLT_Trials_leaderboardByTrial = createHashMap;
GLT_Trials_recentRunsPublic = [];
GLT_Trials_perTrialRunsPublic = createHashMap;

private _mode = if (isNil "GLT_Trials_persistenceMode") then { 0 } else { GLT_Trials_persistenceMode };
if (_mode > 0) then {
    ["default", _mode] call GLT_Trials_fnc_saveLeaderboard;
};

GLT_Trials_recentRunsDirty = false;

publicVariable "GLT_Trials_recentRunsPublic";
publicVariable "GLT_Trials_perTrialRunsPublic";

true

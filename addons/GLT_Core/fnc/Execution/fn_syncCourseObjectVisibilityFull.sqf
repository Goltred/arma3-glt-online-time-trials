/*
    GLT_Trials_fnc_syncCourseObjectVisibilityFull
    Server: apply course hide/show for every trial (mission register / reconcile).
    Updates GLT_Trials_courseVisLastActiveTids to match current active runs.
*/

if (!isServer) exitWith {};

if (isNil "GLT_Trials_courseObjectsByTrial") exitWith {};
if (isNil "GLT_Trials_trials") exitWith {};

private _activeTids = [] call GLT_Trials_fnc_collectActiveTrialIds;

["COURSE VIS full sync activeTrialIds=%1 modEnabled=%2 enabled=%3",
    _activeTids,
    missionNamespace getVariable ["GLT_Trials_modEnabled", true],
    missionNamespace getVariable ["GLT_Trials_enabled", true]
] call GLT_Trials_fnc_debugLog;

{
    [_x select 0, _activeTids] call GLT_Trials_fnc_applyCourseVisibilityForTrial;
} forEach GLT_Trials_trials;

GLT_Trials_courseVisLastActiveTids = +_activeTids;

true

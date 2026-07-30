/*
    GLT_Trials_fnc_shutdownDisabled
    Server: cancel every active run the same way as a normal abort/cancel, then clear public state.
    Course visibility is handled by abortRun → syncCourseObjectVisibilityFull (same as leaving a vehicle).
*/

if (!isServer) exitWith {};

private _runs = +GLT_Trials_activeRunsPrivate;
private _n = count _runs;
if (_n > 0) then {
    ["SHUTDOWN aborting %1 active run(s)", _n] call GLT_Trials_fnc_debugLog;
    { [_x] call GLT_Trials_fnc_abortRun; } forEach _runs;
} else {
    ["SHUTDOWN no active runs — syncing course visibility only"] call GLT_Trials_fnc_debugLog;
};

GLT_Trials_activeRunsPrivate = [];
GLT_Trials_activeRunsPublic = [];
publicVariable "GLT_Trials_activeRunsPublic";
GLT_Trials_activeRunsPublicLastPv = [];

// Ensure courses are hidden with no active runs (abort already syncs; this covers zero-run disable).
[] call GLT_Trials_fnc_syncCourseObjectVisibilityFull;

true

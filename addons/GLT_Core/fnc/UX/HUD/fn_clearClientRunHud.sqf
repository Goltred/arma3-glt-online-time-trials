/*
    GLT_Trials_fnc_clearClientRunHud
    Client: wipe in-vehicle trial HUD state and hint (used on disable / forced teardown).
*/

if (!hasInterface) exitWith {};

GLT_Trials_clientHudShown = false;
GLT_Trials_clientRunId = -1;
GLT_Trials_clientRunSyncedOnce = false;
GLT_Trials_clientRunSyncStarted = -1;
GLT_Trials_lastSeenRunRow = [];
GLT_Trials_lastSeenRunAt = -1;
GLT_Trials_finishHudUntil = -1;
GLT_Trials_clientHudSpectator = false;
GLT_Trials_spectatorResolveMissFrames = 0;

[] call GLT_Trials_fnc_deleteTrialRouteMarkers;
hintSilent "";

// Hide IGUI overlays that Draw3D would usually dismiss.
{
    private _c = uiNamespace getVariable [_x, controlNull];
    if (!isNull _c) then { _c ctrlShow false; };
} forEach [
    "GLT_Trials_hoverBarBg",
    "GLT_Trials_hoverBarProg",
    "GLT_Trials_hoverBarTxt",
    "GLT_Trials_deliverHudBg",
    "GLT_Trials_deliverHudTxt"
];

true

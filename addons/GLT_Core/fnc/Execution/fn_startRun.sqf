/*
    GLT_Trials_fnc_startRun
    Server-side start handler for the trial vehicle operator selecting a trial.
    Params: [_heli, _trialId, _player]
    Returns: runId (number) or -1 if rejected.
*/

params ["_heli", "_trialId", "_player"];

if (!isServer) exitWith {-1};
if (!(missionNamespace getVariable ["GLT_Trials_enabled", true])) exitWith {-1};
if (!(missionNamespace getVariable ["GLT_Trials_trialsAvailable", false])) exitWith {-1};
if (isNull _heli) exitWith {-1};
if (isNull _player) exitWith {-1};
if (!isPlayer _player) exitWith {-1};

private _pilotUID = getPlayerUID _player;
if (_pilotUID isEqualTo "") exitWith {-1};

private _trial = GLT_Trials_trialsById getOrDefault [_trialId, nil];
if (isNil "_trial") exitWith {-1};

// Internal trial row = `_trialConfig` in fn_registerTrial.sqf (order must stay identical).
private _tcTrialName = 1;
private _tcAllowedHelis = 2;
private _tcSegments = 9;
private _tcOptionalDestroyRows = 15;
private _tcOptionalDestroyInfRows = 16;
private _tcVehicleCategoryMask = 17;

private _trialName = _trial select _tcTrialName;
private _allowedHelis = _trial select _tcAllowedHelis;

private _heliType = typeOf _heli;
// Empty allowedHelis = any vehicle classname (see registerTrial / Eden defaults).
if !((count _allowedHelis isEqualTo 0) || (_allowedHelis find _heliType >= 0)) exitWith {-1};

private _catMask = _trial param [_tcVehicleCategoryMask, []];
if ((count _catMask) isEqualTo 4) then {
    if (!([_heli, _catMask] call GLT_Trials_fnc_vehicleMatchesTrialCategoryMask)) exitWith {-1};
};

private _segments = _trial select _tcSegments;

// Only allow one active run per pilot.
if ({ (_x get "pilotUID") isEqualTo _pilotUID } count GLT_Trials_activeRunsPrivate > 0) exitWith {-1};

// Driver, or empty driver seat + unit can take driver (e.g. heli copilot).
if !([_player, _heli] call GLT_Trials_fnc_playerIsTrialVehicleController) exitWith {-1};

private _runId = floor (diag_tickTime * 1000);

private _groupId = groupId group _player;
private _heliCallsign = if (_groupId isEqualTo "") then { "UNKNOWN" } else { _groupId };
private _pilotName = name _player;

private _run = createHashMap;
_run set ["runId", _runId];
_run set ["trialId", _trialId];
_run set ["trialName", _trialName];
_run set ["pilotUID", _pilotUID];
_run set ["pilotName", _pilotName];
_run set ["heliCallsign", _heliCallsign];
_run set ["heliType", _heliType];
_run set ["heli", _heli];
_run set ["pilotObj", _player];
_run set ["startTime", -1];
_run set ["finishNow", -1];

// segmentIndex 0 = first waypoint; startTime stays -1 until segment 0 completes (timer arms then).
_run set ["segmentIndex", 0];
_run set ["segmentsCount", count _segments];

_run set ["hoverStartTime", -1];
_run set ["landStayStartTime", -1];
_run set ["slingStayStartTime", -1];
_run set ["endStayStartTime", -1];
_run set ["slingCargoObj", nil];
_run set ["slingCargoLegIdx", -1];
_run set ["slingCargoSegEntered", -1];
_run set ["destroyMandatoryObjs", []];
_run set ["destroyOptionalObjs", []];
_run set ["destroyInfMandatoryGrps", []];
_run set ["destroyInfOptionalGrps", []];
_run set ["optionalDestroySpawned", false];
_run set ["destroyCurrentObj", objNull];
_run set ["destroyCurrentGroup", grpNull];

_run set ["lastPosWorld", getPosWorld _heli];
_run set ["lastTickNow", time];

// tickServer uses this to decide whether to record leaderboard.
_run set ["didFinish", false];

// Optional destroy rows spawn after segment 0 completes (timer arms) — see fn_updateRunState.
private _optionalDestroyRows = _trial param [_tcOptionalDestroyRows, []];
private _optionalDestroyInfRows = _trial param [_tcOptionalDestroyInfRows, []];
_run set ["optionalDestroyRowsPending", +_optionalDestroyRows];
_run set ["optionalDestroyInfRowsPending", +_optionalDestroyInfRows];

GLT_Trials_activeRunsPrivate pushBack _run;
[_run] call GLT_Trials_fnc_installTrialRunGetOutEh;
[_run, _segments, 0] call GLT_Trials_fnc_runSlingCargoOnSegmentEnter;

["START runId=%1 trialId=%2 pilot=%3 vehicle=%4",
    _runId,
    _trialId,
    _pilotName,
    _heliType
] call GLT_Trials_fnc_debugLog;

// Publish active run row immediately; tick loop can be up to ~0.1s behind Draw3D on clients.
[time] call GLT_Trials_fnc_tickServer;
publicVariable "GLT_Trials_activeRunsPublic";
GLT_Trials_activeRunsPublicLastPv = +GLT_Trials_activeRunsPublic;

_runId


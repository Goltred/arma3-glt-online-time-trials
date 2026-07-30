/*
    GLT_Trials_fnc_requestCancelRun
    Server: trial vehicle operator requests to cancel their active trial run.
    Params: [_player]
*/

params ["_player"];
if (!isServer) exitWith {};
if (isNull _player) exitWith {};
if (!isPlayer _player) exitWith {};

private _uid = getPlayerUID _player;
if (_uid isEqualTo "") exitWith {};

private _idx = GLT_Trials_activeRunsPrivate findIf { (_x get "pilotUID") isEqualTo _uid };
if (_idx < 0) exitWith {};

private _run = GLT_Trials_activeRunsPrivate select _idx;
private _heli = _run get "heli";
if (isNull _heli) exitWith {};
// Allow cancel from on foot / after dismount — UID match is enough (pilot owns this run row).

_run set ["pilotCancelRequested", true];
["CANCEL requested runId=%1 trialId=%2 pilotUID=%3 (menu/terminal)",
    _run getOrDefault ["runId", -1],
    _run getOrDefault ["trialId", ""],
    _uid
] call GLT_Trials_fnc_debugLog;
[time] call GLT_Trials_fnc_tickServer;

true

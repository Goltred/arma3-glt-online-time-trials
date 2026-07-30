/*
    GLT_Trials_fnc_terminalRequestServerTickSnapshot
    Server: push tick diagnostics to the requesting client's missionNamespace for terminal admin.
    Payload [_tickCount, _firstStartDiag, _lastIntervalSec, _lastExecDurSec]:
      _firstStartDiag = diag_tickTime when fn_tickServer first ran (-1 if never).
      _lastIntervalSec = diag_tickTime gap since previous tick start (0 on first call).
      _lastExecDurSec = duration of the last completed fn_tickServer run.
    Params: [_player]
*/

params [["_player", objNull]];
if (!isServer) exitWith {};
if (isNull _player) exitWith {};

private _owner = owner _player;
if (_owner < 0) exitWith {};

private _cnt = if (isNil "GLT_Trials_serverTickCount") then { 0 } else { GLT_Trials_serverTickCount };
private _first = if (isNil "GLT_Trials_serverTickFirstDiagTime") then { -1 } else { GLT_Trials_serverTickFirstDiagTime };
private _gap = if (isNil "GLT_Trials_serverTickLastIntervalSec") then { 0 } else { GLT_Trials_serverTickLastIntervalSec };
private _dur = if (isNil "GLT_Trials_serverTickLastExecDurSec") then { 0 } else { GLT_Trials_serverTickLastExecDurSec };
private _snap = [_cnt, _first, _gap, _dur];

[_snap] remoteExecCall [{
    missionNamespace setVariable ["GLT_Trials_terminalServerTickSnapshot", _this];
}, _owner];

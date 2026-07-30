/*
    GLT_Trials_fnc_installTrialRunGetOutEh
    Server: monitor trial vehicle for the registered pilot fully disembarking (MP-safe vs vehicle-state lag).
    Params: [_run]
*/

params ["_run"];
if (!isServer) exitWith {};
if (isNil "_run") exitWith {};

private _heli = _run get "heli";
if (isNull _heli) exitWith {};

private _ehIdx = _heli addEventHandler ["GetOut", {
    params ["_veh", "_position", "_unit", "_turret"];
    if (!isServer) exitWith {};
    if (isNull _unit || {!isPlayer _unit}) exitWith {};
    private _uid = getPlayerUID _unit;
    if (_uid isEqualTo "") exitWith {};
    // Next frame: seat switches (driver→turret) fire GetOut but the unit stays in crew.
    [_veh, _unit, _uid] spawn {
        uiSleep 0;
        params ["_veh", "_unit", "_uid"];
        if (isNull _unit) exitWith {};
        if (_unit in crew _veh) exitWith {};
        private _idx = GLT_Trials_activeRunsPrivate findIf {
            private _r = _x;
            (_r get "pilotUID") isEqualTo _uid && { (_r get "heli") isEqualTo _veh }
        };
        if (_idx < 0) exitWith {};
        private _run = GLT_Trials_activeRunsPrivate select _idx;
        if (_run getOrDefault ["pilotCancelRequested", false]) exitWith {};
        _run set ["pilotCancelRequested", true];
        ["CANCEL requested runId=%1 trialId=%2 pilotUID=%3 (GetOut)",
            _run getOrDefault ["runId", -1],
            _run getOrDefault ["trialId", ""],
            _uid
        ] call GLT_Trials_fnc_debugLog;
        [time] call GLT_Trials_fnc_tickServer;
    };
}];

_run set ["trialVehGetOutEh", _ehIdx];

true

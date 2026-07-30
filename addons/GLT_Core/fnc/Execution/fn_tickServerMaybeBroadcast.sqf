/*
    GLT_Trials_fnc_tickServerMaybeBroadcast
    Server: throttled publicVariable for active/recent run HUD tables.
    Params: [_now, _broadcastInterval]
    Skips activeRunsPublic PV when the payload is unchanged (avoids idle network spam).
*/

params ["_now", "_broadcastInterval"];

if ((_now - GLT_Trials_lastBroadcastTime) < _broadcastInterval) exitWith {};

private _active = missionNamespace getVariable ["GLT_Trials_activeRunsPublic", []];
private _lastActive = missionNamespace getVariable ["GLT_Trials_activeRunsPublicLastPv", []];
private _activeChanged = !(_active isEqualTo _lastActive);

if (_activeChanged) then {
    publicVariable "GLT_Trials_activeRunsPublic";
    GLT_Trials_activeRunsPublicLastPv = +_active;
};

if (GLT_Trials_recentRunsDirty) then {
    publicVariable "GLT_Trials_recentRunsPublic";
    publicVariable "GLT_Trials_perTrialRunsPublic";
    GLT_Trials_recentRunsDirty = false;
};

// Advance throttle only when we considered a broadcast slot (matched previous behavior).
GLT_Trials_lastBroadcastTime = _now;

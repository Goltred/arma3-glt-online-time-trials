/*
    GLT_Trials_fnc_setEnabled
    Server: apply master enable/disable at runtime.
    Params: [_enabled] (bool)

    Disable: flip flags, abort runs via the normal cancel path, notify clients.
    Enable: restore flags, sync visibility, start tick loop.
    Idempotent: safe if CBA and the tick loop both observe disable.
*/

params [["_enabled", true, [true, 0]]];
if (!isServer) exitWith {};
if !(missionNamespace getVariable ["GLT_Trials_serverReady", false]) exitWith {};

if (_enabled isEqualType 0) then { _enabled = _enabled > 0; };

if (!_enabled) then {
    private _alreadyOff = !(missionNamespace getVariable ["GLT_Trials_modEnabled", true]);
    if (_alreadyOff) then {
        [
            "DISABLE idempotent (already off) leftoverRuns=%1",
            count (missionNamespace getVariable ["GLT_Trials_activeRunsPrivate", []])
        ] call GLT_Trials_fnc_debugLog;
        if ((count GLT_Trials_activeRunsPrivate) > 0) then {
            [] call GLT_Trials_fnc_shutdownDisabled;
        };
    } else {
        [
            "DISABLE requested tickLoopActive=%1 activeRuns=%2",
            missionNamespace getVariable ["GLT_Trials_tickLoopActive", false],
            count (missionNamespace getVariable ["GLT_Trials_activeRunsPrivate", []])
        ] call GLT_Trials_fnc_debugLog;

        // Flip broadcast flag before abort so course sync + clients see disable.
        GLT_Trials_modEnabled = false;
        publicVariable "GLT_Trials_modEnabled";
        GLT_Trials_trialsAvailable = false;
        publicVariable "GLT_Trials_trialsAvailable";

        // Same path as cancelling every run (abortRun → course visibility sync).
        [] call GLT_Trials_fnc_shutdownDisabled;

        if (hasInterface) then {
            [false] call GLT_Trials_fnc_setEnabledClient;
        };
        [false] remoteExecCall ["GLT_Trials_fnc_setEnabledClient", -2];
    };
} else {
    // Refuse enable if CBA master flag is already off (stale/mis-parsed true).
    if !(missionNamespace getVariable ["GLT_Trials_enabled", true]) exitWith {
        ["ENABLE ignored — GLT_Trials_enabled is false"] call GLT_Trials_fnc_debugLog;
        true
    };

    ["ENABLE requested"] call GLT_Trials_fnc_debugLog;

    // Only wipe orphans when coming from disabled — do not abort runs on a duplicate enable.
    if !(missionNamespace getVariable ["GLT_Trials_modEnabled", false]) then {
        [] call GLT_Trials_fnc_shutdownDisabled;
    };

    GLT_Trials_trialsAvailable = (!isNil "GLT_Trials_trials") && { (count GLT_Trials_trials) > 0 };
    publicVariable "GLT_Trials_trialsAvailable";
    GLT_Trials_modEnabled = true;
    publicVariable "GLT_Trials_modEnabled";

    [] call GLT_Trials_fnc_syncCourseObjectVisibilityFull;
    [] call GLT_Trials_fnc_ensureTickLoop;

    if (hasInterface) then {
        [true] call GLT_Trials_fnc_setEnabledClient;
    };
    [true] remoteExecCall ["GLT_Trials_fnc_setEnabledClient", -2];
};

true

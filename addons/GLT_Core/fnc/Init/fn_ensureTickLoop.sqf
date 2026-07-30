/*
    GLT_Trials_fnc_ensureTickLoop
    Server: start the run-tick scheduler if the mod is enabled and trials exist.
    While running, each wake checks enable flags; if disabled, drive the normal
    setEnabled(false) path (abort + client teardown) then exit.
*/

if (!isServer) exitWith {};
if (missionNamespace getVariable ["GLT_Trials_tickLoopActive", false]) exitWith {};
if ((count (missionNamespace getVariable ["GLT_Trials_trials", []])) isEqualTo 0) exitWith {};
if (!(missionNamespace getVariable ["GLT_Trials_enabled", true])) exitWith {};
if (!(missionNamespace getVariable ["GLT_Trials_modEnabled", true])) exitWith {};

GLT_Trials_tickLoopActive = true;
["TICK loop started"] call GLT_Trials_fnc_debugLog;

[] spawn {
    while {true} do {
        private _enabled = missionNamespace getVariable ["GLT_Trials_enabled", true];
        private _modEnabled = missionNamespace getVariable ["GLT_Trials_modEnabled", true];
        if (!_enabled || {!_modEnabled}) then {
            // CBA can flip GLT_Trials_enabled before the change script reaches setEnabled.
            // Bare shutdownDisabled leaves modEnabled=true and skips client teardown, so local
            // hideObject false from the 3D window keeps gates visible despite hideObjectGlobal.
            if (_modEnabled) then {
                ["TICK disable race — routing through setEnabled"] call GLT_Trials_fnc_debugLog;
                [false] call GLT_Trials_fnc_setEnabled;
            };
            break;
        };

        if (GLT_Trials_trialsAvailable || { (count GLT_Trials_activeRunsPrivate) > 0 }) then {
            [time] call GLT_Trials_fnc_tickServer;
        };

        if ((count GLT_Trials_activeRunsPrivate) > 0) then {
            uiSleep 0.25;
        } else {
            uiSleep 0.75;
        };
    };

    GLT_Trials_tickLoopActive = false;
    [
        "TICK loop stopped enabled=%1 modEnabled=%2",
        missionNamespace getVariable ["GLT_Trials_enabled", true],
        missionNamespace getVariable ["GLT_Trials_modEnabled", true]
    ] call GLT_Trials_fnc_debugLog;
};

true

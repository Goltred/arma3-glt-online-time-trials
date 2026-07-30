/*
    GLT_Trials_fnc_drawFrame
    Draw3D handler used to render the Time Trials HUD (and nothing else).
*/

if (!hasInterface) exitWith {};
// CBA live value applies immediately from Addon Options; server flag can only force off.
private _modEnabled = missionNamespace getVariable ["GLT_Trials_enabled", true];
if (_modEnabled isEqualType 0) then { _modEnabled = _modEnabled > 0; };
if (!(missionNamespace getVariable ["GLT_Trials_modEnabled", true])) then {
    _modEnabled = false;
};
if (!_modEnabled) exitWith {
    // Tear down Draw3D immediately so finish-banner / sync HUD cannot keep redrawing.
    if (!isNil "GLT_Trials_draw3D_eh" && { GLT_Trials_draw3D_eh >= 0 }) then {
        removeMissionEventHandler ["Draw3D", GLT_Trials_draw3D_eh];
        GLT_Trials_draw3D_eh = -1;
    };
    [] call GLT_Trials_fnc_clearClientRunHud;
    true
};
if (!(missionNamespace getVariable ["GLT_Trials_trialsAvailable", false])) exitWith {
    if (!isNil "GLT_Trials_draw3D_eh" && { GLT_Trials_draw3D_eh >= 0 }) then {
        removeMissionEventHandler ["Draw3D", GLT_Trials_draw3D_eh];
        GLT_Trials_draw3D_eh = -1;
    };
    [] call GLT_Trials_fnc_clearClientRunHud;
    true
};

// MP: crew in the trial vehicle adopt the driver's public run row (HUD, markers, smoke, 3D window).
private _resolvedRow = [] call GLT_Trials_fnc_resolveClientHudRun;
private _onFoot = (vehicle player isEqualTo player);
if ((count _resolvedRow) > 0) then {
    GLT_Trials_spectatorResolveMissFrames = 0;
    private _rid = parseNumber (str (_resolvedRow select 0));
    private _prevRid = if (isNil "GLT_Trials_clientRunId") then { -1 } else { parseNumber (str GLT_Trials_clientRunId) };
    if (_rid isNotEqualTo _prevRid) then {
        GLT_Trials_clientRunSyncStarted = -1;
        GLT_Trials_clientRunSyncedOnce = false;
    };
    GLT_Trials_clientRunId = _rid;
    GLT_Trials_clientHudShown = true;
    GLT_Trials_clientHudSpectator = ((getPlayerUID player) isNotEqualTo (_resolvedRow select 1));
} else {
    private _pendingFirstSync = GLT_Trials_clientHudShown
        && { (parseNumber (str GLT_Trials_clientRunId)) >= 0 }
        && { !(missionNamespace getVariable ["GLT_Trials_clientRunSyncedOnce", false]) };
    if (!_pendingFirstSync) then {
        private _clearStaleHud = {
            GLT_Trials_spectatorResolveMissFrames = 0;
            GLT_Trials_clientRunSyncStarted = -1;
            GLT_Trials_clientHudShown = false;
            GLT_Trials_clientRunId = -1;
            GLT_Trials_clientRunSyncedOnce = false;
            GLT_Trials_lastSeenRunRow = [];
            GLT_Trials_lastSeenRunAt = -1;
            GLT_Trials_finishHudUntil = -1;
            GLT_Trials_clientHudSpectator = false;
            [] call GLT_Trials_fnc_deleteTrialRouteMarkers;
            hintSilent "";
        };
        if (GLT_Trials_clientHudShown && { GLT_Trials_clientHudSpectator }) then {
            private _pendingFinishBanner = false;
            if (!isNil "GLT_Trials_lastSeenRunRow" && {!isNil "GLT_Trials_finishHudUntil"}) then {
                _pendingFinishBanner = (count GLT_Trials_lastSeenRunRow) > 0 && { GLT_Trials_finishHudUntil > time };
            };
            private _dropSpectator = false;
            if (_onFoot) then {
                _dropSpectator = !_pendingFinishBanner;
            } else {
                if (_pendingFinishBanner) then {
                    GLT_Trials_spectatorResolveMissFrames = 0;
                    _dropSpectator = false;
                } else {
                    // In a vehicle: tolerate brief empty activeRunsPublic between server broadcasts (~0.25s).
                    GLT_Trials_spectatorResolveMissFrames = GLT_Trials_spectatorResolveMissFrames + 1;
                    if (GLT_Trials_spectatorResolveMissFrames > 45) then {
                        _dropSpectator = true;
                    };
                };
            };
            if (_dropSpectator) then {
                [] call _clearStaleHud;
            };
        };
        // Pilot HUD can go stale the same way if resolve rules change or PV lags; mirror spectator tolerance.
        if (GLT_Trials_clientHudShown && { !(GLT_Trials_clientHudSpectator) }) then {
            private _dropPilot = false;
            // Finish / discard banner: same gate as updateBaseScreens (lastSeenRunRow + finishHudUntil).
            private _pendingFinishBanner = false;
            if (!isNil "GLT_Trials_lastSeenRunRow" && {!isNil "GLT_Trials_finishHudUntil"}) then {
                _pendingFinishBanner = (count GLT_Trials_lastSeenRunRow) > 0 && { GLT_Trials_finishHudUntil > time };
            };
            if (_onFoot) then {
                // Leaving the vehicle clears the public run row immediately (resolveClientHudRun requires
                // the pilot to still be in the trial vehicle). Do not wipe HUD while the finish banner is active.
                _dropPilot = !_pendingFinishBanner;
            } else {
                // Still in vehicle but server row is gone (run ended): tolerate empty resolve briefly — do not
                // use the short miss counter alone or the final-time hint disappears in ~45 Draw3D frames.
                if (_pendingFinishBanner) then {
                    GLT_Trials_spectatorResolveMissFrames = 0;
                    _dropPilot = false;
                } else {
                    GLT_Trials_spectatorResolveMissFrames = GLT_Trials_spectatorResolveMissFrames + 1;
                    if (GLT_Trials_spectatorResolveMissFrames > 45) then {
                        _dropPilot = true;
                    };
                };
            };
            if (_dropPilot) then {
                [] call _clearStaleHud;
            };
        };
    };
};

call GLT_Trials_fnc_syncCourseObjects3DWindow;
call GLT_Trials_fnc_updateHoverProgressBar;
call GLT_Trials_fnc_syncHoverZoneLights;
call GLT_Trials_fnc_syncLandPointSmoke;
call GLT_Trials_fnc_syncSlingPickupSmoke;
call GLT_Trials_fnc_syncSlingDeliverVisuals;
call GLT_Trials_fnc_syncSlingDeliverSmoke;
call GLT_Trials_fnc_syncDestroyTargetSmoke;
call GLT_Trials_fnc_updateHoverZoneLightsIntensity;
call GLT_Trials_fnc_updateSlingDeliverRectLightsIntensity;
call GLT_Trials_fnc_updateBaseScreens;

true


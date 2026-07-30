/*
    GLT_Trials_fnc_syncCourseObjects3DWindow
    Client: locally hide course objects (start / gates / hover VR disc / land / sling helpers) so only
    the current route step and the next two remain visible in 3D. Does not touch map markers.

    Server still toggles hideObjectGlobal via syncCourseObjectVisibilityFull / ForTrialIds when a trial has any active run;
    this layer applies hideObject (local only) for the driver and vehicle crew based on HUD run state.
    When a run row is resolved, other trials' course objects are locally hidden so concurrent actives
    do not clutter 3D; GLT_Trials_course3dOtherTrialObjs tracks restores between frames and on reset.
    Restore uses GLT_Trials_activeRunsPublic (row index 13 = trialId): local hideObject false would defeat
    server hideObjectGlobal on inactive trials after cancel, so visibility is aligned to still-active runs.

    Important: local hideObject false overrides hideObjectGlobal true (BIKI). After a run finishes, the
    server hides the course globally; do not keep re-applying the last window (END leaves the end ring
    with hideObject false) or that ring stays visible until local overrides are cleared.

    Trial row GLT_Trials_trials index 8 = course object list; index 9 = vehicle category mask; index 10 = reversed-route
    flag (1 = segment order inverted vs Eden routeIndex on objects; 0 = forward); 11–12 = destroy flags. See registerTrial.
    Each course object should have GLT_Trials_routeIndex (set
    at register time). Missing routeIndex => left visible (compat with older missions).

    Optional: missionNamespace GLT_Trials_timeTrialsShowFullCourse3D = true — disable windowing.

    Re-applies hideObject only when the window signature changes (trial / wp / active-trial set / mode),
    not every Draw3D frame.
*/

if (!hasInterface) exitWith {};

private _clearAppliedSig = {
    missionNamespace setVariable ["GLT_Trials_course3dAppliedSig", nil];
};

// Mod disabled: never apply hideObject false (would defeat hideObjectGlobal).
if (!(missionNamespace getVariable ["GLT_Trials_modEnabled", true])) exitWith {
    call _clearAppliedSig;
    [] call GLT_Trials_fnc_hideAllCourseObjectsLocal;
};
if (!(missionNamespace getVariable ["GLT_Trials_enabled", true])) exitWith {
    call _clearAppliedSig;
    [] call GLT_Trials_fnc_hideAllCourseObjectsLocal;
};

private _collectActiveTrialIds = {
    private _activeTrialIds = [];
    if (!isNil "GLT_Trials_activeRunsPublic") then {
        {
            private _tidR = _x param [13, ""];
            if (_tidR isNotEqualTo "") then { _activeTrialIds pushBackUnique _tidR };
        } forEach GLT_Trials_activeRunsPublic;
    };
    _activeTrialIds
};

private _applyWindow = {
    params ["_activeR", "_iMax", "_courseObjs", ["_nRoute", -1], ["_routeInverted", 0]];
    // Precompute inverted physical indices once (not per course object).
    private _phis = [];
    if (_routeInverted > 0 && { _nRoute > 0 }) then {
        private _j = _activeR;
        while { _j <= _iMax } do {
            _phis pushBackUnique ((_nRoute - 1 - _j) max 0);
            _j = _j + 1;
        };
    };
    {
        if (isNull _x) then { continue };
        if (_x getVariable ["GLT_Trials_runtimeAlwaysHidden", false]) then {
            _x hideObject true;
            continue;
        };
        private _ri = _x getVariable ["GLT_Trials_routeIndex", -1];
        private _show = true;
        if (_ri >= 0) then {
            if ((count _phis) > 0) then {
                _show = (_phis find _ri) >= 0;
            } else {
                _show = _ri >= _activeR && { _ri <= _iMax };
            };
        };
        _x hideObject (!_show);
    } forEach _courseObjs;
};

private _restoreOtherTrialCourse3DObjs = {
    // Do not use hideObject false blindly: it overrides hideObjectGlobal true (BIKI), which would
    // show every inactive trial's course after cancel / reset while the server still has them hidden.
    private _activeTrialIds = [] call _collectActiveTrialIds;
    {
        private _o = _x;
        if (!isNull _o) then {
            if (_o getVariable ["GLT_Trials_runtimeAlwaysHidden", false]) then {
                _o hideObject true;
            } else {
                private _show = false;
                if (!isNil "GLT_Trials_trials") then {
                    {
                        private _row = _x;
                        private _rtid = _row select 0;
                        if ((_activeTrialIds find _rtid) < 0) then { continue };
                        if ((_row param [8, []]) find _o >= 0) exitWith { _show = true };
                    } forEach GLT_Trials_trials;
                };
                _o hideObject (!_show);
            };
        };
    } forEach (missionNamespace getVariable ["GLT_Trials_course3dOtherTrialObjs", []]);
    missionNamespace setVariable ["GLT_Trials_course3dOtherTrialObjs", []];
};

private _hideOtherTrialsCourse3D = {
    params ["_ownTid", "_ownCourseObjs"];
    call _restoreOtherTrialCourse3DObjs;
    if (isNil "GLT_Trials_trials") exitWith {};
    private _newOther = [];
    {
        private _rowTid = _x select 0;
        if (_rowTid isEqualTo _ownTid) then { continue };
        {
            if (isNull _x) then { continue };
            if (_x in _ownCourseObjs) then { continue };
            _x hideObject true;
            _newOther pushBackUnique _x;
        } forEach (_x param [8, []]);
    } forEach GLT_Trials_trials;
    missionNamespace setVariable ["GLT_Trials_course3dOtherTrialObjs", _newOther];
};

// Clear local hideObject overrides so server hideObjectGlobal is not defeated (see header).
private _resetLocal = {
    call _restoreOtherTrialCourse3DObjs;
    private _objs = missionNamespace getVariable ["GLT_Trials_course3dWindowObjs", []];
    if ((count _objs) isEqualTo 0) then {
        private _c = missionNamespace getVariable ["GLT_Trials_course3dCache", []];
        if ((count _c) >= 3) then { _objs = _c select 2 };
    };
    if ((count _objs) isEqualTo 0) then {
        if (!isNil "GLT_Trials_lastSeenRunRow") then {
            private _tid = GLT_Trials_lastSeenRunRow param [13, ""];
            if (!isNil "GLT_Trials_trials" && { _tid isNotEqualTo "" }) then {
                _objs = ([_tid] call GLT_Trials_fnc_findPublicTrialRowById) param [8, []];
            };
        };
    };
    {
        if (!isNull _x) then {
            _x hideObject true;
        };
    } forEach _objs;
    missionNamespace setVariable ["GLT_Trials_course3dWindowObjs", []];
    missionNamespace setVariable ["GLT_Trials_course3dCache", []];
    call _clearAppliedSig;
};

private _shouldApply = {
    params ["_sig"];
    private _prev = missionNamespace getVariable ["GLT_Trials_course3dAppliedSig", []];
    if (_sig isEqualTo _prev) exitWith { false };
    missionNamespace setVariable ["GLT_Trials_course3dAppliedSig", _sig];
    true
};

if (!GLT_Trials_clientHudShown) exitWith { call _resetLocal };

// While HUD thinks we have a run, missing/empty public row is usually a short MP sync gap
// (broadcast ~0.25s). Resetting here would hideObject false on everything for one frame — END
// During brief empty activeRunsPublic, keep last frame's local visibility instead of flashing.
private _runIdN = if (isNil "GLT_Trials_clientRunId") then { -1 } else { parseNumber (str GLT_Trials_clientRunId) };
private _expectingRunRow = _runIdN >= 0;
private _activeTids = [] call _collectActiveTrialIds;

if (isNil "GLT_Trials_activeRunsPublic") exitWith {
    if (!_expectingRunRow) then { call _resetLocal } else {
        private _gapCache = missionNamespace getVariable ["GLT_Trials_course3dCache", []];
        private _gapSig = ["gap", _runIdN, _gapCache param [0, -1], _gapCache param [1, -1], _activeTids];
        if ([_gapSig] call _shouldApply) then {
            call _restoreOtherTrialCourse3DObjs;
            if ((count _gapCache) >= 5) then {
                [_gapCache select 0, _gapCache select 1, _gapCache select 2, _gapCache select 3, _gapCache select 4] call _applyWindow;
            } else {
                if ((count _gapCache) >= 3) then {
                    [_gapCache select 0, _gapCache select 1, _gapCache select 2] call _applyWindow;
                };
            };
        };
    };
};

private _myRun = [] call GLT_Trials_fnc_resolveClientHudRun;

if ((count _myRun) isEqualTo 0) exitWith {
    if (!_expectingRunRow) then {
        call _resetLocal;
    } else {
        private _syncedOnce = missionNamespace getVariable ["GLT_Trials_clientRunSyncedOnce", false];
        if (!_syncedOnce) then {
            // First server row not yet seen: empty public list is usually a short MP sync gap.
            private _gapCache = missionNamespace getVariable ["GLT_Trials_course3dCache", []];
            private _gapSig = ["gapPre", _runIdN, _gapCache param [0, -1], _gapCache param [1, -1], _activeTids];
            if ([_gapSig] call _shouldApply) then {
                call _restoreOtherTrialCourse3DObjs;
                if ((count _gapCache) >= 5) then {
                    [_gapCache select 0, _gapCache select 1, _gapCache select 2, _gapCache select 3, _gapCache select 4] call _applyWindow;
                } else {
                    if ((count _gapCache) >= 3) then {
                        [_gapCache select 0, _gapCache select 1, _gapCache select 2] call _applyWindow;
                    };
                };
            };
        } else {
            // Row gone after we had a row: run finished/aborted — do not re-apply END window (local hideObject false).
            call _resetLocal;
        };
    };
};

if (missionNamespace getVariable ["GLT_Trials_timeTrialsShowFullCourse3D", false]) exitWith {
    private _tidF = _myRun param [13, ""];
    private _fullSig = ["full", _tidF, _activeTids];
    if !([_fullSig] call _shouldApply) exitWith { true };
    private _trialRowFull = if (!isNil "GLT_Trials_trials" && { _tidF isNotEqualTo "" }) then {
        [_tidF] call GLT_Trials_fnc_findPublicTrialRowById
    } else {
        []
    };
    private _objsF = _trialRowFull param [8, []];
    [_tidF, _objsF] call _hideOtherTrialsCourse3D;
    {
        if (!isNull _x) then {
            _x hideObject (_x getVariable ["GLT_Trials_runtimeAlwaysHidden", false]);
        };
    } forEach _objsF;
    missionNamespace setVariable ["GLT_Trials_course3dWindowObjs", _objsF];
    missionNamespace setVariable ["GLT_Trials_course3dCache", []];
};

private _tid = _myRun param [13, ""];
private _trialRow = if (!isNil "GLT_Trials_trials" && { _tid isNotEqualTo "" }) then {
    [_tid] call GLT_Trials_fnc_findPublicTrialRowById
} else {
    []
};

private _courseObjs = _trialRow param [8, []];
if ((count _courseObjs) isEqualTo 0) exitWith { call _restoreOtherTrialCourse3DObjs };

private _route = _trialRow param [7, []];
if ((count _route) isEqualTo 0) exitWith { call _restoreOtherTrialCourse3DObjs };

private _segType = _myRun param [9, ""];
private _wpIndex = _myRun param [10, 0];
if !(_wpIndex isEqualType 0) then { _wpIndex = parseNumber (str _wpIndex) };

// mapRoute is segment-only; route index matches HUD waypoint index.
private _activeR = _wpIndex;

if (_activeR < 0) then { _activeR = 0 };
private _nR = count _route;
if (_activeR >= _nR) then { _activeR = _nR - 1 };

private _iMax = (_activeR + 2) min (_nR - 1);

private _routeInv = _trialRow param [10, 0];
if !(_routeInv isEqualType 0) then { _routeInv = parseNumber (str _routeInv) };

private _winSig = ["win", _tid, _activeR, _iMax, _nR, _routeInv, _segType, _activeTids];
if !([_winSig] call _shouldApply) exitWith { true };

[_tid, _courseObjs] call _hideOtherTrialsCourse3D;
[_activeR, _iMax, _courseObjs, _nR, _routeInv] call _applyWindow;

missionNamespace setVariable ["GLT_Trials_course3dWindowObjs", _courseObjs];
missionNamespace setVariable ["GLT_Trials_course3dCache", [_activeR, _iMax, _courseObjs, _nR, _routeInv]];

true

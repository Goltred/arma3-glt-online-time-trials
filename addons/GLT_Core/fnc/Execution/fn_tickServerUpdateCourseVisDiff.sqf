/*
    GLT_Trials_fnc_tickServerUpdateCourseVisDiff
    Server: sync course object visibility when active-trial membership changes.
    Params: none (reads missionNamespace trial globals)
*/

if (!isNil "GLT_Trials_trials" && { (count GLT_Trials_trials) > 0 }) then {
    private _nowTids = [] call GLT_Trials_fnc_collectActiveTrialIds;

    private _prev = GLT_Trials_courseVisLastActiveTids;
    private _dirtyTids = [];
    {
        if (!(_x in _prev)) then { _dirtyTids pushBackUnique _x };
    } forEach _nowTids;
    {
        if (!(_x in _nowTids)) then { _dirtyTids pushBackUnique _x };
    } forEach _prev;

    if ((count _dirtyTids) > 0) then {
        // Forward and (R) trials share the same course object list; re-apply visibility for both ids
        // whenever either becomes dirty, otherwise one run ending can hideObjectGlobal the whole list
        // while the sibling trial id stays active but was not in the symmetric-diff set.
        private _trialRowExists = {
            params ["_tid"];
            (count (GLT_Trials_trials select { (_x select 0) isEqualTo _tid })) > 0
        };
        private _expanded = +_dirtyTids;
        private _suf = "_glt_inv";
        {
            private _t = _x;
            if ((count _t) >= (count _suf) && { (_t select [(count _t) - (count _suf)]) isEqualTo _suf }) then {
                private _base = _t select [0, (count _t) - (count _suf)];
                if (_base isNotEqualTo "" && { [_base] call _trialRowExists }) then {
                    _expanded pushBackUnique _base;
                };
            } else {
                private _invT = _t + _suf;
                if ([_invT] call _trialRowExists) then {
                    _expanded pushBackUnique _invT;
                };
            };
        } forEach +_dirtyTids;

        _expanded call GLT_Trials_fnc_syncCourseObjectVisibilityForTrialIds;
    };
    GLT_Trials_courseVisLastActiveTids = +_nowTids;
};

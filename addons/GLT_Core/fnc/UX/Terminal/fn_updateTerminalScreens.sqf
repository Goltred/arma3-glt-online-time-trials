/*
    GLT_Trials_fnc_updateTerminalScreens
    Builds terminal Rsc content for a single player.

    Params: ["_mode"]
    Returns: [titleText, bodyStructuredText, pageIndexZeroBased, totalPages]
*/

params ["_mode"];
if (!hasInterface) exitWith { ["Time Trials Terminal", "<t size='0.85'>Client unavailable.</t>", 0, 1] };

if (isNil "GLT_Trials_activeRunsPublic") exitWith { ["Time Trials Terminal", "<t size='0.85'>Waiting for server data...</t>", 0, 1] };
if (isNil "GLT_Trials_recentRunsPublic") exitWith { ["Time Trials Terminal", "<t size='0.85'>Waiting for server data...</t>", 0, 1] };
if (isNil "GLT_Trials_perTrialRunsPublic") exitWith { ["Time Trials Terminal", "<t size='0.85'>Waiting for leaderboard data...</t>", 0, 1] };

private _modeUpper = toUpper _mode;
private _title = "Time Trials Terminal";
private _body = "";
private _page = missionNamespace getVariable ["GLT_Trials_terminalListPage", 0];
private _totalPages = 1;
if (_page < 0) then { _page = 0; };

switch (_modeUpper) do {
    case "LIVE": {
        _title = "Time Trials - Live Trials";
        private _runs = GLT_Trials_activeRunsPublic;
        if ((count _runs) isEqualTo 0) then {
            _body = "<t size='0.85' color='#cccccc'>No active trials.</t>";
            _page = 0;
            _totalPages = 1;
        } else {
            private _runsPerPage = ["LIVE"] call GLT_Trials_fnc_terminalRowsPerPage;
            _totalPages = ceil ((count _runs) / _runsPerPage);
            if (_totalPages < 1) then { _totalPages = 1; };
            if (_page >= _totalPages) then { _page = _totalPages - 1; };
            private _start = _page * _runsPerPage;
            private _endExclusive = (_start + _runsPerPage) min (count _runs);
            for "_i" from _start to (_endExclusive - 1) do {
                private _run = _runs select _i;
                private _heliCallsign = _run select 2;
                private _pilotName = _run select 3;
                private _grid = _run select 4;
                private _trialName = _run select 5;
                private _segmentDesc = _run select 6;
                private _elapsed = _run select 7;

                _body = _body + format [
                    "<t size='0.85' color='#ffffff'>%1 - %2</t><br/><t size='0.85' color='#9ad9ff'>%3 - %4</t><br/><t size='0.85' color='#cfcfcf'>%5 (%6)</t><br/><br/>",
                    _heliCallsign,
                    _pilotName,
                    _grid,
                    _trialName,
                    _segmentDesc,
                    [_elapsed] call GLT_Trials_fnc_formatElapsedWithMs
                ];
            };
        };
    };

    case "LEADERBOARD": {
        private _ctx = missionNamespace getVariable ["GLT_Trials_terminalLbContext", "RECENT"];
        private _isZeus = missionNamespace getVariable ["GLT_Trials_terminalIsZeus", false];
        if ((!_isZeus) && { _ctx in ["ADMIN", "ADMIN_CONFIRM", "ADMIN_RESULT"] }) then {
            _ctx = "RECENT";
            missionNamespace setVariable ["GLT_Trials_terminalLbContext", _ctx];
        };
        private _trialId = missionNamespace getVariable ["GLT_Trials_terminalLbTrialId", ""];
        private _pickIdx = missionNamespace getVariable ["GLT_Trials_terminalTrialPickIdx", 0];
        private _trialList = [] call GLT_Trials_fnc_terminalBuildTrialList;

        if ((count _trialList) > 0 && { _trialId isEqualTo "" }) then {
            _trialId = (_trialList select 0) select 0;
        };
        private _trialFound = _trialList findIf { (_x select 0) isEqualTo _trialId };
        if ((count _trialList) > 0 && { _trialFound < 0 }) then {
            _trialId = (_trialList select 0) select 0;
            _trialFound = 0;
        };
        missionNamespace setVariable ["GLT_Trials_terminalLbTrialId", _trialId];

        switch (_ctx) do {
            case "TRIAL_PICK": {
                _title = "Time Trials - Select Trial";
                private _rows = _trialList;
                if ((count _rows) isEqualTo 0) then {
                    _body = "<t size='0.85' color='#cccccc'>No trials registered.</t>";
                    _page = 0;
                    _totalPages = 1;
                } else {
                    private _rowsPerPage = ["LEADERBOARD_TRIAL_PICK"] call GLT_Trials_fnc_terminalRowsPerPage;
                    _totalPages = ceil ((count _rows) / _rowsPerPage);
                    if (_totalPages < 1) then { _totalPages = 1; };
                    if (_page >= _totalPages) then { _page = _totalPages - 1; };
                    if (_pickIdx < 0) then { _pickIdx = 0; };
                    if (_pickIdx >= (count _rows)) then { _pickIdx = (count _rows) - 1; };

                    private _start = _page * _rowsPerPage;
                    private _endExclusive = (_start + _rowsPerPage) min (count _rows);
                    if ((_pickIdx < _start) || { _pickIdx >= _endExclusive }) then { _pickIdx = _start; };

                    // Body shares the listbox rect — keep empty so selecting a row never flashes hint text underneath.
                    _body = "";
                    missionNamespace setVariable ["GLT_Trials_terminalTrialPickIdx", _pickIdx];
                };
            };

            case "PER_TRIAL": {
                private _trialName = if (_trialFound >= 0) then { (_trialList select _trialFound) select 1 } else { "Trial" };
                _title = format ["Time Trials - %1", _trialName];

                private _rows = GLT_Trials_perTrialRunsPublic getOrDefault [_trialId, []];
                if ((count _rows) isEqualTo 0) then {
                    _body = "<t size='0.85' color='#cccccc'>No attempts recorded for this trial.</t>";
                    _page = 0;
                    _totalPages = 1;
                } else {
                    private _rowsPerPage = ["LEADERBOARD_PER_TRIAL"] call GLT_Trials_fnc_terminalRowsPerPage;
                    if (_rowsPerPage < 1) then { _rowsPerPage = 1; };
                    private _nRows = count _rows;
                    _totalPages = ceil (_nRows / _rowsPerPage);
                    if (_totalPages < 1) then { _totalPages = 1; };
                    if (_page >= _totalPages) then { _page = _totalPages - 1; };
                    private _start = _page * _rowsPerPage;
                    private _endExclusive = (_start + _rowsPerPage) min _nRows;
                    if (_nRows > 0 && { _endExclusive <= _start }) then {
                        _page = 0;
                        _start = 0;
                        _endExclusive = (_rowsPerPage min _nRows);
                    };
                    for "_i" from _start to (_endExclusive - 1) do {
                        private _entry = _rows select _i;
                        private _pilotName = _entry select 1;
                        private _totalTime = _entry select 2;
                        private _dateStamp = _entry select 3;
                        private _rank = _i + 1;
                        _body = _body + format [
                            "<t size='0.85' color='#ffffff'><t color='#ffd36e'>#%1</t> - %2 - %3 - %4</t><br/>",
                            _rank,
                            _pilotName,
                            _dateStamp,
                            ([_totalTime] call GLT_Trials_fnc_formatElapsedWithMs)
                        ];
                    };
                };
            };

            case "RECENT": {
                _title = "Time Trials - Recent";
                private _rows = GLT_Trials_recentRunsPublic;
                if ((count _rows) isEqualTo 0) then {
                    _body = "<t size='0.85' color='#cccccc'>No completed runs yet.</t>";
                    _page = 0;
                    _totalPages = 1;
                } else {
                    private _rowsSorted = [+_rows, [], { _x select 5 }, "DESCEND"] call BIS_fnc_sortBy;
                    private _rowsPerPage = ["LEADERBOARD_RECENT"] call GLT_Trials_fnc_terminalRowsPerPage;
                    if (_rowsPerPage < 1) then { _rowsPerPage = 1; };
                    private _nSorted = count _rowsSorted;
                    _totalPages = ceil (_nSorted / _rowsPerPage);
                    if (_totalPages < 1) then { _totalPages = 1; };
                    if (_page >= _totalPages) then { _page = _totalPages - 1; };
                    private _start = _page * _rowsPerPage;
                    private _endExclusive = (_start + _rowsPerPage) min _nSorted;
                    if (_nSorted > 0 && { _endExclusive <= _start }) then {
                        _page = 0;
                        _start = 0;
                        _endExclusive = (_rowsPerPage min _nSorted);
                    };
                    for "_i" from _start to (_endExclusive - 1) do {
                        private _entry = _rowsSorted select _i;
                        private _trialName = _entry select 1;
                        private _pilotName = _entry select 3;
                        private _totalTime = _entry select 4;
                        private _dateStamp = _entry select 5;
                        _body = _body + format [
                            "<t size='0.85' color='#ffffff'>%1 - %2 - %3 - %4</t><br/>",
                            _dateStamp,
                            _trialName,
                            _pilotName,
                            ([_totalTime] call GLT_Trials_fnc_formatElapsedWithMs)
                        ];
                    };
                };
            };

            case "ADMIN": {
                _title = "Time Trials - Admin";
                private _entryCount = 0;
                {
                    _entryCount = _entryCount + (count _x);
                } forEach values GLT_Trials_perTrialRunsPublic;
                private _trialRegCount = if (isNil "GLT_Trials_trials") then { 0 } else { count GLT_Trials_trials };
                private _snap = missionNamespace getVariable ["GLT_Trials_terminalServerTickSnapshot", [-1, -1, -1, -1]];
                private _tickLine = "";
                if ((_snap select 0) < 0) then {
                    _tickLine = "<t size='0.85' color='#888888'>Server tick stats: … (waiting)</t><br/>";
                } else {
                    private _tickN = _snap param [0, -1];
                    private _started = _snap param [1, -1];
                    private _gap = _snap param [2, 0];
                    private _execDur = _snap param [3, 0];
                    private _sec3 = { (round (_this * 1000)) / 1000 };
                    if (_tickN <= 0) then {
                        _tickLine = "<t size='0.85' color='#888888'>Server tick stats: no GLT_Trials_fnc_tickServer runs yet (idle loop skips).</t><br/>";
                    } else {
                        private _gapR = _gap call _sec3;
                        private _hzHint = "";
                        if (_gapR > 0.001) then {
                            private _hz = (round ((1 / _gapR) * 10)) / 10;
                            _hzHint = format [" (~%1 Hz)", _hz];
                        };
                        private _startedStr = if (_started < 0) then {
                            "—"
                        } else {
                            format ["%1", _started call _sec3]
                        };
                        _tickLine = format [
                            "<t size='0.85' color='#9ad9ff'>Tick calls: %1<br/>First tick started at diag_tickTime: %2 s<br/>Last spacing between starts: %3 s%4<br/>Last tick execution time: %5 s</t><br/>",
                            _tickN,
                            _startedStr,
                            format ["%1", _gapR],
                            _hzHint,
                            format ["%1", _execDur call _sec3]
                        ];
                    };
                };
                _body = format [
                    "<t size='0.85' color='#ffd36e'>Stored leaderboard entries: %1</t><br/><t size='0.85' color='#cfefff'>Registered trials: %2</t><br/>%3",
                    _entryCount,
                    _trialRegCount,
                    _tickLine
                ];
                _page = 0;
                _totalPages = 1;
            };

            case "ADMIN_CONFIRM": {
                _title = "Time Trials - Admin";
                _body = "<t size='0.85' color='#ffb0a0'>This will clear ALL stored trials data. Are you sure?</t>";
                _page = 0;
                _totalPages = 1;
            };

            case "ADMIN_RESULT": {
                _title = "Time Trials - Admin";
                _body = "<t size='0.85' color='#9cff9c'>Data cleared!</t>";
                _page = 0;
                _totalPages = 1;
            };

            default {
                missionNamespace setVariable ["GLT_Trials_terminalLbContext", "RECENT"];
                _title = "Time Trials - Recent";
                _body = "<t size='0.85' color='#cccccc'>No completed runs yet.</t>";
                _page = 0;
                _totalPages = 1;
            };
        };
    };

    default {
        _body = "<t size='0.85' color='#ff8888'>Unknown terminal mode.</t>";
        _page = 0;
        _totalPages = 1;
    };
};

missionNamespace setVariable ["GLT_Trials_terminalListPage", _page];
[_title, _body, _page, _totalPages]


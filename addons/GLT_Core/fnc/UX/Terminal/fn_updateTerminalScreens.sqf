/*
    GLT_Trials_fnc_updateTerminalScreens
    Builds terminal Rsc content for a single player.

    Params: ["_mode"]
    Returns: [titleText, bodyStructuredText, pageIndexZeroBased, totalPages]
*/

params ["_mode"];
if (!hasInterface) exitWith { ["Time Trials Terminal", "<t size='0.9'>Client unavailable.</t>", 0, 1] };

if (isNil "GLT_Trials_activeRunsPublic") exitWith { ["Time Trials Terminal", "<t size='0.9'>Waiting for server data...</t>", 0, 1] };
if (isNil "GLT_Trials_recentRunsPublic") exitWith { ["Time Trials Terminal", "<t size='0.9'>Waiting for server data...</t>", 0, 1] };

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
            _body = "<t size='0.9' color='#cccccc'>No active trials.</t>";
            _page = 0;
            _totalPages = 1;
        } else {
            private _runsPerPage = 5;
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
                    "<t size='0.88' color='#ffffff'>%1 - %2</t><br/><t size='0.8' color='#9ad9ff'>%3 - %4</t><br/><t size='0.8' color='#cfcfcf'>%5 (%6)</t><br/><br/>",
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
        _title = "Time Trials - Leaderboard";
        private _rows = GLT_Trials_recentRunsPublic;
        if ((count _rows) isEqualTo 0) then {
            _body = "<t size='0.9' color='#cccccc'>No completed runs yet.</t>";
            _page = 0;
            _totalPages = 1;
        } else {
            private _rowsPerPage = 12;
            _totalPages = ceil ((count _rows) / _rowsPerPage);
            if (_totalPages < 1) then { _totalPages = 1; };
            if (_page >= _totalPages) then { _page = _totalPages - 1; };
            private _start = _page * _rowsPerPage;
            private _endExclusive = (_start + _rowsPerPage) min (count _rows);
            for "_i" from _start to (_endExclusive - 1) do {
                private _entry = _rows select _i;
                private _trialName = _entry select 0;
                private _pilotName = _entry select 1;
                private _totalTime = _entry select 2;
                private _dateStamp = _entry select 3;
                private _rank = _i + 1;

                // One line: Rank - Trial - Pilot - Date - Run time
                _body = _body + format [
                    "<t size='0.85' color='#ffffff'><t color='#ffd36e'>#%1</t> - %2 - %3 - %4 - %5</t><br/>",
                    _rank,
                    _trialName,
                    _pilotName,
                    _dateStamp,
                    ([_totalTime] call GLT_Trials_fnc_formatElapsedWithMs)
                ];
            };
        };
    };

    default {
        _body = "<t size='0.9' color='#ff8888'>Unknown terminal mode.</t>";
        _page = 0;
        _totalPages = 1;
    };
};

missionNamespace setVariable ["GLT_Trials_terminalListPage", _page];
[_title, _body, _page, _totalPages]


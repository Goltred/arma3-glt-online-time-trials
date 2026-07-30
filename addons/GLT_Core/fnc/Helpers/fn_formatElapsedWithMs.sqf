/*
    GLT_Trials_fnc_formatElapsedWithMs
    Human-readable elapsed time with milliseconds (H:MM:SS.mmm).
    Params: [_seconds]
*/

params ["_sec"];

if (isNil "_sec") exitWith { "0:00:00.000" };
if (!(_sec isEqualType 0)) then { _sec = parseNumber (str _sec); };
if (!finite _sec) exitWith { "0:00:00.000" };
if (_sec < 0) then { _sec = 0 };

private _whole = floor _sec;
private _frac = _sec - _whole;
if (_frac < 0) then { _frac = 0 };

private _ms = round (_frac * 1000);
if (_ms >= 1000) then {
    _ms = 0;
    _whole = _whole + 1;
};
if (_ms < 0) then { _ms = 0 };

private _msStr = str _ms;
while { (count _msStr) < 3 } do { _msStr = "0" + _msStr };

format ["%1.%2", [_whole] call BIS_fnc_secondsToString, _msStr]

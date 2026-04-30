/*
    GLT_Trials_fnc_terminalApplyModeVisuals
    Terminal (88100): tab emphasis on hint labels.
    Params: [_display, _mode]
        _display: display from findDisplay 88100
        _mode: optional "LIVE" / "LEADERBOARD" (default: missionNamespace GLT_Trials_terminalMode)
*/

params [
    ["_disp", displayNull],
    ["_mode", ""]
];

if (isNull _disp) exitWith {};

private _modeU = toUpper (if (_mode isEqualTo "") then {
    missionNamespace getVariable ["GLT_Trials_terminalMode", "LEADERBOARD"]
} else {
    _mode
});

private _colActive = [0.2, 0.9, 1, 1];
private _colDim = [1, 1, 1, 0.55];
private _colAccent = [0.35, 0.95, 0.98, 1];

private _cActiveHint = _disp displayCtrl 1700;
private _cBoardHint = _disp displayCtrl 1701;
private _cPickHint = _disp displayCtrl 1704;
private _cPrevHint = _disp displayCtrl 1702;
private _cNextHint = _disp displayCtrl 1703;
private _ctx = missionNamespace getVariable ["GLT_Trials_terminalLbContext", "RECENT"];

if (!isNull _cActiveHint) then {
    if (_modeU isEqualTo "LIVE") then {
        // 1700–1704 = RscPicture label textures; tint only — do not ctrlSetText or texture path breaks.
        _cActiveHint ctrlSetTextColor _colActive;
        if (!isNull _cBoardHint) then {
            _cBoardHint ctrlSetTextColor _colDim;
        };
        if (!isNull _cPickHint) then {
            _cPickHint ctrlSetTextColor _colDim;
        };
    } else {
        _cActiveHint ctrlSetTextColor _colDim;
        switch (_ctx) do {
            case "RECENT": {
                if (!isNull _cBoardHint) then { _cBoardHint ctrlSetTextColor _colActive; };
                if (!isNull _cPickHint) then { _cPickHint ctrlSetTextColor _colDim; };
            };
            default {
                if (!isNull _cBoardHint) then { _cBoardHint ctrlSetTextColor _colDim; };
                if (!isNull _cPickHint) then { _cPickHint ctrlSetTextColor _colActive; };
            };
        };
    };
};

if (!isNull _cPrevHint) then { _cPrevHint ctrlSetTextColor _colAccent; };
if (!isNull _cNextHint) then { _cNextHint ctrlSetTextColor _colAccent; };

// Re-apply angle after dynamic text changes so labels stay diagonal.
[_disp] call GLT_Trials_fnc_terminalCommitHintAngles;

true

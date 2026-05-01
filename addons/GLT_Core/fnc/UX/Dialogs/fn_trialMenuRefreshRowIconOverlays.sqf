/*
    GLT_Trials_fnc_trialMenuRefreshRowIconOverlays
    Client: remove prior overlay pictures, then place mandatory/optional destroy icons at the right end of each visible list row.
    Params: [_display, _list]
*/

params [["_disp", displayNull], ["_list", controlNull]];
if (!hasInterface) exitWith {};
if (isNull _disp || { isNull _list }) exitWith {};

disableSerialization;

{
    if (!isNull _x) then { ctrlDelete _x };
} forEach (missionNamespace getVariable ["GLT_Trials_trialMenuRowPicControls", []]);
missionNamespace setVariable ["GLT_Trials_trialMenuRowPicControls", []];
missionNamespace setVariable ["GLT_Trials_trialMenuNextPicIdc", 17100];

private _n = lbSize _list;
if (_n <= 0) exitWith {};

private _lp = ctrlPosition _list;
private _rowH = missionNamespace getVariable ["GLT_Trials_trialMenuLbRowH", 24 * pixelH];
private _margin = 4 * pixelW;
private _gap = 2 * pixelW;
private _iw = 18 * pixelW;
private _ih = 18 * pixelH;
private _vyOff = 3 * pixelH;
private _texExplosion = "\z\GLT\addons\GLT_Core\ui\icon_explosion.paa";
private _texSkull = "\z\GLT\addons\GLT_Core\ui\icon_skull.paa";
private _rightEdge = (_lp select 0) + (_lp select 2);
private _created = [];

for "_lbIdx" from 0 to (_n - 1) do {
    private _tid = _list lbData _lbIdx;
    if (_tid isEqualTo "") then { continue };
    private _pub = [_tid] call GLT_Trials_fnc_findPublicTrialRowById;
    private _mand = if ((count _pub) > 11) then { _pub select 11 } else { 0 };
    private _opt = if ((count _pub) > 12) then { _pub select 12 } else { 0 };
    if (_mand <= 0 && {_opt <= 0}) then { continue };

    private _y = (_lp select 1) + _lbIdx * _rowH + _vyOff;
    private _xSkull = _rightEdge - _margin - _iw;
    private _xExpl = _xSkull - _gap - _iw;

    if (_mand > 0 && {_opt > 0}) then {
        private _idcE = missionNamespace getVariable "GLT_Trials_trialMenuNextPicIdc";
        missionNamespace setVariable ["GLT_Trials_trialMenuNextPicIdc", _idcE + 1];
        private _cE = _disp ctrlCreate ["RscPicture", _idcE];
        _cE ctrlSetPosition [_xExpl, _y, _iw, _ih];
        _cE ctrlSetText _texExplosion;
        _cE ctrlSetTooltip "Weapons Required";
        _cE ctrlCommit 0;
        _created pushBack _cE;

        private _idcS = missionNamespace getVariable "GLT_Trials_trialMenuNextPicIdc";
        missionNamespace setVariable ["GLT_Trials_trialMenuNextPicIdc", _idcS + 1];
        private _cS = _disp ctrlCreate ["RscPicture", _idcS];
        _cS ctrlSetPosition [_xSkull, _y, _iw, _ih];
        _cS ctrlSetText _texSkull;
        _cS ctrlSetTooltip "Enemy Spotted!";
        _cS ctrlCommit 0;
        _created pushBack _cS;
    } else {
        if (_mand > 0) then {
            private _idc = missionNamespace getVariable "GLT_Trials_trialMenuNextPicIdc";
            missionNamespace setVariable ["GLT_Trials_trialMenuNextPicIdc", _idc + 1];
            private _c = _disp ctrlCreate ["RscPicture", _idc];
            _c ctrlSetPosition [_xSkull, _y, _iw, _ih];
            _c ctrlSetText _texExplosion;
            _c ctrlSetTooltip "Weapons Required";
            _c ctrlCommit 0;
            _created pushBack _c;
        } else {
            private _idc2 = missionNamespace getVariable "GLT_Trials_trialMenuNextPicIdc";
            missionNamespace setVariable ["GLT_Trials_trialMenuNextPicIdc", _idc2 + 1];
            private _c2 = _disp ctrlCreate ["RscPicture", _idc2];
            _c2 ctrlSetPosition [_xSkull, _y, _iw, _ih];
            _c2 ctrlSetText _texSkull;
            _c2 ctrlSetTooltip "Enemy Spotted!";
            _c2 ctrlCommit 0;
            _created pushBack _c2;
        };
    };
};

missionNamespace setVariable ["GLT_Trials_trialMenuRowPicControls", _created];

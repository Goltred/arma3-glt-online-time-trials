/*
    GLT_Trials_fnc_trialMenuStyleListRow
    Client: clear listbox row pictures (icons are overlay controls), apply row colors and row tooltip (display 88000).
    Params: [_list, _lbIdx, _trialId, _trialName]
*/

params [["_list", controlNull], ["_lbIdx", -1], ["_trialId", "", [""]], ["_trialName", "", [""]]];
if (isNull _list) exitWith {};
if (_lbIdx < 0) exitWith {};

private _pub = [_trialId] call GLT_Trials_fnc_findPublicTrialRowById;
private _mand = if ((count _pub) > 11) then { _pub select 11 } else { 0 };
private _opt = if ((count _pub) > 12) then { _pub select 12 } else { 0 };
_mand = if (_mand > 0) then { 1 } else { 0 };
_opt = if (_opt > 0) then { 1 } else { 0 };

_list lbSetPicture [_lbIdx, ""];
_list lbSetPictureRight [_lbIdx, ""];

// Match terminal trial picker (88100): white row text; selection still reads on green row tint from config.
private _colNormal = [1, 1, 1, 1];
private _colSel = [1, 1, 1, 1];

_list lbSetColor [_lbIdx, _colNormal];
_list lbSetSelectColor [_lbIdx, _colSel];

private _tipLines = [];
if (_mand > 0) then { _tipLines pushBack "Weapons Required"; };
if (_opt > 0) then { _tipLines pushBack "Enemy Spotted!"; };
private _tipBody = "";
{
    if !(_tipBody isEqualTo "") then { _tipBody = _tipBody + toString [10]; };
    _tipBody = _tipBody + _x;
} forEach _tipLines;
private _tip = if (_tipBody isEqualTo "") then {
    _trialName
} else {
    _tipBody + toString [10, 10] + _trialName
};
_list lbSetTooltip [_lbIdx, _tip];

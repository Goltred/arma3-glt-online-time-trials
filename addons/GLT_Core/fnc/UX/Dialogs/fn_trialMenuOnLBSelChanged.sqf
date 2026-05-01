/*
    GLT_Trials_fnc_trialMenuOnLBSelChanged
    Client: RscListbox onLBSelChanged for trial selector (88000). Handles deselect-on-repeat and hint label.
    Params: from engine — [control|idc, lbIndex]
*/

params [["_p0", controlNull], ["_lbIdx", -1]];
private _list = _p0;
if (typename _p0 isEqualTo "SCALAR") then {
    private _d = findDisplay 88000;
    if (!isNull _d) then { _list = _d displayCtrl _p0; };
};
if (isNull _list) exitWith {};
private _disp = ctrlParent _list;
if (isNull _disp) exitWith {};
private _lbl = _disp displayCtrl 1012;

private _suppress = missionNamespace getVariable ["GLT_Trials_trialMenuSelToggleLock", false];
private _last = missionNamespace getVariable ["GLT_Trials_trialMenuLastSelIdx", -1];

if (!_suppress && { _lbIdx >= 0 } && { _lbIdx isEqualTo _last }) then {
    missionNamespace setVariable ["GLT_Trials_trialMenuSelToggleLock", true];
    _list lbSetCurSel -1;
    missionNamespace setVariable ["GLT_Trials_trialMenuSelToggleLock", false];
    missionNamespace setVariable ["GLT_Trials_trialMenuLastSelIdx", -1];
    _lbl ctrlSetText "Select a trial";
    _lbl ctrlSetTextColor [1, 0.9, 0.25, 1];
} else {
    missionNamespace setVariable ["GLT_Trials_trialMenuLastSelIdx", _lbIdx];
    if (_lbIdx >= 0) then {
        _lbl ctrlSetText "Start Trial?";
        _lbl ctrlSetTextColor [0.35, 0.95, 0.98, 1];
    } else {
        _lbl ctrlSetText "Select a trial";
        _lbl ctrlSetTextColor [1, 0.9, 0.25, 1];
    };
};

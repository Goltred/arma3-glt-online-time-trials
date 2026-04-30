/*
    GLT_Trials_fnc_removeTrialRunGetOutEh
    Server: remove GetOut monitor installed by GLT_Trials_fnc_installTrialRunGetOutEh.
    Params: [_run]
*/

params ["_run"];
if (!isServer) exitWith {};
if (isNil "_run") exitWith {};

private _ehIx = _run getOrDefault ["trialVehGetOutEh", -1];
private _h = _run get "heli";
if (_ehIx >= 0 && {!isNull _h}) then {
    _h removeEventHandler ["GetOut", _ehIx];
};
_run set ["trialVehGetOutEh", -1];

true

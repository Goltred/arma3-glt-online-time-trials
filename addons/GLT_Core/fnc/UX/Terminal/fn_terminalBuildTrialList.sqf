/*
    GLT_Trials_fnc_terminalBuildTrialList
    Client helper: returns unique trial rows sorted by name.
    Return shape: [[trialId, trialName], ...]
*/

if (!hasInterface) exitWith {[]};
if (isNil "GLT_Trials_trials") exitWith {[]};

private _seen = createHashMap;
private _out = [];
{
    private _trialId = _x param [0, ""];
    private _trialName = _x param [1, ""];
    if (_trialId isEqualTo "") then { continue; };
    if (_seen getOrDefault [_trialId, false]) then { continue; };
    _seen set [_trialId, true];
    _out pushBack [_trialId, _trialName];
} forEach GLT_Trials_trials;

[_out, [], { toLower (_x select 1) }, "ASCEND"] call BIS_fnc_sortBy

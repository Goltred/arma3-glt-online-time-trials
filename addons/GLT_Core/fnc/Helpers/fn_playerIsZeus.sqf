/*
    GLT_Trials_fnc_playerIsZeus
    Client helper: true when the given unit is assigned to any curator module.
    Params: [_unit] (optional, defaults to player)
*/

params [["_unit", objNull]];
if (isNull _unit) then { _unit = player; };
if (isNull _unit) exitWith { false };

private _isZeus = false;
{
    if (!isNull _x && { (getAssignedCuratorUnit _x) isEqualTo _unit }) exitWith {
        _isZeus = true;
    };
} forEach allCurators;

_isZeus

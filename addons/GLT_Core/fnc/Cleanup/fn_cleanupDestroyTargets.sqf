/*
    GLT_Trials_fnc_cleanupDestroyTargets
    Server: remove spawned destroy targets for a run.
    Params: [_run]

    Dismounted AI from destroy-target vehicles stay in their crew group; deleteVehicleCrew only clears seats.
    fn_spawnDestroyTarget stores GLT_Trials_destroyTargetCrewGrp on the vehicle — delete every unit in that group,
    then the group, then the hull.
*/

params ["_run"];
if (!isServer) exitWith {};
if (isNil "_run") exitWith {};

private _cleanupDestroyVeh = {
    params ["_veh"];
    if (isNull _veh) exitWith {};
    private _crewGrp = _veh getVariable ["GLT_Trials_destroyTargetCrewGrp", grpNull];
    if (!isNull _crewGrp) then {
        { if (!isNull _x) then { deleteVehicle _x } } forEach (+(units _crewGrp));
        deleteGroup _crewGrp;
    };
    deleteVehicleCrew _veh;
    deleteVehicle _veh;
};

private _mandatory = _run getOrDefault ["destroyMandatoryObjs", []];
{ [_x] call _cleanupDestroyVeh } forEach _mandatory;
_run set ["destroyMandatoryObjs", []];

private _optional = _run getOrDefault ["destroyOptionalObjs", []];
{ [_x] call _cleanupDestroyVeh } forEach _optional;
_run set ["destroyOptionalObjs", []];

_run set ["destroyCurrentObj", objNull];

private _mandatoryInf = _run getOrDefault ["destroyInfMandatoryGrps", []];
{
    if (!isNull _x) then {
        {
            if (!isNull _x) then { deleteVehicle _x };
        } forEach units _x;
        deleteGroup _x;
    };
} forEach _mandatoryInf;
_run set ["destroyInfMandatoryGrps", []];

private _optionalInf = _run getOrDefault ["destroyInfOptionalGrps", []];
{
    if (!isNull _x) then {
        {
            if (!isNull _x) then { deleteVehicle _x };
        } forEach units _x;
        deleteGroup _x;
    };
} forEach _optionalInf;
_run set ["destroyInfOptionalGrps", []];

_run set ["destroyCurrentGroup", grpNull];

true

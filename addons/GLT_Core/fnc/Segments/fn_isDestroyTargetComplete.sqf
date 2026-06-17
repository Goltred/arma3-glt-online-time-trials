/*
    GLT_Trials_fnc_isDestroyTargetComplete
    Params: [_veh]
    Returns: true when the destroy objective is cleared.

    Unmanned targets (no crew requested or crew spawn failed): hull disabled or wrecked (!alive || !canMove).

    Manned targets (Eden spawn driver/gunner and at least one AI spawned): do not complete on immobilise alone —
    an alive gunner/driver/commander/turret occupant still in the vehicle keeps the segment open until the hull is
    dead, everyone has dismounted, or no living crew remain in the vehicle (turret no longer a threat).
*/

params ["_veh"];

if (isNull _veh) exitWith { true };
if (!(alive _veh)) exitWith { true };

private _wantCrew = _veh getVariable ["GLT_Trials_destroyTargetWantCrew", false];
private _spawnedCrew = _veh getVariable ["GLT_Trials_destroyTargetSpawnedCrewCount", 0];
private _strictCrewClear = _wantCrew && {_spawnedCrew > 0};

if (!_strictCrewClear) exitWith {
    !(canMove _veh)
};

private _aliveMounted = { alive _x && { vehicle _x == _veh } } count crew _veh;
if (_aliveMounted < 1) exitWith { true };

false

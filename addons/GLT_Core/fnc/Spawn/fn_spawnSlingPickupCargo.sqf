/*
    GLT_Trials_fnc_spawnSlingPickupCargo
    Server: create one trial sling cargo for a pickup segment row.
    Params: [_run, _seg] — _seg = ["SLING_PICKUP", edenSegIdx, posASL, cargoClass]

    Call only from GLT_Trials_fnc_runSlingCargoOnSegmentEnter (once per route segment).
    Tracks slingCargoLegIdx (Eden segment index) so duplicate calls for the same leg are no-ops.
    Placement: Eden helper ASL + surface normal.
*/

params ["_run", "_seg"];

if (!isServer) exitWith { false };

_legIdx = [_seg select 1, 0] call GLT_Trials_fnc_numberFromEden;
_readyLeg = [_run getOrDefault ["slingCargoLegIdx", -1], -1] call GLT_Trials_fnc_numberFromEden;
_priorCargo = _run getOrDefault ["slingCargoObj", objNull];
if (isNil "_priorCargo") then { _priorCargo = objNull };

if (_readyLeg == _legIdx && !isNull _priorCargo && alive _priorCargo) exitWith { true };

if (!isNull _priorCargo) then {
    deleteVehicle _priorCargo;
    _run set ["slingCargoObj", nil];
};

_helperASL = +(_seg select 2);
_cargoClass = _seg select 3;
if ((count _helperASL) < 3) exitWith { false };
if !(_cargoClass isEqualType "") then { _cargoClass = str _cargoClass };
if (_cargoClass isEqualTo "") then { _cargoClass = "Land_FoodSacks_01_cargo_white_idap_F" };

_cargo = createVehicle [_cargoClass, [0, 0, 0], [], 0, "CAN_COLLIDE"];
if (isNull _cargo) exitWith { false };

_cargo setPosASL _helperASL;
_cargo setVectorUp (surfaceNormal getPosASL _cargo);
_cargo enableSimulationGlobal true;

_run set ["slingCargoLegIdx", _legIdx];
_run set ["slingCargoObj", _cargo];

true

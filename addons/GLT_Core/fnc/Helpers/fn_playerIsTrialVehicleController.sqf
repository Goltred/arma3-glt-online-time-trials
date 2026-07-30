/*
    GLT_Trials_fnc_playerIsTrialVehicleController
    Params: [_unit, _veh]
    Returns true if _unit may act as the trial vehicle operator for this mod (Ctrl+Shift+O menu,
    start/cancel run, server run tick): they are the driver, or the driver seat is empty
    and they are in _veh and can move into the driver seat (e.g. helicopter copilot).
*/

params ["_unit", "_veh"];

if (isNull _unit || { isNull _veh }) exitWith { false };
if (!alive _unit) exitWith { false };
if (vehicle _unit != _veh) exitWith { false };

if (driver _veh == _unit) exitWith { true };
if (!isNull (driver _veh)) exitWith { false };

// Free driver slot (vanilla); there is no canMoveInDriver SQF command — bogus name caused "Missing ;" parse errors.
(_veh emptyPositions "Driver") > 0

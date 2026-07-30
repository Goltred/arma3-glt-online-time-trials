/*
    GLT_Trials_fnc_vehicleMotionUiKind
    Params: [_vehicle]
    Returns: "AIR" | "GROUND" | "SHIP"
*/

params [["_vehicle", objNull, [objNull]]];

if (isNull _vehicle) exitWith { "AIR" };

private _isHeli = _vehicle isKindOf "Helicopter";
if (!_isHeli && { _vehicle isKindOf "Air" }) then {
    private _sim = toLower getText (configFile >> "CfgVehicles" >> typeOf _vehicle >> "simulation");
    _isHeli = ((_sim find "helicopter") >= 0) || { _sim isEqualTo "helicopterrtd" };
};

if (_isHeli || { _vehicle isKindOf "Plane" } || { _vehicle isKindOf "Air" }) exitWith { "AIR" };
if (_vehicle isKindOf "Ship") exitWith { "SHIP" };
if (_vehicle isKindOf "LandVehicle") exitWith { "GROUND" };

"AIR"

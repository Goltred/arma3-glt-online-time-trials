/*
    GLT_Trials_fnc_runSlingCargoOnSegmentEnter
    Server: run once when the active run enters a new route segmentIndex (0..n-1).
    Spawns sling cargo when the segment row requires a pickup box.

    Params: [_run, _segments, _segmentIndex]
*/

params ["_run", "_segments", "_segmentIndex"];

if (!isServer) exitWith {};
if (_segmentIndex < 0) exitWith {};
if (_segmentIndex >= (count _segments)) exitWith {};

_entered = _run getOrDefault ["slingCargoSegEntered", -1];
if (_segmentIndex isEqualTo _entered) exitWith {};

_run set ["slingCargoSegEntered", _segmentIndex];

_seg = _segments select _segmentIndex;
_type = _seg select 0;

switch (_type) do {
    case "SLING_PICKUP": {
        _delShape = [_seg] call GLT_Trials_fnc_segmentSlingDeliverShapeFromInvPickupRow;
        if ((count _delShape) isEqualTo 0) then {
            [_run, _seg] call GLT_Trials_fnc_spawnSlingPickupCargo;
        };
    };

    case "SLING_DELIVER_CIRCLE";
    case "SLING_DELIVER_RECT": {
        _pickSeg = [_seg] call GLT_Trials_fnc_segmentSlingPickupSegFromInvDeliverRow;
        if ((count _pickSeg) > 0) then {
            [_run, _pickSeg] call GLT_Trials_fnc_spawnSlingPickupCargo;
        };
    };
};

true

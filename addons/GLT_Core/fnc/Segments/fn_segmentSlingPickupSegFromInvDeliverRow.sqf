/*
    GLT_Trials_fnc_segmentSlingPickupSegFromInvDeliverRow
    Params: [_segRow] — SLING_DELIVER_* row optionally extended with INV_PICKUP + cargo class (reversed-route sling swap).
    Returns: [] if not pickup-logic; else ["SLING_PICKUP", segIdx, posASL, cargoClass] for spawnSlingPickupCargo / hook check.
*/

params [["_segRow", [], [[]]]];
private _t = _segRow select 0;

if (_t isEqualTo "SLING_DELIVER_CIRCLE") exitWith {
    if ((count _segRow) > 5 && { (_segRow select 4) isEqualTo "INV_PICKUP" }) then {
        ["SLING_PICKUP", _segRow select 1, _segRow select 2, _segRow select 5]
    } else {
        []
    };
};

if (_t isEqualTo "SLING_DELIVER_RECT") exitWith {
    if ((count _segRow) > 10 && { (_segRow select 9) isEqualTo "INV_PICKUP" }) then {
        ["SLING_PICKUP", _segRow select 1, _segRow select 2, _segRow select 10]
    } else {
        []
    };
};

[]

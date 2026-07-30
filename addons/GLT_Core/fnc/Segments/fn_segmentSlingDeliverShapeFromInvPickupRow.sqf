/*
    GLT_Trials_fnc_segmentSlingDeliverShapeFromInvPickupRow
    Params: [_segRow] — SLING_PICKUP row optionally extended with INV_DELIVER tail (reversed-route sling swap).
    Returns: [] if not deliver-logic; else minimal row for pointInSlingDeliveryZone / sling deliver HUD:
      ["SLING_DELIVER_CIRCLE", segIdx, centerASL, radius] or full SLING_DELIVER_RECT row (indices match register).
*/

params [["_segRow", [], [[]]]];
if ((count _segRow) < 7) exitWith { [] };
if ((_segRow select 0) isNotEqualTo "SLING_PICKUP") exitWith { [] };
if ((_segRow select 4) isNotEqualTo "INV_DELIVER") exitWith { [] };

private _idx = _segRow select 1;
private _c = _segRow select 2;

if ((count _segRow) > 6 && { (_segRow select 5) isEqualTo "CIRCLE" }) exitWith {
    ["SLING_DELIVER_CIRCLE", _idx, _c, _segRow select 6]
};

if ((count _segRow) > 11 && { (_segRow select 5) isEqualTo "RECT" }) exitWith {
    [
        "SLING_DELIVER_RECT",
        _idx,
        _c,
        _segRow select 6,
        _segRow select 7,
        _segRow select 8,
        _segRow select 9,
        _segRow select 10,
        _segRow select 11
    ]
};

[]

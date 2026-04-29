/*
    GLT_Trials_fnc_segmentWaypointLabel
    Map marker text only (HUD uses longer strings from fn_tickServer).

    Params: [_kind, _order, _posWorld]
      _kind: "START" | "END" | segment type (e.g. "CROSS_GATE")
      _order: 0-based map-route / segment index (same as server segmentIndex); ignored for START / END.
      _posWorld: optional world pos (ASL) for altitude display.
      Display numbers are 1-based to match fn_tickServer HUD strings (_segIdx + 1).
*/

params ["_kind", "_order", ["_posWorld", []]];

private _n = _order + 1;
private _altTag = "";
if ((_kind in ["CROSS_GATE", "HOVER_POINT"]) && { (_posWorld isEqualType []) && { (count _posWorld) >= 3 } }) then {
    private _altAgL = round (((ASLToAGL _posWorld) select 2) max 0);
    _altTag = format [" (%1m AGL)", _altAgL];
};

switch (_kind) do {
    case "START": { "Start" };
    case "END": { "End" };
    case "CROSS_GATE": { format ["%1%2", _n, _altTag] };
    case "HOVER_POINT": { format ["Hover at %1%2", _n, _altTag] };
    case "LAND_POINT": { format ["Land %1", _n] };
    case "SLING_PICKUP": { format ["Sling pickup %1", _n] };
    case "SLING_DELIVER_CIRCLE";
    case "SLING_DELIVER_RECT": { format ["Sling deliver %1", _n] };
    case "DESTROY_TARGET": { format ["Destroy %1", _n] };
    case "DESTROY_INFANTRY": { format ["Destroy infantry %1", _n] };
    default { format ["WP %1", _n] };
};

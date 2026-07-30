/*
    GLT_Trials_fnc_destroyObjectiveSmokePosASL
    Server: ASL for destroy-segment HUD smoke — lateral offset from anchor, height = terrain + 0.5m at that XY.
    Avoids spawning the shell at the vehicle’s hull ASL (often underground / clipping) so the plume stays visible.

    Params: [_anchor]
      _anchor — Object (vehicle / unit) or 2–3 vector from segment config when no spawned object yet.
    Returns: [x, y, z] ASL or [] if unusable.
*/

params ["_anchor"];

private _lateralM = 2.5;
private _aglM = 0.5;

private _xy = [];

if (_anchor isEqualType []) then {
    if ((count _anchor) < 2) exitWith { [] };
    private _x = _anchor select 0;
    private _y = _anchor select 1;
    // Slight east shift so fallback isn’t exactly on the editor marker / hull origin.
    _xy = [_x + 1.25, _y];
} else {
    if (isNull _anchor) exitWith { [] };
    private _asl = getPosASL _anchor;
    private _f = vectorDir _anchor;
    private _horiz = _f vectorCrossProduct [0, 0, 1];
    if ((vectorMagnitude _horiz) < 0.0001) then {
        _horiz = [1, 0, 0];
    } else {
        _horiz = vectorNormalized _horiz;
    };
    _xy = _asl vectorAdd (_horiz vectorMultiply _lateralM);
};

private _z = getTerrainHeightASL [_xy select 0, _xy select 1];
[_xy select 0, _xy select 1, _z + _aglM]

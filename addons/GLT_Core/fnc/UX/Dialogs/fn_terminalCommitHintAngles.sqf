/*
    GLT_Trials_fnc_terminalCommitHintAngles
    Terminal hint labels (1700–1705): rotate ~45°. All are strip pictures and use center pivotY.
    Safe to call repeatedly (e.g. after label text updates) to keep rotation persistent.

    Params: [_display]
*/

params [["_disp", displayNull]];
if (isNull _disp) exitWith {};

// Clockwise degrees per BIKI ctrlSetAngle; -45 tilts CCW so labels read up-left from the button column.
private _angleDeg = -45;
private _pivotX = 0.5;

{
    private _c = _disp displayCtrl _x;
    if (!isNull _c) then {
        _c ctrlSetAngle [_angleDeg, _pivotX, 0.5, true];
    };
} forEach [1700, 1701, 1702, 1703, 1704, 1705];

true

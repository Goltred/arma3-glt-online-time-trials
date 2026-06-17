/*
    GLT_Trials_fnc_segmentSlingLogicalHudType
    Params: [_segRow] — segment array from trial config (possibly extended for reversed-route sling swap).
    Returns: "" if not a sling segment; otherwise HUD / client contract type after inverted-route role swap:
      SLING_PICKUP | SLING_DELIVER_CIRCLE | SLING_DELIVER_RECT
*/

params [["_segRow", [], [[]]]];
if ((count _segRow) < 2) exitWith { "" };

private _t = _segRow select 0;
if (_t isEqualTo "SLING_PICKUP") exitWith {
    private _out = "SLING_PICKUP";
    if ((count _segRow) > 5 && { (_segRow select 4) isEqualTo "INV_DELIVER" }) then {
        if ((count _segRow) > 6 && { (_segRow select 5) isEqualTo "CIRCLE" }) then {
            _out = "SLING_DELIVER_CIRCLE";
        } else {
            if ((count _segRow) > 11 && { (_segRow select 5) isEqualTo "RECT" }) then {
                _out = "SLING_DELIVER_RECT";
            };
        };
    };
    _out
};

if (_t isEqualTo "SLING_DELIVER_CIRCLE") exitWith {
    private _out = _t;
    if ((count _segRow) > 5 && { (_segRow select 4) isEqualTo "INV_PICKUP" }) then {
        _out = "SLING_PICKUP";
    };
    _out
};

if (_t isEqualTo "SLING_DELIVER_RECT") exitWith {
    private _out = _t;
    if ((count _segRow) > 9 && { (_segRow select 9) isEqualTo "INV_PICKUP" }) then {
        _out = "SLING_PICKUP";
    };
    _out
};

""

/*
    GLT_Trials_fnc_applyInvertedSlingSegmentSwap
    Reversed-route trials reverse segment order; sling pickup must precede drop in play order, so swap roles:
      forward pickup zone ↔ forward drop zone (geometry + cargo preserved on the correct Eden objects).

    Params: [_segmentsForward, _segmentsReversedInv]
      _segmentsForward — sorted segment rows for the base trial (before reverse).
      _segmentsReversedInv — same rows as used for the _glt_inv trial after reverse; mutated in place.

    Pairs each SLING_PICKUP immediately followed by SLING_DELIVER_CIRCLE or SLING_DELIVER_RECT in forward order.
*/

params [["_segmentsForward", [], [[]]], ["_segmentsReversedInv", [], [[]]]];

private _n = count _segmentsForward;
if (_n < 2) exitWith {};

private _i = 0;
while { _i < (_n - 1) } do {
    private _a = _segmentsForward select _i;
    private _b = _segmentsForward select (_i + 1);
    private _ta = _a select 0;
    private _tb = _b select 0;
    if (
        _ta isEqualTo "SLING_PICKUP"
        && { _tb isEqualTo "SLING_DELIVER_CIRCLE" || { _tb isEqualTo "SLING_DELIVER_RECT" } }
    ) then {
        private _pIdx = _a select 1;
        private _dIdx = _b select 1;
        private _pi = _segmentsReversedInv findIf {
            ((_x select 1) isEqualTo _pIdx) && { (_x select 0) isEqualTo "SLING_PICKUP" }
        };
        private _di = _segmentsReversedInv findIf {
            ((_x select 1) isEqualTo _dIdx) && {
                (_x select 0) isEqualTo "SLING_DELIVER_CIRCLE" || { (_x select 0) isEqualTo "SLING_DELIVER_RECT" }
            }
        };
        if (_pi >= 0 && { _di >= 0 }) then {
            private _newP = +_a;
            if ((_b select 0) isEqualTo "SLING_DELIVER_CIRCLE") then {
                _newP append ["INV_DELIVER", "CIRCLE", _b select 3];
            } else {
                _newP append [
                    "INV_DELIVER",
                    "RECT",
                    _b select 3,
                    _b select 4,
                    _b select 5,
                    _b select 6,
                    _b select 7,
                    _b select 8
                ];
            };
            private _newD = +_b;
            _newD append ["INV_PICKUP", _a select 3];
            _segmentsReversedInv set [_pi, _newP];
            _segmentsReversedInv set [_di, _newD];
        };
        _i = _i + 2;
    } else {
        _i = _i + 1;
    };
};

true

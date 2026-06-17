/*
    GLT_Trials_fnc_tickServerSegmentHudMeta
    Server: HUD description, world position hint, and segment type for the current segment index.
    Params: [_run, _segments, _segIdx]
    Returns: [_segmentDesc, _segmentPos, _segmentType]
*/

params ["_run", "_segments", "_segIdx"];

private _segmentDesc = "";
private _segmentPos = [0, 0, 0];
private _segmentType = "";

if (_segIdx < count _segments) then {
    private _seg = _segments select _segIdx;
    _segmentType = _seg select 0;
    private _slLog = [_seg] call GLT_Trials_fnc_segmentSlingLogicalHudType;
    if (_slLog isNotEqualTo "") then {
        _segmentType = _slLog;
    };
    _segmentPos = _seg select 2;
    private _uiKind = [(_run getOrDefault ["heli", objNull])] call GLT_Trials_fnc_vehicleMotionUiKind;
    private _altSuffix = "";
    // AGL in main segment line only for cross gates; hover altitude is shown in client hover-zone hints.
    if ((_segmentType isEqualTo "CROSS_GATE") && { (_segmentPos isEqualType []) && { (count _segmentPos) >= 3 } }) then {
        private _altAgl = round (((ASLToAGL _segmentPos) select 2) max 0);
        _altSuffix = format [" (%1m AGL)", _altAgl];
    };

    switch (_segmentType) do {
        case "CROSS_GATE": {
            _segmentDesc = switch (_uiKind) do {
                case "GROUND": { format ["Drive through gate %1%2", _segIdx + 1, _altSuffix] };
                case "SHIP": { format ["Pass through gate %1%2", _segIdx + 1, _altSuffix] };
                default { format ["Fly through gate %1%2", _segIdx + 1, _altSuffix] };
            };
        };
        case "HOVER_POINT": {
            _segmentDesc = switch (_uiKind) do {
                case "GROUND": { format ["Stop at point %1", _segIdx + 1] };
                case "SHIP": { format ["Hold at point %1", _segIdx + 1] };
                default { format ["Hover above %1", _segIdx + 1] };
            };
        };
        case "LAND_POINT": {
            _segmentDesc = switch (_uiKind) do {
                case "GROUND": { format ["Stop at point %1", _segIdx + 1] };
                case "SHIP": { format ["Hold at point %1", _segIdx + 1] };
                default { format ["Land at %1", _segIdx + 1] };
            };
        };
        case "SLING_PICKUP": {
            _segmentDesc = format ["Sling pickup %1", _segIdx + 1];
        };
        case "SLING_DELIVER_CIRCLE";
        case "SLING_DELIVER_RECT": {
            _segmentDesc = format ["Sling deliver %1", _segIdx + 1];
        };
        case "DESTROY_TARGET": {
            private _disp = _seg select 7;
            private _targetObj = _run getOrDefault ["destroyCurrentObj", objNull];
            private _targetPos = _seg select 2;
            if (!isNull _targetObj) then {
                _targetPos = getPosWorld _targetObj;
            };
            private _gridT = mapGridPosition _targetPos;
            _segmentPos = _targetPos;
            _segmentDesc = format ["Destroy %1 at %2", _disp, _gridT];
        };
        case "DESTROY_INFANTRY": {
            private _disp = _seg select 6;
            private _targetObj = _run getOrDefault ["destroyCurrentObj", objNull];
            private _targetPos = _seg select 2;
            if (!isNull _targetObj) then {
                _targetPos = getPosWorld _targetObj;
            };
            private _gridT = mapGridPosition _targetPos;
            _segmentPos = _targetPos;
            _segmentDesc = format ["Eliminate %1 at %2", _disp, _gridT];
        };
        default { _segmentDesc = "Segment"; };
    };
} else {
    if ((count _segments) > 0) then {
        private _segF = _segments select ((count _segments) - 1);
        _segmentType = _segF select 0;
        _segmentPos = _segF select 2;
        _segmentDesc = "Finalizing…";
    };
};

[_segmentDesc, _segmentPos, _segmentType]

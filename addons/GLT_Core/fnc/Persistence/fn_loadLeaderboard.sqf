/*
    GLT_Trials_fnc_loadLeaderboard
    Params: [_key, _mode]
    Returns: hashmap ["recent", [...], "byTrial", createHashMap]
    Backward compatible with legacy flat array entries.
*/

params ["_key", "_mode"];

if (!isServer) exitWith {createHashMapFromArray [["recent", []], ["byTrial", createHashMap]]};
if (isNil "_mode") then { _mode = 0 };
if (_mode <= 0) exitWith {createHashMapFromArray [["recent", []], ["byTrial", createHashMap]]};

private _backend = GLT_Trials_persistenceBackend;
if (isNil "_backend") then { _backend = "profileNamespace" };

switch (_backend) do {
    case "profileNamespace": {
        private _varName = format ["GLT_Trials_leaderboard_%1", _key];
        private _data = profileNamespace getVariable [_varName, []];
        // trialId -> HashMap(pilotUID -> rows). Skips non-[k,v] rows so createHashMapFromArray never errors.
        // HashMap keys must be HashMapKey types (not HashMap); malformed profile rows can put a HashMap in slot 0 — skip those.
        private _hydrateByTrialFromPairs = {
            params [["_rawPairs", []]];
            if (typeName _rawPairs isNotEqualTo "ARRAY") then { _rawPairs = []; };
            private _pairsOut = [];
            {
                if (_x isEqualType [] && { (count _x) >= 2 }) then {
                    private _trialId = _x select 0;
                    if !(_trialId isEqualType createHashMap) then {
                        private _pilotBlob = _x select 1;
                        private _pilotHm = createHashMap;
                        if (_pilotBlob isEqualType createHashMap) then {
                            _pilotHm = _pilotBlob;
                        } else {
                            if (_pilotBlob isEqualType []) then {
                                private _pp = [];
                                {
                                    private _pr = _x;
                                    if (_pr isEqualType [] && { (count _pr) == 2 }) then {
                                        _pp pushBack _pr;
                                    };
                                } forEach _pilotBlob;
                                _pilotHm = if ((count _pp) > 0) then { createHashMapFromArray _pp } else { createHashMap };
                            };
                        };
                        _pairsOut pushBack [_trialId, _pilotHm];
                    };
                };
            } forEach _rawPairs;
            createHashMapFromArray _pairsOut
        };
        // Preferred v2 shape: [2, recentRows, byTrialPairs]
        if (_data isEqualType [] && { (count _data) >= 3 } && { (_data select 0) isEqualTo 2 }) then {
            private _recentV2 = _data select 1;
            if (typeName _recentV2 isNotEqualTo "ARRAY") then { _recentV2 = []; };
            private _pairs = _data select 2;
            if (typeName _pairs isNotEqualTo "ARRAY") then { _pairs = []; };
            createHashMapFromArray [
                ["recent", _recentV2],
                ["byTrial", [_pairs] call _hydrateByTrialFromPairs]
            ]
        } else {
        if (_data isEqualType createHashMap) then {
            private _recent = _data getOrDefault ["recent", []];
            if (typeName _recent isNotEqualTo "ARRAY") then { _recent = []; };
            private _byTrial = _data getOrDefault ["byTrial", createHashMap];
            if !(_byTrial isEqualType createHashMap) then {
                _byTrial = createHashMap;
            };
            createHashMapFromArray [
                ["recent", _recent],
                ["byTrial", [toArray _byTrial] call _hydrateByTrialFromPairs]
            ]
        } else {
            // Legacy format: flat recent array only.
            if (typeName _data isNotEqualTo "ARRAY") then { _data = [] };
            private _legacyRecent = [];
            {
                if ((count _x) >= 4) then {
                    _legacyRecent pushBack [
                        "",             // trialId unknown in legacy payload
                        _x select 0,    // trialName
                        "",             // pilotUID unknown in legacy payload
                        _x select 1,    // pilotName
                        _x select 2,    // totalTime
                        _x select 3,    // dateStamp
                        -1              // runId unknown
                    ];
                };
            } forEach _data;
            createHashMapFromArray [
                ["recent", _legacyRecent],
                ["byTrial", createHashMap]
            ]
        };
        };
    };
    default {
        createHashMapFromArray [["recent", []], ["byTrial", createHashMap]]
    };
};


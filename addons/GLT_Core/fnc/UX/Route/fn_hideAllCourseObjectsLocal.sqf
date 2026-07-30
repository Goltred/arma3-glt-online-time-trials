/*
    GLT_Trials_fnc_hideAllCourseObjectsLocal
    Client: hideObject true on known course objects (clears local overrides that defeat hideObjectGlobal).
    Same idea as the 3D-window reset after a normal cancel.
*/

if (!hasInterface) exitWith {};

private _objs = [];
{
    if (!isNull _x) then { _objs pushBackUnique _x };
} forEach (missionNamespace getVariable ["GLT_Trials_course3dWindowObjs", []]);
{
    if (!isNull _x) then { _objs pushBackUnique _x };
} forEach (missionNamespace getVariable ["GLT_Trials_course3dOtherTrialObjs", []]);

if (!isNil "GLT_Trials_trials") then {
    {
        { if (!isNull _x) then { _objs pushBackUnique _x }; } forEach (_x param [8, []]);
    } forEach GLT_Trials_trials;
};

{ _x hideObject true; } forEach _objs;

["CLIENT hideAllCourseObjectsLocal count=%1", count _objs] call GLT_Trials_fnc_debugLog;

missionNamespace setVariable ["GLT_Trials_course3dWindowObjs", []];
missionNamespace setVariable ["GLT_Trials_course3dOtherTrialObjs", []];
missionNamespace setVariable ["GLT_Trials_course3dCache", []];
missionNamespace setVariable ["GLT_Trials_course3dAppliedSig", nil];

true

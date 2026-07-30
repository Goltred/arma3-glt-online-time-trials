/*
    GLT_Trials_fnc_trialMenuOnUnloadCleanup
    Client: RscDisplayGLT_Trials_Selector onUnload — delete row icon overlays and clear trial menu missionNamespace state.
*/

if (!hasInterface) exitWith {};

{
    if (!isNull _x) then { ctrlDelete _x };
} forEach (missionNamespace getVariable ["GLT_Trials_trialMenuRowPicControls", []]);
missionNamespace setVariable ["GLT_Trials_trialMenuRowPicControls", []];
missionNamespace setVariable ["GLT_Trials_trialMenuNextPicIdc", 17100];

missionNamespace setVariable ["GLT_Trials_trialVehicle", objNull];
missionNamespace setVariable ["GLT_Trials_trialEligible", []];
missionNamespace setVariable ["GLT_Trials_trialMenuActiveRow", []];

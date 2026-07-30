/*
    GLT_Trials_fnc_initClient
    Client-side bootstrap for the time trial framework.
*/

if (!hasInterface) exitWith {};
if (isNil "GLT_Trials_trialsAvailable") then { GLT_Trials_trialsAvailable = false; };
if (isNil { missionNamespace getVariable "GLT_Trials_categoryMaskByTrialId" }) then {
    GLT_Trials_categoryMaskByTrialId = createHashMap;
};

// Clear any stray local hover lamps from a previous session (e.g. editor restart).
[] call GLT_Trials_fnc_clearHoverZoneLights;
[] call GLT_Trials_fnc_clearLandPointSmoke;
[] call GLT_Trials_fnc_clearSlingPickupSmoke;
[] call GLT_Trials_fnc_clearSlingDeliverSmoke;
[] call GLT_Trials_fnc_clearDestroyTargetSmoke;
[] call GLT_Trials_fnc_clearSlingDeliverVisuals;
// Progress bar controls live in uiNamespace only (not missionNamespace — controls are not serializable).
uiNamespace setVariable ["GLT_Trials_hoverBarBg", nil];
uiNamespace setVariable ["GLT_Trials_hoverBarProg", nil];
uiNamespace setVariable ["GLT_Trials_hoverBarTxt", nil];
uiNamespace setVariable ["GLT_Trials_deliverHudBg", nil];
uiNamespace setVariable ["GLT_Trials_deliverHudTxt", nil];

// Terminal Rsc uses this flag for cleanup; keep false so trial HUD is never blocked at mission start.
GLT_Trials_terminalViewActive = false;

// Local client state containers
GLT_Trials_clientActiveRun = objNull;   // info about the run this client is viewing/participating in
GLT_Trials_clientHudShown = false;

GLT_Trials_clientRunId = -1;
GLT_Trials_clientRunSyncedOnce = false;
GLT_Trials_clientHudSpectator = false;
GLT_Trials_spectatorResolveMissFrames = 0;
GLT_Trials_draw3D_eh = -1;

// Draw3D handler drives HUD + guidance markers. Install it lazily so clean missions (no trials)
// have zero per-frame cost: only attach once trials are available. The installer reads the flag
// itself, so it is safe to call at init (JIP, flag already synced) and from the public variable
// handler (server broadcasts the flag true after registration).
GLT_Trials_draw3DInstaller = {
    if (!hasInterface) exitWith {};
    if (!(missionNamespace getVariable ["GLT_Trials_enabled", true])) exitWith {};
    if (!(missionNamespace getVariable ["GLT_Trials_trialsAvailable", false])) exitWith {};
    if (!isNil "GLT_Trials_draw3D_eh" && { GLT_Trials_draw3D_eh >= 0 }) exitWith {};
    GLT_Trials_draw3D_eh = addMissionEventHandler ["Draw3D", {
        call GLT_Trials_fnc_drawFrame;
    }];
};

// Clients rely on server broadcasts (GLT_Trials_activeRunsPublic / GLT_Trials_recentRunsPublic) for timing + state.

// Trial menu: CBA keybind (Ctrl+Shift+O) when CBA is loaded.
// Handler no-ops when master enable is off (see onKeySelectTrial).
// Run on key *up*: opening Rsc from keyDown while modifiers are active often drops the first open
// (display 46 / createDisplay not ready until the next tick or after the key stack unwinds).
if (isClass (configFile >> "CfgPatches" >> "cba_main")) then {
    // DIK_O = 0x18; modifiers [shift, ctrl, alt] => Ctrl + Shift + O
    // overwrite=true restores this default if a temporary Shift+T default was written to the profile.
    ["GLT_Trials",
     "TimeTrialsSelect",
     ["Time Trials - Select Trial", "Open the trial menu as driver, or as copilot when the pilot seat is empty (eligible vehicle)."],
     {},
     { [] call GLT_Trials_fnc_onKeySelectTrial },
     [0x18, [true, true, false]],
     false,
     0,
     true
    ] call CBA_fnc_addKeybind;
};

GLT_Trials_clientReady = true;

// Apply current enable state (installs terminal actions when on; tears down when off).
// Prefer server-broadcast GLT_Trials_modEnabled over CBA local value (mission setting sync can lag).
private _modEnabled = missionNamespace getVariable [
    "GLT_Trials_modEnabled",
    missionNamespace getVariable ["GLT_Trials_enabled", true]
];
[_modEnabled] call GLT_Trials_fnc_setEnabledClient;

// Server authoritative enable (set from setEnabled) — reliable for dedicated/listen teardown.
"GLT_Trials_modEnabled" addPublicVariableEventHandler {
    params ["_name", "_value"];
    // Server-broadcast enable wins over CBA local timing for HUD/teardown.
    [_value] call GLT_Trials_fnc_setEnabledClient;
};

// When server flips trialsAvailable (register / setEnabled), refresh client UX using server enable flag.
"GLT_Trials_trialsAvailable" addPublicVariableEventHandler {
    private _en = missionNamespace getVariable [
        "GLT_Trials_modEnabled",
        missionNamespace getVariable ["GLT_Trials_enabled", true]
    ];
    [_en] call GLT_Trials_fnc_setEnabledClient;
};

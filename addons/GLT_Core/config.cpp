class CfgPatches
{
    class GLT_Core
    {
        units[] = {};
        weapons[] = {};
        requiredVersion = 1.0;
        requiredAddons[] = {
            "cba_main",
            "A3_Structures_F_Training",
            "A3_Structures_F_Mil_Helipads",
            "A3_Signs_F"
        };
        author = "Goltred";
    };
};

class CfgEditorCategories
{
    class GLT_Trials
    {
        displayName = "Online Time Trials";
        Priority = 0;
        side = 8;
    };
};

class CfgEditorSubcategories
{
    class GLT_Trials_Config
    {
        displayName = "Online Time Trials - Config";
    };
    class GLT_Trials_Trials
    {
        displayName = "Online Time Trials - Trials";
    };
    class GLT_Trials_Segments
    {
        displayName = "Online Time Trials - Segments";
    };
    class GLT_Trials_Terminals
    {
        displayName = "Online Time Trials - Terminals";
    };
};

class CfgFunctions
{
    class GLT_Trials_Core
    {
        tag = "GLT_Trials";

        class Init
        {
            file = "\z\GLT\addons\GLT_Core\fnc\Init";
            class initServer
            {
                postInit = 1;
                serverOnly = 1;
            };
            class initClient
            {
                postInit = 1;
                serverOnly = 0;
            };
        };

        class Register
        {
            file = "\z\GLT\addons\GLT_Core\fnc\Register";
            class registerTrial {};
            class collectSegmentTrialIds {};
            class collectSegmentObjectsForTrialMeta {};
            class resolveTrialMetaObject {};
            class resolveSegmentCourseObject {};
            class registerSegments_DestroyTarget {};
            class registerSegments_DestroyInfantry {};
        };

        class Execution
        {
            file = "\z\GLT\addons\GLT_Core\fnc\Execution";
            class startRun {};
            class installTrialRunGetOutEh {};
            class removeTrialRunGetOutEh {};
            class requestCancelRun {};
            class updateRunState {};
            class tickServer {};
            class tickServerBuildActiveRunPublicRow {};
            class tickServerHoverLandHudExtras {};
            class tickServerMaybeBroadcast {};
            class tickServerProcessFinishedRun {};
            class tickServerSegmentHudMeta {};
            class tickServerSlingCargoOnHook {};
            class tickServerSlingDeliverHud {};
            class tickServerUpdateCourseVisDiff {};
            class finishRun {};
            class abortRun {};
            class syncCourseObjectVisibilityFull {};
            class syncCourseObjectVisibilityForTrialIds {};
            class collectActiveTrialIds {};
            class applyCourseVisibilityForTrial {};
        };

        class Segments
        {
            file = "\z\GLT\addons\GLT_Core\fnc\Segments";
            class pointInSlingRect {};
            class pointInSlingDeliveryZone {};
            class isDestroyTargetComplete {};
            class isDestroyInfantryComplete {};
            class segmentWaypointLabel {};
        };

        class Spawn
        {
            file = "\z\GLT\addons\GLT_Core\fnc\Spawn";
            class ensureSlingPickupCargo {};
            class spawnDestroyTarget {};
            class spawnDestroyInfantry {};
        };

        class Cleanup
        {
            file = "\z\GLT\addons\GLT_Core\fnc\Cleanup";
            class cleanupSlingCargo {};
            class cleanupDestroyTargets {};
        };

        class Helpers
        {
            file = "\z\GLT\addons\GLT_Core\fnc\Helpers";
            class parseAllowedHelis {};
            class vehicleMatchesTrialCategoryMask {};
            class resolveTrialCategoryMask {};
            class calcOBBData {};
            class getHelperLightDimsFromObj {};
            class normalizeHelperLightDims {};
            class numberFromEden {};
            class resolveClientHudRun {};
            class playerIsTrialVehicleController {};
            class findPublicTrialRowById {};
            class vehicleMotionUiKind {};
            class formatElapsedWithMs {};
        };

        class UXDialogs
        {
            file = "\z\GLT\addons\GLT_Core\fnc\UX\Dialogs";
            class openTrialMenu {};
            class onKeySelectTrial {};
            class trialDialogButton {};
            class terminalDialogButton {};
            class openTerminalView {};
        };

        class UXHUD
        {
            file = "\z\GLT\addons\GLT_Core\fnc\UX\HUD";
            class updateHud {};
            class drawFrame {};
            class applyDistanceLightIntensity {};
            class updateHoverProgressBar {};
            class updateHoverZoneLightsIntensity {};
            class updateSlingDeliverRectLightsIntensity {};
        };

        class UXRoute
        {
            file = "\z\GLT\addons\GLT_Core\fnc\UX\Route";
            class updateTrialRouteMarkers {};
            class syncCourseObjects3DWindow {};
            class deleteTrialRouteMarkers {};
        };

        class UXTerminal
        {
            file = "\z\GLT\addons\GLT_Core\fnc\UX\Terminal";
            class updateBaseScreens {};
            class updateTerminalScreens {};
        };

        class UXEffects
        {
            file = "\z\GLT\addons\GLT_Core\fnc\UX\Effects";
            class hoverZoneLights {};
            class clearHoverZoneLights {};
            class syncHoverZoneLights {};
            class clearUiNamespaceSmokeShell {};
            class syncHudSmokeShell {};
            class syncLandPointSmoke {};
            class clearLandPointSmoke {};
            class syncSlingPickupSmoke {};
            class clearSlingPickupSmoke {};
            class syncSlingDeliverVisuals {};
            class clearSlingDeliverVisuals {};
            class syncSlingDeliverSmoke {};
            class clearSlingDeliverSmoke {};
            class syncDestroyTargetSmoke {};
            class clearDestroyTargetSmoke {};
        };

        class Persistence
        {
            file = "\z\GLT\addons\GLT_Core\fnc\Persistence";
            class loadLeaderboard {};
            class saveLeaderboard {};
        };
    };
};

// Simple trial selection dialog
class RscText;
class RscButton;
class RscListbox;
class RscStructuredText;
class RscPicture;
class RscControlsGroup;

class RscDisplayGLT_Trials_Selector
{
    idd = 88000;
    movingEnable = 0;
    enableSimulation = 1;
    onUnload = "missionNamespace setVariable ['GLT_Trials_trialVehicle', objNull]; missionNamespace setVariable ['GLT_Trials_trialEligible', []]; missionNamespace setVariable ['GLT_Trials_trialMenuActiveRow', []];";

    class controls
    {
        class TabletFrame: RscPicture
        {
            idc = 1011;
            text = "\z\GLT\addons\GLT_Core\ui\tablet_bezel_ca.paa";
            // Scale up while preserving square aspect ratio and center alignment.
            x = 0.5 - (750 * pixelW);
            y = 0.5 - (750 * pixelH);
            w = 1500 * pixelW;
            h = 1500 * pixelH;
        };

        class ActiveBackdrop: RscText
        {
            idc = 1010;
            text = "";
            // Anchored to measured screen area from source bezel art (scaled to 1500x1500).
            x = (0.5 - (750 * pixelW)) + (237 * pixelW);
            y = (0.5 - (750 * pixelH)) + (444 * pixelH);
            w = 954 * pixelW;
            h = 646 * pixelH;
            // Fill the full tablet screen area so UI text always sits over a dark panel.
            colorBackground[] = {0.01, 0.04, 0.03, 0.86};
            show = 1;
        };

        class Title: RscText
        {
            idc = 1000;
            text = "";
            x = (0.5 - (750 * pixelW)) + (237 * pixelW);
            y = (0.5 - (750 * pixelH)) + (452 * pixelH);
            w = 954 * pixelW;
            h = 40 * pixelH;
            colorText[] = {0.72, 0.98, 0.78, 1};
            colorBackground[] = {0, 0, 0, 0};
            font = "EtelkaMonospacePro";
            shadow = 1;
        };

        class ActionHintLabel: RscText
        {
            idc = 1012;
            text = "";
            // Right-aligned prompt; wide enough so long strings are not clipped on the left.
            // Inner screen x=237..1191 (w=954); keep right edge at 1191.
            x = (0.5 - (750 * pixelW)) + (691 * pixelW);
            y = (0.5 - (750 * pixelH)) + (950 * pixelH);
            w = 500 * pixelW;
            h = 48 * pixelH;
            colorText[] = {0.35, 0.95, 0.98, 1};
            colorBackground[] = {0, 0, 0, 0};
            font = "EtelkaMonospacePro";
            style = 1; // right-aligned text
            shadow = 1;
        };

        class PageLabel: RscText
        {
            idc = 1013;
            text = "";
            x = (0.5 - (750 * pixelW)) + (915 * pixelW);
            y = (0.5 - (750 * pixelH)) + (452 * pixelH);
            w = 276 * pixelW;
            h = 40 * pixelH;
            colorText[] = {0.35, 0.95, 0.98, 1};
            colorBackground[] = {0, 0, 0, 0};
            font = "EtelkaMonospacePro";
            style = 1;
            shadow = 1;
        };

        class ActiveSummaryGroup: RscControlsGroup
        {
            idc = 1002;
            x = (0.5 - (750 * pixelW)) + (237 * pixelW);
            y = (0.5 - (750 * pixelH)) + (500 * pixelH);
            w = 954 * pixelW;
            h = 514 * pixelH;
            show = 0;
            class controls
            {
                class ActiveSummary: RscStructuredText
                {
                    idc = 1001;
                    text = "";
                    x = 0;
                    y = 0;
                    w = 954 * pixelW;
                    h = 514 * pixelH;
                    colorText[] = {0.72, 0.98, 0.78, 1};
                    colorBackground[] = {0, 0, 0, 0};
                };
            };
        };

        class TrialList: RscListbox
        {
            idc = 1500;
            x = (0.5 - (750 * pixelW)) + (237 * pixelW);
            y = (0.5 - (750 * pixelH)) + (500 * pixelH);
            w = 954 * pixelW;
            h = 514 * pixelH;
            onLBSelChanged = "private _d = findDisplay 88000; if (isNull _d) exitWith {}; private _list = _d displayCtrl 1500; private _lbl = _d displayCtrl 1012; private _idx = _this select 1; private _suppress = missionNamespace getVariable ['GLT_Trials_trialMenuSelToggleLock', false]; private _last = missionNamespace getVariable ['GLT_Trials_trialMenuLastSelIdx', -1]; if (!_suppress && { _idx >= 0 } && { _idx isEqualTo _last }) then { missionNamespace setVariable ['GLT_Trials_trialMenuSelToggleLock', true]; _list lbSetCurSel -1; missionNamespace setVariable ['GLT_Trials_trialMenuSelToggleLock', false]; missionNamespace setVariable ['GLT_Trials_trialMenuLastSelIdx', -1]; _lbl ctrlSetText 'Select a trial'; _lbl ctrlSetTextColor [1, 0.9, 0.25, 1]; } else { missionNamespace setVariable ['GLT_Trials_trialMenuLastSelIdx', _idx]; if (_idx >= 0) then { _lbl ctrlSetText 'Start Trial?'; _lbl ctrlSetTextColor [0.35, 0.95, 0.98, 1]; } else { _lbl ctrlSetText 'Select a trial'; _lbl ctrlSetTextColor [1, 0.9, 0.25, 1]; }; };";
            // Let the full-screen backdrop provide the dark panel behind text.
            colorBackground[] = {0, 0, 0, 0};
            color[] = {0.74, 0.98, 0.80, 1};
            colorSelect[] = {0.88, 1, 0.91, 1};
            colorSelect2[] = {0.88, 1, 0.91, 1};
            colorSelectBackground[] = {0.16, 0.34, 0.24, 0.95};
            colorSelectBackground2[] = {0.16, 0.34, 0.24, 0.95};
            colorScrollbar[] = {0, 0, 0, 0};
            font = "EtelkaMonospacePro";
            sizeEx = 24 * pixelH;
        };

        class TrialButton: RscButton
        {
            colorBackground[] = {0.04, 0.11, 0.08, 0.86};
            colorBackgroundActive[] = {0.12, 0.28, 0.20, 0.98};
            colorBackgroundFocused[] = {0.04, 0.11, 0.08, 0.86};
            colorFocused[] = {0.82, 1, 0.87, 1};
            color[] = {0.78, 0.99, 0.83, 1};
            colorActive[] = {0.94, 1, 0.95, 1};
            font = "EtelkaMonospacePro";
            // Base row is a template only (no idc): hide so RV does not spawn a stray button. Children override show.
            show = 0;
            // Vanilla CT_BUTTON can pulse text/background using period*; non-zero periodFocus reads as focus "blink".
            period = 0;
            periodFocus = 0;
            periodOver = 0;
        }

        // Physical tablet button hotspots (1024 source coords scaled to 1500 frame).
        class TabletPowerHotspot: TrialButton
        {
            idc = 1610;
            text = "";
            x = (0.5 - (750 * pixelW)) + (1331.54 * pixelW);
            y = (0.5 - (750 * pixelH)) + (487.80 * pixelH);
            w = 64.45 * pixelW;
            h = 54.20 * pixelH;
            tooltip = "Close";
            action = "['CANCEL'] call GLT_Trials_fnc_trialDialogButton;";
            colorBackground[] = {0, 0, 0, 0};
            colorBackgroundActive[] = {0.12, 0.28, 0.20, 0.35};
            colorBackgroundFocused[] = {0, 0, 0, 0};
            colorFocused[] = {0, 0, 0, 0};
            color[] = {0, 0, 0, 0};
            colorActive[] = {0, 0, 0, 0};
            show = 1;
        };

        class TabletUpHotspot: TrialButton
        {
            idc = 1611;
            text = "";
            x = (0.5 - (750 * pixelW)) + (1294.92 * pixelW);
            y = (0.5 - (750 * pixelH)) + (559.57 * pixelH);
            w = 55.66 * pixelW;
            h = 39.55 * pixelH;
            tooltip = "Previous page";
            action = "['PAGE_UP'] call GLT_Trials_fnc_trialDialogButton;";
            colorBackground[] = {0, 0, 0, 0};
            colorBackgroundActive[] = {0.12, 0.28, 0.20, 0.35};
            colorBackgroundFocused[] = {0, 0, 0, 0};
            colorFocused[] = {0, 0, 0, 0};
            color[] = {0, 0, 0, 0};
            colorActive[] = {0, 0, 0, 0};
            show = 1;
        };

        class TabletDownHotspot: TrialButton
        {
            idc = 1612;
            text = "";
            x = (0.5 - (750 * pixelW)) + (1294.92 * pixelW);
            y = (0.5 - (750 * pixelH)) + (656.25 * pixelH);
            w = 55.66 * pixelW;
            h = 38.09 * pixelH;
            tooltip = "Next page";
            action = "['PAGE_DOWN'] call GLT_Trials_fnc_trialDialogButton;";
            colorBackground[] = {0, 0, 0, 0};
            colorBackgroundActive[] = {0.12, 0.28, 0.20, 0.35};
            colorBackgroundFocused[] = {0, 0, 0, 0};
            colorFocused[] = {0, 0, 0, 0};
            color[] = {0, 0, 0, 0};
            colorActive[] = {0, 0, 0, 0};
            show = 1;
        };

        class TabletOkHotspot: TrialButton
        {
            idc = 1613;
            text = "";
            x = (0.5 - (750 * pixelW)) + (1250.98 * pixelW);
            y = (0.5 - (750 * pixelH)) + (950.68 * pixelH);
            w = 62.99 * pixelW;
            h = 42.48 * pixelH;
            tooltip = "Start / Stop trial";
            action = "private _active = missionNamespace getVariable ['GLT_Trials_trialMenuActiveRow', []]; if ((count _active) > 0) then { ['STOP'] call GLT_Trials_fnc_trialDialogButton; } else { ['OK'] call GLT_Trials_fnc_trialDialogButton; };";
            colorBackground[] = {0, 0, 0, 0};
            colorBackgroundActive[] = {0.12, 0.28, 0.20, 0.35};
            colorBackgroundFocused[] = {0, 0, 0, 0};
            colorFocused[] = {0, 0, 0, 0};
            color[] = {0, 0, 0, 0};
            colorActive[] = {0, 0, 0, 0};
            show = 1;
        };
    };
};

class RscDisplayGLT_Trials_Terminal
{
    idd = 88100;
    movingEnable = 0;
    enableSimulation = 1;
    onUnload = "GLT_Trials_terminalViewActive = false; missionNamespace setVariable ['GLT_Trials_terminalMode', 'LIVE']; missionNamespace setVariable ['GLT_Trials_terminalObject', objNull];";

    class controls
    {
        class Frame: RscText
        {
            idc = 1200;
            text = "";
            x = 0.22 - (100 * pixelW); y = 0.18;
            w = 0.56 + (200 * pixelW); h = 0.62;
            colorBackground[] = {0, 0, 0, 0.75};
        };

        class Title: RscText
        {
            idc = 1100;
            text = "Time Trials Terminal";
            x = 0.24 - (100 * pixelW); y = 0.20;
            w = 0.52 + (200 * pixelW); h = 0.04;
        };

        class LiveButton: RscButton
        {
            idc = 1602;
            text = "Live Trials";
            x = 0.24 - (100 * pixelW); y = 0.25;
            w = 0.16; h = 0.04;
            action = "['LIVE'] call GLT_Trials_fnc_terminalDialogButton;";
        };

        class LeaderboardButton: RscButton
        {
            idc = 1603;
            text = "Leaderboard";
            x = 0.41 - (100 * pixelW); y = 0.25;
            w = 0.16; h = 0.04;
            action = "['LEADERBOARD'] call GLT_Trials_fnc_terminalDialogButton;";
        };

        class CloseButton: RscButton
        {
            idc = 1604;
            text = "Close";
            x = 0.72 + (100 * pixelW); y = 0.25;
            w = 0.06; h = 0.04;
            action = "['CLOSE'] call GLT_Trials_fnc_terminalDialogButton;";
        };

        class PrevPageButton: RscButton
        {
            idc = 1605;
            text = "Prev";
            x = 0.58 + (100 * pixelW); y = 0.25;
            w = 0.06; h = 0.04;
            action = "['PREV'] call GLT_Trials_fnc_terminalDialogButton;";
        };

        class NextPageButton: RscButton
        {
            idc = 1606;
            text = "Next";
            x = 0.65 + (100 * pixelW); y = 0.25;
            w = 0.06; h = 0.04;
            action = "['NEXT'] call GLT_Trials_fnc_terminalDialogButton;";
        };

        class PageInfo: RscText
        {
            idc = 1102;
            text = "Page 1 / 1";
            x = 0.58 + (100 * pixelW); y = 0.295;
            w = 0.16; h = 0.04;
            colorText[] = {0.85, 0.85, 0.85, 1};
            colorBackground[] = {0, 0, 0, 0};
        };

        class Body: RscStructuredText
        {
            idc = 1101;
            text = "";
            x = 0.24 - (100 * pixelW); y = 0.31;
            w = 0.52 + (200 * pixelW); h = 0.47;
        };
    };
};

// Eden editor objects/helpers
#include "cfgTimeTrial_Core.hpp"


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
            class playerIsZeus {};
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
            class terminalApplyModeVisuals {};
            class terminalApplyScreenContent {};
            class terminalRequestServerTickSnapshot {};
            class terminalCommitHintAngles {};
            class trialMenuStyleListRow {};
            class trialMenuOnLBSelChanged {};
            class trialMenuRefreshRowIconOverlays {};
            class trialMenuOnUnloadCleanup {};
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
            class terminalBuildTrialList {};
            class updateBaseScreens {};
            class updateTerminalScreens {};
            class terminalRowsPerPage {};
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
            class clearStoredTrialLeaderboard {};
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

#include "cfgGLT_Trials_RscCommon.hpp"

// Shared bases for selector + terminal (inherit to avoid duplicated color/period blocks).
class GLT_Trials_Rsc_TabletPanel: RscText
{
    text = "";
    colorBackground[] = { GLT_TRIALS_UI_PANEL_BG };
    colorText[] = {0, 0, 0, 0};
};

class GLT_Trials_Rsc_TrialUiTitle: RscText
{
    text = "";
    colorText[] = { GLT_TRIALS_UI_TITLE_TXT };
    colorBackground[] = {0, 0, 0, 0};
    font = "EtelkaMonospacePro";
    shadow = 1;
};

class GLT_Trials_Rsc_TrialUiAccent: RscText
{
    text = "";
    colorText[] = { GLT_TRIALS_UI_ACCENT_TXT };
    colorBackground[] = {0, 0, 0, 0};
    font = "EtelkaMonospacePro";
    shadow = 1;
    style = 0;
};

class GLT_Trials_Rsc_InvisibleHotspot: RscButton
{
    text = "";
    period = 0;
    periodFocus = 0;
    periodOver = 0;
    font = "EtelkaMonospacePro";
    colorBackground[] = {0, 0, 0, 0};
    colorBackgroundDisabled[] = {0, 0, 0, 0};
    colorBackgroundActive[] = { GLT_TRIALS_UI_HOTSPOT_FLASH };
    colorBackgroundFocused[] = {0, 0, 0, 0};
    colorFocused[] = {0, 0, 0, 0};
    color[] = {0, 0, 0, 0};
    colorDisabled[] = {0, 0, 0, 0};
    colorActive[] = {0, 0, 0, 0};
};

class RscDisplayGLT_Trials_Selector
{
    idd = 88000;
    movingEnable = 0;
    enableSimulation = 1;
    onUnload = "[] call GLT_Trials_fnc_trialMenuOnUnloadCleanup;";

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

        class ActiveBackdrop: GLT_Trials_Rsc_TabletPanel
        {
            idc = 1010;
            // Anchored to measured screen area from source bezel art (scaled to 1500x1500).
            x = (0.5 - (750 * pixelW)) + (237 * pixelW);
            y = (0.5 - (750 * pixelH)) + (444 * pixelH);
            w = 954 * pixelW;
            h = 646 * pixelH;
            show = 1;
        };

        class Title: GLT_Trials_Rsc_TrialUiTitle
        {
            idc = 1000;
            x = (0.5 - (750 * pixelW)) + (237 * pixelW);
            y = (0.5 - (750 * pixelH)) + (452 * pixelH);
            w = 954 * pixelW;
            h = 40 * pixelH;
        };

        class ActionHintLabel: GLT_Trials_Rsc_TrialUiAccent
        {
            idc = 1012;
            // Right-aligned prompt; wide enough so long strings are not clipped on the left.
            // Inner screen x=237..1191 (w=954); keep right edge at 1191.
            x = (0.5 - (750 * pixelW)) + (691 * pixelW);
            y = (0.5 - (750 * pixelH)) + (950 * pixelH);
            w = 500 * pixelW;
            h = 48 * pixelH;
            style = 1; // right-aligned text
        };

        class PageLabel: GLT_Trials_Rsc_TrialUiAccent
        {
            idc = 1013;
            x = (0.5 - (750 * pixelW)) + (915 * pixelW);
            y = (0.5 - (750 * pixelH)) + (452 * pixelH);
            w = 276 * pixelW;
            h = 40 * pixelH;
            style = 1;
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
            onLBSelChanged = "_this call GLT_Trials_fnc_trialMenuOnLBSelChanged;";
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
        class TabletPowerHotspot: GLT_Trials_Rsc_InvisibleHotspot
        {
            idc = 1610;
            x = (0.5 - (750 * pixelW)) + (1331.54 * pixelW);
            y = (0.5 - (750 * pixelH)) + (487.80 * pixelH);
            w = 64.45 * pixelW;
            h = 54.20 * pixelH;
            tooltip = "Close";
            action = "['CANCEL'] call GLT_Trials_fnc_trialDialogButton;";
            show = 1;
        };

        class TabletUpHotspot: GLT_Trials_Rsc_InvisibleHotspot
        {
            idc = 1611;
            x = (0.5 - (750 * pixelW)) + (1294.92 * pixelW);
            y = (0.5 - (750 * pixelH)) + (559.57 * pixelH);
            w = 55.66 * pixelW;
            h = 39.55 * pixelH;
            tooltip = "Previous page";
            action = "['PAGE_UP'] call GLT_Trials_fnc_trialDialogButton;";
            show = 1;
        };

        class TabletDownHotspot: GLT_Trials_Rsc_InvisibleHotspot
        {
            idc = 1612;
            x = (0.5 - (750 * pixelW)) + (1294.92 * pixelW);
            y = (0.5 - (750 * pixelH)) + (656.25 * pixelH);
            w = 55.66 * pixelW;
            h = 38.09 * pixelH;
            tooltip = "Next page";
            action = "['PAGE_DOWN'] call GLT_Trials_fnc_trialDialogButton;";
            show = 1;
        };

        class TabletOkHotspot: GLT_Trials_Rsc_InvisibleHotspot
        {
            idc = 1613;
            x = (0.5 - (750 * pixelW)) + (1250.98 * pixelW);
            y = (0.5 - (750 * pixelH)) + (950.68 * pixelH);
            w = 62.99 * pixelW;
            h = 42.48 * pixelH;
            tooltip = "Start / Stop trial";
            action = "private _active = missionNamespace getVariable ['GLT_Trials_trialMenuActiveRow', []]; if ((count _active) > 0) then { ['STOP'] call GLT_Trials_fnc_trialDialogButton; } else { ['OK'] call GLT_Trials_fnc_trialDialogButton; };";
            show = 1;
        };
    };
};

class RscDisplayGLT_Trials_Terminal
{
    idd = 88100;
    movingEnable = 0;
    enableSimulation = 1;
    onUnload = "GLT_Trials_terminalViewActive = false; missionNamespace setVariable ['GLT_Trials_terminalMode', 'LEADERBOARD']; missionNamespace setVariable ['GLT_Trials_terminalObject', objNull]; missionNamespace setVariable ['GLT_Trials_terminalLbContext', 'RECENT']; missionNamespace setVariable ['GLT_Trials_terminalLbTrialId', '']; missionNamespace setVariable ['GLT_Trials_terminalTrialPickIdx', 0]; missionNamespace setVariable ['GLT_Trials_terminalTrialPickIdxLocal', -1]; missionNamespace setVariable ['GLT_Trials_terminalTrialPickPopulateLock', false]; missionNamespace setVariable ['GLT_Trials_terminalIsZeus', false]; missionNamespace setVariable ['GLT_Trials_terminalAdminPendingReturnToken', 0]; missionNamespace setVariable ['GLT_Trials_terminalServerTickSnapshot', nil];";

    class controls
    {
        // Dark panel behind transparent screen (slightly larger than clear aperture; see cfgGLT_Trials_RscCommon.hpp).
        class TerminalScreenBackdrop: GLT_Trials_Rsc_TabletPanel
        {
            idc = 1200;
            x = 0.5 + ((((GLT_TRIALS_TERM_HOLE_L - GLT_TRIALS_TERM_BACKDROP_OUTSET)) - GLT_TRIALS_TERM_ANCHOR_X) * pixelW);
            y = 0.5 + ((((GLT_TRIALS_TERM_HOLE_T - GLT_TRIALS_TERM_BACKDROP_OUTSET)) - GLT_TRIALS_TERM_ANCHOR_Y) * pixelH);
            w = ((GLT_TRIALS_TERM_HOLE_R - GLT_TRIALS_TERM_HOLE_L) + (2 * GLT_TRIALS_TERM_BACKDROP_OUTSET)) * pixelW;
            h = ((GLT_TRIALS_TERM_HOLE_B - GLT_TRIALS_TERM_HOLE_T) + (2 * GLT_TRIALS_TERM_BACKDROP_OUTSET)) * pixelH;
            // Selector tablet keeps GLT_TRIALS_UI_PANEL_BG (0.86); terminal PAA is transparent — block world bleed-through.
            colorBackground[] = { GLT_TRIALS_UI_TERMINAL_PANEL_BG_OPAQUE };
            show = 1;
        };

        class Body: RscStructuredText
        {
            idc = 1101;
            text = "";
            x = 0.5 + ((((GLT_TRIALS_TERM_HOLE_L + 16)) - GLT_TRIALS_TERM_ANCHOR_X) * pixelW);
            y = 0.5 + ((((GLT_TRIALS_TERM_HOLE_T + 16 + 44)) - GLT_TRIALS_TERM_ANCHOR_Y) * pixelH);
            w = (((GLT_TRIALS_TERM_HOLE_R - 16) - (GLT_TRIALS_TERM_HOLE_L + 16))) * pixelW;
            h = GLT_TRIALS_TERM_BODY_CONTENT_H_TEX * pixelH;
            colorText[] = { GLT_TRIALS_UI_TITLE_TXT };
            colorBackground[] = { GLT_TRIALS_UI_TERMINAL_PANEL_BG_OPAQUE };
        };

        class TrialSelectList: RscListbox
        {
            idc = 1501;
            x = 0.5 + ((((GLT_TRIALS_TERM_HOLE_L + 16)) - GLT_TRIALS_TERM_ANCHOR_X) * pixelW);
            y = 0.5 + ((((GLT_TRIALS_TERM_HOLE_T + 16 + 44)) - GLT_TRIALS_TERM_ANCHOR_Y) * pixelH);
            w = (((GLT_TRIALS_TERM_HOLE_R - 16) - (GLT_TRIALS_TERM_HOLE_L + 16))) * pixelW;
            h = GLT_TRIALS_TERM_BODY_CONTENT_H_TEX * pixelH;
            colorBackground[] = { GLT_TRIALS_UI_TERMINAL_PANEL_BG_OPAQUE };
            color[] = {0.74, 0.98, 0.80, 1};
            colorSelect[] = {0.88, 1, 0.91, 1};
            colorSelect2[] = {0.88, 1, 0.91, 1};
            colorSelectBackground[] = {0.16, 0.34, 0.24, 0.95};
            colorSelectBackground2[] = {0.16, 0.34, 0.24, 0.95};
            colorScrollbar[] = {0, 0, 0, 0};
            font = "EtelkaMonospacePro";
            sizeEx = 24 * pixelH;
            show = 0;
            onLBSelChanged = "private _idx = _this select 1; if (_idx < 0) exitWith {}; if (missionNamespace getVariable ['GLT_Trials_terminalTrialPickPopulateLock', false]) exitWith {}; missionNamespace setVariable ['GLT_Trials_terminalTrialPickIdxLocal', _idx]; ['SELECT_TRIAL'] call GLT_Trials_fnc_terminalDialogButton;";
        };

        class AdminClearButton: RscButton
        {
            idc = 1610;
            text = "Clear Stored Data";
            x = 0.5 + ((((GLT_TRIALS_TERM_ADMIN_BTN_LEFT_TEX)) - GLT_TRIALS_TERM_ANCHOR_X) * pixelW);
            y = 0.5 + ((((GLT_TRIALS_TERM_ADMIN_BTN_ROW1_TOP_TEX)) - GLT_TRIALS_TERM_ANCHOR_Y) * pixelH);
            w = GLT_TRIALS_TERM_ADMIN_BTN_W_WIDE * pixelW;
            h = GLT_TRIALS_TERM_ADMIN_BTN_H * pixelH;
            font = "EtelkaMonospacePro";
            sizeEx = 22 * pixelH;
            colorBackground[] = { GLT_TRIALS_UI_BTN_GREEN_BG };
            colorBackgroundActive[] = { GLT_TRIALS_UI_BTN_GREEN_BG_ACTIVE };
            colorFocused[] = { GLT_TRIALS_UI_BTN_GREEN_BG_FOCUS };
            colorDisabled[] = { GLT_TRIALS_UI_BTN_GREEN_BG_DISABLED };
            color[] = { GLT_TRIALS_UI_BTN_GREEN_TEXT };
            colorActive[] = { GLT_TRIALS_UI_BTN_GREEN_TEXT_ACTIVE };
            action = "['ADMIN_CLEAR'] call GLT_Trials_fnc_terminalDialogButton;";
            show = 0;
        };

        class AdminConfirmYesButton: RscButton
        {
            idc = 1611;
            text = "Yes";
            x = 0.5 + ((((GLT_TRIALS_TERM_ADMIN_BTN_LEFT_TEX)) - GLT_TRIALS_TERM_ANCHOR_X) * pixelW);
            y = 0.5 + ((((GLT_TRIALS_TERM_ADMIN_BTN_ROW1_TOP_TEX)) - GLT_TRIALS_TERM_ANCHOR_Y) * pixelH);
            w = GLT_TRIALS_TERM_ADMIN_BTN_W_COMPACT * pixelW;
            h = GLT_TRIALS_TERM_ADMIN_BTN_H * pixelH;
            font = "EtelkaMonospacePro";
            sizeEx = 22 * pixelH;
            colorBackground[] = { GLT_TRIALS_UI_BTN_GREEN_BG };
            colorBackgroundActive[] = { GLT_TRIALS_UI_BTN_GREEN_BG_ACTIVE };
            colorFocused[] = { GLT_TRIALS_UI_BTN_GREEN_BG_FOCUS };
            colorDisabled[] = { GLT_TRIALS_UI_BTN_GREEN_BG_DISABLED };
            color[] = { GLT_TRIALS_UI_BTN_GREEN_TEXT };
            colorActive[] = { GLT_TRIALS_UI_BTN_GREEN_TEXT_ACTIVE };
            action = "['ADMIN_CONFIRM_YES'] call GLT_Trials_fnc_terminalDialogButton;";
            show = 0;
        };

        class AdminConfirmNoButton: RscButton
        {
            idc = 1612;
            text = "No";
            x = 0.5 + ((((GLT_TRIALS_TERM_ADMIN_BTN_LEFT_TEX + GLT_TRIALS_TERM_ADMIN_BTN_W_COMPACT + GLT_TRIALS_TERM_ADMIN_BTN_GAP_TEX)) - GLT_TRIALS_TERM_ANCHOR_X) * pixelW);
            y = 0.5 + ((((GLT_TRIALS_TERM_ADMIN_BTN_ROW1_TOP_TEX)) - GLT_TRIALS_TERM_ANCHOR_Y) * pixelH);
            w = GLT_TRIALS_TERM_ADMIN_BTN_W_COMPACT * pixelW;
            h = GLT_TRIALS_TERM_ADMIN_BTN_H * pixelH;
            font = "EtelkaMonospacePro";
            sizeEx = 22 * pixelH;
            colorBackground[] = { GLT_TRIALS_UI_BTN_GREEN_BG };
            colorBackgroundActive[] = { GLT_TRIALS_UI_BTN_GREEN_BG_ACTIVE };
            colorFocused[] = { GLT_TRIALS_UI_BTN_GREEN_BG_FOCUS };
            colorDisabled[] = { GLT_TRIALS_UI_BTN_GREEN_BG_DISABLED };
            color[] = { GLT_TRIALS_UI_BTN_GREEN_TEXT };
            colorActive[] = { GLT_TRIALS_UI_BTN_GREEN_TEXT_ACTIVE };
            action = "['ADMIN_CONFIRM_NO'] call GLT_Trials_fnc_terminalDialogButton;";
            show = 0;
        };

        class Title: GLT_Trials_Rsc_TrialUiTitle
        {
            idc = 1100;
            text = "Time Trials Terminal";
            x = 0.5 + ((((GLT_TRIALS_TERM_HOLE_L + 16)) - GLT_TRIALS_TERM_ANCHOR_X) * pixelW);
            y = 0.5 + ((((GLT_TRIALS_TERM_HOLE_T + 16)) - GLT_TRIALS_TERM_ANCHOR_Y) * pixelH);
            w = (((GLT_TRIALS_TERM_HOLE_R - 16) - (GLT_TRIALS_TERM_HOLE_L + 16))) * pixelW;
            h = 40 * pixelH;
        };

        class PageInfo: GLT_Trials_Rsc_TrialUiAccent
        {
            idc = 1102;
            text = "Page 1 / 1";
            x = 0.5 + ((((GLT_TRIALS_TERM_HOLE_R - 16 - 276)) - GLT_TRIALS_TERM_ANCHOR_X) * pixelW);
            y = 0.5 + ((((GLT_TRIALS_TERM_HOLE_T + 16)) - GLT_TRIALS_TERM_ANCHOR_Y) * pixelH);
            w = 276 * pixelW;
            h = 40 * pixelH;
            style = 1;
        };

        class TerminalBezel: RscPicture
        {
            idc = 1201;
            text = "\z\GLT\addons\GLT_Core\ui\screen_bezel_ca.paa";
            x = 0.5 - (GLT_TRIALS_TERM_ANCHOR_X * pixelW);
            y = 0.5 - (GLT_TRIALS_TERM_ANCHOR_Y * pixelH);
            w = GLT_TRIALS_TERM_TEX_W * pixelW;
            h = GLT_TRIALS_TERM_TEX_H * pixelH;
        };

        // Hotspots before hint labels so invisible buttons do not paint over text; hints listed last draw on top (clicks still hit buttons first in hit-test order may vary — RscText usually does not eat clicks).
        class LiveHotspot: GLT_Trials_Rsc_InvisibleHotspot
        {
            idc = 1602;
            x = 0.5 + ((((GLT_TRIALS_TERM_BTN_CX_ACTIVE - GLT_TRIALS_TERM_BTN_HALF)) - GLT_TRIALS_TERM_ANCHOR_X) * pixelW);
            y = 0.5 + ((((GLT_TRIALS_TERM_BTN_CY - GLT_TRIALS_TERM_BTN_HALF)) - GLT_TRIALS_TERM_ANCHOR_Y) * pixelH);
            w = 61 * pixelW;
            h = 61 * pixelH;
            tooltip = "Active runs";
            action = "['LIVE'] call GLT_Trials_fnc_terminalDialogButton;";
            show = 1;
        };

        class LeaderboardHotspot: GLT_Trials_Rsc_InvisibleHotspot
        {
            idc = 1603;
            x = 0.5 + ((((GLT_TRIALS_TERM_BTN_CX_BOARD - GLT_TRIALS_TERM_BTN_HALF)) - GLT_TRIALS_TERM_ANCHOR_X) * pixelW);
            y = 0.5 + ((((GLT_TRIALS_TERM_BTN_CY - GLT_TRIALS_TERM_BTN_HALF)) - GLT_TRIALS_TERM_ANCHOR_Y) * pixelH);
            w = 61 * pixelW;
            h = 61 * pixelH;
            tooltip = "Recent runs";
            action = "['RECENT'] call GLT_Trials_fnc_terminalDialogButton;";
            show = 1;
        };

        class TrialPickHotspot: GLT_Trials_Rsc_InvisibleHotspot
        {
            idc = 1607;
            x = 0.5 + ((((GLT_TRIALS_TERM_BTN_CX_TRIALPICK - GLT_TRIALS_TERM_BTN_HALF)) - GLT_TRIALS_TERM_ANCHOR_X) * pixelW);
            y = 0.5 + ((((GLT_TRIALS_TERM_BTN_CY - GLT_TRIALS_TERM_BTN_HALF)) - GLT_TRIALS_TERM_ANCHOR_Y) * pixelH);
            w = 61 * pixelW;
            h = 61 * pixelH;
            tooltip = "Leaderboards";
            action = "['LEADERBOARD'] call GLT_Trials_fnc_terminalDialogButton;";
            show = 1;
        };

        class AdminHotspot: GLT_Trials_Rsc_InvisibleHotspot
        {
            idc = 1608;
            x = 0.5 + ((((1160 - GLT_TRIALS_TERM_BTN_HALF)) - GLT_TRIALS_TERM_ANCHOR_X) * pixelW);
            y = 0.5 + ((((1573 - GLT_TRIALS_TERM_BTN_HALF)) - GLT_TRIALS_TERM_ANCHOR_Y) * pixelH);
            w = 61 * pixelW;
            h = 61 * pixelH;
            tooltip = "Admin";
            action = "['ADMIN'] call GLT_Trials_fnc_terminalDialogButton;";
            show = 0;
        };

        class CloseHotspot: GLT_Trials_Rsc_InvisibleHotspot
        {
            idc = 1604;
            x = 0.5 + (((1655) - GLT_TRIALS_TERM_ANCHOR_X) * pixelW);
            y = 0.5 + (((1517) - GLT_TRIALS_TERM_ANCHOR_Y) * pixelH);
            w = 93 * pixelW;
            h = 96 * pixelH;
            tooltip = "Close";
            action = "['CLOSE'] call GLT_Trials_fnc_terminalDialogButton;";
            show = 1;
        };

        class PrevPageHotspot: GLT_Trials_Rsc_InvisibleHotspot
        {
            idc = 1605;
            x = 0.5 + ((((GLT_TRIALS_TERM_BTN_CX_PREV - GLT_TRIALS_TERM_BTN_HALF)) - GLT_TRIALS_TERM_ANCHOR_X) * pixelW);
            y = 0.5 + ((((GLT_TRIALS_TERM_BTN_CY - GLT_TRIALS_TERM_BTN_HALF)) - GLT_TRIALS_TERM_ANCHOR_Y) * pixelH);
            w = 61 * pixelW;
            h = 61 * pixelH;
            tooltip = "Previous page";
            action = "['PREV'] call GLT_Trials_fnc_terminalDialogButton;";
            show = 1;
        };

        class NextPageHotspot: GLT_Trials_Rsc_InvisibleHotspot
        {
            idc = 1606;
            x = 0.5 + ((((GLT_TRIALS_TERM_BTN_CX_NEXT - GLT_TRIALS_TERM_BTN_HALF)) - GLT_TRIALS_TERM_ANCHOR_X) * pixelW);
            y = 0.5 + ((((GLT_TRIALS_TERM_BTN_CY - GLT_TRIALS_TERM_BTN_HALF)) - GLT_TRIALS_TERM_ANCHOR_Y) * pixelH);
            w = 61 * pixelW;
            h = 61 * pixelH;
            tooltip = "Next page";
            action = "['NEXT'] call GLT_Trials_fnc_terminalDialogButton;";
            show = 1;
        };

        // Strip image labels: shared GLT_TRIALS_TERM_STRIP_LABEL_* in cfgGLT_Trials_RscCommon.hpp; x = BTN_CX minus CX nudge (left-aligned PAA).
        class TerminalHintActive: RscPicture
        {
            idc = 1700;
            text = "\z\GLT\addons\GLT_Core\ui\label_active.paa";
            x = 0.5 + ((((GLT_TRIALS_TERM_BTN_CX_ACTIVE - GLT_TRIALS_TERM_STRIP_LABEL_CX_NUDGE_TEX)) - GLT_TRIALS_TERM_ANCHOR_X) * pixelW);
            y = 0.5 + ((GLT_TRIALS_TERM_STRIP_LABEL_TOP_TEX - GLT_TRIALS_TERM_ANCHOR_Y) * pixelH);
            w = GLT_TRIALS_TERM_STRIP_LABEL_PICT_W * pixelW;
            h = GLT_TRIALS_TERM_STRIP_LABEL_PICT_H * pixelH;
            color[] = {1, 1, 1, 1};
        };

        class TerminalHintBoard: RscPicture
        {
            idc = 1701;
            text = "\z\GLT\addons\GLT_Core\ui\label_recent.paa";
            x = 0.5 + ((((GLT_TRIALS_TERM_BTN_CX_BOARD - GLT_TRIALS_TERM_STRIP_LABEL_CX_NUDGE_TEX)) - GLT_TRIALS_TERM_ANCHOR_X) * pixelW);
            y = 0.5 + ((GLT_TRIALS_TERM_STRIP_LABEL_TOP_TEX - GLT_TRIALS_TERM_ANCHOR_Y) * pixelH);
            w = GLT_TRIALS_TERM_STRIP_LABEL_PICT_W * pixelW;
            h = GLT_TRIALS_TERM_STRIP_LABEL_PICT_H * pixelH;
            color[] = {1, 1, 1, 1};
        };

        class TerminalHintTrialPick: RscPicture
        {
            idc = 1704;
            text = "\z\GLT\addons\GLT_Core\ui\label_leaderboard.paa";
            x = 0.5 + ((((GLT_TRIALS_TERM_BTN_CX_TRIALPICK - GLT_TRIALS_TERM_STRIP_LABEL_CX_NUDGE_TEX)) - GLT_TRIALS_TERM_ANCHOR_X) * pixelW);
            y = 0.5 + ((GLT_TRIALS_TERM_STRIP_LABEL_TOP_TEX - GLT_TRIALS_TERM_ANCHOR_Y) * pixelH);
            w = GLT_TRIALS_TERM_STRIP_LABEL_PICT_W * pixelW;
            h = GLT_TRIALS_TERM_STRIP_LABEL_PICT_H * pixelH;
            color[] = {1, 1, 1, 1};
        };

        class TerminalHintAdmin: RscPicture
        {
            idc = 1705;
            text = "\z\GLT\addons\GLT_Core\ui\label_admin.paa";
            x = 0.5 + ((((1160 - GLT_TRIALS_TERM_STRIP_LABEL_CX_NUDGE_TEX)) - GLT_TRIALS_TERM_ANCHOR_X) * pixelW);
            y = 0.5 + ((GLT_TRIALS_TERM_STRIP_LABEL_TOP_TEX - GLT_TRIALS_TERM_ANCHOR_Y) * pixelH);
            w = GLT_TRIALS_TERM_STRIP_LABEL_PICT_W * pixelW;
            h = GLT_TRIALS_TERM_STRIP_LABEL_PICT_H * pixelH;
            color[] = {1, 1, 1, 1};
            show = 0;
        };

        class TerminalHintPrev: RscPicture
        {
            idc = 1702;
            text = "\z\GLT\addons\GLT_Core\ui\label_prev.paa";
            x = 0.5 + ((((GLT_TRIALS_TERM_BTN_CX_PREV - GLT_TRIALS_TERM_STRIP_LABEL_CX_NUDGE_TEX)) - GLT_TRIALS_TERM_ANCHOR_X) * pixelW);
            y = 0.5 + ((GLT_TRIALS_TERM_STRIP_LABEL_TOP_TEX - GLT_TRIALS_TERM_ANCHOR_Y) * pixelH);
            w = GLT_TRIALS_TERM_STRIP_LABEL_PICT_W * pixelW;
            h = GLT_TRIALS_TERM_STRIP_LABEL_PICT_H * pixelH;
            color[] = {1, 1, 1, 1};
        };

        class TerminalHintNext: RscPicture
        {
            idc = 1703;
            text = "\z\GLT\addons\GLT_Core\ui\label_next.paa";
            x = 0.5 + ((((GLT_TRIALS_TERM_BTN_CX_NEXT - GLT_TRIALS_TERM_STRIP_LABEL_CX_NUDGE_TEX)) - GLT_TRIALS_TERM_ANCHOR_X) * pixelW);
            y = 0.5 + ((GLT_TRIALS_TERM_STRIP_LABEL_TOP_TEX - GLT_TRIALS_TERM_ANCHOR_Y) * pixelH);
            w = GLT_TRIALS_TERM_STRIP_LABEL_PICT_W * pixelW;
            h = GLT_TRIALS_TERM_STRIP_LABEL_PICT_H * pixelH;
            color[] = {1, 1, 1, 1};
        };
    };
};

// Eden editor objects/helpers
#include "cfgTimeTrial_Core.hpp"


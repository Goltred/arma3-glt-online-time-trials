class CfgPatches
{
    class GLT_Core
    {
        units[] = {};
        weapons[] = {};
        version = "1.1.0";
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
            class initSettings
            {
                preInit = 1;
            };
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
            class setEnabled {};
            class setEnabledClient {};
            class ensureTickLoop {};
            class shutdownDisabled {};
        };

        class Register
        {
            file = "\z\GLT\addons\GLT_Core\fnc\Register";
            class registerTrial {};
            class collectSegmentTrialIds {};
            class collectSegmentObjectsForTrialMeta {};
            class resolveTrialMetaObject {};
            class resolveSegmentCourseObject {};
            class applyInvertedSlingSegmentSwap {};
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
            class segmentSlingLogicalHudType {};
            class segmentSlingDeliverShapeFromInvPickupRow {};
            class segmentSlingPickupSegFromInvDeliverRow {};
            class isDestroyTargetComplete {};
            class isDestroyInfantryComplete {};
            class segmentWaypointLabel {};
        };

        class Spawn
        {
            file = "\z\GLT\addons\GLT_Core\fnc\Spawn";
            class runSlingCargoOnSegmentEnter {};
            class spawnSlingPickupCargo {};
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
            class destroyObjectiveSmokePosASL {};
            class getHelperLightDimsFromObj {};
            class normalizeHelperLightDims {};
            class numberFromEden {};
            class resolveClientHudRun {};
            class playerIsZeus {};
            class playerIsTrialVehicleController {};
            class findPublicTrialRowById {};
            class vehicleMotionUiKind {};
            class formatElapsedWithMs {};
            class debugLog {};
            class cbaEnabled {};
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
            class terminalRefreshTrialPickList {};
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
            class clearClientRunHud {};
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
            class hideAllCourseObjectsLocal {};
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
    font = GLT_TRIALS_TERM_BODY_FONT;
    sizeEx = GLT_TRIALS_UI_TITLE_SIZEEX;
    shadow = 1;
};

class GLT_Trials_Rsc_TrialUiAccent: RscText
{
    text = "";
    colorText[] = { GLT_TRIALS_UI_ACCENT_TXT };
    colorBackground[] = {0, 0, 0, 0};
    font = GLT_TRIALS_TERM_BODY_FONT;
    sizeEx = GLT_TRIALS_UI_BODY_SIZEEX;
    shadow = 1;
    style = 0;
};

class GLT_Trials_Rsc_InvisibleHotspot: RscButton
{
    text = "";
    period = 0;
    periodFocus = 0;
    periodOver = 0;
    font = GLT_TRIALS_TERM_BODY_FONT;
    sizeEx = GLT_TRIALS_UI_BODY_SIZEEX;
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
            // CfgConvert does not run cpp — use literal safeZone expressions (1500 px art, uniform scale).
            x = "(safeZoneX + safeZoneW * 0.5) + (-750) * ((safeZoneW min safeZoneH) / 1500)";
            y = "(safeZoneY + safeZoneH * 0.5) + (-750) * ((safeZoneW min safeZoneH) / 1500)";
            w = "((safeZoneW min safeZoneH))";
            h = "((safeZoneW min safeZoneH))";
        };

        class ActiveBackdrop: GLT_Trials_Rsc_TabletPanel
        {
            idc = 1010;
            // Anchored to measured screen area from source bezel art (scaled to 1500x1500).
            x = "(safeZoneX + safeZoneW * 0.5) + (-513) * ((safeZoneW min safeZoneH) / 1500)";
            y = "(safeZoneY + safeZoneH * 0.5) + (-306) * ((safeZoneW min safeZoneH) / 1500)";
            w = "(954) * ((safeZoneW min safeZoneH) / 1500)";
            h = "(646) * ((safeZoneW min safeZoneH) / 1500)";
            show = 1;
        };

        class Title: GLT_Trials_Rsc_TrialUiTitle
        {
            idc = 1000;
            x = "(safeZoneX + safeZoneW * 0.5) + (-513) * ((safeZoneW min safeZoneH) / 1500)";
            y = "(safeZoneY + safeZoneH * 0.5) + (-298) * ((safeZoneW min safeZoneH) / 1500)";
            w = "(954) * ((safeZoneW min safeZoneH) / 1500)";
            h = "(40) * ((safeZoneW min safeZoneH) / 1500)";
        };

        class ActionHintLabel: GLT_Trials_Rsc_TrialUiAccent
        {
            idc = 1012;
            // Right-aligned prompt; wide enough so long strings are not clipped on the left.
            // Inner screen x=237..1191 (w=954); keep right edge at 1191.
            x = "(safeZoneX + safeZoneW * 0.5) + (-59) * ((safeZoneW min safeZoneH) / 1500)";
            y = "(safeZoneY + safeZoneH * 0.5) + (200) * ((safeZoneW min safeZoneH) / 1500)";
            w = "(500) * ((safeZoneW min safeZoneH) / 1500)";
            h = "(48) * ((safeZoneW min safeZoneH) / 1500)";
            style = 1; // right-aligned text
        };

        class PageLabel: GLT_Trials_Rsc_TrialUiAccent
        {
            idc = 1013;
            x = "(safeZoneX + safeZoneW * 0.5) + (165) * ((safeZoneW min safeZoneH) / 1500)";
            y = "(safeZoneY + safeZoneH * 0.5) + (-298) * ((safeZoneW min safeZoneH) / 1500)";
            w = "(276) * ((safeZoneW min safeZoneH) / 1500)";
            h = "(40) * ((safeZoneW min safeZoneH) / 1500)";
            style = 1;
        };

        class ActiveSummaryGroup: RscControlsGroup
        {
            idc = 1002;
            x = "(safeZoneX + safeZoneW * 0.5) + (-513) * ((safeZoneW min safeZoneH) / 1500)";
            y = "(safeZoneY + safeZoneH * 0.5) + (-250) * ((safeZoneW min safeZoneH) / 1500)";
            w = "(954) * ((safeZoneW min safeZoneH) / 1500)";
            h = "(514) * ((safeZoneW min safeZoneH) / 1500)";
            show = 0;
            class VScrollbar
            {
                width = 0;
                color[] = {0, 0, 0, 0};
                autoScrollEnabled = 0;
            };
            class HScrollbar
            {
                height = 0;
                color[] = {0, 0, 0, 0};
                autoScrollEnabled = 0;
            };
            class controls
            {
                class ActiveSummary: RscStructuredText
                {
                    idc = 1001;
                    text = "";
                    x = 0;
                    y = 0;
                    w = "(954) * ((safeZoneW min safeZoneH) / 1500)";
                    h = "(514) * ((safeZoneW min safeZoneH) / 1500)";
                    font = GLT_TRIALS_TERM_BODY_FONT;
                    size = GLT_TRIALS_TERM_BODY_STRUCTURED_SIZE;
                    shadow = 0;
                    colorText[] = {1, 1, 1, 1};
                    colorBackground[] = {0, 0, 0, 0};
                    class ScrollBar
                    {
                        color[] = {0, 0, 0, 0};
                        colorActive[] = {0, 0, 0, 0};
                        colorDisabled[] = {0, 0, 0, 0};
                        thumb = "\A3\ui_f\data\gui\cfg\scrollbar\thumb_ca.paa";
                        arrowEmpty = "\A3\ui_f\data\gui\cfg\scrollbar\arrowEmpty_ca.paa";
                        arrowFull = "\A3\ui_f\data\gui\cfg\scrollbar\arrowFull_ca.paa";
                        border = "\A3\ui_f\data\gui\cfg\scrollbar\border_ca.paa";
                        shadow = 0;
                        width = 0;
                        height = 0;
                        scrollSpeed = 0;
                    };
                };
            };
        };

        class TrialList: RscListbox
        {
            idc = 1500;
            x = "(safeZoneX + safeZoneW * 0.5) + (-513) * ((safeZoneW min safeZoneH) / 1500)";
            y = "(safeZoneY + safeZoneH * 0.5) + (-250) * ((safeZoneW min safeZoneH) / 1500)";
            w = "(954) * ((safeZoneW min safeZoneH) / 1500)";
            h = "(514) * ((safeZoneW min safeZoneH) / 1500)";
            onLBSelChanged = "_this call GLT_Trials_fnc_trialMenuOnLBSelChanged;";
            // Let the full-screen backdrop provide the dark panel behind text.
            colorBackground[] = {0, 0, 0, 0};
            colorSelectBackground[] = {0.16, 0.34, 0.24, 0.95};
            colorSelectBackground2[] = {0.16, 0.34, 0.24, 0.95};
            colorScrollbar[] = {0, 0, 0, 0};
            font = GLT_TRIALS_TERM_BODY_FONT;
            sizeEx = GLT_TRIALS_TERM_LISTBOX_SIZEEX;
            shadow = 0;
            color[] = {1, 1, 1, 1};
            colorSelect[] = {1, 1, 1, 1};
            colorSelect2[] = {1, 1, 1, 1};
            class ListScrollBar
            {
                color[] = {0, 0, 0, 0};
                colorActive[] = {0, 0, 0, 0};
                colorDisabled[] = {0, 0, 0, 0};
                thumb = "\A3\ui_f\data\gui\cfg\scrollbar\thumb_ca.paa";
                arrowEmpty = "\A3\ui_f\data\gui\cfg\scrollbar\arrowEmpty_ca.paa";
                arrowFull = "\A3\ui_f\data\gui\cfg\scrollbar\arrowFull_ca.paa";
                border = "\A3\ui_f\data\gui\cfg\scrollbar\border_ca.paa";
                shadow = 0;
                width = 0;
                height = 0;
                scrollSpeed = 0;
            };
        };

        class TrialButton: RscButton
        {
            colorBackground[] = {0.04, 0.11, 0.08, 0.86};
            colorBackgroundActive[] = {0.12, 0.28, 0.20, 0.98};
            colorBackgroundFocused[] = {0.04, 0.11, 0.08, 0.86};
            colorFocused[] = {0.82, 1, 0.87, 1};
            color[] = {0.78, 0.99, 0.83, 1};
            colorActive[] = {0.94, 1, 0.95, 1};
            font = GLT_TRIALS_TERM_BODY_FONT;
            sizeEx = GLT_TRIALS_UI_BODY_SIZEEX;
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
            x = "(safeZoneX + safeZoneW * 0.5) + (581.54) * ((safeZoneW min safeZoneH) / 1500)";
            y = "(safeZoneY + safeZoneH * 0.5) + (-262.2) * ((safeZoneW min safeZoneH) / 1500)";
            w = "(64.45) * ((safeZoneW min safeZoneH) / 1500)";
            h = "(54.2) * ((safeZoneW min safeZoneH) / 1500)";
            tooltip = "Close";
            action = "['CANCEL'] call GLT_Trials_fnc_trialDialogButton;";
            show = 1;
        };

        class TabletUpHotspot: GLT_Trials_Rsc_InvisibleHotspot
        {
            idc = 1611;
            x = "(safeZoneX + safeZoneW * 0.5) + (544.92) * ((safeZoneW min safeZoneH) / 1500)";
            y = "(safeZoneY + safeZoneH * 0.5) + (-190.43) * ((safeZoneW min safeZoneH) / 1500)";
            w = "(55.66) * ((safeZoneW min safeZoneH) / 1500)";
            h = "(39.55) * ((safeZoneW min safeZoneH) / 1500)";
            tooltip = "Previous page";
            action = "['PAGE_UP'] call GLT_Trials_fnc_trialDialogButton;";
            show = 1;
        };

        class TabletDownHotspot: GLT_Trials_Rsc_InvisibleHotspot
        {
            idc = 1612;
            x = "(safeZoneX + safeZoneW * 0.5) + (544.92) * ((safeZoneW min safeZoneH) / 1500)";
            y = "(safeZoneY + safeZoneH * 0.5) + (-93.75) * ((safeZoneW min safeZoneH) / 1500)";
            w = "(55.66) * ((safeZoneW min safeZoneH) / 1500)";
            h = "(38.09) * ((safeZoneW min safeZoneH) / 1500)";
            tooltip = "Next page";
            action = "['PAGE_DOWN'] call GLT_Trials_fnc_trialDialogButton;";
            show = 1;
        };

        class TabletOkHotspot: GLT_Trials_Rsc_InvisibleHotspot
        {
            idc = 1613;
            x = "(safeZoneX + safeZoneW * 0.5) + (500.98) * ((safeZoneW min safeZoneH) / 1500)";
            y = "(safeZoneY + safeZoneH * 0.5) + (200.68) * ((safeZoneW min safeZoneH) / 1500)";
            w = "(62.99) * ((safeZoneW min safeZoneH) / 1500)";
            h = "(42.48) * ((safeZoneW min safeZoneH) / 1500)";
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
    onUnload = "GLT_Trials_terminalViewActive = false; missionNamespace setVariable ['GLT_Trials_terminalMode', 'LEADERBOARD']; missionNamespace setVariable ['GLT_Trials_terminalObject', objNull]; missionNamespace setVariable ['GLT_Trials_terminalLbContext', 'RECENT']; missionNamespace setVariable ['GLT_Trials_terminalLbTrialId', '']; missionNamespace setVariable ['GLT_Trials_terminalTrialPickIdx', 0]; missionNamespace setVariable ['GLT_Trials_terminalTrialPickIdxLocal', -1]; missionNamespace setVariable ['GLT_Trials_terminalTrialPickPopulateLock', false]; missionNamespace setVariable ['GLT_Trials_terminalAdminUiToken', 0]; missionNamespace setVariable ['GLT_Trials_terminalLastBodyStr', '']; missionNamespace setVariable ['GLT_Trials_terminalLastBodyHidden', false]; missionNamespace setVariable ['GLT_Trials_terminalLastLbCtx', 'RECENT']; missionNamespace setVariable ['GLT_Trials_terminalIsZeus', false]; missionNamespace setVariable ['GLT_Trials_terminalAdminPendingReturnToken', 0]; missionNamespace setVariable ['GLT_Trials_terminalServerTickSnapshot', nil];";

    class controls
    {
        // Dark panel behind transparent screen (slightly larger than clear aperture; see cfgGLT_Trials_RscCommon.hpp).
        class TerminalScreenBackdrop: GLT_Trials_Rsc_TabletPanel
        {
            idc = 1200;
            x = "(safeZoneX + safeZoneW * 0.5) + (-754) * ((safeZoneW min safeZoneH) / 2048)";
            y = "(safeZoneY + safeZoneH * 0.5) + (-440) * ((safeZoneW min safeZoneH) / 2048)";
            w = "(1508) * ((safeZoneW min safeZoneH) / 2048)";
            h = "(880) * ((safeZoneW min safeZoneH) / 2048)";
            // Selector tablet keeps GLT_TRIALS_UI_PANEL_BG (0.86); terminal PAA is transparent — block world bleed-through.
            colorBackground[] = { GLT_TRIALS_UI_TERMINAL_PANEL_BG_OPAQUE };
            show = 1;
        };

        class Body: RscStructuredText
        {
            idc = 1101;
            text = "";
            x = "(safeZoneX + safeZoneW * 0.5) + (-726) * ((safeZoneW min safeZoneH) / 2048)";
            y = "(safeZoneY + safeZoneH * 0.5) + (-368) * ((safeZoneW min safeZoneH) / 2048)";
            w = "(1452) * ((safeZoneW min safeZoneH) / 2048)";
            h = "(580) * ((safeZoneW min safeZoneH) / 2048)";
            // Explicit stack shared with TrialSelectList — avoids implicit default vs Etelka mismatch.
            font = GLT_TRIALS_TERM_BODY_FONT;
            size = GLT_TRIALS_TERM_BODY_STRUCTURED_SIZE;
            shadow = 0;
            colorText[] = { 1, 1, 1, 1 };
            colorBackground[] = { GLT_TRIALS_UI_TERMINAL_PANEL_BG_OPAQUE };
            // Pagination only: hide overflow scrollbar (rows-per-page must still fit content).
            class ScrollBar
            {
                color[] = {0, 0, 0, 0};
                colorActive[] = {0, 0, 0, 0};
                colorDisabled[] = {0, 0, 0, 0};
                thumb = "\A3\ui_f\data\gui\cfg\scrollbar\thumb_ca.paa";
                arrowEmpty = "\A3\ui_f\data\gui\cfg\scrollbar\arrowEmpty_ca.paa";
                arrowFull = "\A3\ui_f\data\gui\cfg\scrollbar\arrowFull_ca.paa";
                border = "\A3\ui_f\data\gui\cfg\scrollbar\border_ca.paa";
                shadow = 0;
                width = 0;
                height = 0;
                scrollSpeed = 0;
            };
        };

        class TrialSelectList: RscListbox
        {
            idc = 1501;
            x = "(safeZoneX + safeZoneW * 0.5) + (-726) * ((safeZoneW min safeZoneH) / 2048)";
            y = "(safeZoneY + safeZoneH * 0.5) + (-368) * ((safeZoneW min safeZoneH) / 2048)";
            w = "(1452) * ((safeZoneW min safeZoneH) / 2048)";
            h = "(580) * ((safeZoneW min safeZoneH) / 2048)";
            colorBackground[] = { GLT_TRIALS_UI_TERMINAL_PANEL_BG_OPAQUE };
            colorSelectBackground[] = {0.16, 0.34, 0.24, 0.95};
            colorSelectBackground2[] = {0.16, 0.34, 0.24, 0.95};
            colorScrollbar[] = {0, 0, 0, 0};
            font = GLT_TRIALS_TERM_BODY_FONT;
            sizeEx = GLT_TRIALS_TERM_LISTBOX_SIZEEX;
            shadow = 0;
            // Match Recent body lines (#ffffff in SQF); selection stays white on green row tint.
            color[] = {1, 1, 1, 1};
            colorSelect[] = {1, 1, 1, 1};
            colorSelect2[] = {1, 1, 1, 1};
            class ListScrollBar
            {
                color[] = {0, 0, 0, 0};
                colorActive[] = {0, 0, 0, 0};
                colorDisabled[] = {0, 0, 0, 0};
                thumb = "\A3\ui_f\data\gui\cfg\scrollbar\thumb_ca.paa";
                arrowEmpty = "\A3\ui_f\data\gui\cfg\scrollbar\arrowEmpty_ca.paa";
                arrowFull = "\A3\ui_f\data\gui\cfg\scrollbar\arrowFull_ca.paa";
                border = "\A3\ui_f\data\gui\cfg\scrollbar\border_ca.paa";
                shadow = 0;
                width = 0;
                height = 0;
                scrollSpeed = 0;
            };
            show = 0;
            onLBSelChanged = "private _idx = _this select 1; if (_idx < 0) exitWith {}; if (missionNamespace getVariable ['GLT_Trials_terminalTrialPickPopulateLock', false]) exitWith {}; missionNamespace setVariable ['GLT_Trials_terminalTrialPickIdxLocal', _idx]; ['SELECT_TRIAL'] call GLT_Trials_fnc_terminalDialogButton;";
        };

        class Title: GLT_Trials_Rsc_TrialUiTitle
        {
            idc = 1100;
            text = "Time Trials Terminal";
            x = "(safeZoneX + safeZoneW * 0.5) + (-726) * ((safeZoneW min safeZoneH) / 2048)";
            y = "(safeZoneY + safeZoneH * 0.5) + (-412) * ((safeZoneW min safeZoneH) / 2048)";
            w = "(1452) * ((safeZoneW min safeZoneH) / 2048)";
            h = "(40) * ((safeZoneW min safeZoneH) / 2048)";
        };

        class PageInfo: GLT_Trials_Rsc_TrialUiAccent
        {
            idc = 1102;
            text = "Page 1 / 1";
            x = "(safeZoneX + safeZoneW * 0.5) + (450) * ((safeZoneW min safeZoneH) / 2048)";
            y = "(safeZoneY + safeZoneH * 0.5) + (-412) * ((safeZoneW min safeZoneH) / 2048)";
            w = "(276) * ((safeZoneW min safeZoneH) / 2048)";
            h = "(40) * ((safeZoneW min safeZoneH) / 2048)";
            style = 1;
        };

        class TerminalBezel: RscPicture
        {
            idc = 1201;
            text = "\z\GLT\addons\GLT_Core\ui\screen_bezel_ca.paa";
            x = "(safeZoneX + safeZoneW * 0.5) + (-1026) * ((safeZoneW min safeZoneH) / 2048)";
            y = "(safeZoneY + safeZoneH * 0.5) + (-1004) * ((safeZoneW min safeZoneH) / 2048)";
            w = "(2048) * ((safeZoneW min safeZoneH) / 2048)";
            h = "(2048) * ((safeZoneW min safeZoneH) / 2048)";
        };

        // Hotspots before hint labels so invisible buttons do not paint over text; hints listed last draw on top (clicks still hit buttons first in hit-test order may vary — RscText usually does not eat clicks).
        class LiveHotspot: GLT_Trials_Rsc_InvisibleHotspot
        {
            idc = 1602;
            x = "(safeZoneX + safeZoneW * 0.5) + (-375.5) * ((safeZoneW min safeZoneH) / 2048)";
            y = "(safeZoneY + safeZoneH * 0.5) + (538.5) * ((safeZoneW min safeZoneH) / 2048)";
            w = "(61) * ((safeZoneW min safeZoneH) / 2048)";
            h = "(61) * ((safeZoneW min safeZoneH) / 2048)";
            tooltip = "Active runs";
            action = "['LIVE'] call GLT_Trials_fnc_terminalDialogButton;";
            show = 1;
        };

        class LeaderboardHotspot: GLT_Trials_Rsc_InvisibleHotspot
        {
            idc = 1603;
            x = "(safeZoneX + safeZoneW * 0.5) + (-278.5) * ((safeZoneW min safeZoneH) / 2048)";
            y = "(safeZoneY + safeZoneH * 0.5) + (538.5) * ((safeZoneW min safeZoneH) / 2048)";
            w = "(61) * ((safeZoneW min safeZoneH) / 2048)";
            h = "(61) * ((safeZoneW min safeZoneH) / 2048)";
            tooltip = "Recent runs";
            action = "['RECENT'] call GLT_Trials_fnc_terminalDialogButton;";
            show = 1;
        };

        class TrialPickHotspot: GLT_Trials_Rsc_InvisibleHotspot
        {
            idc = 1607;
            x = "(safeZoneX + safeZoneW * 0.5) + (-182.5) * ((safeZoneW min safeZoneH) / 2048)";
            y = "(safeZoneY + safeZoneH * 0.5) + (538.5) * ((safeZoneW min safeZoneH) / 2048)";
            w = "(61) * ((safeZoneW min safeZoneH) / 2048)";
            h = "(61) * ((safeZoneW min safeZoneH) / 2048)";
            tooltip = "Leaderboards";
            action = "['LEADERBOARD'] call GLT_Trials_fnc_terminalDialogButton;";
            show = 1;
        };

        class AdminHotspot: GLT_Trials_Rsc_InvisibleHotspot
        {
            idc = 1608;
            x = "(safeZoneX + safeZoneW * 0.5) + (103.5) * ((safeZoneW min safeZoneH) / 2048)";
            y = "(safeZoneY + safeZoneH * 0.5) + (538.5) * ((safeZoneW min safeZoneH) / 2048)";
            w = "(61) * ((safeZoneW min safeZoneH) / 2048)";
            h = "(61) * ((safeZoneW min safeZoneH) / 2048)";
            tooltip = "Admin";
            action = "['ADMIN'] call GLT_Trials_fnc_terminalDialogButton;";
            show = 0;
        };

        class CloseHotspot: GLT_Trials_Rsc_InvisibleHotspot
        {
            idc = 1604;
            x = "(safeZoneX + safeZoneW * 0.5) + (629) * ((safeZoneW min safeZoneH) / 2048)";
            y = "(safeZoneY + safeZoneH * 0.5) + (513) * ((safeZoneW min safeZoneH) / 2048)";
            w = "(93) * ((safeZoneW min safeZoneH) / 2048)";
            h = "(96) * ((safeZoneW min safeZoneH) / 2048)";
            tooltip = "Close";
            action = "['CLOSE'] call GLT_Trials_fnc_terminalDialogButton;";
            show = 1;
        };

        class PrevPageHotspot: GLT_Trials_Rsc_InvisibleHotspot
        {
            idc = 1605;
            x = "(safeZoneX + safeZoneW * 0.5) + (198.5) * ((safeZoneW min safeZoneH) / 2048)";
            y = "(safeZoneY + safeZoneH * 0.5) + (538.5) * ((safeZoneW min safeZoneH) / 2048)";
            w = "(61) * ((safeZoneW min safeZoneH) / 2048)";
            h = "(61) * ((safeZoneW min safeZoneH) / 2048)";
            tooltip = "Previous page";
            action = "['PREV'] call GLT_Trials_fnc_terminalDialogButton;";
            show = 1;
        };

        class NextPageHotspot: GLT_Trials_Rsc_InvisibleHotspot
        {
            idc = 1606;
            x = "(safeZoneX + safeZoneW * 0.5) + (294.5) * ((safeZoneW min safeZoneH) / 2048)";
            y = "(safeZoneY + safeZoneH * 0.5) + (538.5) * ((safeZoneW min safeZoneH) / 2048)";
            w = "(61) * ((safeZoneW min safeZoneH) / 2048)";
            h = "(61) * ((safeZoneW min safeZoneH) / 2048)";
            tooltip = "Next page";
            action = "['NEXT'] call GLT_Trials_fnc_terminalDialogButton;";
            show = 1;
        };

        // Strip image labels: shared GLT_TRIALS_TERM_STRIP_LABEL_* in cfgGLT_Trials_RscCommon.hpp; x = BTN_CX minus CX nudge (left-aligned PAA).
        class TerminalHintActive: RscPicture
        {
            idc = 1700;
            text = "\z\GLT\addons\GLT_Core\ui\label_active.paa";
            x = "(safeZoneX + safeZoneW * 0.5) + (-373) * ((safeZoneW min safeZoneH) / 2048)";
            y = "(safeZoneY + safeZoneH * 0.5) + (259) * ((safeZoneW min safeZoneH) / 2048)";
            w = "(160) * ((safeZoneW min safeZoneH) / 2048)";
            h = "(180) * ((safeZoneW min safeZoneH) / 2048)";
            color[] = {1, 1, 1, 1};
        };

        class TerminalHintBoard: RscPicture
        {
            idc = 1701;
            text = "\z\GLT\addons\GLT_Core\ui\label_recent.paa";
            x = "(safeZoneX + safeZoneW * 0.5) + (-276) * ((safeZoneW min safeZoneH) / 2048)";
            y = "(safeZoneY + safeZoneH * 0.5) + (259) * ((safeZoneW min safeZoneH) / 2048)";
            w = "(160) * ((safeZoneW min safeZoneH) / 2048)";
            h = "(180) * ((safeZoneW min safeZoneH) / 2048)";
            color[] = {1, 1, 1, 1};
        };

        class TerminalHintTrialPick: RscPicture
        {
            idc = 1704;
            text = "\z\GLT\addons\GLT_Core\ui\label_leaderboard.paa";
            x = "(safeZoneX + safeZoneW * 0.5) + (-180) * ((safeZoneW min safeZoneH) / 2048)";
            y = "(safeZoneY + safeZoneH * 0.5) + (259) * ((safeZoneW min safeZoneH) / 2048)";
            w = "(160) * ((safeZoneW min safeZoneH) / 2048)";
            h = "(180) * ((safeZoneW min safeZoneH) / 2048)";
            color[] = {1, 1, 1, 1};
        };

        class TerminalHintAdmin: RscPicture
        {
            idc = 1705;
            text = "\z\GLT\addons\GLT_Core\ui\label_admin.paa";
            x = "(safeZoneX + safeZoneW * 0.5) + (106) * ((safeZoneW min safeZoneH) / 2048)";
            y = "(safeZoneY + safeZoneH * 0.5) + (259) * ((safeZoneW min safeZoneH) / 2048)";
            w = "(160) * ((safeZoneW min safeZoneH) / 2048)";
            h = "(180) * ((safeZoneW min safeZoneH) / 2048)";
            color[] = {1, 1, 1, 1};
            show = 0;
        };

        class TerminalHintPrev: RscPicture
        {
            idc = 1702;
            text = "\z\GLT\addons\GLT_Core\ui\label_prev.paa";
            x = "(safeZoneX + safeZoneW * 0.5) + (201) * ((safeZoneW min safeZoneH) / 2048)";
            y = "(safeZoneY + safeZoneH * 0.5) + (259) * ((safeZoneW min safeZoneH) / 2048)";
            w = "(160) * ((safeZoneW min safeZoneH) / 2048)";
            h = "(180) * ((safeZoneW min safeZoneH) / 2048)";
            color[] = {1, 1, 1, 1};
        };

        class TerminalHintNext: RscPicture
        {
            idc = 1703;
            text = "\z\GLT\addons\GLT_Core\ui\label_next.paa";
            x = "(safeZoneX + safeZoneW * 0.5) + (297) * ((safeZoneW min safeZoneH) / 2048)";
            y = "(safeZoneY + safeZoneH * 0.5) + (259) * ((safeZoneW min safeZoneH) / 2048)";
            w = "(160) * ((safeZoneW min safeZoneH) / 2048)";
            h = "(180) * ((safeZoneW min safeZoneH) / 2048)";
            color[] = {1, 1, 1, 1};
        };

        // After strip hints: admin RscButtons must stay topmost so focused Body (1101) cannot paint over them; y is adjusted in fn_terminalApplyScreenContent.sqf.
        class AdminClearButton: RscButton
        {
            idc = 1610;
            text = "Clear Stored Data";
            x = "(safeZoneX + safeZoneW * 0.5) + (-726) * ((safeZoneW min safeZoneH) / 2048)";
            y = "(safeZoneY + safeZoneH * 0.5) + (-224) * ((safeZoneW min safeZoneH) / 2048)";
            w = "(360) * ((safeZoneW min safeZoneH) / 2048)";
            h = "(48) * ((safeZoneW min safeZoneH) / 2048)";
            font = GLT_TRIALS_TERM_BODY_FONT;
            sizeEx = GLT_TRIALS_UI_BODY_SIZEEX;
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
            x = "(safeZoneX + safeZoneW * 0.5) + (-726) * ((safeZoneW min safeZoneH) / 2048)";
            y = "(safeZoneY + safeZoneH * 0.5) + (-224) * ((safeZoneW min safeZoneH) / 2048)";
            w = "(148) * ((safeZoneW min safeZoneH) / 2048)";
            h = "(48) * ((safeZoneW min safeZoneH) / 2048)";
            font = GLT_TRIALS_TERM_BODY_FONT;
            sizeEx = GLT_TRIALS_UI_BODY_SIZEEX;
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
            x = "(safeZoneX + safeZoneW * 0.5) + (-566) * ((safeZoneW min safeZoneH) / 2048)";
            y = "(safeZoneY + safeZoneH * 0.5) + (-224) * ((safeZoneW min safeZoneH) / 2048)";
            w = "(148) * ((safeZoneW min safeZoneH) / 2048)";
            h = "(48) * ((safeZoneW min safeZoneH) / 2048)";
            font = GLT_TRIALS_TERM_BODY_FONT;
            sizeEx = GLT_TRIALS_UI_BODY_SIZEEX;
            colorBackground[] = { GLT_TRIALS_UI_BTN_GREEN_BG };
            colorBackgroundActive[] = { GLT_TRIALS_UI_BTN_GREEN_BG_ACTIVE };
            colorFocused[] = { GLT_TRIALS_UI_BTN_GREEN_BG_FOCUS };
            colorDisabled[] = { GLT_TRIALS_UI_BTN_GREEN_BG_DISABLED };
            color[] = { GLT_TRIALS_UI_BTN_GREEN_TEXT };
            colorActive[] = { GLT_TRIALS_UI_BTN_GREEN_TEXT_ACTIVE };
            action = "['ADMIN_CONFIRM_NO'] call GLT_Trials_fnc_terminalDialogButton;";
            show = 0;
        };
    };
};

// Eden editor objects/helpers
#include "cfgTimeTrial_Core.hpp"


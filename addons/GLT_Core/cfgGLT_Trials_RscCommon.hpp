// Shared UI constants for trial selector (88000) and terminal (88100) Rsc displays.
// Use in config.cpp preprocessor expressions only (comma-separated tuple members).
// Layout x/y/w/h for those displays are literal quoted safeZone expressions in config.cpp — AddonBuilder CfgConvert does not run C preprocessor on config sources.

#define GLT_TRIALS_UI_PANEL_BG 0.01, 0.04, 0.03, 0.86
// Terminal bezel art has transparent regions; use full alpha so the mission never shows through.
#define GLT_TRIALS_UI_TERMINAL_PANEL_BG_OPAQUE 0.01, 0.04, 0.03, 1
#define GLT_TRIALS_UI_HOTSPOT_FLASH 0.12, 0.28, 0.20, 0.35
#define GLT_TRIALS_UI_TITLE_TXT 0.72, 0.98, 0.78, 1
#define GLT_TRIALS_UI_ACCENT_TXT 0.35, 0.95, 0.98, 1

// Body readout + list rows: terminal (88100 Body 1101 / TrialSelectList 1501) and selector (88000 ActiveSummary 1001 / TrialList 1500).
// Same stack as typical Arma RscStructuredText default (not Etelka). Listbox sizeEx tuned vs Body `size` for `<t size='0.85'>` in SQF.
#define GLT_TRIALS_TERM_BODY_FONT "RobotoCondensedLight"
// ~+4pt vs prior 0.038; keep terminal Body + selector ActiveSummary in sync.
#define GLT_TRIALS_TERM_BODY_STRUCTURED_SIZE 0.043
// Body-sized controls: list rows, page labels, accent RscText, admin buttons, hotspots (TrialUiAccent stack).
#define GLT_TRIALS_UI_BODY_SIZEEX (25 * pixelH)
#define GLT_TRIALS_TERM_LISTBOX_SIZEEX GLT_TRIALS_UI_BODY_SIZEEX
// Title bars only (TrialUiTitle): slightly larger than body; keep GLT_TRIALS_UI_TITLE_TXT color in config bases.
#define GLT_TRIALS_UI_TITLE_SIZEEX (29 * pixelH)

// Terminal bezel (screen_bezel_ca.paa): texture space, center of clear aperture = display center.
#define GLT_TRIALS_TERM_TEX_W 2048
#define GLT_TRIALS_TERM_TEX_H 2048
#define GLT_TRIALS_TERM_ANCHOR_X 1026
#define GLT_TRIALS_TERM_ANCHOR_Y 1004
// Clear hole corners (top-left / bottom-right) in source pixels; backdrop is outset by this margin.
#define GLT_TRIALS_TERM_HOLE_L 284
#define GLT_TRIALS_TERM_HOLE_R 1768
#define GLT_TRIALS_TERM_HOLE_T 576
#define GLT_TRIALS_TERM_HOLE_B 1432
#define GLT_TRIALS_TERM_BACKDROP_OUTSET 12
// Reserved inside bottom of clear hole (above inner bottom HOLE_B-16) so soft-key labels stay on-screen; Body/Listbox `h` shrink by this.
#define GLT_TRIALS_TERM_LABEL_STRIP_H_TEX 200
// Vertical span (bezel texels) of RscDisplayGLT_Trials_Terminal Body / listbox — same as their `h` in config.cpp.
#define GLT_TRIALS_TERM_BODY_CONTENT_H_TEX (((GLT_TRIALS_TERM_HOLE_B - 16) - (GLT_TRIALS_TERM_HOLE_T + 16 + 44)) - GLT_TRIALS_TERM_LABEL_STRIP_H_TEX)
// Paging estimates for GLT_Trials_fnc_terminalRowsPerPage.sqf (must stay in sync): body ~580 texels tall vs *_LINE_H_TEX / *_BLOCK_H_TEX.
// Pessimistic line block for Recent / per-trial StructuredText (0.85 + <br/>); avoids scrollbar when names wrap slightly.
#define GLT_TRIALS_TERM_LB_LINE_H_TEX 38
// Listbox trial picker row height estimate (Roboto + selection row); keep fn_terminalRowsPerPage in sync.
#define GLT_TRIALS_TERM_TRIAL_PICK_LINE_H_TEX 52
#define GLT_TRIALS_TERM_LIVE_RUN_BLOCK_H_TEX 88
// Terminal bottom soft keys (bezel texels): centers from layout spec; top = cy - 30.5
#define GLT_TRIALS_TERM_BTN_CX_ACTIVE 681
#define GLT_TRIALS_TERM_BTN_CX_BOARD 778
#define GLT_TRIALS_TERM_BTN_CX_TRIALPICK 874
#define GLT_TRIALS_TERM_BTN_CX_PREV 1255
#define GLT_TRIALS_TERM_BTN_CX_NEXT 1351
#define GLT_TRIALS_TERM_BTN_CY 1573
#define GLT_TRIALS_TERM_BTN_HALF 30.5
// Strip image labels (left-aligned PAA): shared y/w/h — tweak once for all; each control sets x from its GLT_TRIALS_TERM_BTN_CX_*.
#define GLT_TRIALS_TERM_STRIP_LABEL_PICT_W 160
#define GLT_TRIALS_TERM_STRIP_LABEL_PICT_H 180
// Gap (texels) between picture bottom and inner hole bottom (HOLE_B-16). Negative pushes slightly into bezel so labels visually touch the edge.
#define GLT_TRIALS_TERM_STRIP_LABEL_BOTTOM_INSET -49
// Positive: subtract from strip TOP in texels (moves RscPicture strip labels up on screen). Tune with RscDisplayGLT_Trials_Terminal TerminalHint* `y` delta in config.cpp (must equal TOP_TEX - GLT_TRIALS_TERM_ANCHOR_Y).
#define GLT_TRIALS_TERM_STRIP_LABEL_Y_ADJUST_TEX 22
// Subtract from BTN_CX_* for control left edge (same units as layout texels). Increase to move labels left (first letter toward button center for left-aligned art).
#define GLT_TRIALS_TERM_STRIP_LABEL_CX_NUDGE_TEX 28
#define GLT_TRIALS_TERM_STRIP_LABEL_TOP_TEX ((GLT_TRIALS_TERM_HOLE_B - 16 - GLT_TRIALS_TERM_STRIP_LABEL_BOTTOM_INSET - GLT_TRIALS_TERM_STRIP_LABEL_PICT_H) - GLT_TRIALS_TERM_STRIP_LABEL_Y_ADJUST_TEX)
// Admin terminal RscButtons: left edge aligns with Body inner margin; default y (ROW1_TOP_TEX) is overridden in fn_terminalApplyScreenContent.sqf from Body text height.
#define GLT_TRIALS_TERM_ADMIN_BTN_LEFT_TEX (GLT_TRIALS_TERM_HOLE_L + 16)
#define GLT_TRIALS_TERM_ADMIN_BTN_W_WIDE 360
#define GLT_TRIALS_TERM_ADMIN_BTN_W_COMPACT 148
#define GLT_TRIALS_TERM_ADMIN_BTN_H 48
#define GLT_TRIALS_TERM_ADMIN_BTN_GAP_TEX 12
#define GLT_TRIALS_TERM_ADMIN_BTN_ROW1_TOP_TEX (GLT_TRIALS_TERM_HOLE_T + 16 + 44 + 144)
// Texels from Body content top (HOLE_T+16+44) to default first admin button row — keep in sync with ROW1_TOP_TEX offset used as SQF fallback.
#define GLT_TRIALS_TERM_ADMIN_BTN_DEFAULT_ROW_OFFSET_TEX 144
// Button chrome (green panel; readable on terminal black)
#define GLT_TRIALS_UI_BTN_GREEN_BG 0.10, 0.28, 0.16, 0.95
#define GLT_TRIALS_UI_BTN_GREEN_BG_ACTIVE 0.14, 0.42, 0.24, 1
#define GLT_TRIALS_UI_BTN_GREEN_BG_FOCUS 0.12, 0.36, 0.20, 1
#define GLT_TRIALS_UI_BTN_GREEN_BG_DISABLED 0.05, 0.10, 0.06, 0.55
#define GLT_TRIALS_UI_BTN_GREEN_TEXT 0.88, 0.98, 0.90, 1
#define GLT_TRIALS_UI_BTN_GREEN_TEXT_ACTIVE 1, 1, 1, 1

/*
    GLT_Trials_fnc_terminalRowsPerPage
    Terminal list paging: how many items fit in the Body region (88100).

    Params: [_mode]
      Supported: "LIVE", "LEADERBOARD_RECENT", "LEADERBOARD_PER_TRIAL", "LEADERBOARD_TRIAL_PICK"
    Returns: scalar — rows per page for the requested terminal context

    Body height in bezel texels must match GLT_TRIALS_TERM_BODY_CONTENT_H_TEX in cfgGLT_Trials_RscCommon.hpp
    and RscDisplayGLT_Trials_Terminal Body `h` in config.cpp (hole inner height minus GLT_TRIALS_TERM_LABEL_STRIP_H_TEX).

    Estimates (texels per item, same coordinate system as the 2048 layout):
    - LEADERBOARD (StructuredText): one line size 0.85 + <br/> — use GLT_TRIALS_TERM_LB_LINE_H_TEX (slightly pessimistic for wrap/long names).
    - TRIAL_PICK (Listbox): row height for Roboto list sizeEx — use GLT_TRIALS_TERM_TRIAL_PICK_LINE_H_TEX (pessimistic vs engine row metrics).
    - LIVE: three lines (0.88/0.8) + spacing per run in updateTerminalScreens ≈ GLT_TRIALS_TERM_LIVE_RUN_BLOCK_H_TEX (76) → floor(_bodyHTex/76) runs.
*/

params [["_mode", "LIVE"]];

private _m = toUpper _mode;
// = GLT_TRIALS_TERM_BODY_CONTENT_H_TEX (keep in sync with cfgGLT_Trials_RscCommon.hpp; subtract GLT_TRIALS_TERM_LABEL_STRIP_H_TEX)
private _bodyHTex = ((1432 - 16) - (576 + 16 + 44)) - 200;

if (_m isEqualTo "LIVE") exitWith {
    private _runBlockTex = 88; // sync with GLT_TRIALS_TERM_LIVE_RUN_BLOCK_H_TEX
    (floor (_bodyHTex / _runBlockTex)) max 3 min 12
};

if (_m isEqualTo "LEADERBOARD_TRIAL_PICK") exitWith {
    // Listbox row height is larger than StructuredText 0.85 lines; stay conservative so no in-control scrollbar.
    private _trialLineTex = 52; // sync with GLT_TRIALS_TERM_TRIAL_PICK_LINE_H_TEX in cfgGLT_Trials_RscCommon.hpp
    (floor (_bodyHTex / _trialLineTex)) max 4 min 40
};

// sync with GLT_TRIALS_TERM_LB_LINE_H_TEX in cfgGLT_Trials_RscCommon.hpp
private _lbLineTex = 38;
(floor (_bodyHTex / _lbLineTex)) max 6 min 40

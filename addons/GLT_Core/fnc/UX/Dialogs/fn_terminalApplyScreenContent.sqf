/*
    GLT_Trials_fnc_terminalApplyScreenContent
    Client: push title/body/page label/paging buttons from updateTerminalScreens + tab visuals (terminal 88100).
    Call immediately after terminalDialogButton mutates missionNamespace so Body never shows stale TRIAL_PICK hint
    when the listbox is hidden (Body and list share the same rectangle). During TRIAL_PICK with visible rows,
    Body stays hidden (empty structured text only) so RscStructuredText cannot repaint over the listbox after paging.
    Admin RscButtons (1610–1612) are placed below the Body rect on the next frame so Body async repaint cannot cover them.
    GLT_Trials_fnc_terminalRefreshTrialPickList rebuilds the trial picker listbox after Body updates.
    Params: [_display]
*/

params [["_disp", displayNull]];
if (!hasInterface) exitWith {};
if (isNull _disp) exitWith {};

private _modeLocal = missionNamespace getVariable ["GLT_Trials_terminalMode", "LEADERBOARD"];
private _content = [_modeLocal] call GLT_Trials_fnc_updateTerminalScreens;
private _title = _content select 0;
private _body = _content select 1;
private _page = _content select 2;
private _totalPages = _content select 3;
private _isZeus = missionNamespace getVariable ["GLT_Trials_terminalIsZeus", false];
// updateTerminalScreens may normalize lb context (e.g. non-Zeus); read after content build.
private _lbCtx = missionNamespace getVariable ["GLT_Trials_terminalLbContext", "RECENT"];
private _lbCtxPrev = missionNamespace getVariable ["GLT_Trials_terminalLastLbCtx", "RECENT"];
if (_lbCtx isNotEqualTo _lbCtxPrev) then {
    missionNamespace setVariable ["GLT_Trials_terminalLastBodyStr", ""];
};
missionNamespace setVariable ["GLT_Trials_terminalLastLbCtx", _lbCtx];
private _isAdmin = (_modeLocal isEqualTo "LEADERBOARD") && { _lbCtx isEqualTo "ADMIN" };
private _isAdminConfirm = (_modeLocal isEqualTo "LEADERBOARD") && { _lbCtx isEqualTo "ADMIN_CONFIRM" };

// Trial picker (TRIAL_PICK) keeps Body empty so rows live only in 1501; RscStructuredText still repaints
// over the shared rect after paging — hiding Body stops it obscuring the list until focus/mouse moves.
private _hideBodyForTrialPickOverlay = (_modeLocal isEqualTo "LEADERBOARD") && { _lbCtx isEqualTo "TRIAL_PICK" } && { _body isEqualTo "" };

(_disp displayCtrl 1100) ctrlSetText _title;
private _bodyCtrl = _disp displayCtrl 1101;
private _hideBodyPrev = missionNamespace getVariable ["GLT_Trials_terminalLastBodyHidden", false];
if (_hideBodyForTrialPickOverlay isNotEqualTo _hideBodyPrev) then {
    missionNamespace setVariable ["GLT_Trials_terminalLastBodyStr", ""];
};
missionNamespace setVariable ["GLT_Trials_terminalLastBodyHidden", _hideBodyForTrialPickOverlay];
_bodyCtrl ctrlShow !_hideBodyForTrialPickOverlay;
// Skip identical Body repaints — ctrlCommit on StructuredText can async-paint over stacked controls.
if !(_body isEqualTo (missionNamespace getVariable ["GLT_Trials_terminalLastBodyStr", ""])) then {
    _bodyCtrl ctrlSetStructuredText parseText _body;
    _bodyCtrl ctrlCommit 0;
    missionNamespace setVariable ["GLT_Trials_terminalLastBodyStr", _body];
};
[_disp] call GLT_Trials_fnc_terminalRefreshTrialPickList;
(_disp displayCtrl 1102) ctrlSetText format ["Page %1 / %2", _page + 1, _totalPages];
private _btnPrev = _disp displayCtrl 1605;
private _btnNext = _disp displayCtrl 1606;
private _canPage = _totalPages > 1;
_btnPrev ctrlEnable (_canPage && { _page > 0 });
_btnNext ctrlEnable (_canPage && { _page < (_totalPages - 1) });

private _btnAdminHotspot = _disp displayCtrl 1608;
if (!isNull _btnAdminHotspot) then {
    _btnAdminHotspot ctrlShow _isZeus;
    _btnAdminHotspot ctrlEnable _isZeus;
};

private _hintAdmin = _disp displayCtrl 1705;
if (!isNull _hintAdmin) then {
    _hintAdmin ctrlShow _isZeus;
};

private _btnClear = _disp displayCtrl 1610;
private _btnYes = _disp displayCtrl 1611;
private _btnNo = _disp displayCtrl 1612;

// Admin RscButtons must sit below the Body rect (not inside it). RscStructuredText repaints its full
// bounding box asynchronously after ctrlCommit and will cover in-body buttons until focus/mouse moves.
if (_isAdmin || _isAdminConfirm) then {
    if (!isNull _bodyCtrl && {!isNull _btnClear}) then {
        private _bodyPos = ctrlPosition _bodyCtrl;
        private _bodyTop = _bodyPos select 1;
        private _bodyH = _bodyPos select 3;
        private _btnY = (_bodyTop + _bodyH) + (8 * pixelH);

        private _adminUiTok = (missionNamespace getVariable ["GLT_Trials_terminalAdminUiToken", 0]) + 1;
        missionNamespace setVariable ["GLT_Trials_terminalAdminUiToken", _adminUiTok];

        [_disp, _adminUiTok, _lbCtx, _btnY, _isAdmin, _isAdminConfirm] spawn {
            params ["_disp", "_tok", "_ctxWant", "_btnY", "_showClear", "_showConfirm"];
            uiSleep 0;
            if (isNull _disp) exitWith {};
            if (!((missionNamespace getVariable ["GLT_Trials_terminalAdminUiToken", -1]) isEqualTo _tok)) exitWith {};
            if (!((missionNamespace getVariable ["GLT_Trials_terminalLbContext", "RECENT"]) isEqualTo _ctxWant)) exitWith {};

            {
                private _c = _disp displayCtrl _x;
                if (!isNull _c) then {
                    private _p = ctrlPosition _c;
                    _c ctrlSetPosition [_p select 0, _btnY, _p select 2, _p select 3];
                    _c ctrlCommit 0;
                };
            } forEach [1610, 1611, 1612];

            private _btnClearL = _disp displayCtrl 1610;
            private _btnYesL = _disp displayCtrl 1611;
            private _btnNoL = _disp displayCtrl 1612;
            if (!isNull _btnClearL) then {
                _btnClearL ctrlShow _showClear;
                _btnClearL ctrlEnable _showClear;
                _btnClearL ctrlCommit 0;
            };
            if (!isNull _btnYesL) then {
                _btnYesL ctrlShow _showConfirm;
                _btnYesL ctrlEnable _showConfirm;
                _btnYesL ctrlCommit 0;
            };
            if (!isNull _btnNoL) then {
                _btnNoL ctrlShow _showConfirm;
                _btnNoL ctrlEnable _showConfirm;
                _btnNoL ctrlCommit 0;
            };
        };
    };
} else {
    if (!isNull _btnClear) then {
        _btnClear ctrlShow false;
        _btnClear ctrlEnable false;
        _btnClear ctrlCommit 0;
    };
    if (!isNull _btnYes) then {
        _btnYes ctrlShow false;
        _btnYes ctrlEnable false;
        _btnYes ctrlCommit 0;
    };
    if (!isNull _btnNo) then {
        _btnNo ctrlShow false;
        _btnNo ctrlEnable false;
        _btnNo ctrlCommit 0;
    };
};

[_disp, _modeLocal] call GLT_Trials_fnc_terminalApplyModeVisuals;

true

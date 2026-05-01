/*
    GLT_Trials_fnc_terminalApplyScreenContent
    Client: push title/body/page label/paging buttons from updateTerminalScreens + tab visuals (terminal 88100).
    Call immediately after terminalDialogButton mutates missionNamespace so Body never shows stale TRIAL_PICK hint
    when the listbox is hidden (Body and list share the same rectangle).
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
private _lbCtx = missionNamespace getVariable ["GLT_Trials_terminalLbContext", "RECENT"];
private _isAdmin = (_modeLocal isEqualTo "LEADERBOARD") && { _lbCtx isEqualTo "ADMIN" };
private _isAdminConfirm = (_modeLocal isEqualTo "LEADERBOARD") && { _lbCtx isEqualTo "ADMIN_CONFIRM" };

(_disp displayCtrl 1100) ctrlSetText _title;
(_disp displayCtrl 1101) ctrlSetStructuredText parseText _body;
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
if (!isNull _btnClear) then {
    _btnClear ctrlShow _isAdmin;
    _btnClear ctrlEnable _isAdmin;
};

private _btnYes = _disp displayCtrl 1611;
if (!isNull _btnYes) then {
    _btnYes ctrlShow _isAdminConfirm;
    _btnYes ctrlEnable _isAdminConfirm;
};

private _btnNo = _disp displayCtrl 1612;
if (!isNull _btnNo) then {
    _btnNo ctrlShow _isAdminConfirm;
    _btnNo ctrlEnable _isAdminConfirm;
};

[_disp, _modeLocal] call GLT_Trials_fnc_terminalApplyModeVisuals;

true

# Manual test plan — Online Time Trials

Use this checklist after meaningful changes (especially run lifecycle, HUD, enable/disable, terminals).  
Mark the date and pass/fail so regressions are obvious over time.

**How to run:** rebuild/load the mod → **check Enable** under Addon Options → Online Time Trials (off by default) → start a mission with at least one registered trial + terminal → work top to bottom. Prefer listen host first; re-check critical MP items on dedicated when you can.

**Optional:** enable Addon Options → Online Time Trials → **Debug logging** if you need RPT breadcrumbs (`CANCEL` / `ABORT` / `DISABLE` / `CLIENT`).

---

## Session log

| Date | Build / commit | Tester | Notes |
|------|----------------|--------|-------|
|      |                |        |       |

---

## Checklist

### 1) Trial menu outside vehicle
- [ ] On foot (or not in an eligible trial vehicle), open the trial menu keybind (default **Ctrl+Shift+O**).
- [ ] **Expect:** a clear hint that you need to be in a vehicle / eligible seat — menu does **not** open as if a run could start.

### 2) Terminal: leaderboards + admin + tick
- [ ] Walk up to a **Terminal**, use scroll action **Time Trials Terminal**.
- [ ] **Leaderboards / recent:** UI opens and lists look sane (empty is OK if no finishes yet).
- [ ] **Admin panel:** open it (Zeus/admin as your mission allows).
- [ ] Note **server tick** (or equivalent) value; wait a few seconds; refresh / watch again.
- [ ] **Expect:** tick **increases** while the mod is enabled (even with no active run). Confirms the server tick loop is alive.

### 3) Select + start trial from vehicle
- [ ] Get in an **eligible** vehicle as driver/pilot.
- [ ] Open trial menu → select a trial → confirm/start.
- [ ] **Expect:** selected trial starts; HUD appears; course waypoints for the run become visible (3D window + map markers as designed).

### 4) Cancel from tablet / trial UI
- [ ] During an active run, cancel via the trial tablet/menu cancel action.
- [ ] **Expect:** run ends; **3D waypoints hide**; **map route markers disappear**; HUD clears (no stuck hint).

### 5) Cancel by getting out
- [ ] Start a trial again.
- [ ] Fully **get out** of the trial vehicle (not just seat-swap).
- [ ] **Expect:** run cancels; waypoints and map markers disappear (same as a normal cancel).

### 6) Disable mod mid-run
- [ ] Start a trial again.
- [ ] Addon Options → Online Time Trials → **uncheck Enable**.
- [ ] **Expect:**
  - waypoints hide
  - map markers disappear
  - brief disable hint if you were in a run/UI (auto-clears)
  - trial menu keybind does **nothing** useful / does not open a start flow
  - terminal scroll action is **gone** (object can remain)
- [ ] Re-enable the mod when done with this step so later tests work.

### 7) Finish a trial cleanly
- [ ] Start a trial and complete it normally (all segments).
- [ ] **Expect:** finish feedback; no stuck HUD, no leftover waypoints/markers, no blockers to exiting the vehicle or starting again.

### 8) Leaderboard after finish
- [ ] Open the **Terminal** after a successful finish.
- [ ] **Expect:** the run appears under **recent** (and trial leaderboard if that view is populated).

---

## Quick regression extras (optional but useful)

- [ ] **Reversed (R) trial:** start/cancel once if the mission offers one.
- [ ] **Re-enable after disable:** start a trial again; waypoints show only for the active run.
- [ ] **Debug RPT (if logging on):** disable mid-run should show `DISABLE` / `ABORT` / `CLIENT disabled` — not a lone `ENABLE` first.

---

## Failure notes

If something fails, jot: step #, SP/listen/dedicated, trial id, and whether debug logging was on.

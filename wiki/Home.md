# Online Time Trials

Documentation for the **Online Time Trials** Arma 3 mod (GLT): mission setup in Eden, segment types, player controls, and troubleshooting.

## Contents

- [What this mod does](#what-this-mod-does)
- [Requirements](#requirements)
- [Creating a trial](#creating-a-trial)
- [Reversed route trials](#reversed-route-trials)
- [Start and end of a trial](#start-and-end-of-a-trial)
- [Segment types](#segment-types)
- [Vehicle filters](#vehicle-filters)
- [How players start a trial](#how-players-start-a-trial)
- [Active runs and cancellation](#active-runs-and-cancellation)
- [Troubleshooting checklist](#troubleshooting-checklist)
- [In-game UI](#in-game-ui)
- [Time Trials Terminal](#time-trials-terminal)
- [Tips for mission makers](#tips-for-mission-makers)

---

## What this mod does

Online Time Trials lets mission makers place timed trials in any scenario (single player or multiplayer). Each trial is a course built from ordered **segment waypoints** (gates, hovers, sling loads, destroy targets, and more), completed in sequence while the mod records total time. The trial **vehicle operator** opens the selector, picks a trial, and the server tracks the run with timing, HUD feedback, optional leaderboard persistence, and an in-world **Terminal** with Live / Recent / Leaderboard views.

## Requirements

| Dependency | Notes |
|------------|--------|
| [CBA_A3](https://steamcommunity.com/workshop/filedetails/?id=450814997) | Default keybind to open the trial menu; Addon Options → **Online Time Trials** → **Enable** (off by default — turn on for the mission/server) |

![Mod overview](https://raw.githubusercontent.com/Goltred/arma3-glt-online-time-trials/refs/heads/main/steam/Hero.png)

## Creating a trial

In **Eden**: `Props` → **Online Time Trials**: **Online Time Trials - Segments** (waypoints and destroy modules), **Online Time Trials - Terminals** for terminal object. **Trial Definition** can be found in the Logic section

1. Place one **Trial Definition** (`GLT_Trials_TrialMeta`) per course (required for registration).
2. On the definition: set **Trial Id** (unique on the map), **Trial Name**, optional **Allowed Vehicle Classes**, category checkboxes, and optional **Offer reversed route** (see [Reversed route trials](#reversed-route-trials)).
3. Place segment modules; set **Segment Index** in ascending order.
4. **Sync each segment** to its **Trial Definition** (trials are built from that object’s synchronized segments).
5. Optional: **Master** (leaderboard persistence: profile vs per-mission reset).
6. Optional: **Terminal** objects (in-game **Time Trials Terminal**: live runs, recent finishes, per-trial boards).

> **Important:** Trial Definition objects are editor helpers. They are removed when the mission starts; that is expected.

![Eden editor placement](https://raw.githubusercontent.com/Goltred/arma3-glt-online-time-trials/refs/heads/main/steam/Eden.png)

## Reversed route trials

On the **Trial Definition**, **Offer reversed route** (when enabled and the course has more than one segment) registers a **second** selectable trial with the same vehicle rules but **reversed waypoint order**.

- Menu name: the trial’s display name plus **` (R)`**.
- Internal trial id: your **Trial Id** with suffix **`_glt_inv`**. Do **not** use that string as a separate Trial Definition id unless you intend to.

## Start and end of a trial

| Concept | Behavior |
|---------|----------|
| **Start** | The segment with the **lowest Segment Index** is the first waypoint. The timer starts after that segment is completed. |
| **End** | The segment with the **highest Segment Index** is the last waypoint; finishing it stops the timer. |

You can choose which segment types sit at the start and end (e.g. landed vs in-flight start).

## Segment types

Shared behavior:

- Each segment has a **Segment Index** (order).
- Assignment to a course is by **sync to the Trial Definition**.
- **Destroy** segments can be **Optional obstacle only**: they appear for the run, do **not** count as waypoints, and despawn when the run ends.

### Reference

| Type | Purpose |
|------|---------|
| **Cross Gate** | Fly through a vertical gate plane. Tune **Gate Radius** and **Plane Cross Tolerance**. |
| **Hover Point** | Hold position for **Hover Duration** inside the horizontal circle (**Extra horizontal radius** adjusts the 2D gate size). Stay within **Alt Min / Alt Max** (meters above the waypoint marker center). Optional helper light fade distances. |
| **Land Point** | Land inside **Land Radius**; stay down for **Stay Duration**. |
| **Sling Pickup** | Pick up cargo; **Cargo class** is a `CfgVehicles` classname (spawned for the run). |
| **Sling Deliver (Circle)** | Ground delivery inside **Delivery Radius** (cones mark the zone). |
| **Sling Deliver (Rectangle)** | Delivery in a rectangle: **Half Width**, **Half Length**; optional **corner light** fades (like hover). |
| **Destroy Target** | Destroy a spawned **Vehicle**. Options: crew spawn, sides, skill. Can be **Optional obstacle only**. |
| **Destroy Infantry** | Destroy a spawned **squad** (**Infantry class**, **Unit count**, **Squad skill**). Can be **Optional obstacle only**. |

![In-game hints](https://raw.githubusercontent.com/Goltred/arma3-glt-online-time-trials/refs/heads/main/steam/Hints.png)

## Vehicle filters

Eligibility uses **both** the optional classname list and the category mask (when the mask applies).

| Configuration | Effect |
|----------------|--------|
| **Allowed Vehicle Classes** empty | Any vehicle **classname** is allowed by the whitelist step (category rules still apply below). |
| **Allowed Vehicle Classes** set | Vehicle **typeOf** must appear in the comma-separated list **and** category rules must pass. |
| **Categories** (*Helicopter*, *Plane*, *Ground*, *Ship*) | If **no** category attribute has ever been set on the definition (fresh Eden object), the mask behaves like **helicopter-only**. If any category attribute exists and **at least one** box is ticked, the driver vehicle must match **at least one** ticked category. If every box is **unticked**, the category filter is **off** (still subject to Allowed Vehicle Classes). |

## How players start a trial

1. Enter an **eligible** vehicle as the **driver / pilot**, **or** sit in that vehicle while the **driver seat is empty** and your role can take driver (e.g. many helicopter copilots).
2. Press **`Ctrl + Shift + O`** (CBA: **Time Trials - Select Trial**). The trial menu opens as a **non-blocking overlay** (you can still move and look around).
3. Pick a trial from the list (**OK** confirms). Long lists use **pagination**; row **tooltips** call out trials with mandatory destroy segments (**Weapons Required**) or optional destroy obstacles (**Enemy Spotted!**).
4. While a run is active, the same key opens an **active run** layout (**Stop Trial?**) instead of the picker.

If the menu is empty: wait for server sync; confirm you count as the trial vehicle operator; confirm the vehicle matches that trial’s category and class filters.

## Active runs and cancellation

- **Success:** finishing the last segment records time to **Recent** and **per-trial** leaderboards (subject to Master persistence settings). Times can show **fractional seconds** (milliseconds).
- **Cancellation:** if the registered pilot **fully leaves** the trial vehicle (disembarks), the server **aborts** the run — **no** leaderboard entry. The same applies when the run ends without a proper finish (for example the trial vehicle is destroyed): cleanup runs, but the run is **not** scored like a completion.

## User Tablet

When pressing Ctrl+Shift+O, the user tablet will open up, offering the controls to browse trials, start it and cancel them.

### Overview

Image of tablet with controls highlighted
Up and Down arrows: Navigate pages
Select button: Executes the action outlined in the screen

## In-game UI

| Element | Role |
|---------|------|
| **Trial selector** | Lists eligible trials; pagination when needed; row tooltips for destroy-heavy trials; **OK** starts run, **Cancel** closes; **active run** mode offers stop/cancel. |
| **HUD / Draw3D** | Timer and guidance while a run is active (may follow crew-as-driver resolution when applicable). |
| **Hover progress** | Progress for hover segments (bar / text); vertical limits from **Alt Min / Alt Max**. |
| **Sling delivery HUD** | Feedback in circle or rectangle delivery zones. |
| **Course helpers** | Gates, smoke, lights, 3D hints for the active segment; visibility updates while trials run. |
| **Map markers** | Route labels match HUD segment numbering (1-based). |

![UI during a run](https://raw.githubusercontent.com/Goltred/arma3-glt-online-time-trials/refs/heads/main/steam/UI.png)

## Time Trials Terminal

The terminal offers a ground object where users will be able to look for information about past trials.

### Overview

TODO: Image of terminal UI with buttons highlighted

### Active

TODO: Image of ACtive UI
### Recent

TODO: Image of Recent UI
### Leaderboards

TODO: Image of leaderboards UI

### Admin

TODO: Image of admin UI
Players assigned to a curator module get an **Admin** area on the terminal: summary counts, lightweight **server tick** diagnostics, and a control to **clear all stored leaderboard data** (with confirmation). Clearing runs on the server and wipes persisted data when persistence is enabled.


| Mode | Content |
|------|---------|
| **Live** | Active runs: callsign, pilot, grid, trial, segment summary, elapsed time. Paginated when many runs run at once. |
| **Recent** | Newest completed finishes across trials (timestamp, trial, pilot, time). Paginated. |
| **Leaderboards** | Pick a trial (paginated list), then view **stored attempts** for that trial (paginated). |

Per-trial storage keeps up to **three** best attempts per pilot per trial (improvements can replace the worst of the three).

## Tips for mission makers

- One unique **Trial Id** per course on the map.
- Order segments with **Segment Index** ascending; gaps are OK, duplicates on the same trial are risky.
- Registration follows **Trial Definition** sync links—verify every segment is linked.
- **Touch Method** and **Touch Padding** on Eden objects tighten or loosen hull checks (see Eden tooltips).
- Reuse layouts with Eden **custom compositions** or by copying helper objects between missions on the same terrain.

## Troubleshooting checklist

- [ ] **Trial Definition** present with non-empty **Trial Id**.
- [ ] Every segment **synced** to the correct **Trial Definition**.
- [ ] **Segment Index** values valid (ordered; avoid accidental duplicates).
- [ ] **Trial Id** unique per course on the map (and no accidental clash with `_glt_inv` reversed-route ids).
- [ ] Vehicle matches **category** and (if set) **Allowed Vehicle Classes**.
- [ ] Player is the **driver**, or **eligible copilot** with an empty driver seat, before opening the selector.

---

*Author: Goltred (Online Time Trials / GLT)*

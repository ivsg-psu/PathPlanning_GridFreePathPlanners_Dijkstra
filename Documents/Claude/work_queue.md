# Work queue: Dijkstra   (updated 2026-12-23)
Next IDs: Q005 · S001 · W005 · D003 · T001 · B003 · L001 · R001
<!-- Kit v0.9. The kit's startup hook shows Claude this file from the top down to the Item notes, Finished or Done section, each line cut at about 260 characters: keep the important parts near the top, and every card shown (the start-up text ends with "cut for length" when it is not; long sections go below Item notes). The priorities are cards: skill session-handoff and its cards.md (template, fields, rules; Kit W084). Claude updates the ID ledger in the same edit that assigns an ID. -->

## Goals
*Two to five goals: what will be true, for whom, and what shows it is reached. Every card names one. Claude drafts them marked (draft); the user confirms.*
- **G1 The two planning functions give right answers, or a clear error, for every input they accept, for the people and repos that call them.** Done when: each function has a test script that passes, including blocked and one-way cases.
- **G2 Someone new to the repo can install it, run a demo and see a planned path without help.** Done when: the repo follows the current IVSG template and its demo runs from a fresh copy.

## Names
*Names a cold reader (who knows the user's projects but not this session) would not know.*
- **distance matrix (`p2pdist`)**: the table of straight-line distances between all points, `Inf` where an obstacle blocks the line; made by `fcn_point_to_point_distances.m`, read by `fcn_Dijkstra_paths.m`.
- **one-way matrix**: a distance matrix where going from m to n differs from going from n to m.

## Priorities
*As of: 2026-12-23 01:02*
*One card per open W- or T-item, ranked in the user's order (#1 first). Status is Now, Waiting, Paused, Blocked or Someday; Next by is the user's first name, Claude, or a repo. Fields and rules: skill session-handoff, cards.md.*

### #1 The repo follows the current IVSG template, with a demo
*The repo holds two functions from 2021, their test scripts from 2026-12-23, and a two-line README; nothing yet shows a new user how to use them.*
- **Status:** Waiting
- **Goal:** G2
- **What:** There is no demo, `Functions` folder, installer or usage text; `fcn_point_to_point_distances` lacks the repo's name; `.gitignore` lacks the template's `Utilities/` line; bad inputs get no clear error.
- **Why:** A new user has only the comments in the code.
- **How:** Skill `repo-migration`, on its own branch; list every caller before any rename.
- **Then:** Sean tests, merges and makes the release.
- **Next by:** Sean
- **Next:** Answer the open half of Q004 (template work, or not?).
- **Sean's part:** Light: one click now; tests and a merge later
- **Duration:** Claude 30 min (estimated), Sean 30 min (estimated)
- **Can start:** when Q004 is answered
- **Waits on:** Q004, and Q001 before any rename
- **As of:** 2026-12-23 01:02
- **ID:** W003

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to.*
- **Q001** Which repos call the Dijkstra repo's two functions, `fcn_Dijkstra_paths` and `fcn_point_to_point_distances`? (A) None that Sean knows of: Claude may rename them during the template work. (B) Some do: Sean names them, and Claude lists every call before a rename. (C) Not sure: the names stay as they are.
- **Q002** What units and axes do the x and y inputs of the Dijkstra repo use? The code states none. (A) Any consistent unit, x and y in a plane: documented that way. (B) Meters, x east and y north. (C) Meters, x forward and y left.
- **Q004** (the goals are accepted, D002; only the template work is open) Should the Dijkstra repo be brought to the current IVSG template, and are the draft goals right (W003; goals: right answers from both functions, and a demo a new user can run)? (A) Yes to both. (B) Goals yes, but only tests for the two functions, no template work. (C) Leave the code as an archive: W001 to W003 are closed and the goals rewritten.

### Tests to run
*T-step ranges and the design file they are in.*
- (none)

## Bugs (open)
*Full B-items are kept here until closed (skill debugging).*
- (none)

## Rules learned (to place into the kit)
*`L### (<who>, YYYY-MM-DD HH:MM) "<their words>" → proposed layer: global / skill / project`*
- (none)

## Item notes
*Longer records of cards, by ID, when a card would grow too long.*
- **B001** (closed 2026-12-23) `fcn_Dijkstra_paths` gave `Inf` for node 2 of `[0 1; Inf 0]`, which is 1 away, and ran to its limit and printed "loopBreaker" when a group of nodes could not be reached. **Cause:** nodes with no way out were subtracted from the number of nodes to visit, and nothing stopped the search when no reachable node was left. **Fix:** the count is gone; the search stops when no reachable node is left. **Guard:** cases 90001 to 90003 in `script_test_fcn_Dijkstra_paths.m`; 400 random matrices also match MATLAB's `digraph`. **Left as it was:** an unreachable node still gets the path `1`, because the outputs stay the same until the callers are known (Q001).
- **B002** (closed 2026-12-23) `fcn_point_to_point_distances` stopped with "Size inputs must be integers" for `accuracy` 0.3 on level and upright lines, and let a slanted line end inside an obstacle. **Cause:** the number of test points was `1/accuracy + 1`, and the colon steps stopped before the line's end. **Fix:** `linspace` with a whole number of points, both ends included. **Guard:** cases 90001 to 90003 in `script_test_fcn_point_to_point_distances.m`.
- **Before and after both fixes:** 300 random maps with steps that divide 1 evenly gave the same 57,145 matrix entries and the same paths (scripts `claudeRun_before.m` and `claudeRun_after.m` in Claude's work folder, `scratch`).

## Finished (newest first)
- 2026-12-23 Sean merged `claude/2026-12-23-kit-add` into `main` (pull request 1, 26bc682): the kit files, W001, W002 and W004. Checked after a fetch: `main` and the branch hold the same files.
- 2026-12-23 W001 `fcn_Dijkstra_paths` handles one-way matrices and unreachable nodes (B001; see Item notes).
- 2026-12-23 W002 `fcn_point_to_point_distances` handles steps that do not divide 1 evenly (B002; see Item notes).
- 2026-12-23 W004 Answered REQ_BoundedAStar_W005 by reading only: this repo calls no function of another path-planning repo, and asks for none; no code changed.
- 2026-12-23 `CLAUDE.md` and the records filled in from the repo (skill bc-setup, BC003).
- 2026-12-23 Project set up from Claude_BrennanStarterKit (core, matlab).

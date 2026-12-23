# Work queue: Dijkstra   (updated 2026-12-23)
Next IDs: Q005 · S001 · W005 · D002 · T001 · B001 · L001 · R001
<!-- Kit v0.9. The kit's startup hook shows Claude this file from the top down to the Item notes, Finished or Done section, each line cut at about 260 characters: keep the important parts near the top, and every card shown (the start-up text ends with "cut for length" when it is not; long sections go below Item notes). The priorities are cards: skill session-handoff and its cards.md (template, fields, rules; Kit W084). Claude updates the ID ledger in the same edit that assigns an ID. -->

## Goals
*Two to five goals: what will be true, for whom, and what shows it is reached. Every card names one. Claude drafts them marked (draft); the user confirms.*
- **G1 (draft) The two planning functions give right answers, or a clear error, for every input they accept, for the people and repos that call them.** Done when: each function has a test script that passes, including blocked and one-way cases.
- **G2 (draft) Someone new to the repo can install it, run a demo and see a planned path without help.** Done when: the repo follows the current IVSG template and its demo runs from a fresh copy.

## Names
*Names a cold reader (who knows the user's projects but not this session) would not know.*
- **distance matrix (`p2pdist`)**: the table of straight-line distances between all points, `Inf` where an obstacle blocks the line; made by `fcn_point_to_point_distances.m`, read by `fcn_Dijkstra_paths.m`.
- **one-way matrix**: a distance matrix where going from m to n differs from going from n to m.

## Priorities
*As of: 2026-12-23 00:13*
*One card per open W- or T-item, ranked in the user's order (#1 first). Status is Now, Waiting, Paused, Blocked or Someday; Next by is the user's first name, Claude, or a repo. Fields and rules: skill session-handoff, cards.md.*

### #1 The shortest-path function is right, or says so, when some nodes cannot be reached
*Found by reading `fcn_Dijkstra_paths.m` on 2026-12-23; not run. Matrices made by this repo's own distance function are never one-way, so only the unreachable case can occur with them.*
- **Status:** Waiting
- **Goal:** G1
- **What:** Two cases. One-way: a node with no way out is left out of the search, so with `p2pdist = [0 1; Inf 0]` node 2 comes back as `Inf` instead of 1. Unreachable: a separate group of connected nodes makes the search repeat until its limit and print "loopBreaker", and unreachable nodes get the path `1`.
- **Why:** The first is a wrong answer with no warning; the second gives a path that looks real unless the caller also checks the distance.
- **How:** Write the failing cases as tests, then stop the search when no reachable node is left, instead of counting nodes with no way out (lines 20 to 26 and 58 to 63).
- **Then:** Sean reviews the branch.
- **Next by:** Sean
- **Next:** Answer Q003 (must one-way matrices work?).
- **Sean's part:** Light: one click, then a review
- **Duration:** Claude 10 min (estimated), Sean 5 min
- **Can start:** when Q003 is answered
- **Waits on:** Q003
- **As of:** 2026-12-23 00:13
- **ID:** W001

### #2 The distance function handles every step size, or refuses it clearly
*Found by reading `fcn_point_to_point_distances.m` on 2026-12-23; not run.*
- **Status:** Now
- **Goal:** G1
- **What:** When `accuracy` does not divide 1 evenly (for example 0.3), a level or upright line asks for a non-whole number of points (lines 25 and 30), which should be an error, and a slanted line is not tested up to its end (lines 27 and 32).
- **Why:** The header says only "how small of a step"; nothing warns that some steps fail or leave part of a line unchecked.
- **How:** Confirm with a test, then make the test points with `linspace`, which always includes both ends.
- **Then:** Sean reviews the branch.
- **Next by:** Claude
- **Next:** Write a test with `accuracy` 0.3 on one level and one slanted line.
- **Sean's part:** Light: review the branch
- **Duration:** Claude 10 min (estimated), Sean 5 min
- **Can start:** now
- **As of:** 2026-12-23 00:13
- **ID:** W002

### #3 The repo follows the current IVSG template, with a demo and tests
*The repo holds two functions from 2021 and a two-line README; nothing shows how to use them.*
- **Status:** Waiting
- **Goal:** G2
- **What:** There is no demo, test script, `Functions` folder, installer or usage text; `fcn_point_to_point_distances` lacks the repo's name; `.gitignore` lacks the template's `Utilities/` line.
- **Why:** Nothing checks that the functions work, and a new user has only the comments in the code.
- **How:** Skill `repo-migration`, on its own branch; list every caller before any rename.
- **Then:** Sean tests, merges and makes the release.
- **Next by:** Sean
- **Next:** Answer Q004 (bring it to the template, or leave it?).
- **Sean's part:** Light: one click now; tests and a merge later
- **Duration:** Claude 30 min (estimated), Sean 30 min (estimated)
- **Can start:** when Q004 is answered
- **Waits on:** Q004, and Q001 before any rename
- **As of:** 2026-12-23 00:13
- **ID:** W003

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to.*
- **Q001** Which repos call the Dijkstra repo's two functions, `fcn_Dijkstra_paths` and `fcn_point_to_point_distances`? (A) None that Sean knows of: Claude may rename them during the template work. (B) Some do: Sean names them, and Claude lists every call before a rename. (C) Not sure: the names stay as they are.
- **Q002** What units and axes do the x and y inputs of the Dijkstra repo use? The code states none. (A) Any consistent unit, x and y in a plane: documented that way. (B) Meters, x east and y north. (C) Meters, x forward and y left.
- **Q003** Must `fcn_Dijkstra_paths` work when the distance from m to n differs from n to m (W001)? Its header allows it, but it can then return a wrong `Inf`. (A) Yes: Claude fixes both cases in W001. (B) No: Claude adds an error for one-way input and fixes only the unreachable case.
- **Q004** Should the Dijkstra repo be brought to the current IVSG template, and are the draft goals right (W003; goals: right answers from both functions, and a demo a new user can run)? (A) Yes to both. (B) Goals yes, but only tests for the two functions, no template work. (C) Leave the code as an archive: W001 to W003 are closed and the goals rewritten.

### Tests to run
*T-step ranges and the design file they are in.*
- (none)

## Bugs (open)
*Full B-items are kept here until closed (skill debugging).*
- (none confirmed; W001 and W002 were found by reading and get a B-number if a test confirms them)

## Rules learned (to place into the kit)
*`L### (<who>, YYYY-MM-DD HH:MM) "<their words>" → proposed layer: global / skill / project`*
- (none)

## Item notes
*Longer records of cards, by ID, when a card would grow too long.*

## Finished (newest first)
- 2026-12-23 W004 Answered REQ_BoundedAStar_W005 by reading only: this repo calls no function of another path-planning repo, and asks for none; no code changed.
- 2026-12-23 `CLAUDE.md` and the records filled in from the repo (skill bc-setup, BC003).
- 2026-12-23 Project set up from Claude_BrennanStarterKit (core, matlab).

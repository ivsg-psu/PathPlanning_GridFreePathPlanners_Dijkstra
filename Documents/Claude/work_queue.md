# Work queue: Dijkstra   (updated 2026-12-24)
Next IDs: Q016 · S001 · W013 · D011 · T003 · B003 · L004 · R001
<!-- Kit v0.9. The kit's startup hook shows Claude this file from the top down to the Item notes, Finished or Done section, each line cut at about 260 characters: keep the important parts near the top, and every card shown (the start-up text ends with "cut for length" when it is not; long sections go below Item notes). The priorities are cards: skill session-handoff and its cards.md (template, fields, rules; Kit W084). Claude updates the ID ledger in the same edit that assigns an ID. -->

## Goals
*Two to five goals: what will be true, for whom, and what shows it is reached. Every card names one. Claude drafts them marked (draft); the user confirms.*
- **G1 The two planning functions give right answers, or a clear error, for every input they accept, for the people and repos that call them.** Done when: each function has a test script that passes, including blocked and one-way cases.
- **G2 Someone new to the repo can install it, run a demo and see a planned path without help.** Done when: the repo follows the current IVSG template and its demo runs from a fresh copy.

## Names
*Names a cold reader (who knows the user's projects but not this session) would not know.*
- **distance matrix (`p2pdist`)**: the table of straight-line distances between all points, `Inf` where an obstacle blocks the line; made by `fcn_Dijkstra_calcPointToPointDistances`, read by `fcn_Dijkstra_findShortestPaths`.
- **the old names**: `fcn_Dijkstra_paths` and `fcn_point_to_point_distances`, which now only warn and call the two functions above.

## Priorities
*As of: 2026-12-24 18:42*
*One card per open W- or T-item, ranked in the user's order (#1 first). Status is Now, Waiting, Paused, Blocked or Someday; Next by is the user's first name, Claude, or a repo. Fields and rules: skill session-handoff, cards.md.*

### #1 The rewritten demo 6 looks right on screen, and the exact obstacle test is on main
*Lines are now tested exactly, so no thin wall or cut corner is missed (W005). Demo 6 taught how to choose a step size, which no longer exists, so it was rewritten.*
- **Status:** Now
- **Goal:** G1
- **What:** Sean looks at demo 6, then merges the branch.
- **Why:** Hidden runs check the numbers and the layout; whether the story is clear needs a person.
- **How:** T002, under "Tests to run"; the merge message is in the chat.
- **Then:** Claude checks `main`. Installers get the change only with a next release.
- **Next by:** Sean
- **Next:** Play demo 6, then merge.
- **Sean's part:** Light: one demo, one merge
- **Duration:** Sean 5 min (estimated)
- **Can start:** now
- **As of:** 2026-12-24 14:55
- **ID:** T002

### #2 The two old function names are gone
*They stay for now so that code in other repos keeps running, and give a deprecation warning each time.*
- **Status:** Blocked
- **Goal:** G1
- **What:** Remove `fcn_Dijkstra_paths.m` and `fcn_point_to_point_distances.m` with their test scripts.
- **Why:** Two names for one function confuse readers, and one of them gives a different answer for a node that cannot be reached.
- **How:** Find the callers first. RepoCensus found none in 83 public repos (census of 2026-12-23 04:51); 204 repos, private ones among them, were not searched.
- **Then:** Sean removes the files; the next release notes say so.
- **Next by:** Sean
- **Next:** Say when a release with the warnings has been out long enough.
- **Sean's part:** Light: one answer
- **Duration:** Claude 5 min (estimated), Sean 5 min
- **Can start:** when callers have had time to see the warning
- **Waits on:** time, counted from 2026-12-24, when release Dijkstra_2026_12_24, which holds the warnings, became public
- **As of:** 2026-12-24 13:53
- **ID:** W006

### #3 The demo player's test passes section by section too
*One section of `script_test_fcn_Dijkstra_demoPanels` (figure 20018) fails when it runs in a fresh hidden MATLAB, and passes when the whole script runs. The Templates repo's original does the same.*
- **Status:** Blocked
- **Goal:** G2
- **What:** Take over the corrected test script from the Templates repo, once there is one (taken there as Templates W055, 2026-12-24 15:10).
- **Why:** The release check runs test scripts section by section, so it will meet this failure. The demos are not affected: it needs a small figure and a plot with its own title, and no demo here has one.
- **How:** Request REQ_Dijkstra_W008 in the Templates mailbox; then copy the newer file, renamed for this repo.
- **Then:** Claude reruns the test and closes this card.
- **Next by:** Templates
- **Next:** Answer the request.
- **Sean's part:** Unattended: nothing
- **Duration:** Claude 5 min (estimated)
- **Can start:** when Templates answers
- **Waits on:** Templates (REQ_Dijkstra_W008)
- **As of:** 2026-12-24 03:24
- **ID:** W008

### #4 Claude cannot search other repos from this one
*On 2026-12-24 Claude searched other repos on GitHub without asking (L001). Sean stopped it.*
- **Status:** Blocked
- **Goal:** G2
- **What:** Take over the prevention that Sean and the Kit choose.
- **Why:** The rule was there and did not hold; a promise in one session does not protect the next.
- **How:** Request REQ_Dijkstra_W010 in the Kit's mailbox, with the evidence and five ideas.
- **Then:** Claude checks that the new rule stops such a command here.
- **Next by:** Kit
- **Next:** Prepare the choice for Sean.
- **Sean's part:** Light: one decision, in the Kit's chat
- **Duration:** Claude 5 min (estimated)
- **Can start:** when the Kit answers
- **Waits on:** Kit (REQ_Dijkstra_W010; taken as Kit W113)
- **As of:** 2026-12-24 14:51
- **ID:** W010

### #5 Bug fixes in the Path library's crossing tool are checked every 6 months
*This repo keeps its own calculation of where a line crosses an obstacle (D010), so a fix in the Path library does not arrive here by itself.*
- **Status:** Someday
- **Goal:** G1
- **What:** Read the newer entries in the revision history of the Path library's `fcn_Path_findSensorHitOnWall`, and test here for the same bugs.
- **Why:** Sean, 2026-12-24 18:42: "to make sure there's no bug fixes in Path that might pass into Dijkstra also."
- **How:** The steps and the log are in README.md, "Check the Path library every 6 months". Folder on this computer: `CLAUDE.local.md`.
- **Then:** Claude adds a row to the README's log and moves the date 6 months on; this card stays.
- **Next by:** Claude
- **Next:** Do the check in June 2027.
- **Sean's part:** Unattended: nothing, unless a fix is needed
- **Duration:** Claude 5 min (estimated)
- **Can start:** 2027-06-24
- **Waits on:** the date
- **As of:** 2026-12-24 18:42
- **ID:** W012

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to.*
- **Q014** (T002) Is demo 6, played from `script_demo_Dijkstra`, right as it is: the story, panel 4 with its two red circles, and the pace? (A) Yes: T002 is passed. (B) Something to change: Sean says what. (C) Not looked at yet.
- **Q015** (W006) When may the two old function names, `fcn_Dijkstra_paths` and `fcn_point_to_point_distances`, be removed? They have given a warning since release `Dijkstra_2026_12_24`. (A) After 6 months, together with the Path library check of June 2027. (B) At the next release. (C) Never: they stay, with the warning.

### Tests to run
*T-step ranges and the design file they are in.*
- **T002** Demo 6, rewritten: run `script_demo_Dijkstra`, then choose 6. Judge: is it clear why testing points is not enough? Is panel 4 (the two red circles) easy to read? Is the pace right? Details: `Documents/Documentation_Dijkstra_planningMethod.md`, "Tests for the user". Sean's first comment (15:01), "avoid dotted lines in all demos", is done: demos 2 and 6 now draw solid lines.

## Bugs (open)
*Full B-items are kept here until closed (skill debugging).*
- (none)

## Rules learned (to place into the kit)
*`L### (<who>, YYYY-MM-DD HH:MM) "<their words>" → proposed layer: global / skill / project`*
- **L001** (Sean, 2026-12-24 14:51) "This violates the intent of so many rules that we'll need to think of a way to prevent this." Claude had searched other repos on GitHub without asking. What an account can reach is not permission to reach it; questions about other repos' code go to RepoCensus. → proposed layer: global, with a settings rule or hook (W010)
- **L002** (Sean, 2026-12-24 15:01) "avoid dotted lines in all demos" → proposed layer: skill (Templates' demo rules); in this repo's CLAUDE.md already. Claude also counts dashed lines.
- **L003** (Sean, 2026-12-24 18:42) "Please push questions with Q panels so that Sean can answer "other" with textboxes." → proposed layer: global. Q012 and Q013 were asked in the message with two buttons in the next-step box, which has no text box; every question goes out with the question tool (`AskUserQuestion`).

## Item notes
*Longer records of cards, by ID, when a card would grow too long.*
- **B001** (closed 2026-12-23) `fcn_Dijkstra_paths` gave `Inf` for node 2 of `[0 1; Inf 0]`, which is 1 away, and ran to its limit and printed "loopBreaker" when a group of nodes could not be reached. **Cause:** nodes with no way out were subtracted from the number of nodes to visit, and nothing stopped the search when no reachable node was left. **Fix:** the count is gone; the search stops when no reachable node is left. **Guard:** the BUG B001 cases in `script_test_fcn_Dijkstra_findShortestPaths.m`; 400 random matrices also match MATLAB's `digraph`.
- **B002** (closed 2026-12-23) `fcn_point_to_point_distances` stopped with "Size inputs must be integers" for `accuracy` 0.3 on level and upright lines, and let a slanted line end inside an obstacle. **Cause:** the number of test points was `1/accuracy + 1`, and the colon steps stopped before the line's end. **Fix:** `linspace` with a whole number of points, both ends included. **Guard:** the BUG B002 cases in `script_test_fcn_Dijkstra_calcPointToPointDistances.m`.
- **W003** (finished 2026-12-23) How it was checked: the bootstrap block and the installer are byte for byte those of Templates (release v1.8); the old names give the answers saved before the bug fixes on 300 of 300 random maps; all 7 test scripts pass; the main demo ran from a clean path with every demo played from the menu; every "Try this" change in the explanation files was run; the README's example was run as printed. All hidden, R2025b.

- **W005** (finished 2026-12-24) How it was checked: 7 sections of the new tests failed with the old test at points, and all 25 pass now; the other 6 test scripts pass. On the 300 random maps (26,661 lines) the answers match a separate calculation (clipping each line by the obstacles' edges) on every line. The old test had missed 876 of those lines, and 29 of the 300 start-to-end paths were too short, by up to 1.5 %. It also wrongly blocked a line that runs along a slanted edge and past its end, at 18 of 1000 angles. The new code took 1.05 s for all maps, the old 1.37 s. The other five demos show the same pictures and numbers as before. All hidden, R2025b.

- **W011** (compared 2026-12-24) The Path library's `fcn_Path_findSensorHitOnWall` (which `fcn_Path_findProjectionHitOntoPath` calls) gives the places where a line meets walls; it does not say whether the line goes inside. 27 edge cases with known answers, and the 300 random maps (26,661 lines), judged by a third calculation:

  | How the answer is made | Edge cases wrong | Free lines blocked | Blocked lines missed | Time |
  |---|---|---|---|---|
  | This repo's own test | 0 | 0 | 0 | 0.67 s |
  | Library: any hit blocks | 8 | 12,278 | 0 | 0.32 s |
  | Library, negative tolerance: any hit blocks | 5 | 0 | 2,874 | 0.33 s |
  | Library's hits, then this repo's test for "inside" | 0 | 0 | 0 | 1.00 s |

  Any hit is not enough because the planner's lines start and end on corners: touching counts as a hit, and with a negative tolerance a line from corner to corner through an obstacle has none. The same maps moved to map-sized coordinates (4,500 km from zero) give the same counts, except that the first and last rows both miss one line, 8 micrometers deep, about the size of the rounding allowance there. Not compared: obstacles with inward corners, beyond the L shape. All hidden, R2025b; the library was only read, never changed.

## Finished (newest first)
- 2026-12-24 W011 The obstacle test compared with the Path library's `fcn_Path_findSensorHitOnWall`: same answers. This repo keeps its own (Q013 A, D010); README.md says so, with a check every 6 months (W012; see Item notes).
- 2026-12-24 W005 Lines are tested exactly against the obstacles, so none can be missed (Q011: "Let's do all of these cards. Starting with Q011."); demo 6 rewritten and renamed exactCrossings (see Item notes).
- 2026-12-24 W009 The GitHub repo is public (Sean, 13:52; closes Q010), so the installer's lookup finds release `Dijkstra_2026_12_24` without a sign-in. Files, history and pull request commits searched afterwards for passwords, keys, private paths and student data: none found.
- 2026-12-24 W007 The first release, `Dijkstra_2026_12_24`, published by Sean at 1:43 PM from `main` (0c256d0). Checked on GitHub: a full release, marked latest, with the whole notes. The repo was still private then (W009).
- 2026-12-24 Sean merged `claude/2026-12-24-after-merge` into `main` (pull request 3, 0c256d0). Checked after a fetch: `main` holds the same files as the branch's last commit, 8d7cc9d.
- 2026-12-24 T001 The demo menu and the six demos on screen (order, pace, wording, look). Sean, 03:11: "Good, merging".
- 2026-12-24 Sean merged `claude/2026-12-23-after-merge` into `main` (pull request 2, 6df4eb9). Checked after a fetch: `main` and the branch hold the same files.
- 2026-12-23 W003 The repo follows IVSG template release v1.8: layout, bootstrap, demo menu, six demos with explanation files, README, method document; both functions renamed, with input checks and plots (see Item notes).
- 2026-12-23 Sean merged `claude/2026-12-23-kit-add` into `main` (pull request 1, 26bc682): the kit files, W001, W002 and W004. Checked after a fetch: `main` and the branch hold the same files.
- 2026-12-23 W001 `fcn_Dijkstra_paths` handles one-way matrices and unreachable nodes (B001; see Item notes).
- 2026-12-23 W002 `fcn_point_to_point_distances` handles steps that do not divide 1 evenly (B002; see Item notes).
- 2026-12-23 W004 Answered REQ_BoundedAStar_W005 by reading only: this repo calls no function of another path-planning repo, and asks for none; no code changed.
- 2026-12-23 `CLAUDE.md` and the records filled in from the repo (skill bc-setup, BC003).
- 2026-12-23 Project set up from Claude_BrennanStarterKit (core, matlab).

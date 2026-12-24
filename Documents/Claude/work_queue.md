# Work queue: Dijkstra   (updated 2026-12-24)
Next IDs: Q011 · S001 · W010 · D008 · T002 · B003 · L001 · R001
<!-- Kit v0.9. The kit's startup hook shows Claude this file from the top down to the Item notes, Finished or Done section, each line cut at about 260 characters: keep the important parts near the top, and every card shown (the start-up text ends with "cut for length" when it is not; long sections go below Item notes). The priorities are cards: skill session-handoff and its cards.md (template, fields, rules; Kit W084). Claude updates the ID ledger in the same edit that assigns an ID. -->

## Goals
*Two to five goals: what will be true, for whom, and what shows it is reached. Every card names one. Claude drafts them marked (draft); the user confirms.*
- **G1 The two planning functions give right answers, or a clear error, for every input they accept, for the people and repos that call them.** Done when: each function has a test script that passes, including blocked and one-way cases.
- **G2 Someone new to the repo can install it, run a demo and see a planned path without help.** Done when: the repo follows the current IVSG template and its demo runs from a fresh copy.

## Names
*Names a cold reader (who knows the user's projects but not this session) would not know.*
- **distance matrix (`p2pdist`)**: the table of straight-line distances between all points, `Inf` where an obstacle blocks the line; made by `fcn_Dijkstra_calcPointToPointDistances`, read by `fcn_Dijkstra_findShortestPaths`.
- **the old names**: `fcn_Dijkstra_paths` and `fcn_point_to_point_distances`, which now only warn and call the two functions above.
- **step size (`accuracy`)**: how far apart the points are at which a line is tested against the obstacles, as a fraction of the line's length.

## Priorities
*As of: 2026-12-24 13:45*
*One card per open W- or T-item, ranked in the user's order (#1 first). Status is Now, Waiting, Paused, Blocked or Someday; Next by is the user's first name, Claude, or a repo. Fields and rules: skill session-handoff, cards.md.*

### #1 Other IVSG repos can install this one
*The first release is published, but the GitHub repo is private, and the IVSG installer finds only public repos.*
- **Status:** Waiting
- **Goal:** G2
- **What:** Decide whether the GitHub repo becomes public, then make it so.
- **Why:** Without a sign-in, GitHub answers "404 Not Found" for this repo and its release (tried 2026-12-24), as it would for an installer. The installer's own comment says every IVSG library must be a public repo. The README's `git clone` line also fails for anyone without access.
- **How:** Claude first reads the files and the git history for private material, since `Documents/Claude/` would be public too; then Sean changes the visibility in GitHub's settings.
- **Then:** Claude repeats the check without a sign-in.
- **Next by:** Sean
- **Next:** Answer Q010.
- **Sean's part:** Light: one answer, then the setting on GitHub
- **Duration:** Claude 5 min (estimated), Sean 5 min
- **Can start:** now
- **Waits on:** Q010
- **As of:** 2026-12-24 13:45
- **ID:** W009

### #2 No obstacle can be missed, whatever the step size
*Demo 6 shows the limit: a line is tested only at points, so a thin wall or a cut corner can slip between them, with no warning.*
- **Status:** Someday
- **Goal:** G1
- **What:** Replace the test at points in `fcn_Dijkstra_calcPointToPointDistances` by a calculation of where a line crosses each obstacle's edges.
- **Why:** A missed wall gives a path through it that looks right. With step 0.25 and a wall 0.3 thick, the path was 10.77 long instead of 10.79, because it cut a corner.
- **How:** Tests first (thin wall, cut corner, along an edge, touching a corner), then compare with the present function on the 300 saved maps. The input `accuracy` would no longer matter, so what becomes of it is Sean's choice.
- **Then:** Sean reviews the branch.
- **Next by:** Sean
- **Next:** Say whether this is wanted.
- **Sean's part:** Light: one answer, then a review
- **Duration:** Claude 15 min (estimated), Sean 5 min
- **Can start:** someday
- **As of:** 2026-12-23 05:47
- **ID:** W005

### #3 The two old function names are gone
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
- **Waits on:** time. The warnings are in release Dijkstra_2026_12_24, but reach callers through the installer only once the repo is public (W009)
- **As of:** 2026-12-24 13:45
- **ID:** W006

### #4 The demo player's test passes section by section too
*One section of `script_test_fcn_Dijkstra_demoPanels` (figure 20018) fails when it runs in a fresh hidden MATLAB, and passes when the whole script runs. The Templates repo's original does the same.*
- **Status:** Blocked
- **Goal:** G2
- **What:** Take over the corrected test script from the Templates repo, once there is one.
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

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to.*
- **Q010** (W009) Should the Dijkstra GitHub repo become public, so that other IVSG repos can install it? (A) Check, then public: Claude reads the files and git history for private material and reports; Sean then changes the setting. (B) Keep it private: the installer cannot fetch it, and people with access clone it by hand; Claude says so in the README.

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
- **B001** (closed 2026-12-23) `fcn_Dijkstra_paths` gave `Inf` for node 2 of `[0 1; Inf 0]`, which is 1 away, and ran to its limit and printed "loopBreaker" when a group of nodes could not be reached. **Cause:** nodes with no way out were subtracted from the number of nodes to visit, and nothing stopped the search when no reachable node was left. **Fix:** the count is gone; the search stops when no reachable node is left. **Guard:** the BUG B001 cases in `script_test_fcn_Dijkstra_findShortestPaths.m`; 400 random matrices also match MATLAB's `digraph`.
- **B002** (closed 2026-12-23) `fcn_point_to_point_distances` stopped with "Size inputs must be integers" for `accuracy` 0.3 on level and upright lines, and let a slanted line end inside an obstacle. **Cause:** the number of test points was `1/accuracy + 1`, and the colon steps stopped before the line's end. **Fix:** `linspace` with a whole number of points, both ends included. **Guard:** the BUG B002 cases in `script_test_fcn_Dijkstra_calcPointToPointDistances.m`.
- **W003** (finished 2026-12-23) How it was checked: the bootstrap block and the installer are byte for byte those of Templates (release v1.8); the old names give the answers saved before the bug fixes on 300 of 300 random maps; all 7 test scripts pass; the main demo ran from a clean path with every demo played from the menu; every "Try this" change in the explanation files was run; the README's example was run as printed. All hidden, R2025b.

## Finished (newest first)
- 2026-12-24 W007 The first release, `Dijkstra_2026_12_24`, published by Sean at 1:43 PM from `main` (0c256d0). Checked on GitHub: a full release, marked latest, with the whole notes. The repo is private, so installers cannot fetch it yet (W009).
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

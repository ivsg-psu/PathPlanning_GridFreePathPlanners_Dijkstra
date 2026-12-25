# Dijkstra   (project code DIJKS)
<!-- Kit v0.9 (DRAFT), roles per KIT-D029. Made from Claude_BrennanStarterKit profiles: core, matlab on 2026-12-23. Filled in from the repo by skill bc-setup, 2026-12-23. Keep under ~100 lines: this file loads in every session in this repo. -->

**Owner: Sean Brennan (sbrennan@psu.edu)**   <!-- The repo owner (KIT-D029): reviews and merges into main (in branch mode Claude makes its own claude/ branches, KIT-D053; in owner-commits mode the owner makes them), approves exceptions, deletions and copies between repos. Skills say "the repo owner" and mean this person. -->

**Session marker: ✳️ Dijkstra**   <!-- One icon per project, from the list in the kit README; no two projects share one (KIT-D022). Every message starts with it, then the time. A second session on this project at the same time adds its role: ✳️ Dijkstra·UI. -->

**This file and `Documents/Claude/` are this project's rules and record.** Nothing else holds project rules (no copies in a Claude app project, no stray how-we-work files). If another document disagrees with this one, say so to the user.

## Never open   <!-- KIT-D042. Files and folders Claude must never read, search, copy or check, even when asked indirectly. Each line here ALSO gets deny rules in .claude/settings.json, so Claude Code enforces it: "Read(/<path>)", "Edit(/<path>)" and "Bash(*<distinctive part of the name>*)" (a single leading / means "from the repo root"; use /<folder>/** for a whole folder). Never "//C:/...": with the colon it matches nothing (sandbox test 2026-12-07). The Read rule stops Claude's file tools and cat; only the Bash rule stops Windows type and Get-Content; the rule in the global CLAUDE.md covers everything else (scripts, MATLAB, wildcard names). Delete this section only if the repo has no such files. -->
- (none: Sean Brennan, 2026-12-23)

## Git
- **Git mode: branch mode**   <!-- "branch mode" (default: Claude commits and pushes only claude/… branches; the repo owner merges into main) or "owner commits" (opt-out: Claude never commits). The two modes differ in .claude/settings.json. To switch modes, the repo owner runs the kit's update_repo_kit.ps1 -GitMode branch (or owner): it changes this line and the settings together, keeping the repo's own rules. Details: skill git-workflow. -->
- File sizes: under 20 MB may be committed; over 20 MB goes to `LargeData/` (never committed) unless the repo owner approves an exception, recorded in `Documents/Claude/style_exceptions.md` (KIT-D030). (GitHub warns at 50 MB and refuses 100 MB.) This repo has no `LargeData/` yet; if one is made, the repo owner backs it up by hand and says where, and Claude reminds them after major data changes and weekly.

## Purpose
- Grid-free path planning with Dijkstra's algorithm, first started by Seth Tau (2018+) (from README.md).
- Two planning functions: `fcn_Dijkstra_calcPointToPointDistances` builds the matrix of straight-line distances between points that see each other past polygon obstacles; `fcn_Dijkstra_findShortestPaths` finds the shortest path from node 1 to every other node of such a matrix (from their headers).

## Start here
- State: `Documents/Claude/handoff.md`, `work_queue.md`, `decisions.md` (the kit's start-up hook, installed on each computer, shows Claude the top of the handoff and the open work at session start).
- Paths on this computer (where this repo is, Claude's work folder `Project_Dijkstra`, git, MATLAB version): `CLAUDE.local.md`, one per computer, not committed. If it is missing, ask the user and create it from the kit's template.
- Design and reference docs: `Documents/Documentation_Dijkstra_*.md`, one per topic. Method and limits: `Documentation_Dijkstra_planningMethod.md`; one `..._DemoExplanation_<topic>.md` per demo.
- Using the Claude app instead of Claude Code: paste `Documents/Claude/claude_app_project_instructions.md` into the app project's instructions.

## Commands
- Demo: `script_demo_Dijkstra` at the repo root sets the path and opens the demo menu. Hidden, with answers in advance: `setenv('MATLABFLAG_DIJKSTRA_DEMO_MENU_RESPONSES','1|q')` first.
- Tests, after the demo has set the path: each `script_test_<function>` in `Functions/`. The slow one is `script_test_fcn_Dijkstra_demoPanels` (about 60 s); the others take under 20 s (measured 2026-12-23).
- Release check (slow, installs DebugTools): the `if 1==0` section in `script_demo_Dijkstra.m`.

## Layout (only what differs from the profile's standard)
- None: IVSG template release v1.10 (2026-12-24); `dependencies.json` is `[]`, so nothing is installed.

## Single sources ("one list in one place")
- The demos: `demoList` in `script_demo_Dijkstra.m` (EDIT HERE).

## Conventions for this repo
- Units and axes: any consistent unit; x and y in a flat plane (D004).
- Node 1 is always the start (from the header of `fcn_Dijkstra_findShortestPaths`).
- In the distance matrix, `Inf` means "no straight line"; the value in row m, column n is the distance from m to n, and may differ from n to m (D002).
- Demos draw solid lines only, never dotted or dashed: lines are told apart by color and width (L002).
- `demoPanels`, `demoMenu` and `demoIcon` are copies from the Templates repo, renamed: a fix to them goes there as a change request, never only here.

## Related repos
- Change requests to any repo go to the shared folder `%USERPROFILE%\Desktop\Claude\Requests\<that repo>\`, never into that repo (skill `change-requests`, KIT-D052).   <!-- kit line: update_repo_kit.ps1 keeps it current -->
- This repo's code calls no other IVSG repo and needs no toolbox (checked with `requiredFilesAndProducts`, 2026-12-23).
- Templates (`Errata\MATLAB\Templates`): the layout, the bootstrap block, the installer and the three demo functions come from there.
- Repos that call the old function names, removed 2026-12-24: none found in 83 public repos (RepoCensus, 2026-12-23); 204 repos were not searched, so there may be some. README.md, "Code that uses the old function names", says what to change.

## Glossary
- `p2pdist`: square matrix of point-to-point distances, `Inf` where a straight line is blocked.
- `polysplit`: one row per obstacle; its two columns are the first and last position of that obstacle's corners in `xvert`, `yvert`.
- `accuracy`: old sixth input of `fcn_Dijkstra_calcPointToPointDistances`, not used since 2026-12-24 (W005); kept in place so that older calls still run.
- `nodeDist`, `nodePath`, `pathCols`: per node, the shortest distance from node 1, the nodes on that path (one row per node, zeros at the end), and how many nodes it has.
- settled: a node whose shortest distance is final; `searchOrder` lists them in that order.

## Gotchas
- The old names `fcn_Dijkstra_paths` and `fcn_point_to_point_distances` are gone since 2026-12-24 (D011); they live on only in histories and release notes.
- An unreachable node has an empty path (zeros, `pathCols` 0) (D006).
- Where a line crosses an obstacle is calculated here, not by the Path library; README.md has a check for its bug fixes every 6 months (D010, W012).
- Lines are tested exactly since 2026-12-24 (W005). To check them with `inpolygon`, leave out the obstacle's own edges: rounding puts some points of a slanted edge "inside". A line along an edge is free.
- Running the demo menu writes `Data/answersSoFar_Dijkstra_demo.mat` (git-ignored); runs with answers in advance do not.

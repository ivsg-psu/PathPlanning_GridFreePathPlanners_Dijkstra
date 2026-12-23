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
- Two MATLAB functions: one builds the matrix of straight-line distances between points that do not cross polygon obstacles; the other finds the shortest path from node 1 to every other node of such a matrix (from fcn_point_to_point_distances.m:2, fcn_Dijkstra_paths.m:7).
- Who uses it, and which repos call it: waiting on Sean (Q001).

## Start here
- State: `Documents/Claude/handoff.md`, `work_queue.md`, `decisions.md` (the kit's start-up hook, installed on each computer, shows Claude the top of the handoff and the open work at session start).
- Paths on this computer (where this repo is, Claude's work folder `Project_Dijkstra`, git, MATLAB version): `CLAUDE.local.md`, one per computer, not committed. If it is missing, ask the user and create it from the kit's template.
- Design and reference docs: `Documents/Documentation_Dijkstra_*.md`, one per topic (only the template exists so far).
- Using the Claude app instead of Claude Code: paste `Documents/Claude/claude_app_project_instructions.md` into the app project's instructions.

## Commands
- Tests, with MATLAB's folder at the repo root: `script_test_fcn_Dijkstra_paths`, then `script_test_fcn_point_to_point_distances`; each ends with "ALL CASES PASSED" or stops at the first failure.
- Demo script: none yet (W003) (from the file list, `git ls-files`).
- The two functions in order (from fcn_point_to_point_distances.m:1, fcn_Dijkstra_paths.m:1):
  `p2pdist = fcn_point_to_point_distances(xpoints,ypoints,xvert,yvert,polysplit,accuracy);`
  `[nodeDist,nodePath,pathCols] = fcn_Dijkstra_paths(p2pdist);`

## Layout (only what differs from the profile's standard)
- Repo root: both functions and their test scripts sit here; there is no `Functions/`, demo script, installer or `Data/` (from the file list, `git ls-files`).

## Conventions for this repo
- Units and axes: UNCONFIRMED. The code names only x and y; distances come out in the unit of the inputs (from fcn_point_to_point_distances.m:45). Waiting on Sean (Q002).
- Node 1 is always the start (from fcn_Dijkstra_paths.m:24).
- In the distance matrix, `Inf` means "no straight line"; the value in row m, column n is the distance from m to n, and may differ from n to m (D002) (from fcn_Dijkstra_paths.m:5).
- Old names: neither function carries the current form `fcn_Dijkstra_` + verb + noun in full (`fcn_point_to_point_distances` has no repo prefix). Rename only as part of W003, after listing the callers (Q001) (from fcn_point_to_point_distances.m:1).

## Related repos
- Change requests to any repo go to the shared folder `%USERPROFILE%\Desktop\Claude\Requests\<that repo>\`, never into that repo (skill `change-requests`, KIT-D052).   <!-- kit line: update_repo_kit.ps1 keeps it current -->
- This repo's code calls no other IVSG repo; `inpolygon` is MATLAB's own (from fcn_point_to_point_distances.m:39).
- Repos that call these functions: waiting on Sean (Q001).

## Glossary
- `p2pdist`: square matrix of point-to-point distances, `Inf` where a straight line is blocked (from fcn_point_to_point_distances.m:14).
- `polysplit`: one row per obstacle; its two columns are the first and last index of that obstacle's vertices in `xvert`, `yvert` (from fcn_point_to_point_distances.m:39).
- `accuracy`: the step used to test a line against obstacles, as a fraction of the line's length (0.01 = 101 points), not a distance; one that does not divide 1 evenly is made smaller until it does (from fcn_point_to_point_distances.m:29).
- `nodeDist`, `nodePath`, `pathCols`: per node, the shortest distance from node 1, the nodes on that path (one row per node, zeros at the end), and how many nodes it has (from fcn_Dijkstra_paths.m:7).

## Gotchas
- Nothing in the code writes a file or prints to the command window (from a search of both functions).
- An unreachable node still gets the path `1` and `pathCols` 1; only `nodeDist` = `Inf` shows it cannot be reached (from fcn_Dijkstra_paths.m:27). Left so on purpose until the callers are known (Q001).
- An obstacle can be missed when the step is coarse: lines are checked only at sampled points, and a point on an obstacle's edge counts as free (from fcn_point_to_point_distances.m:35).

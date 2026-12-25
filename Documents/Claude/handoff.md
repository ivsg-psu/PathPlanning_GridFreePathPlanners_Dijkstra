# Handoff — 2026-12-24 20:41 ET
Was doing: the second release, `Dijkstra_2026_12_24b`, prepared on claude/2026-12-24-after-release together with its code (W013); waiting for Sean's merge, then his release from `main`.
Files touched (uncommitted): none (git log shows the last commit)
Running now: nothing
Next step: after the merge and the release, `git fetch origin`, check that `main` holds the branch's files and that the release was made from it, start a new branch, close W013.
Open questions: none
Waiting on the user: the merge and the release (W013). Waiting on Templates: REQ_Dijkstra_W008, REQ_Dijkstra_W014. Waiting on the Kit: REQ_Dijkstra_W010 (L001).
Gotchas found this session: L001: never search other repos or use the `gh` tool from here; questions about other repos' code go to RepoCensus. L003: every question to Sean goes out as a question panel (`AskUserQuestion`), which has a text box, never only as buttons in the next-step box. This repo is public, so everything committed is too, Documents/Claude/ included. `Utilities\` exists here (DebugTools, git-ignored). Section 20017 of the demo player's test measures time: run it with no other MATLAB working.
Commit message ready: none pending
Context not carried over: none. Claude's hidden checks are in Project_Dijkstra\scratch: claudeRun_releaseCheck.m is the template's release check; claudeRun_panelSections.m runs the demo player's test section by section; claudeRun_afterRemoval.m tests the planning functions; claudeRun_pathCompare.m compares with the Path library; claudeOld_calcAtPoints.m is the old test at points. Older claudeRun_ files there that call the old names no longer run.

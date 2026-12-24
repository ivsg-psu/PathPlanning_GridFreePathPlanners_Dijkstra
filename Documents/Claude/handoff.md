# Handoff — 2026-12-24 18:42 ET
Was doing: W011 finished: this repo keeps its own crossing calculation (D010), and README.md has the comparison and a 6-month check (W012). W005 waits on claude/2026-12-24-after-release for Sean's look at demo 6 (T002) and the merge.
Files touched (uncommitted): none (git log shows the last commit)
Running now: nothing
Next step: after the merge, `git fetch origin`, check main, start a new branch, move T002 to Finished. Then ask whether to publish a next release: installers get W005 only that way.
Open questions: Q014 (T002, demo 6), Q015 (W006, when to remove the old names)
Waiting on the user: Q014, Q015 and the merge. Waiting on Templates: REQ_Dijkstra_W008. Waiting on the Kit: REQ_Dijkstra_W010 (L001).
Gotchas found this session: L001: never search other repos or use the `gh` tool from here; questions about other repos' code go to RepoCensus. L003: every question to Sean goes out as a question panel (`AskUserQuestion`), which has a text box, never only as buttons in the next-step box. This repo is public, so everything committed is too, Documents/Claude/ included. `Utilities\` exists here (DebugTools, git-ignored).
Commit message ready: none pending
Context not carried over: none. Claude's hidden checks are in Project_Dijkstra\scratch: claudeRun_pathCompare.m compares with the Path library; claudeOld_calcAtPoints.m is the old test at points.

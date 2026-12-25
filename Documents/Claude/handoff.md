# Handoff — 2026-12-24 19:08 ET
Was doing: the two old function names removed (W006, D011) and T002 passed; all committed on claude/2026-12-24-after-release, which waits for Sean's merge (W013).
Files touched (uncommitted): none (git log shows the last commit)
Running now: nothing
Next step: after the merge, `git fetch origin`, check main, start a new branch, then prepare the second release: its notes must say that the old names are gone. Installers get W005 only with that release.
Open questions: none
Waiting on the user: the merge (W013). Waiting on Templates: REQ_Dijkstra_W008. Waiting on the Kit: REQ_Dijkstra_W010 (L001).
Gotchas found this session: L001: never search other repos or use the `gh` tool from here; questions about other repos' code go to RepoCensus. L003: every question to Sean goes out as a question panel (`AskUserQuestion`), which has a text box, never only as buttons in the next-step box. This repo is public, so everything committed is too, Documents/Claude/ included. `Utilities\` exists here (DebugTools, git-ignored).
Commit message ready: none pending
Context not carried over: none. Claude's hidden checks are in Project_Dijkstra\scratch: claudeRun_afterRemoval.m tests the planning functions; claudeRun_pathCompare.m compares with the Path library; claudeOld_calcAtPoints.m is the old test at points. Older claudeRun_ files there that call the old names no longer run.

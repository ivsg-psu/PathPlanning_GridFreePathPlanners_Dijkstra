# Handoff — 2026-12-24 21:13 ET
Was doing: closed W013: the second release, `Dijkstra_2026_12_24b`, is out, made from `main` (0a69571). The records are on claude/2026-12-24-after-release-b.
Files touched (uncommitted): none (git log shows the last commit)
Running now: nothing
Next step: nothing Claude can start alone. When release Templates_2026_12_24b is published, take over the corrected demo player and its test (W008, W014). The Path library check (W012) is a scheduled task of the Claude app, next on 2027-06-15, not a card (L004).
Open questions: none
Waiting on the user: nothing. Waiting on Templates: release Templates_2026_12_24b (REQ_Dijkstra_W008 and REQ_Dijkstra_W014, both repaired in it). W010 is the Kit's task now (Kit W113), off this list; its Done receipt needs only a line in seen.txt.
Gotchas found this session: L001: never search other repos or use the `gh` tool from here; questions about other repos' code go to RepoCensus. L003: every question to Sean goes out as a question panel (`AskUserQuestion`), which has a text box, never only as buttons in the next-step box. This repo is public, so everything committed is too, Documents/Claude/ included. `Utilities\` exists here (DebugTools, git-ignored). Section 20017 of the demo player's test measures time: run it with no other MATLAB working.
Commit message ready: none pending
Context not carried over: none. Claude's hidden checks are in Project_Dijkstra\scratch: claudeRun_releaseCheck.m is the template's release check; claudeRun_releaseState.m reads this repo's public release state; claudeRun_panelSections.m runs the demo player's test section by section; claudeRun_afterRemoval.m tests the planning functions; claudeRun_pathCompare.m compares with the Path library; claudeOld_calcAtPoints.m is the old test at points. Older claudeRun_ files there that call the old names no longer run.

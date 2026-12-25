# Decisions: Dijkstra
<!-- Kit v0.9. Append-only: add entries at the bottom; never edit an old one. To change a decision, add a new entry that says "supersedes D###". Decisions in the words of the person who made them. -->

## Entry format

```
## D### · YYYY-MM-DD HH:MM ET · <who decided>
<What was decided.>  ← <Q-ID or S-ID it answers, if any>
Why: <reason>
Affects: <W-IDs, files, skills>
```

---

## D001 · 2026-12-23 · Sean Brennan (sbrennan@psu.edu)
Set up this repo from Claude_BrennanStarterKit with profiles core, matlab.
Why: uniform behavior across projects.
Affects: CLAUDE.md, .claude/, Documents/Claude/.

## D002 · 2026-12-23 about 00:43 ET · Sean Brennan
"Test, then fix": Claude may test, and then fix, W001 and W002; one-way distances should work; both draft goals are accepted.  ← Q003 A, and the goals half of Q004
Source: clicked in the Kit's chat (its Q299 A) and relayed to this session by the Kit's session; not seen in this chat.
Why: not given in the relay.
Affects: W001, W002, B001, B002, G1, G2.

## D003 · 2026-12-23 05:08 to about 05:14 ET · Sean Brennan
"please make sure repo format is matched to latest template (current format is not matched well now)", with a demo menu, demos, documentation, README and cards, done unattended; then the change list approved, all seven items.  ← Q004 A (template half), Q009 A
Why: "current format is not matched well now".
Affects: W003, the whole repo.

## D004 · 2026-12-23 about 05:12 ET · Sean Brennan
Units: any consistent unit; x and y in a plane.  ← Q002 A
Why: not given.
Affects: function headers, README.md, CLAUDE.md, planningMethod.md.

## D005 · 2026-12-23 about 05:11 ET · Sean Brennan
The functions are renamed, and the old names stay as forwarders: "(A) but give deprecation warnings within the wrapping functions so that it is not a silent fail."  ← Q005 A, and Q001 ("Not sure, but if you need to know, ask Kit and RepoCensus")
Why: callers in other repos are not known; nothing should stop working, and nothing should go unnoticed.
Affects: fcn_Dijkstra_paths.m, fcn_point_to_point_distances.m, W006, style_exceptions.md.

## D006 · 2026-12-23 about 05:11 ET · Sean Brennan
A node that cannot be reached gets an empty path (zeros, 0 nodes). The old name keeps the old answer.  ← Q006 A
Why: the old answer, path 1, looks like a real path.
Affects: fcn_Dijkstra_findShortestPaths.m, demo 4.

## D007 · 2026-12-23 about 05:12 ET · Sean Brennan
All six demos; and the functions' headers name Seth Tau (2018+) as the original author.  ← Q007 A, Q008 A
Why: not given.
Affects: DemoScripts/, the two functions' headers.

## D008 · 2026-12-24 13:52 ET · Sean Brennan
The GitHub repo is public: "Visibility was changed to public."  ← Q010
Why: not given; Q010 asked it so that other IVSG repos can install this one.
Affects: W009, W006, everything committed here from now on (Documents/Claude/ included).

## D009 · 2026-12-24 13:57 ET · Sean Brennan
Build the exact obstacle test: "Let's do all of these cards. Starting with Q011."  ← Q011 A
Why: a path through a missed wall looks right, and nothing warns (from the question).
Claude's default, open to change at the review: the input `accuracy` keeps its place but is not used, so that older calls still run.
Affects: W005, fcn_Dijkstra_calcPointToPointDistances.m, demo 6.

## D010 · 2026-12-24 18:42 ET · Sean Brennan
This repo keeps its own crossing calculation: "let's use (A) but document clearly in the README that the function was compared to Path's function, and make a reminder there to check periodically (once every 6 months or so) to make sure there's no bug fixes in Path that might pass into Dijkstra also."  ← Q013 A
Why: the two gave the same answers (W011); the reminder covers the cost, that fixes in the Path library do not arrive here.
Affects: README.md, W011, W012.

## D011 · 2026-12-24, between 18:43 and 19:08 ET · Sean Brennan
The two old function names are removed: "Remove now".  ← Q015; supersedes the forwarders of D005, and the old name's answer in D006
Why: not given. The question said that no callers were found in 83 public repos, and that 204 repos were not searched.
Affects: fcn_Dijkstra_paths.m, fcn_point_to_point_distances.m and their test scripts (deleted), README.md, W006, style_exceptions.md.

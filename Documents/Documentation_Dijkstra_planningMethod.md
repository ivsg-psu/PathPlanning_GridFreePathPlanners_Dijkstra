# Design: planning a path without a grid

*How this repo plans a path: what each function does, what it assumes, and where it can go wrong. For a first look, run `script_demo_Dijkstra` and read the demo explanations. Layout from `Documentation_Dijkstra_template.md`.*

**Status:** BUILT. First written by Seth Tau (2018+); moved to IVSG template release v1.8 on 2026-12-23, Sean Brennan (drafted with Claude).

## Review now

- T002: demo 6 on screen (under "Tests for the user").

## 1. What it is for

Find the shortest path from a start to an end around obstacles that are polygons. Many planners lay a grid over the map; this one does not need to, because a shortest path around polygons only bends at their corners. So only the start, the end and the corners matter.

## 2. The two steps

1. **Which points can see each other?** `fcn_Dijkstra_calcPointToPointDistances` takes every pair of points and gives the straight-line distance between them, or `Inf` if an obstacle blocks the line. The result is the distance matrix, `p2pdist`.
2. **What is the shortest way along those lines?** `fcn_Dijkstra_findShortestPaths` runs Dijkstra's algorithm on that matrix and gives the shortest path from the first point to every other point.

```
p2pdist = fcn_Dijkstra_calcPointToPointDistances(xpoints, ypoints, xvert, yvert, polysplit);
[nodeDist, nodePath, pathCols, searchOrder] = fcn_Dijkstra_findShortestPaths(p2pdist);
```

The second step works with any matrix of distances, not only one from the first step: road lengths, times or costs, also one-way (demo 3).

## 3. How the inputs fit together

- `xpoints`, `ypoints`: the start **first**, then all corners, then the end. The search always starts at the first point.
- `xvert`, `yvert`: the corners only, one obstacle after the other, in order around each.
- `polysplit`: one row per obstacle: the positions of its first and last corner in `xvert` and `yvert`. Two obstacles with 4 and 3 corners give `[1 4; 5 7]`.
- `accuracy`: an old sixth input, no longer used. Older code may still give it; new code leaves it out.
- **Units:** any, as long as all inputs use the same one. The distances come out in that unit. x and y are the two axes of a flat plane.

## 4. How to read the outputs

| Output | For node k | If node k cannot be reached |
|---|---|---|
| `nodeDist(k)` | the length of its shortest path | `Inf` |
| `nodePath(k,1:pathCols(k))` | the nodes on that path, from 1 to k | an empty row (zeros) |
| `pathCols(k)` | how many nodes that is | 0 |
| `searchOrder` | the reachable nodes, nearest first | not in the list |

## 5. What it assumes, and its limits

- **Lines are tested exactly.** Each line is cut where it meets an obstacle's outline, and the middle of each piece is tested, so no thin obstacle or cut corner is missed (demo 6). Distances below about 1e-12 of the largest coordinate count as zero, so that rounding errors do not block a line along an edge: 5 micrometers for map coordinates of 5000 km in meters.
- **An obstacle needs an area.** One or two corners make a point or a line, which blocks nothing.
- **Edges are free.** A line along an obstacle's edge, or touching a corner, is not blocked, also where two obstacles share that edge. A path therefore touches the obstacles; to keep a distance, make the obstacles larger first.
- **Distances are zero or more.** Dijkstra's algorithm is wrong with negative ones, so the input check refuses them.
- **Obstacles may overlap** (demo 4). Corners that lie inside another obstacle do no harm.
- **The start is node 1.** To start elsewhere, put that point first (demo 3 shows how).

## 6. The old names

`fcn_Dijkstra_paths` and `fcn_point_to_point_distances` are the names from before 2026-12-23. They still work: each gives the warning `Dijkstra:deprecatedName`, then calls the new function without its input checks. The lines printed under the warning show which line of your code still uses the old name.

One answer differs: for a node that cannot be reached, `fcn_Dijkstra_paths` still gives the path `1` with 1 node, as before, where the new function gives an empty path.

## 7. How it is tested

- `script_test_fcn_Dijkstra_findShortestPaths`: known answers, and 400 random graphs (200 of them one-way) compared with MATLAB's own `digraph` and `distances`.
- `script_test_fcn_Dijkstra_calcPointToPointDistances`: known answers for squares and an L shape, thin walls, corners just cut or just touched, lines along edges at 100 angles, map-sized coordinates, wrong inputs, and 40 random obstacles checked with `inpolygon` and `polyshape`.
- `script_test_fcn_Dijkstra_paths` and `script_test_fcn_point_to_point_distances`: the old names warn and give their old answers.

## 8. Plan

1. Remove the two old names once no other repo calls them.

## Tests for the user

**T002** Demo 6, rewritten on 2026-12-24. Run this from the repo root, then choose 6:
```
script_demo_Dijkstra
```
- Is it clear why testing points along a line is not enough?
- Is panel 4 easy to read: the two red circles where the line meets the wall?
- Is the pace right?

(T001, the demo menu and the six demos on screen, passed 2026-12-24.)

## Open questions

### Question list

(none)

## Change log

- 2026-12-23, Claude, for Sean Brennan: wrote this file, with the move to template release v1.8.
- 2026-12-24 03:11, Sean Brennan, T001 (the demo menu and the six demos on screen), passed: "Good, merging".
- 2026-12-24, Claude, for Sean Brennan ("Let's do all of these cards. Starting with Q011."): section 5, lines are now tested exactly (W005).

## Sources

- The code and its tests in `Functions/`.
- `README.md`, for the repo's origin (Seth Tau, 2018+).

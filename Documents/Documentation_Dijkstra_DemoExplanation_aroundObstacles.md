# Demo: plan a path around polygon obstacles

*Script `DemoScripts/script_demo_Dijkstra_aroundObstacles.m`; it shows `fcn_Dijkstra_calcPointToPointDistances` and `fcn_Dijkstra_findShortestPaths` together. Menu option 2 of `script_demo_Dijkstra`.*

## How to run it

After `script_demo_Dijkstra` has run once (it sets the path), type:
```
script_demo_Dijkstra_aroundObstacles
```
To open it at a panel, for example panel 3:
```
demoStartPanel = 3; script_demo_Dijkstra_aroundObstacles
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 6 | The goal: the shortest way from the start to the end that crosses no obstacle | The straight line (red) is blocked |
| 2 of 6 | The setup: the points are the start, the 12 corners, and the end | No grid is needed: a shortest path only bends at corners |
| 3 of 6 | The 37 of 91 lines between two points that cross no obstacle (green) | Lines along an obstacle's edge count as free |
| 4 of 6 | The shortest path from the start to every point (orange) | One search gives all of them |
| 5 of 6 | The path to the end (blue): 5 lines, length 11.05 | |
| 6 of 6 | The summary | The path touches the corners |

## The idea

Two steps:
1. Measure the straight line between every two points, and give it the distance `Inf` if an obstacle blocks it.
2. Find the shortest path along the lines that are left.

```
% xpoints, ypoints: the start, then every corner, then the end
% polysplit: one row per obstacle, its first and last corner in xvert, yvert
p2pdist = fcn_Dijkstra_calcPointToPointDistances(xpoints, ypoints, xvert, yvert, polysplit, 0.01);
[nodeDist, nodePath, pathCols] = fcn_Dijkstra_findShortestPaths(p2pdist);
pathToEnd = nodePath(end,1:pathCols(end));
```

A path planned this way touches the obstacles. For a vehicle with a width, make each obstacle larger by the distance to keep, then plan.

## The last panel

![The last panel of the demo: three grey obstacles, the lines that cross none of them in green, the shortest path to every point in orange, and the path from start to end in blue](../Images/DemoExplanation_aroundObstacles_lastPanel.png)

## Try this

- Move the end to `[10 0]`: the path changes sides and goes below the obstacles, length 10.95.
- Add an obstacle to the list `obstacles`, with its corners in order around it.

## Where it is tested

`Functions/script_test_fcn_Dijkstra_calcPointToPointDistances.m` and `Functions/script_test_fcn_Dijkstra_findShortestPaths.m` (its second DEMO case is a path around a square).

# Demo: find the shortest paths on a small graph, node by node

*Script `DemoScripts/script_demo_Dijkstra_smallGraph.m`; it shows `fcn_Dijkstra_findShortestPaths`. Menu option 1 of `script_demo_Dijkstra`.*

## How to run it

After `script_demo_Dijkstra` has run once (it sets the path), type:
```
script_demo_Dijkstra_smallGraph
```
To open it at a panel, for example panel 3:
```
demoStartPanel = 3; script_demo_Dijkstra_smallGraph
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 5 | The goal: the shortest way from P1 to every other point | |
| 2 of 5 | The setup: 6 points, 9 lines, each with its length | The lengths are given, like roads that bend; they are not measured from the drawing |
| 3 of 5 (6 steps) | One point settled per step (green), and what its lines (orange) improve | P2 drops from 4 to 3 at step 2, P4 from 10 to 8 at step 3, P5 from 12 to 10 at step 4, P6 from 14 to 13 at step 5 |
| 4 of 5 | The shortest path to P6: P1 - P3 - P2 - P4 - P5 - P6, length 13 (blue) | It uses 5 lines, although P6 can be reached with 3 |
| 5 of 5 | The summary | The direct line from P1 to P2 has length 4; going through P3 takes only 3 |

## The idea

The search keeps the best distance known so far to every point. Again and again it takes the nearest point not yet settled, calls it settled, and looks whether that point's lines give any other point a shorter way.

A settled distance is final. Any other way to that point would have to pass through a point that is at least as far away, and lines are never shorter than zero.

```
% Row m, column n is the distance from Pm to Pn, Inf where there is no line
[nodeDist, nodePath, pathCols, searchOrder] = fcn_Dijkstra_findShortestPaths(p2pdist);
pathToEnd = nodePath(6,1:pathCols(6));   % the points on the path to P6
```

## The last panel

![The last panel of the demo: six green points joined by lines with their lengths, each point's distance from P1 beside it, and the shortest path to P6 in blue](../Images/DemoExplanation_smallGraph_lastPanel.png)

## Try this

- In `lineList`, change the length of the line from P3 to P2 from 1 to 3: the path to P2 becomes the direct line.
- Take a line out of `lineList`, for example `4 5 2`: the path to P6 changes.

## Where it is tested

`Functions/script_test_fcn_Dijkstra_findShortestPaths.m`: 400 random graphs give the same distances as MATLAB's own `digraph` and `distances`.

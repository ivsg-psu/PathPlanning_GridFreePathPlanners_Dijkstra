# Demo: one-way lines change the way there and the way back

*Script `DemoScripts/script_demo_Dijkstra_oneWayLines.m`; it shows `fcn_Dijkstra_findShortestPaths`. Menu option 3 of `script_demo_Dijkstra`.*

## How to run it

After `script_demo_Dijkstra` has run once (it sets the path), type:
```
script_demo_Dijkstra_oneWayLines
```
To open it at a panel, for example panel 3:
```
demoStartPanel = 3; script_demo_Dijkstra_oneWayLines
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 5 | The goal: from P1 to P4 and back, on a ring road that runs one way | |
| 2 of 5 | The setup: four one-way lines, with their lengths | P4 to P1 is 3, but P1 to P4 is `Inf` |
| 3 of 5 (3 steps) | The way there, one line at a time (blue) | 4, then 7, then 11 |
| 4 of 5 | The way back (orange): one line, length 3 | The points were put in a new order, P4 first |
| 5 of 5 | The summary | The distance matrix need not be the same both ways |

## The idea

In the distance matrix, row m, column n is the distance **from** point m **to** point n. A one-way line fills only one of the two values and leaves the other at `Inf`.

The search always starts at point 1. To start somewhere else, put that point first, then give the results their own numbers again:

```
newOrder = [startNode, setdiff(1:numNodes, startNode)];
[distBack, pathBack, colsBack] = fcn_Dijkstra_findShortestPaths(p2pdist(newOrder,newOrder));
k = find(newOrder==goalNode);
nodesBack = newOrder(pathBack(k,1:colsBack(k)));
```

`fcn_Dijkstra_calcPointToPointDistances` always gives the same distance both ways, so one-way lines come from your own data, such as streets or slopes.

## The last panel

![The last panel of the demo: a ring road of four points with arrows, the way from P1 to P4 in blue around three sides, and the way back in orange along the fourth](../Images/DemoExplanation_oneWayLines_lastPanel.png)

## Try this

- Add the row `1 4` to `oneWayLines`: the ring's left side now runs both ways, and the way there becomes 3.
- Take out the row `4 1`: there is no way back, so `lengthBack` is `Inf` and `nodesBack` is empty. (The narration is written for a way back that exists.)

## Where it is tested

`Functions/script_test_fcn_Dijkstra_findShortestPaths.m`, cases for bug B001: before 2026-12-23, a one-way line could give a wrong `Inf`.

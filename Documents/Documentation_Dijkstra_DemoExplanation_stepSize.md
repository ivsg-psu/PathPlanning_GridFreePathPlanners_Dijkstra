# Demo: see a coarse step miss an obstacle

*Script `DemoScripts/script_demo_Dijkstra_stepSize.m`; it shows the input `accuracy` of `fcn_Dijkstra_calcPointToPointDistances`. Menu option 6 of `script_demo_Dijkstra`.*

## How to run it

After `script_demo_Dijkstra` has run once (it sets the path), type:
```
script_demo_Dijkstra_stepSize
```
To open it at a panel, for example panel 3:
```
demoStartPanel = 3; script_demo_Dijkstra_stepSize
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 4 | The goal: choose the step size so that no obstacle is missed | |
| 2 of 4 | The setup: a wall 0.3 thick across a straight line 10 long | |
| 3 of 4 (4 steps) | The same map planned with `accuracy` 0.25, 0.10, 0.05 and 0.02 | Only with 0.02 does a tested point (red) fall in the wall; before that, the path goes straight through it |
| 4 of 4 | The summary: 10.00 through the wall (wrong), 10.89 around it (right) | The function gives no warning when it misses a wall |

## The idea

The function does not calculate where a line crosses an obstacle. It tests points along the line, `accuracy` times the line's length apart, and calls the line blocked if any of them lies inside an obstacle. A wall thinner than the gap between two points can be missed.

The rule: keep `accuracy` below the thickness of the thinnest obstacle divided by the length of the longest line. Here that is 0.3/10 = 0.03.

```
accuracy = 0.9*thinnestObstacle/longestLine;
p2pdist = fcn_Dijkstra_calcPointToPointDistances(xpoints, ypoints, xvert, yvert, polysplit, accuracy);
```

Two limits remain:
- The rule is for lines that cross an obstacle from one side to the other. A line that only just cuts a corner is inside for a shorter distance, and can still be missed.
- A smaller step takes longer: half the step tests twice as many points.

## The last panel

![The last panel of the demo: a thin wall between the start and the end, the wrong path straight through it in dashed red, and the right path around it in blue](../Images/DemoExplanation_stepSize_lastPanel.png)

## Try this

- Add 0.03 to `stepSizes`, between 0.05 and 0.02: it finds the wall.
- Move the wall to x = 4.9 to 5.2 (change 3.1 to 4.9 and 3.4 to 5.2 in `wallXY`): now even 0.25 and 0.10 find it, by luck, since one tested point is at x = 5. Their path is still wrong: 10.77 long instead of 10.79, because it cuts a corner of the wall between two tested points.

## Where it is tested

`Functions/script_test_fcn_Dijkstra_calcPointToPointDistances.m`: several steps give the same answer on one map, and the cases for bug B002 use a step that does not divide 1 evenly.

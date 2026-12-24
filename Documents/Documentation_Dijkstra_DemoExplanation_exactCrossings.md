# Demo: see how a thin wall is never missed

*Script `DemoScripts/script_demo_Dijkstra_exactCrossings.m`; it shows how `fcn_Dijkstra_calcPointToPointDistances` decides whether a line is blocked. Menu option 6 of `script_demo_Dijkstra`.*

## How to run it

After `script_demo_Dijkstra` has run once (it sets the path), type:
```
script_demo_Dijkstra_exactCrossings
```
To open it at a panel, for example panel 3:
```
demoStartPanel = 3; script_demo_Dijkstra_exactCrossings
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 5 | The goal: tell for certain whether an obstacle blocks a line | |
| 2 of 5 | The setup: a wall 0.3 thick across a straight line 10 long | |
| 3 of 5 (4 steps) | Testing points along the line: 5, 11, 21 and 51 of them | Only with 51 does a tested point (red) fall in the wall; before that, the path goes straight through it |
| 4 of 5 | Calculating where the line meets the wall's edges: at x = 3.1 and 3.4 | The piece between them (red) is inside the wall |
| 5 of 5 | The summary: 10.00 through the wall (wrong), 10.89 around it (right) | Nothing would warn you about the wrong one |

## The idea

A line can only go from outside an obstacle to inside it where it meets the obstacle's outline. So:

1. Calculate every place where the line crosses an edge or touches a corner, and cut the line there.
2. Test the middle of each piece. If it is inside the obstacle, the whole piece is, and the line is blocked.

This works for a wall of any thickness, and needs no step size:

```
p2pdist = fcn_Dijkstra_calcPointToPointDistances(xpoints, ypoints, xvert, yvert, polysplit);
```

A piece that runs along an edge is free, and so is a line that only touches a corner.

Until 2026-12-24 this repo tested points along the line, and the input `accuracy` set how far apart they were. Older code may still give that input; it changes nothing.

## The last panel

![The last panel of the demo: a thin wall between the start and the end, the wrong path straight through it in dashed red, and the right path around it in blue](../Images/DemoExplanation_exactCrossings_lastPanel.png)

## Try this

- Make the wall much thinner: change both 3.4 to 3.101 in `wallXY`. Now 51 points miss it too; the calculated crossings still find it.
- Move the wall to x = 4.9 to 5.2 (change 3.1 to 4.9 and 3.4 to 5.2): now 5 points find it, by luck, since one of them is at x = 5. Their path is still wrong: 10.77 long instead of 10.79, because it cuts a corner of the wall between two tested points.

## Where it is tested

`Functions/script_test_fcn_Dijkstra_calcPointToPointDistances.m`: walls down to 0.00000001 thick, corners that are just cut or just touched, lines along edges, and random obstacles checked by two other methods.

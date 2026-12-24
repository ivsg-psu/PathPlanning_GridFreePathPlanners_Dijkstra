# Demo: recognize a goal that cannot be reached

*Script `DemoScripts/script_demo_Dijkstra_unreachableGoal.m`; it shows `fcn_Dijkstra_calcPointToPointDistances` and `fcn_Dijkstra_findShortestPaths`. Menu option 4 of `script_demo_Dijkstra`.*

## How to run it

After `script_demo_Dijkstra` has run once (it sets the path), type:
```
script_demo_Dijkstra_unreachableGoal
```
To open it at a panel, for example panel 4:
```
demoStartPanel = 4; script_demo_Dijkstra_unreachableGoal
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 6 | The goal of the demo: what the outputs say when there is no way | |
| 2 of 6 | The setup: four walls around the goal | The walls overlap at the corners, so no gap is left |
| 3 of 6 | The search reaches 17 of the 18 points (green), then stops by itself | Only the goal is missing |
| 4 of 6 | For the goal, `nodeDist` is `Inf` and `pathCols` is 0 | No distance, and an empty path |
| 5 of 6 | The wall on the right is gone: a path of length 13.32 (blue) | The same search, on another map |
| 6 of 6 | The summary | `Inf` is an answer, not an error |

## The idea

The search stops when no point that is left can be reached. The points it did not reach keep the distance `Inf`, a row of zeros in `nodePath`, and 0 in `pathCols`. Check this before you use a path:

```
if isinf(nodeDist(goalNode))
    disp('There is no way to the goal');
else
    pathToGoal = nodePath(goalNode,1:pathCols(goalNode));
end
```

The old function name `fcn_Dijkstra_paths` gives the path `1`, with 1 node, for such a point. It looks like a real path, which is why the new function gives an empty one.

## The last panel

![The last panel of the demo: three walls around the goal, open on the right, and the shortest path in blue going below the walls and in through the opening](../Images/DemoExplanation_unreachableGoal_lastPanel.png)

## Try this

- Take away another wall for panel 5: change `walls(1:3)` to `walls(2:4)`, which opens the left side. The path is then the straight line, length 8. (The narration of panel 5 still says "on the right".)

## Where it is tested

`Functions/script_test_fcn_Dijkstra_findShortestPaths.m`: "A node that cannot be reached has an empty path", and the cases for bug B001.

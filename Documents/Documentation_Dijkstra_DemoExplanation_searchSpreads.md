# Demo: watch the search spread over a larger map

*Script `DemoScripts/script_demo_Dijkstra_searchSpreads.m`; it shows `fcn_Dijkstra_findShortestPaths` and its output `searchOrder`, as an animation. Menu option 5 of `script_demo_Dijkstra`.*

## How to run it

After `script_demo_Dijkstra` has run once (it sets the path), type:
```
script_demo_Dijkstra_searchSpreads
```
To open it at a panel, for example panel 2 (the animation):
```
demoStartPanel = 2; script_demo_Dijkstra_searchSpreads
```

## Panel by panel

| Panel | What it shows | What to notice |
|---|---|---|
| 1 of 4 | The map: 12 obstacles, 63 points with the start and the end | |
| 2 of 4 (61 steps, an animation) | Walkers leave the start along every shortest path, all at the same speed (orange); points turn green when reached | The blue tick on the progress bar marks when the end is reached; click it to jump there |
| 3 of 4 | The shortest path to the end (blue): 4 lines, length 13.56 | |
| 4 of 4 | The summary | The end was number 61 of 63 points: the search looked almost everywhere first |

## The idea

Dijkstra's algorithm settles the points in order of their distance from the start. That is the same order in which walkers would reach them, if they left the start together at the same speed. The fourth output gives this order:

```
[nodeDist, nodePath, pathCols, searchOrder] = fcn_Dijkstra_findShortestPaths(p2pdist);
issorted(nodeDist(searchOrder))   % true: nearest first
```

The search does not know where the end is, so it spreads in every direction. Methods such as A* add a guess of the distance still to go, so that they look toward the goal first.

## The last panel

![The last panel of the demo: twelve grey obstacles, the shortest path from the start to every corner in orange, and the path to the end in blue](../Images/DemoExplanation_searchSpreads_lastPanel.png)

## Try this

- Change `mapSeed` for another map.
- Move the end close to the start, for example `endXY = [1.5 1.5]`: the end is then number 11 of 63 points, the tick on the progress bar moves to the left, and most of the search happens after it.

## Where it is tested

`Functions/script_test_fcn_Dijkstra_findShortestPaths.m` checks on 400 random graphs that every reachable point is settled once, nearest first.

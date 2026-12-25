# PathPlanning_GridFreePathPlanners_Dijkstra

<!--
The following template is based on:
Best-README-Template
Search for this, and you will find!
-->
<!-- PROJECT LOGO -->
<br />
<p align="center">

  <h2 align="center"> PathPlanning_GridFreePathPlanners_Dijkstra
  </h2>

  <p align="center">
    Grid-free path planning using Dijkstra's algorithm: the shortest path from a start to an end around polygon obstacles, with no grid laid over the map. First started by Seth Tau (2018+).
    <br />
    <br />
    <a href="https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_Dijkstra/tree/main/Documents">View Documents</a>
    ·
    <a href="https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_Dijkstra/issues">Report Bug</a>
    ·
    <a href="https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_Dijkstra/issues">Request Feature</a>
  </p>
</p>

IVSG template: README v1.1 (2026-12-12)

***

<!-- TABLE OF CONTENTS -->
<details open="open">
  <summary><h2 style="display: inline-block">Table of Contents</h2></summary>
  <ol>
    <li><a href="#about-the-project">About the Project</a></li>
    <li>
      <a href="#getting-started">Getting Started</a>
      <ul>
        <li><a href="#installation">Installation</a></li>
        <li><a href="#directories">Top-Level Directories</a></li>
        <li><a href="#dependencies">Dependencies</a></li>
        <li><a href="#check-the-path-library-every-6-months">Check the Path library every 6 months</a></li>
      </ul>
    </li>
    <li><a href="#functions">Functions</a></li>
    <li>
      <a href="#usage">Usage</a>
      <ul>
        <li><a href="#plan-a-path">Plan a path</a></li>
        <li><a href="#demos">Demos</a></li>
        <li><a href="#general-usage">General Usage</a></li>
        <li><a href="#calling-convention-required-inputs-then-namevalue-options">Calling Convention</a></li>
        <li><a href="#code-that-uses-the-old-function-names">Code that uses the old function names</a></li>
      </ul>
    </li>
    <li><a href="#license">License</a></li>
    <li><a href="#release-notes">Release notes</a></li>
    <li><a href="#contact">Contact</a></li>
  </ol>
</details>

***

<!-- ABOUT THE PROJECT -->
## About The Project

A shortest path around polygon obstacles only bends at their corners. So there is no need to lay a grid over the map: it is enough to look at the start, the end and the corners. This repo does that in two steps:

1. measure the straight line between every two of those points, and leave out the lines that an obstacle blocks;
2. find the shortest path along the lines that are left, with Dijkstra's algorithm.

![Three grey obstacles between a start and an end, the lines that cross none of them in green, the shortest path to every corner in orange, and the shortest path to the end in blue](Images/DemoExplanation_aroundObstacles_lastPanel.png)

The second step also works on its own, for any table of distances, times or costs between points, including one-way ones.

How it works, what it assumes and its limits: [Documents/Documentation_Dijkstra_planningMethod.md](Documents/Documentation_Dijkstra_planningMethod.md).

<a href="#pathplanning_gridfreepathplanners_dijkstra">Back to top</a>

***

<!-- GETTING STARTED -->
## Getting Started

To get a local copy up and running follow these simple steps.

### Installation

1. Make sure to run MATLAB R2025b or later. The code requires at least R2021a, because the functions use arguments blocks with Name=Value optional inputs (see <a href="#calling-convention-required-inputs-then-namevalue-options">Calling Convention</a>).

2. Clone the repo

   ```sh
   git clone https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_Dijkstra
   ```

3. Run the main script in the root of the folder, script_demo_Dijkstra.m. It puts this repo's folders on the MATLAB path. This repo needs no libraries, so it installs nothing and needs no internet connection.

4. Confirm it works! If the code works, script_demo_Dijkstra starts without errors, then opens a menu of demos in its own window. Click a demo (or type its number) to watch it: it plays as panels, with buttons along the bottom to step back and forward, pause, change speed, and close. Press Enter in the menu to run the next demo not yet shown; close the menu with its cross button or q.

<a href="#pathplanning_gridfreepathplanners_dijkstra">Back to top</a>

***

<!-- STRUCTURE OF THE REPO -->
### Directories

The following are the top level directories within the repository:
<ul>
 <li>/DemoScripts folder: The demos, named script_demo_Dijkstra_&lt;topic&gt;, run from the menu of script_demo_Dijkstra. Each has an explanation file, Documents/Documentation_Dijkstra_DemoExplanation_&lt;topic&gt;.md.</li>
 <li>/Data folder: Small data files, described in README_DATA.md. It holds none yet.</li>
 <li>/Documents folder: Descriptions of the functionality and usage of the functions and scripts in the repository.</li>
 <li>/Functions folder: All functions of the library, each with a test script named script_test_&lt;function name&gt;.</li>
 <li>/Images folder: The images this README and the documents in /Documents use. Rules: Images/README_IMAGES.md.</li>
 <li>/Installer folder: The installer function that the demo script would use to download libraries, if dependencies.json listed any. It is a verbatim copy of fcn_DebugTools_autoInstallRepos from DebugTools.</li>
 <li>/LargeData folder: Data files too large for GitHub. Not part of the repo (it is in .gitignore), and not used so far.</li>
 <li>/Utilities folder: Not part of the repo (it is in .gitignore). Made only by the release check, which installs DebugTools there.</li>
</ul>

<a href="#pathplanning_gridfreepathplanners_dijkstra">Back to top</a>

***

### Dependencies

This repo needs no libraries: its dependencies.json is `[]`, and the functions use only MATLAB itself, with no toolbox.

<a href="#pathplanning_gridfreepathplanners_dijkstra">Back to top</a>

***

### Check the Path library every 6 months

**Next check: June 2027.**

`fcn_Dijkstra_calcPointToPointDistances` calculates for itself where a line crosses an obstacle's edges. The Path library ([PathPlanning_PathTools_PathClassLibrary](https://github.com/ivsg-psu/PathPlanning_PathTools_PathClassLibrary)) has a function for the same calculation, `fcn_Path_findSensorHitOnWall`, with a longer history of testing and bug fixes. The two were compared on 2026-12-24:

* Both lead to the same free and blocked lines: on all 26,661 lines of 300 random maps, and on 27 special cases, such as thin walls, touched corners, and lines along edges.
* The Path function gives the places where a line meets a wall. It does not say whether the line goes inside an obstacle, so this repo needs its own test for that either way.
* This repo therefore keeps its own calculation, and does not need the Path library.

The cost of that choice: **a bug fixed in the Path library is not fixed here by itself.** So about every 6 months:

1. Open `fcn_Path_findSensorHitOnWall.m` in the Path library's `Functions` folder, and read its revision history from the newest entry back to the one in the last row below.
2. For each bug fix, ask whether `fcn_INTERNAL_isLineBlocked`, at the end of `fcn_Dijkstra_calcPointToPointDistances.m`, could have the same bug. If it could, add a test case for it to `script_test_fcn_Dijkstra_calcPointToPointDistances.m`; if that test fails, fix the function.
3. Add a row below, and change the date of the next check above.

| Checked | Newest entry in the Path function's revision history | Result |
|---|---|---|
| 2026-12-24 | 2025_06_23 | Same answers; nothing to take over |

<a href="#pathplanning_gridfreepathplanners_dijkstra">Back to top</a>

***

<!-- FUNCTION DEFINITIONS -->
## Functions

#### fcn_Dijkstra_calcPointToPointDistances

Gives the straight-line distance between every two points, or `Inf` where a polygon obstacle blocks the line.

```matlab
p2pdist = fcn_Dijkstra_calcPointToPointDistances(xpoints, ypoints, xvert, yvert, polysplit, FigNum=1);
```

Older code also gives a sixth input, `accuracy`. It is no longer used, and may stay or be left out.

#### fcn_Dijkstra_findShortestPaths

Gives the shortest path, and its length, from the first point to every other point, using Dijkstra's algorithm.

```matlab
[nodeDist, nodePath, pathCols, searchOrder] = fcn_Dijkstra_findShortestPaths(p2pdist, FigNum=2);
```

#### fcn_Dijkstra_demoPanels, fcn_Dijkstra_demoMenu, fcn_Dijkstra_demoIcon

Play the demos and show their menu. They are the IVSG template's functions, renamed for this repo, and are not needed for planning.

<a href="#pathplanning_gridfreepathplanners_dijkstra">Back to top</a>

***

## Usage

### Plan a path

After script_demo_Dijkstra has run once, this plans a path around one square. It can be copied as it is:

```matlab
% One obstacle: a square, its corners in order around it
xvert = [1 2 2 1];
yvert = [-1 -1 1 1];
polysplit = [1 4];      % one row per obstacle: its first and last corner

% The points: the start, every corner, the end
xpoints = [0 xvert 3];
ypoints = [0 yvert 0];

% Which points can see each other, and how far apart are they?
p2pdist = fcn_Dijkstra_calcPointToPointDistances(xpoints, ypoints, xvert, yvert, polysplit);

% The shortest path from the start to the end
[nodeDist, nodePath, pathCols] = fcn_Dijkstra_findShortestPaths(p2pdist);
if isinf(nodeDist(end))
    disp('There is no way to the end');
else
    pathToEnd = nodePath(end,1:pathCols(end));
    fprintf('Length %.2f, through points %s\n', nodeDist(end), mat2str(pathToEnd));
end
```

It prints `Length 3.83, through points [1 2 3 6]`.

Any unit may be used, as long as all inputs use the same one. An obstacle blocks a line however thin it is (demo 6); a line along its edge, or touching a corner, is free.

<a href="#pathplanning_gridfreepathplanners_dijkstra">Back to top</a>

***

### Demos

| Demo | Shows | Explanation |
|---|---|---|
| 1 | The shortest paths on a small graph, node by node | [smallGraph](Documents/Documentation_Dijkstra_DemoExplanation_smallGraph.md) |
| 2 | A path around polygon obstacles | [aroundObstacles](Documents/Documentation_Dijkstra_DemoExplanation_aroundObstacles.md) |
| 3 | One-way lines: the way there and the way back differ | [oneWayLines](Documents/Documentation_Dijkstra_DemoExplanation_oneWayLines.md) |
| 4 | A goal that cannot be reached | [unreachableGoal](Documents/Documentation_Dijkstra_DemoExplanation_unreachableGoal.md) |
| 5 | The search spreading over a larger map, as an animation | [searchSpreads](Documents/Documentation_Dijkstra_DemoExplanation_searchSpreads.md) |
| 6 | Why a thin wall is never missed | [exactCrossings](Documents/Documentation_Dijkstra_DemoExplanation_exactCrossings.md) |

<a href="#pathplanning_gridfreepathplanners_dijkstra">Back to top</a>

***

### General Usage

Each of the functions has an associated test script, using the convention

```matlab
script_test_fcn_fcnname
```

where fcnname is the function name as listed above.

As well, each of the functions includes a well-documented header that explains inputs and outputs. These are supported by MATLAB's help style so that one can type:

```matlab
help fcn_fcnname
```

for any function to view function details.

<a href="#pathplanning_gridfreepathplanners_dijkstra">Back to top</a>

***

### Calling Convention: Required Inputs, Then Name=Value Options

Required inputs are given in order. Optional inputs are given as Name=Value pairs after the required inputs, in any order. Any option that is not given takes its default. For example:

```matlab
nodeDist = fcn_Dijkstra_findShortestPaths(p2pdist, NodeXY=[xpoints' ypoints'], FigNum=1);
```

FigNum draws the result in that figure. Passing FigNum=-1 runs a function in fast mode: input checks, debugging, and plotting are skipped. Input checks can also be turned off for every function by setting two environment variables. Note that script_demo_Dijkstra sets MATLABFLAG_DIJKSTRA_FLAG_CHECK_INPUTS to "1" when it starts, so set these after running it:

```matlab
setenv("MATLABFLAG_DIJKSTRA_FLAG_CHECK_INPUTS","0");
setenv("MATLABFLAG_DIJKSTRA_FLAG_DO_DEBUG","0");
```

<a href="#pathplanning_gridfreepathplanners_dijkstra">Back to top</a>

***

### Code that uses the old function names

| Old name | New name |
|---|---|
| fcn_Dijkstra_paths | fcn_Dijkstra_findShortestPaths |
| fcn_point_to_point_distances | fcn_Dijkstra_calcPointToPointDistances |

The old names have been removed. Code that calls them stops with "Unrecognized function or variable": replace the old name with the new one. The inputs are the same. One output differs: for a point that cannot be reached, the new function gives an empty path (zeros, and 0 points), where the old one gave the path `1`.

Release Dijkstra_2026_12_24, the first one, is the last with the old names; they are gone since Dijkstra_2026_12_24b. There they still work, and give a warning that shows which line of your code to change.

<a href="#pathplanning_gridfreepathplanners_dijkstra">Back to top</a>

***

## License

Distributed under the MIT License. See `LICENSE` for more information.

<a href="#pathplanning_gridfreepathplanners_dijkstra">Back to top</a>

***

## Release notes

Releases are listed newest first. Each release's full notes are cut from the demo script's revision history at release time.

### Dijkstra_2026_12_24b: exact obstacle test, old names removed

Lines are now tested exactly against the obstacles, so a thin wall or a cut corner is never missed. The two old function names are gone. This is the second release of the same day, so its name ends in b.

#### Fixed

* **Missed obstacles.** `fcn_Dijkstra_calcPointToPointDistances` calculates where a line crosses an obstacle's edges, instead of testing points along the line. Before, an obstacle thinner than the step between two tested points could be missed, with no warning, and the path then went through it.
* **Lines along a slanted edge.** A line that runs along a slanted edge and past its end could be blocked by a rounding error. It is now free, like every line along an edge.

#### What's new

* **No step size to choose.** The input `accuracy` is no longer used. It may be left out; code that gives it still runs.
* **Demo 6** is rewritten: it shows why testing points along a line is not enough, and how the crossings are calculated. Its script is now `script_demo_Dijkstra_exactCrossings` (was `script_demo_Dijkstra_stepSize`).
* **Compared with the Path library.** Its `fcn_Path_findSensorHitOnWall` leads to the same answers; see <a href="#check-the-path-library-every-6-months">Check the Path library every 6 months</a>.

#### How to update

* Replace `fcn_Dijkstra_paths` with `fcn_Dijkstra_findShortestPaths`, and `fcn_point_to_point_distances` with `fcn_Dijkstra_calcPointToPointDistances`. The inputs are the same; see <a href="#code-that-uses-the-old-function-names">Code that uses the old function names</a>.

#### What may break

* **The old function names are removed.** Code that still calls them stops with "Unrecognized function or variable". They work, with a warning, in release Dijkstra_2026_12_24.
* **Some answers change.** Where an obstacle was missed before, the distance is now `Inf`, and the shortest path may be longer, or there may be none.

### Dijkstra_2026_12_24: first release

Two bug fixes, clearer function names, and a menu of six demos. The planning method itself, first written by Seth Tau (2018+), is the same.

#### Fixed

* **One-way distances.** `fcn_Dijkstra_paths` could give `Inf` for a point that can be reached, when a line led to it but none led away from it. This could only happen when the distance from one point to another differs from the distance back.
* **Unreachable points.** When some points could not be reached, the search ran on to a limit and printed "loopBreaker". It now stops by itself and prints nothing.
* **Uneven step sizes.** `fcn_point_to_point_distances` stopped with an error, or left the end of a line untested, when `accuracy` did not divide 1 evenly (0.3, for example).

#### What's new

* **New function names.** `fcn_Dijkstra_findShortestPaths` (was `fcn_Dijkstra_paths`) and `fcn_Dijkstra_calcPointToPointDistances` (was `fcn_point_to_point_distances`). Both check their inputs and can plot their result with `FigNum`.
* **The order of the search.** `fcn_Dijkstra_findShortestPaths` has a fourth output, `searchOrder`: the points in the order they were settled, nearest first.
* **Six demos.** Run `script_demo_Dijkstra` for a menu. Each demo has an explanation in `Documents/`.
* **Documentation.** `Documents/Documentation_Dijkstra_planningMethod.md` explains the method, its assumptions and its limits.
* **IVSG template release v1.8.** The repo has the standard layout. It needs no other library and no toolbox.

#### How to update

* Replace the old function names with the new ones; the inputs are the same. The old names still work and give a warning that names the new one.

#### What may break

* **A point that cannot be reached** gets an empty path from `fcn_Dijkstra_findShortestPaths` (zeros, and 0 points), where the old function gives the path `1`. The old name still gives the old answer.
* **The functions moved** from the root folder to `Functions/`. Code that added only the root folder to the MATLAB path must add `Functions/` too.

#### Known limit

* An obstacle thinner than the step between two tested points can be missed, with no warning, and so can a corner that a line only just cuts. Keep `accuracy` below the thinnest obstacle divided by the longest line; demo 6 shows why.

<a href="#pathplanning_gridfreepathplanners_dijkstra">Back to top</a>

***

<!-- CONTACT -->
## Contact

Sean Brennan - [sbrennan@psu.edu](mailto:sbrennan@psu.edu)

Project Link: [https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_Dijkstra](https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_Dijkstra)

<a href="#pathplanning_gridfreepathplanners_dijkstra">Back to top</a>

***

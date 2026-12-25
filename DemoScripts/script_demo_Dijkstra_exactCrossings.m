%% script_demo_Dijkstra_exactCrossings
% Demo: how to tell whether a line is blocked by an obstacle. Testing points
% along the line can miss a thin wall, and the planned path then goes
% straight through it. Calculating where the line crosses the wall's edges
% cannot miss it; that is what this repo does.
%
% How to run: first run script_demo_Dijkstra from the repo root (it puts
% this repo's folders on the path), then either choose this demo from its
% menu, or type:
%       script_demo_Dijkstra_exactCrossings
% To open it at a chosen panel (as an explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 3; script_demo_Dijkstra_exactCrossings
%
% It shows its work as panels in one figure, played by
% fcn_Dijkstra_demoPanels: the text at the top narrates each panel, and
% the buttons along the bottom go back and forward, pause, and change
% speed. It prints nothing to the Command Window. It ends when the reader
% presses Close (or q, or Escape) or closes the figure.
%
% This script was written on 2026_12_23 by S. Brennan (drafted with Claude)
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: demo script v2.1 (2026-12-22)

% REVISION HISTORY:
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_demo_Dijkstra_stepSize
%   % * First write of the script
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_demo_Dijkstra_exactCrossings
%   % * Renamed from script_demo_Dijkstra_stepSize, and rewritten: the
%   %   repo's function now calculates the crossings, so the test at points
%   %   is done here, only to compare
%   % * Solid lines only

% TO-DO:
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


%% Settings for this demo
secondsPerStep = 2.5;             % how long each step shows while playing
numPointsToTry = [5 11 21 51];    % EDIT HERE: how many points to test along each line, few to many

%% Check that this repo is set up
% Demo scripts use the repo's functions, so the path must be set first.
if ~exist('fcn_Dijkstra_findShortestPaths','file') || ~exist('fcn_Dijkstra_demoPanels','file')
	error('Run script_demo_Dijkstra first, from the repo root: it puts this repo''s folders on the path.');
end

%% The goal, and the panel to start at
% The menu sets demoMenuChoice just before it runs this script, so the
% figure carries the option's number. A reader (or an explanation file)
% may set demoStartPanel to open the demo at that panel.
if exist('demoMenuChoice','var')
	demoLabel = sprintf('Demo %s', demoMenuChoice);
	clear demoMenuChoice
else
	demoLabel = 'Demo';
end
goalText = sprintf('%s: see how a thin wall is never missed', demoLabel);
if exist('demoStartPanel','var')
	startPanel = demoStartPanel;
	clear demoStartPanel
else
	startPanel = 1;
end

%% The work: every result the panels show, computed first
% The start, the end, and one thin wall between them
startXY = [0 0];
endXY = [10 0];
wallXY = [3.1 -2; 3.4 -2; 3.4 2; 3.1 2];
wallThickness = max(wallXY(:,1)) - min(wallXY(:,1));
pointXY = [startXY; wallXY; endXY];
numPoints = size(pointXY,1);

% Testing at points: the path found with each number of points, and the
% points tested on the straight line from start to end
numTries = numel(numPointsToTry);
pathLengths = zeros(1,numTries);
pathNodes = cell(1,numTries);
testX = cell(1,numTries);
flagsHit = false(1,numTries);
for ith_try = 1:numTries
	distancesAtPoints = fcn_INTERNAL_calcAtPoints(pointXY, wallXY, numPointsToTry(ith_try));
	[nodeDist, nodePath, pathCols] = fcn_Dijkstra_findShortestPaths(distancesAtPoints);
	pathLengths(ith_try) = nodeDist(numPoints);
	pathNodes{ith_try} = nodePath(numPoints,1:pathCols(numPoints));
	flagsHit(ith_try) = isinf(distancesAtPoints(1,numPoints));
	testX{ith_try} = linspace(startXY(1), endXY(1), numPointsToTry(ith_try));
end

% Calculating the crossings: this repo's function
p2pdist = fcn_Dijkstra_calcPointToPointDistances(pointXY(:,1), pointXY(:,2), wallXY(:,1), wallXY(:,2), [1 4]);
[nodeDist, nodePath, pathCols] = fcn_Dijkstra_findShortestPaths(p2pdist);
exactLength = nodeDist(numPoints);
exactNodes = nodePath(numPoints,1:pathCols(numPoints));

% What the drawing function needs, in one structure
sceneData.PointXY = pointXY;
sceneData.WallXY = wallXY;
sceneData.PathLengths = pathLengths;
sceneData.PathNodes = pathNodes;
sceneData.TestX = testX;
sceneData.FlagsHit = flagsHit;
sceneData.LineLength = norm(endXY-startXY);
sceneData.CrossingX = [min(wallXY(:,1)) max(wallXY(:,1))]; % the straight line is level, and the wall's sides are upright
sceneData.ExactLength = exactLength;
sceneData.ExactNodes = exactNodes;

%% The panels: one per step of the story
% Each panel's drawing function draws the whole scene from scratch, so any
% panel can be shown again. Panel 3 has one step per number of points.
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex);
panels = [ ...
	fcn_INTERNAL_makePanel({'Panel 1 (goal): tell for certain whether an obstacle blocks a line, however thin it is'}, ...
	1, secondsPerStep, drawStage(1)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 2 (setup): a wall only %.1f thick, on a straight line %.0f long. Is the line blocked?', wallThickness, sceneData.LineLength)}, ...
	1, secondsPerStep, drawStage(2)); ...
	fcn_INTERNAL_makePanel({'Panel 3: one way is to test points along the line. More and more points:'}, ...
	numTries, secondsPerStep, drawStage(3)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 4: a better way is to calculate where the line meets the wall''s edges: at x = %.1f and x = %.1f.', sceneData.CrossingX); ...
	'The middle of the piece between them is inside the wall, so the line is blocked. No step size is needed.'}, ...
	1, secondsPerStep, drawStage(4)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 5 (summary): with %.0f points per line the path is %.2f long, through the wall; with the crossings it is %.2f, around it.', ...
	numPointsToTry(1), pathLengths(1), exactLength); ...
	'Notice: a path through a wall looks like any other result, so nothing would warn you.'; ...
	['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
	1, secondsPerStep, drawStage(5))];

%% Play the panels
fcn_Dijkstra_demoPanels(panels, Goal=goalText, FigureTag='script_demo_Dijkstra_exactCrossings', StartPanel=startPanel);


%% Functions follow
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   ______                _   _
%  |  ____|              | | (_)
%  | |__ _   _ _ __   ___| |_ _  ___  _ __  ___
%  |  __| | | | '_ \ / __| __| |/ _ \| '_ \/ __|
%  | |  | |_| | | | | (__| |_| | (_) | | | \__ \
%  |_|   \__,_|_| |_|\___|\__|_|\___/|_| |_|___/
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Functions
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% fcn_INTERNAL_calcAtPoints
function distances = fcn_INTERNAL_calcAtPoints(pointXY, wallXY, numTests)
% The way NOT to do it, for comparison: a line counts as blocked only if one
% of numTests points along it falls inside the wall
numPoints = size(pointXY,1);
distances = zeros(numPoints);
for fromPoint = 1:numPoints
	for toPoint = fromPoint+1:numPoints
		testX = linspace(pointXY(fromPoint,1), pointXY(toPoint,1), numTests);
		testY = linspace(pointXY(fromPoint,2), pointXY(toPoint,2), numTests);
		[in, on] = inpolygon(testX, testY, wallXY(:,1), wallXY(:,2));
		if any(in & ~on)
			distances(fromPoint,toPoint) = Inf;
		else
			distances(fromPoint,toPoint) = norm(pointXY(toPoint,:)-pointXY(fromPoint,:));
		end
		distances(toPoint,fromPoint) = distances(fromPoint,toPoint);
	end
end
end % Ends fcn_INTERNAL_calcAtPoints

%% fcn_INTERNAL_makePanel
function panel = fcn_INTERNAL_makePanel(lines, numSteps, secondsPerStep, drawFunction)
% One panel, with the fields fcn_Dijkstra_demoPanels reads
panel.Lines = lines;
panel.Nsteps = numSteps;
panel.Seconds = secondsPerStep;
panel.DrawFcn = drawFunction;
end % Ends fcn_INTERNAL_makePanel

%% fcn_INTERNAL_drawScene
function stepLines = fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex)
% Draws one stage (1 the map, 2 the line to test, 3 the tested points and
% the path for try stepIndex, 4 the crossings, 5 the wrong and the right
% path) into cleared axes
stepLines = {};
pointXY = sceneData.PointXY;
axis(demoAxes,'equal');
xlim(demoAxes,[-1 11]);
ylim(demoAxes,[-4 4]);
xlabel(demoAxes,'x');
ylabel(demoAxes,'y');

% The wall
patch(demoAxes, sceneData.WallXY(:,1), sceneData.WallXY(:,2), [0.6 0.6 0.6], 'DisplayName', 'The wall');

% Stages 2 and 4: the line to test
if 2 == stage || 4 == stage
	plot(demoAxes, pointXY([1 end],1), pointXY([1 end],2), 'k-', 'LineWidth', 2,'DisplayName', 'The straight line, start to end');
end

% Stage 3: the path found with this many points, and the points tested on
% the straight line, those inside the wall in red
if 3 == stage
	thisPath = sceneData.PathNodes{stepIndex};
	thisX = sceneData.TestX{stepIndex};
	plot(demoAxes, pointXY(thisPath,1), pointXY(thisPath,2), 'b-', 'LineWidth', 4, ...
		'DisplayName', sprintf('Path found: %.2f', sceneData.PathLengths(stepIndex)));
	flagsInside = thisX > min(sceneData.WallXY(:,1)) & thisX < max(sceneData.WallXY(:,1));
	plot(demoAxes, thisX(~flagsInside), zeros(1,nnz(~flagsInside)), 'k.', 'MarkerSize', 16, 'LineStyle', 'none', 'DisplayName', 'Tested, free');
	if any(flagsInside)
		plot(demoAxes, thisX(flagsInside), zeros(1,nnz(flagsInside)), 'r.', 'MarkerSize', 26, 'LineStyle', 'none', 'DisplayName', 'Tested, in the wall');
	end
	if sceneData.FlagsHit(stepIndex)
		resultText = 'The wall is found, and the path goes around it.';
	else
		resultText = 'No point falls in the wall, so the path goes straight through it.';
	end
	stepLines = {sprintf('%.0f points, %.2f apart. %s', numel(thisX), sceneData.LineLength/(numel(thisX)-1), resultText)};
end

% Stage 4: the piece inside the wall, and the two crossings
if 4 == stage
	plot(demoAxes, sceneData.CrossingX, [0 0], 'r-', 'LineWidth', 6, 'DisplayName', 'The piece inside the wall');
	plot(demoAxes, sceneData.CrossingX, [0 0], 'ro', 'MarkerSize', 13, 'LineWidth', 2, 'LineStyle', 'none', 'DisplayName', 'The line meets an edge');
end

% Stage 5: the two paths
if 5 == stage
	coarsePath = sceneData.PathNodes{1};
	plot(demoAxes, pointXY(coarsePath,1), pointXY(coarsePath,2), 'r-', 'LineWidth', 4,...
		'DisplayName', sprintf('%.0f points per line: %.2f, wrong', numel(sceneData.TestX{1}), sceneData.PathLengths(1)));
	plot(demoAxes, pointXY(sceneData.ExactNodes,1), pointXY(sceneData.ExactNodes,2), 'b-', 'LineWidth', 4, ...
		'DisplayName', sprintf('Calculated crossings: %.2f, right', sceneData.ExactLength));
end

% The start and the end
plot(demoAxes, pointXY(1,1), pointXY(1,2), 'ko', 'MarkerSize', 11, 'MarkerFaceColor', 'g', 'HandleVisibility', 'off');
plot(demoAxes, pointXY(end,1), pointXY(end,2), 'ks', 'MarkerSize', 12, 'MarkerFaceColor', 'r', 'HandleVisibility', 'off');
text(demoAxes, pointXY(1,1), pointXY(1,2)+0.6, 'Start', 'HorizontalAlignment', 'center');
text(demoAxes, pointXY(end,1), pointXY(end,2)+0.6, 'End', 'HorizontalAlignment', 'center');

legend(demoAxes); % fcn_Dijkstra_demoPanels places it under the plot, centered
end % Ends fcn_INTERNAL_drawScene

%% script_demo_Dijkstra_stepSize
% Demo: a line is tested against the obstacles only at points along it. If
% those points are too far apart, a thin wall slips between them, and the
% planned path goes straight through it. The demo ends with a rule for
% choosing the step.
%
% How to run: first run script_demo_Dijkstra from the repo root (it puts
% this repo's folders on the path), then either choose this demo from its
% menu, or type:
%       script_demo_Dijkstra_stepSize
% To open it at a chosen panel (as an explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 3; script_demo_Dijkstra_stepSize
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
% - First write of the script

% TO-DO:
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


%% Settings for this demo
secondsPerStep = 2.5;              % how long each step shows while playing
stepSizes = [0.25 0.1 0.05 0.02];  % EDIT HERE: the values of accuracy to try, coarse to fine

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
goalText = sprintf('%s: see a coarse step miss an obstacle', demoLabel);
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
wallThickness = 0.3;
pointXY = [startXY; wallXY; endXY];
numPoints = size(pointXY,1);

% The path found with each step size, and the points at which the straight
% line from start to end is tested
numSizes = numel(stepSizes);
pathLengths = zeros(1,numSizes);
pathNodes = cell(1,numSizes);
testX = cell(1,numSizes);
flagsHit = false(1,numSizes);
for ith_size = 1:numSizes
	p2pdist = fcn_Dijkstra_calcPointToPointDistances(pointXY(:,1), pointXY(:,2), wallXY(:,1), wallXY(:,2), [1 4], stepSizes(ith_size));
	[nodeDist, nodePath, pathCols] = fcn_Dijkstra_findShortestPaths(p2pdist);
	pathLengths(ith_size) = nodeDist(numPoints);
	pathNodes{ith_size} = nodePath(numPoints,1:pathCols(numPoints));
	flagsHit(ith_size) = isinf(p2pdist(1,numPoints));
	testX{ith_size} = linspace(startXY(1), endXY(1), ceil(round(1/stepSizes(ith_size),6))+1);
end

% The rule: the step along the longest line must be shorter than the
% thinnest obstacle
lineLength = norm(endXY-startXY);
largestSafeStep = wallThickness/lineLength;

% What the drawing function needs, in one structure
sceneData.PointXY = pointXY;
sceneData.WallXY = wallXY;
sceneData.StepSizes = stepSizes;
sceneData.PathLengths = pathLengths;
sceneData.PathNodes = pathNodes;
sceneData.TestX = testX;
sceneData.FlagsHit = flagsHit;
sceneData.LineLength = lineLength;

%% The panels: one per step of the story
% Each panel's drawing function draws the whole scene from scratch, so any
% panel can be shown again. Panel 3 has one step per step size.
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex);
panels = [ ...
	fcn_INTERNAL_makePanel({'Panel 1 (goal): choose the step size (the input accuracy) so that no obstacle is missed'}, ...
	1, secondsPerStep, drawStage(1)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 2 (setup): a wall only %.1f thick, on a straight line %.0f long. The line is tested only at points along it.', wallThickness, lineLength)}, ...
	1, secondsPerStep, drawStage(2)); ...
	fcn_INTERNAL_makePanel({'Panel 3: the same map, planned with smaller and smaller steps'}, ...
	numSizes, secondsPerStep, drawStage(3)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 4 (summary): with accuracy %.2f the path is %.2f long and goes through the wall; with %.2f it is %.2f, around it.', ...
	stepSizes(1), pathLengths(1), stepSizes(end), pathLengths(end)); ...
	sprintf('Notice: keep accuracy below (thinnest obstacle)/(longest line), here %.1f/%.0f = %.2f. A larger one may still work, by luck.', ...
	wallThickness, lineLength, largestSafeStep); ...
	['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
	1, secondsPerStep, drawStage(4))];

%% Play the panels
fcn_Dijkstra_demoPanels(panels, Goal=goalText, FigureTag='script_demo_Dijkstra_stepSize', StartPanel=startPanel);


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
% Draws one stage (1 the map, 2 the line to test, 3 the test points and path
% for step size stepIndex, 4 the paths of the coarsest and finest steps)
% into cleared axes
stepLines = {};
pointXY = sceneData.PointXY;
axis(demoAxes,'equal');
xlim(demoAxes,[-1 11]);
ylim(demoAxes,[-4 4]);
xlabel(demoAxes,'x');
ylabel(demoAxes,'y');

% The wall
patch(demoAxes, sceneData.WallXY(:,1), sceneData.WallXY(:,2), [0.6 0.6 0.6], 'DisplayName', 'The wall');

% Stage 2: the line to test
if 2 == stage
	plot(demoAxes, pointXY([1 end],1), pointXY([1 end],2), 'r:', 'LineWidth', 2, 'DisplayName', 'The straight line, start to end');
end

% Stage 3: the path found with this step, and the points tested on the
% straight line, those inside the wall in red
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
	stepLines = {sprintf('accuracy = %.2f: %.0f points, %.2f apart. %s', sceneData.StepSizes(stepIndex), numel(thisX), ...
		sceneData.LineLength/(numel(thisX)-1), resultText)};
end

% Stage 4: the two paths
if 4 == stage
	coarsePath = sceneData.PathNodes{1};
	finePath = sceneData.PathNodes{end};
	plot(demoAxes, pointXY(coarsePath,1), pointXY(coarsePath,2), 'r--', 'LineWidth', 3, ...
		'DisplayName', sprintf('accuracy %.2f: %.2f, wrong', sceneData.StepSizes(1), sceneData.PathLengths(1)));
	plot(demoAxes, pointXY(finePath,1), pointXY(finePath,2), 'b-', 'LineWidth', 4, ...
		'DisplayName', sprintf('accuracy %.2f: %.2f, right', sceneData.StepSizes(end), sceneData.PathLengths(end)));
end

% The start and the end
plot(demoAxes, pointXY(1,1), pointXY(1,2), 'ko', 'MarkerSize', 11, 'MarkerFaceColor', 'g', 'HandleVisibility', 'off');
plot(demoAxes, pointXY(end,1), pointXY(end,2), 'ks', 'MarkerSize', 12, 'MarkerFaceColor', 'r', 'HandleVisibility', 'off');
text(demoAxes, pointXY(1,1), pointXY(1,2)+0.6, 'Start', 'HorizontalAlignment', 'center');
text(demoAxes, pointXY(end,1), pointXY(end,2)+0.6, 'End', 'HorizontalAlignment', 'center');

legend(demoAxes); % fcn_Dijkstra_demoPanels places it under the plot, centered
end % Ends fcn_INTERNAL_drawScene

%% script_demo_Dijkstra_unreachableGoal
% Demo: a goal walled in on all sides cannot be reached. The search stops by
% itself, and its outputs say so: the distance is Inf and the path is empty.
% Taking away one wall opens a way.
%
% How to run: first run script_demo_Dijkstra from the repo root (it puts
% this repo's folders on the path), then either choose this demo from its
% menu, or type:
%       script_demo_Dijkstra_unreachableGoal
% To open it at a chosen panel (as an explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 3; script_demo_Dijkstra_unreachableGoal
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
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Left out the input accuracy, which is no longer used

% TO-DO:
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


%% Settings for this demo
secondsPerStep = 2; % how long each step shows while playing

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
goalText = sprintf('%s: recognize a goal that cannot be reached', demoLabel);
if exist('demoStartPanel','var')
	startPanel = demoStartPanel;
	clear demoStartPanel
else
	startPanel = 1;
end

%% The work: every result the panels show, computed first
% The start, the goal, and four walls around the goal, each a rectangle.
% The walls overlap at their corners, so no gap is left. The last one, on
% the right, is taken away for panel 5.
startXY = [0 3];
goalXY = [8 3];
walls = {[6 1; 6.5 1; 6.5 5; 6 5], [6 1; 10 1; 10 1.5; 6 1.5], [6 4.5; 10 4.5; 10 5; 6 5], [9.5 1; 10 1; 10 5; 9.5 5]};

% With all four walls, then with the first three
closedMap = fcn_INTERNAL_planPath(startXY, goalXY, walls);
openMap = fcn_INTERNAL_planPath(startXY, goalXY, walls(1:3));

% The outputs a reader would check, for the goal (the last point)
goalDistance = closedMap.NodeDist(end);
goalPathCount = closedMap.PathCols(end);

%% The panels: one per step of the story
% Each panel's drawing function draws the whole scene up to that panel
% (its "stage"), from scratch, so any panel can be shown again.
drawStage = @(mapData, stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, mapData, stage);
panels = [ ...
	fcn_INTERNAL_makePanel({'Panel 1 (goal): what do the outputs say when there is no way to the goal?'}, ...
	1, secondsPerStep, drawStage(closedMap,1)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 2 (setup): %.0f walls that overlap at the corners surround the goal. The points are the start, their corners, and the goal.', numel(walls))}, ...
	1, secondsPerStep, drawStage(closedMap,2)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 3: the search reaches %.0f of the %.0f points (green), then stops by itself: no line leads further in', ...
	numel(closedMap.SearchOrder), numel(closedMap.NodeDist))}, 1, secondsPerStep, drawStage(closedMap,3)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 4: for the goal, nodeDist is %.0f and pathCols is %.0f: no distance, and an empty path', goalDistance, goalPathCount); ...
	'In your code, check isinf(nodeDist(goal)) before you use the path.'}, 1, secondsPerStep, drawStage(closedMap,4)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 5: take away the wall on the right, and the same search finds a way, %.2f long', openMap.NodeDist(end))}, ...
	1, secondsPerStep, drawStage(openMap,5)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 6 (summary): walled in, the goal''s distance is Inf; with one wall gone, it is %.2f.', openMap.NodeDist(end)); ...
	'Notice: Inf is an answer, not an error. The search has tried every line it could reach.'; ...
	['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
	1, secondsPerStep, drawStage(openMap,5))];

%% Play the panels
fcn_Dijkstra_demoPanels(panels, Goal=goalText, FigureTag='script_demo_Dijkstra_unreachableGoal', StartPanel=startPanel);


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

%% fcn_INTERNAL_planPath
function mapData = fcn_INTERNAL_planPath(startXY, goalXY, walls)
% Plans from the start to the goal past the walls, and keeps what the
% drawing function needs
vertexXY = vertcat(walls{:});
numVertices = cellfun(@(corners) size(corners,1), walls)';
lastVertex = cumsum(numVertices);
polysplit = [lastVertex-numVertices+1, lastVertex];
mapData.PointXY = [startXY; vertexXY; goalXY];
mapData.Walls = walls;
mapData.P2pdist = fcn_Dijkstra_calcPointToPointDistances(mapData.PointXY(:,1), mapData.PointXY(:,2), ...
	vertexXY(:,1), vertexXY(:,2), polysplit);
[mapData.NodeDist, mapData.NodePath, mapData.PathCols, mapData.SearchOrder] = fcn_Dijkstra_findShortestPaths(mapData.P2pdist);
end % Ends fcn_INTERNAL_planPath

%% fcn_INTERNAL_makePanel
function panel = fcn_INTERNAL_makePanel(lines, numSteps, secondsPerStep, drawFunction)
% One panel, with the fields fcn_Dijkstra_demoPanels reads
panel.Lines = lines;
panel.Nsteps = numSteps;
panel.Seconds = secondsPerStep;
panel.DrawFcn = drawFunction;
end % Ends fcn_INTERNAL_makePanel

%% fcn_INTERNAL_drawScene
function stepLines = fcn_INTERNAL_drawScene(demoAxes, mapData, stage)
% Draws the scene up to a stage (1 the map, 2 the points, 3 the lines and
% the points reached, 4 the goal marked as not reached, 5 the path to the
% goal, on the map with a wall gone) into cleared axes
stepLines = {};
pointXY = mapData.PointXY;
numPoints = size(pointXY,1);
axis(demoAxes,'equal');
xlim(demoAxes,[-1 11]);
ylim(demoAxes,[-1 7]);
xlabel(demoAxes,'x');
ylabel(demoAxes,'y');

% The walls
for ith_wall = 1:numel(mapData.Walls)
	corners = mapData.Walls{ith_wall};
	wallPatch = patch(demoAxes, corners(:,1), corners(:,2), [0.6 0.6 0.6], 'EdgeColor', [0.4 0.4 0.4], 'DisplayName', 'Walls');
	if ith_wall > 1
		set(wallPatch, 'HandleVisibility', 'off'); % one legend entry for all of them
	end
end

% Stage 3: the lines that cross no wall, as one plot object
if stage >= 3
	[fromPoints, toPoints] = find(isfinite(triu(mapData.P2pdist,1)) & triu(true(numPoints),1));
	lineX = [pointXY(fromPoints,1) pointXY(toPoints,1) NaN(numel(fromPoints),1)]';
	lineY = [pointXY(fromPoints,2) pointXY(toPoints,2) NaN(numel(fromPoints),1)]';
	plot(demoAxes, lineX(:), lineY(:), '-', 'Color', [0.5 0.8 0.5], 'DisplayName', 'Lines that cross no wall');
end

% Stage 5: the path to the goal
if stage >= 5
	pathToGoal = mapData.NodePath(end,1:mapData.PathCols(end));
	plot(demoAxes, pointXY(pathToGoal,1), pointXY(pathToGoal,2), 'b-', 'LineWidth', 4, ...
		'DisplayName', sprintf('Shortest path: %.2f', mapData.NodeDist(end)));
end

% Stage 2: the corners; from stage 3 on, those reached in green
if stage >= 2
	flagsReached = false(numPoints,1);
	if stage >= 3
		flagsReached(mapData.SearchOrder) = true;
	end
	flagsCorner = true(numPoints,1);
	flagsCorner([1 end]) = false;
	if any(flagsCorner & ~flagsReached)
		plot(demoAxes, pointXY(flagsCorner & ~flagsReached,1), pointXY(flagsCorner & ~flagsReached,2), 'k.', 'MarkerSize', 16, ...
			'LineStyle', 'none', 'DisplayName', 'Corners');
	end
	if any(flagsCorner & flagsReached)
		plot(demoAxes, pointXY(flagsCorner & flagsReached,1), pointXY(flagsCorner & flagsReached,2), '.', 'Color', [0 0.55 0], ...
			'MarkerSize', 20, 'LineStyle', 'none', 'DisplayName', 'Corners reached');
	end
end

% The start and the goal
plot(demoAxes, pointXY(1,1), pointXY(1,2), 'ko', 'MarkerSize', 11, 'MarkerFaceColor', 'g', 'HandleVisibility', 'off');
plot(demoAxes, pointXY(end,1), pointXY(end,2), 'ks', 'MarkerSize', 12, 'MarkerFaceColor', 'y', 'HandleVisibility', 'off');
text(demoAxes, pointXY(1,1), pointXY(1,2)+0.5, 'Start', 'HorizontalAlignment', 'center');
text(demoAxes, pointXY(end,1), pointXY(end,2)+0.5, 'Goal', 'HorizontalAlignment', 'center');
if 4 == stage
	plot(demoAxes, pointXY(end,1), pointXY(end,2), 'rx', 'MarkerSize', 26, 'LineWidth', 4, 'DisplayName', 'Cannot be reached');
	text(demoAxes, pointXY(end,1), pointXY(end,2)-0.8, 'nodeDist = Inf', 'HorizontalAlignment', 'center', 'Color', 'r', 'FontWeight', 'bold');
end

legend(demoAxes); % fcn_Dijkstra_demoPanels places it under the plot, centered
end % Ends fcn_INTERNAL_drawScene

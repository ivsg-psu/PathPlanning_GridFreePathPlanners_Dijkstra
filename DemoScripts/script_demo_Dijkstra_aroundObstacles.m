%% script_demo_Dijkstra_aroundObstacles
% Demo: plan the shortest path from a start to an end around polygon
% obstacles, with both of this repo's functions: first find which points can
% see each other, then find the shortest path along those lines.
%
% How to run: first run script_demo_Dijkstra from the repo root (it puts
% this repo's folders on the path), then either choose this demo from its
% menu, or type:
%       script_demo_Dijkstra_aroundObstacles
% To open it at a chosen panel (as an explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 3; script_demo_Dijkstra_aroundObstacles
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
% - Solid lines only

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
goalText = sprintf('%s: plan a path around polygon obstacles', demoLabel);
if exist('demoStartPanel','var')
	startPanel = demoStartPanel;
	clear demoStartPanel
else
	startPanel = 1;
end

%% The work: every result the panels show, computed first
% The start, the end, and three obstacles, each a list of corners in order
startXY = [0 3];
endXY = [10 3];
obstacles = {[2 1; 4 1; 4 4; 2 4], [5 3; 7 6; 4.8 6.5], [6 0; 8 0.5; 8.5 2.5; 7 4; 5.8 2]};

% All corners in one list, and which of them belong to each obstacle
vertexXY = vertcat(obstacles{:});
numVertices = cellfun(@(corners) size(corners,1), obstacles)';
lastVertex = cumsum(numVertices);
polysplit = [lastVertex-numVertices+1, lastVertex];

% The points: the start, every corner, the end
pointXY = [startXY; vertexXY; endXY];
numPoints = size(pointXY,1);

% Step 1: the distance between every two points that can see each other
p2pdist = fcn_Dijkstra_calcPointToPointDistances(pointXY(:,1), pointXY(:,2), vertexXY(:,1), vertexXY(:,2), polysplit);

% Step 2: the shortest path from the start to every point
[nodeDist, nodePath, pathCols] = fcn_Dijkstra_findShortestPaths(p2pdist);
pathToEnd = nodePath(numPoints,1:pathCols(numPoints));

% What the drawing function needs, in one structure
sceneData.PointXY = pointXY;
sceneData.Obstacles = obstacles;
sceneData.P2pdist = p2pdist;
sceneData.NodeDist = nodeDist;
sceneData.NodePath = nodePath;
sceneData.PathCols = pathCols;
sceneData.PathToEnd = pathToEnd;

%% The panels: one per step of the story
% Each panel's drawing function draws the whole scene up to that panel
% (its "stage"), from scratch, so any panel can be shown again.
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage);
numLines = numPoints*(numPoints-1)/2;
numFreeLines = nnz(isfinite(triu(p2pdist,1)) & triu(true(numPoints),1));
straightLength = norm(endXY-startXY);
panels = [ ...
	fcn_INTERNAL_makePanel({'Panel 1 (goal): find the shortest way from the start to the end that crosses no obstacle'}, ...
	1, secondsPerStep, drawStage(1)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 2 (setup): a shortest path only bends at corners, so the points are the start, the %.0f corners, and the end', size(vertexXY,1))}, ...
	1, secondsPerStep, drawStage(2)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 3: %.0f of the %.0f lines between two points cross no obstacle. The others get the distance Inf.', numFreeLines, numLines)}, ...
	1, secondsPerStep, drawStage(3)); ...
	fcn_INTERNAL_makePanel({'Panel 4: Dijkstra''s algorithm finds the shortest path from the start to every point at once'}, ...
	1, secondsPerStep, drawStage(4)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 5: the path to the end is one of them: %.0f lines, length %.2f', numel(pathToEnd)-1, nodeDist(numPoints))}, ...
	1, secondsPerStep, drawStage(5)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 6 (summary): the shortest path is %.2f long; the blocked straight line would be %.2f.', nodeDist(numPoints), straightLength); ...
	'Notice: the path touches the obstacles'' corners. To keep a distance from them, make the obstacles larger first.'; ...
	['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
	1, secondsPerStep, drawStage(5))];

%% Play the panels
fcn_Dijkstra_demoPanels(panels, Goal=goalText, FigureTag='script_demo_Dijkstra_aroundObstacles', StartPanel=startPanel);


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
function stepLines = fcn_INTERNAL_drawScene(demoAxes, sceneData, stage)
% Draws the scene up to a stage (1 the map, 2 the points, 3 the lines that
% are free, 4 the shortest path to every point, 5 the path to the end) into
% cleared axes
stepLines = {};
pointXY = sceneData.PointXY;
numPoints = size(pointXY,1);
axis(demoAxes,'equal');
xlim(demoAxes,[-1 11]);
ylim(demoAxes,[-1 7.5]);
xlabel(demoAxes,'x');
ylabel(demoAxes,'y');

% The obstacles
for ith_obstacle = 1:numel(sceneData.Obstacles)
	corners = sceneData.Obstacles{ith_obstacle};
	obstaclePatch = patch(demoAxes, corners(:,1), corners(:,2), [0.6 0.6 0.6], 'DisplayName', 'Obstacles');
	if ith_obstacle > 1
		set(obstaclePatch, 'HandleVisibility', 'off'); % one legend entry for all of them
	end
end

% Stage 1: the straight line that would be shortest, if it were free
if stage <= 2
	plot(demoAxes, pointXY([1 numPoints],1), pointXY([1 numPoints],2), 'r-', 'LineWidth', 2,'DisplayName', 'The straight line: blocked');
end

% Stage 3: every line that is free, as one plot object (NaN between lines)
if stage >= 3
	[fromPoints, toPoints] = find(isfinite(triu(sceneData.P2pdist,1)) & triu(true(numPoints),1));
	lineX = [pointXY(fromPoints,1) pointXY(toPoints,1) NaN(numel(fromPoints),1)]';
	lineY = [pointXY(fromPoints,2) pointXY(toPoints,2) NaN(numel(fromPoints),1)]';
	plot(demoAxes, lineX(:), lineY(:), '-', 'Color', [0.5 0.8 0.5], 'DisplayName', 'Lines that cross no obstacle');
end

% Stage 4: the last line of each point's shortest path; together they show
% every shortest path
if stage >= 4
	legX = [];
	legY = [];
	for ith_point = 2:numPoints
		lastLeg = sceneData.NodePath(ith_point,sceneData.PathCols(ith_point)+(-1:0));
		legX = [legX pointXY(lastLeg,1)' NaN]; %#ok<AGROW>
		legY = [legY pointXY(lastLeg,2)' NaN]; %#ok<AGROW>
	end
	plot(demoAxes, legX, legY, '-', 'Color', [0.9 0.5 0.1], 'LineWidth', 2, 'DisplayName', 'Shortest path to every point');
end

% Stage 5: the path to the end
if stage >= 5
	plot(demoAxes, pointXY(sceneData.PathToEnd,1), pointXY(sceneData.PathToEnd,2), 'b-', 'LineWidth', 4, ...
		'DisplayName', sprintf('Shortest path to the end: %.2f', sceneData.NodeDist(numPoints)));
end

% Stage 2: the corners as points; the start and end always
if stage >= 2
	plot(demoAxes, pointXY(2:end-1,1), pointXY(2:end-1,2), 'k.', 'MarkerSize', 16, 'DisplayName', 'The corners');
end
plot(demoAxes, pointXY(1,1), pointXY(1,2), 'ko', 'MarkerSize', 11, 'MarkerFaceColor', 'g', 'HandleVisibility', 'off');
plot(demoAxes, pointXY(end,1), pointXY(end,2), 'ks', 'MarkerSize', 12, 'MarkerFaceColor', 'r', 'HandleVisibility', 'off');
text(demoAxes, pointXY(1,1), pointXY(1,2)+0.5, 'Start', 'HorizontalAlignment', 'center');
text(demoAxes, pointXY(end,1), pointXY(end,2)+0.5, 'End', 'HorizontalAlignment', 'center');

legend(demoAxes); % fcn_Dijkstra_demoPanels places it under the plot, centered
end % Ends fcn_INTERNAL_drawScene

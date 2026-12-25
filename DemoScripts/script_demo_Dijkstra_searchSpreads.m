%% script_demo_Dijkstra_searchSpreads
% Demo: the search on a larger map, as a smooth animation. Picture walkers
% leaving the start along every shortest path at the same speed: the point
% they reach next is always the point the search settles next.
%
% How to run: first run script_demo_Dijkstra from the repo root (it puts
% this repo's folders on the path), then either choose this demo from its
% menu, or type:
%       script_demo_Dijkstra_searchSpreads
% To open it at a chosen panel (as an explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 3; script_demo_Dijkstra_searchSpreads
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
secondsPerStep = 3;     % how long each still panel shows while playing
secondsPerFrame = 0.15; % how long the animation takes from one step to the next
numFrames = 61;         % steps of the animation, from the start to the farthest point
mapSeed = 5;            % EDIT HERE for another map: any whole number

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
goalText = sprintf('%s: watch the search spread over a larger map', demoLabel);
if exist('demoStartPanel','var')
	startPanel = demoStartPanel;
	clear demoStartPanel
else
	startPanel = 1;
end

%% The work: every result the panels show, computed first
% Twelve obstacles, in 4 columns and 3 rows, each a polygon with 4 to 6
% corners around a middle that is moved a little at random. They are 3
% apart and at most 1.1 in radius, so they never touch. The random numbers
% come from a stream of their own, so the map is the same every time.
randomNumbers = RandStream('mt19937ar', 'Seed', mapSeed);
obstacles = cell(1,12);
for ith_obstacle = 1:12
	middleXY = 3*[mod(ith_obstacle-1,4), floor((ith_obstacle-1)/4)] + 0.3*(2*rand(randomNumbers,1,2)-1);
	numCorners = randi(randomNumbers, [4 6]);
	cornerAngles = 2*pi*((1:numCorners)' + 0.6*rand(randomNumbers,numCorners,1))/numCorners;
	radius = 0.8 + 0.3*rand(randomNumbers);
	obstacles{ith_obstacle} = middleXY + radius*[cos(cornerAngles) sin(cornerAngles)];
end
startXY = [-1.8 -1.4];
endXY = [10.8 3];

% All corners in one list, and which of them belong to each obstacle
vertexXY = vertcat(obstacles{:});
numVertices = cellfun(@(corners) size(corners,1), obstacles)';
lastVertex = cumsum(numVertices);
polysplit = [lastVertex-numVertices+1, lastVertex];

% The points, the distances between those that can see each other, and the
% shortest paths
pointXY = [startXY; vertexXY; endXY];
numPoints = size(pointXY,1);
p2pdist = fcn_Dijkstra_calcPointToPointDistances(pointXY(:,1), pointXY(:,2), vertexXY(:,1), vertexXY(:,2), polysplit);
[nodeDist, nodePath, pathCols, searchOrder] = fcn_Dijkstra_findShortestPaths(p2pdist);
pathToEnd = nodePath(numPoints,1:pathCols(numPoints));

% The last line of each point's path: where it comes from, and where to.
% Together they show every shortest path.
lastLines = zeros(numPoints-1,2);
for ith_point = 2:numPoints
	lastLines(ith_point-1,:) = nodePath(ith_point,pathCols(ith_point)+(-1:0));
end

% The frames of the animation: how far the walkers have gone, and the frame
% at which they have reached the end (a mark on the progress bar)
walkedDistances = linspace(0, max(nodeDist), numFrames)';
endFrame = find(walkedDistances >= nodeDist(numPoints), 1);
endPlace = find(searchOrder==numPoints);

% What the drawing function needs, in one structure
sceneData.PointXY = pointXY;
sceneData.Obstacles = obstacles;
sceneData.NodeDist = nodeDist;
sceneData.LastLines = lastLines;
sceneData.WalkedDistances = walkedDistances;
sceneData.PathToEnd = pathToEnd;

%% The panels
% The animation also has a function that moves the walkers between one
% frame and the next while it plays.
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex);
moveWalkers = @(demoAxes, stepIndex, fraction) fcn_INTERNAL_moveWalkers(demoAxes, sceneData, stepIndex, fraction);
panels = [ ...
	fcn_INTERNAL_makePanel({sprintf('Panel 1 (goal): see in what order the search visits a map with %.0f obstacles and %.0f points', numel(obstacles), numPoints)}, ...
	1, secondsPerStep, drawStage(1), [], []); ...
	fcn_INTERNAL_makePanel({'Panel 2: walkers leave the start along every shortest path, all at the same speed.'; ...
	'The blue tick on the progress bar marks when they reach the end.'}, ...
	numFrames, secondsPerFrame, drawStage(2), endFrame, moveWalkers); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 3: the shortest path to the end: %.0f lines, length %.2f', numel(pathToEnd)-1, nodeDist(numPoints))}, ...
	1, secondsPerStep, drawStage(3), [], []); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 4 (summary): the end was number %.0f of the %.0f points the search settled, %.2f from the start.', endPlace, numPoints, nodeDist(numPoints)); ...
	'Notice: the search spreads in every direction, also away from the end. It uses only distances from the start.'; ...
	['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
	1, secondsPerStep, drawStage(3), [], [])];

%% Play the panels
fcn_Dijkstra_demoPanels(panels, Goal=goalText, FigureTag='script_demo_Dijkstra_searchSpreads', StartPanel=startPanel);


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
function panel = fcn_INTERNAL_makePanel(lines, numSteps, secondsPerStep, drawFunction, markSteps, frameFunction)
% One panel, with the fields fcn_Dijkstra_demoPanels reads. markSteps lists
% the steps worth jumping to ([] for none); frameFunction draws the moments
% between steps while playing ([] for none).
panel.Lines = lines;
panel.Nsteps = numSteps;
panel.Seconds = secondsPerStep;
panel.DrawFcn = drawFunction;
panel.Marks = markSteps;
panel.FrameFcn = frameFunction;
end % Ends fcn_INTERNAL_makePanel

%% fcn_INTERNAL_drawScene
function stepLines = fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex)
% Draws one stage (1 the map, 2 the walkers at frame stepIndex, 3 every
% shortest path and the one to the end) into cleared axes
stepLines = {};
pointXY = sceneData.PointXY;
walkerOrange = [0.9 0.5 0.1];
axis(demoAxes,'equal');
xlim(demoAxes,[-3 12]);
ylim(demoAxes,[-2.5 8.5]);
xlabel(demoAxes,'x');
ylabel(demoAxes,'y');

% The obstacles
for ith_obstacle = 1:numel(sceneData.Obstacles)
	corners = sceneData.Obstacles{ith_obstacle};
	obstaclePatch = patch(demoAxes, corners(:,1), corners(:,2), [0.7 0.7 0.7], 'DisplayName', 'Obstacles');
	if ith_obstacle > 1
		set(obstaclePatch, 'HandleVisibility', 'off'); % one legend entry for all of them
	end
end
plot(demoAxes, pointXY(2:end-1,1), pointXY(2:end-1,2), 'k.', 'MarkerSize', 8, 'DisplayName', 'Their corners');

% Stage 2: the walkers' ways so far, and the points they have reached. Both
% are found again by their Tags and moved between frames.
if stage >= 2
	if 2 == stage
		walkedDistance = sceneData.WalkedDistances(stepIndex);
	else
		walkedDistance = Inf;
	end
	[waysX, waysY, flagsReached] = fcn_INTERNAL_findWays(sceneData, walkedDistance);
	plot(demoAxes, waysX, waysY, '-', 'Color', walkerOrange, 'LineWidth', 2, 'Tag', 'waysSoFar', 'DisplayName', 'Shortest path to every point');
	plot(demoAxes, pointXY(flagsReached,1), pointXY(flagsReached,2), '.', 'Color', [0 0.55 0], 'MarkerSize', 18, 'Tag', 'pointsReached', ...
		'DisplayName', 'Points settled');
	if 2 == stage
		stepLines = fcn_INTERNAL_describeWalk(sceneData, walkedDistance);
	end
end

% Stage 3: the path to the end
if stage >= 3
	plot(demoAxes, pointXY(sceneData.PathToEnd,1), pointXY(sceneData.PathToEnd,2), 'b-', 'LineWidth', 4, 'DisplayName', 'Shortest path to the end');
end

% The start and the end
plot(demoAxes, pointXY(1,1), pointXY(1,2), 'ko', 'MarkerSize', 11, 'MarkerFaceColor', 'g', 'HandleVisibility', 'off');
plot(demoAxes, pointXY(end,1), pointXY(end,2), 'ks', 'MarkerSize', 12, 'MarkerFaceColor', 'r', 'HandleVisibility', 'off');
text(demoAxes, pointXY(1,1), pointXY(1,2)-0.5, 'Start', 'HorizontalAlignment', 'center');
text(demoAxes, pointXY(end,1), pointXY(end,2)+0.5, 'End', 'HorizontalAlignment', 'center');

% No legend in the animation: building one takes far longer than the rest
% of a frame. Panel 3's legend names the same lines and points.
if 2 ~= stage
	legend(demoAxes); % fcn_Dijkstra_demoPanels places it under the plot, centered
end
end % Ends fcn_INTERNAL_drawScene

%% fcn_INTERNAL_moveWalkers
function frameLines = fcn_INTERNAL_moveWalkers(demoAxes, sceneData, stepIndex, fraction)
% Moves the walkers to a moment between frame stepIndex and the next, while
% the animation plays: fraction is how far the clock has gone from one to
% the other. Only the data of two plots change; nothing is drawn again.
nextIndex = min(stepIndex+1, numel(sceneData.WalkedDistances));
walkedDistance = sceneData.WalkedDistances(stepIndex) + ...
	fraction*(sceneData.WalkedDistances(nextIndex) - sceneData.WalkedDistances(stepIndex));
[waysX, waysY, flagsReached] = fcn_INTERNAL_findWays(sceneData, walkedDistance);
set(findobj(demoAxes, 'Tag', 'waysSoFar'), 'XData', waysX, 'YData', waysY);
set(findobj(demoAxes, 'Tag', 'pointsReached'), 'XData', sceneData.PointXY(flagsReached,1), 'YData', sceneData.PointXY(flagsReached,2));
frameLines = fcn_INTERNAL_describeWalk(sceneData, walkedDistance);
end % Ends fcn_INTERNAL_moveWalkers

%% fcn_INTERNAL_findWays
function [waysX, waysY, flagsReached] = fcn_INTERNAL_findWays(sceneData, walkedDistance)
% The part of every shortest path that lies within walkedDistance of the
% start, as one line with NaN between the pieces, and the points reached
fromPoints = sceneData.LastLines(:,1);
toPoints = sceneData.LastLines(:,2);
fromDist = sceneData.NodeDist(fromPoints);
lineLengths = sceneData.NodeDist(toPoints) - fromDist;

% How much of each line is walked: 0 not begun, 1 all of it
walkedParts = min(max((walkedDistance - fromDist)./lineLengths, 0), 1);
fromXY = sceneData.PointXY(fromPoints,:);
tipXY = fromXY + walkedParts.*(sceneData.PointXY(toPoints,:) - fromXY);
gaps = NaN(numel(fromPoints),1);
waysX = reshape([fromXY(:,1) tipXY(:,1) gaps]', 1, []);
waysY = reshape([fromXY(:,2) tipXY(:,2) gaps]', 1, []);
flagsReached = sceneData.NodeDist <= walkedDistance;
end % Ends fcn_INTERNAL_findWays

%% fcn_INTERNAL_describeWalk
function walkLines = fcn_INTERNAL_describeWalk(sceneData, walkedDistance)
% The narration for one moment of the animation
walkLines = {sprintf('The walkers have gone %.1f. Points reached: %.0f of %.0f.', walkedDistance, ...
	nnz(sceneData.NodeDist <= walkedDistance), numel(sceneData.NodeDist))};
if walkedDistance >= sceneData.NodeDist(end)
	walkLines{end+1} = sprintf('The end was reached at %.2f.', sceneData.NodeDist(end));
end
end % Ends fcn_INTERNAL_describeWalk

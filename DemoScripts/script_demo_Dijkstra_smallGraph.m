%% script_demo_Dijkstra_smallGraph
% Demo: Dijkstra's algorithm on six points, one point at a time: it always
% goes on from the nearest point not yet done, so each distance it settles
% is final.
%
% How to run: first run script_demo_Dijkstra from the repo root (it puts
% this repo's folders on the path), then either choose this demo from its
% menu, or type:
%       script_demo_Dijkstra_smallGraph
% To open it at a chosen panel (as an explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 3; script_demo_Dijkstra_smallGraph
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
goalText = sprintf('%s: find the shortest paths on a small graph, node by node', demoLabel);
if exist('demoStartPanel','var')
	startPanel = demoStartPanel;
	clear demoStartPanel
else
	startPanel = 1;
end

%% The work: every result the panels show, computed first
% The points (only for drawing), and the lines between them: from, to,
% length. The lengths are given, not measured from the drawing, as if the
% lines were roads that bend.
nodeXY = [0 0; 3 2; 3 -2; 6 2; 6 -2; 9 0];
lineList = [1 2 4; 1 3 2; 2 3 1; 2 4 5; 3 4 8; 3 5 10; 4 5 2; 4 6 6; 5 6 3];
numNodes = size(nodeXY,1);

% The distance matrix: Inf where there is no line, the same both ways
p2pdist = inf(numNodes);
p2pdist(1:numNodes+1:end) = 0;
for ith_line = 1:size(lineList,1)
	p2pdist(lineList(ith_line,1),lineList(ith_line,2)) = lineList(ith_line,3);
	p2pdist(lineList(ith_line,2),lineList(ith_line,1)) = lineList(ith_line,3);
end

% The shortest paths
[nodeDist, nodePath, pathCols, searchOrder] = fcn_Dijkstra_findShortestPaths(p2pdist);
pathToEnd = nodePath(numNodes,1:pathCols(numNodes));

% The best distances known after each point is settled: from the points
% settled so far, one line on. Column k is after k points are settled.
bestSoFar = inf(numNodes,numNodes);
for ith_settled = 1:numNodes
	settledNodes = searchOrder(1:ith_settled);
	bestSoFar(:,ith_settled) = min(nodeDist(settledNodes) + p2pdist(settledNodes,:), [], 1)';
end

% What the drawing function needs, in one structure
sceneData.NodeXY = nodeXY;
sceneData.LineList = lineList;
sceneData.NodeDist = nodeDist;
sceneData.SearchOrder = searchOrder;
sceneData.BestSoFar = bestSoFar;
sceneData.PathToEnd = pathToEnd;

%% The panels: one per step of the story
% Each panel's drawing function draws the whole scene up to that panel
% (its "stage"), from scratch, so any panel can be shown again. Panel 3
% has one step per point settled.
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex);
pathText = strjoin(compose('P%.0f', pathToEnd), ' - ');
panels = [ ...
	fcn_INTERNAL_makePanel({sprintf('Panel 1 (goal): find the shortest way from P1 to every other point, P%.0f above all', numNodes)}, ...
	1, secondsPerStep, drawStage(1)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 2 (setup): %.0f points and %.0f lines, each with its length. Travel is along lines only.', numNodes, size(lineList,1))}, ...
	1, secondsPerStep, drawStage(2)); ...
	fcn_INTERNAL_makePanel({'Panel 3: settle the nearest point not yet settled (green), then see what its lines (orange) improve'}, ...
	numNodes, 1.5*secondsPerStep, drawStage(3)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 4: the shortest path to P%.0f is %s, with length %.0f', numNodes, pathText, nodeDist(numNodes))}, ...
	1, secondsPerStep, drawStage(4)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 5 (summary): the search settled the points nearest first, and P%.0f is %.0f from P1.', numNodes, nodeDist(numNodes)); ...
	sprintf('Notice: the direct line from P1 to P2 has length %.0f, but going through P3 takes only %.0f.', p2pdist(1,2), nodeDist(2)); ...
	['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
	1, secondsPerStep, drawStage(4))];

%% Play the panels
fcn_Dijkstra_demoPanels(panels, Goal=goalText, FigureTag='script_demo_Dijkstra_smallGraph', StartPanel=startPanel);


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
% Draws the scene up to a stage (1 the points, 2 the lines, 3 the search, 4
% the path to the last point) into cleared axes. At stage 3, stepIndex says
% how many points are settled, and the step's lines say what changed.
stepLines = {};
nodeXY = sceneData.NodeXY;
lineList = sceneData.LineList;
numNodes = size(nodeXY,1);
settledGreen = [0.3 0.75 0.3];
newOrange = [0.9 0.5 0.1];
axis(demoAxes,'equal');
xlim(demoAxes,[-3 12.5]);
ylim(demoAxes,[-4 4]);
xlabel(demoAxes,'x');
ylabel(demoAxes,'y');

% How many points are settled at this stage
if stage <= 2
	numSettled = 0;
elseif 3 == stage
	numSettled = stepIndex;
else
	numSettled = numNodes;
end
settledNodes = sceneData.SearchOrder(1:numSettled);

% Stage 2: the lines, as one plot object, then their lengths
if stage >= 2
	lineX = [nodeXY(lineList(:,1),1) nodeXY(lineList(:,2),1) NaN(size(lineList,1),1)]';
	lineY = [nodeXY(lineList(:,1),2) nodeXY(lineList(:,2),2) NaN(size(lineList,1),1)]';
	plot(demoAxes, lineX(:), lineY(:), '-', 'Color', [0.7 0.7 0.7], 'LineWidth', 1.5, 'DisplayName', 'A line, with its length');
end

% Stage 3: the lines from the point just settled
if 3 == stage
	newNode = settledNodes(end);
	flagsTouching = any(lineList(:,1:2)==newNode, 2);
	plot(demoAxes, reshape(lineX(:,flagsTouching),[],1), reshape(lineY(:,flagsTouching),[],1), '-', 'Color', newOrange, 'LineWidth', 3, ...
		'DisplayName', 'Lines of the point just settled');
	stepLines = fcn_INTERNAL_describeStep(sceneData, stepIndex);
end

% Stage 4: the path to the last point
if stage >= 4
	plot(demoAxes, nodeXY(sceneData.PathToEnd,1), nodeXY(sceneData.PathToEnd,2), 'b-', 'LineWidth', 4, ...
		'DisplayName', sprintf('Shortest path to P%.0f', numNodes));
end

% The lengths of the lines, a third of the way along, so that the labels
% of two crossing lines do not meet
if stage >= 2
	for ith_line = 1:size(lineList,1)
		labelXY = (2*nodeXY(lineList(ith_line,1),:) + nodeXY(lineList(ith_line,2),:))/3;
		text(demoAxes, labelXY(1), labelXY(2), sprintf('%.0f', lineList(ith_line,3)), 'BackgroundColor', 'w', ...
			'Margin', 1, 'HorizontalAlignment', 'center');
	end
end

% The points, those settled in green, with their names inside
flagsSettled = false(numNodes,1);
flagsSettled(settledNodes) = true;
if any(~flagsSettled)
	plot(demoAxes, nodeXY(~flagsSettled,1), nodeXY(~flagsSettled,2), 'ko', 'MarkerSize', 24, 'MarkerFaceColor', 'w', ...
		'LineStyle', 'none', 'DisplayName', 'Not yet settled');
end
if any(flagsSettled)
	plot(demoAxes, nodeXY(flagsSettled,1), nodeXY(flagsSettled,2), 'ko', 'MarkerSize', 24, 'MarkerFaceColor', settledGreen, ...
		'LineStyle', 'none', 'DisplayName', 'Settled');
end
for ith_node = 1:numNodes
	text(demoAxes, nodeXY(ith_node,1), nodeXY(ith_node,2), sprintf('P%.0f', ith_node), 'HorizontalAlignment', 'center', 'FontWeight', 'bold');
end

% The best distance known to each point, outside the graph (left of the
% first point, right of the last, above the upper points, below the lower
% ones), so it does not sit on a line
if numSettled >= 1
	for ith_node = 1:numNodes
		thisDistance = sceneData.BestSoFar(ith_node,numSettled);
		if 1 == ith_node
			distanceText = 'the start';
		elseif isinf(thisDistance)
			distanceText = 'not found yet';
		else
			distanceText = sprintf('%.0f from P1', thisDistance);
		end
		labelAlignment = 'center';
		labelXY = nodeXY(ith_node,:);
		if 1 == ith_node
			labelXY = labelXY + [-0.7 0];
			labelAlignment = 'right';
		elseif numNodes == ith_node
			labelXY = labelXY + [0.7 0];
			labelAlignment = 'left';
		elseif labelXY(2) < 0
			labelXY = labelXY + [0 -0.9];
		else
			labelXY = labelXY + [0 0.9];
		end
		distanceLabel = text(demoAxes, labelXY(1), labelXY(2), distanceText, 'HorizontalAlignment', labelAlignment);
		if flagsSettled(ith_node)
			set(distanceLabel, 'FontWeight', 'bold', 'Color', [0 0.45 0]);
		end
	end
end

if stage >= 2
	legend(demoAxes); % fcn_Dijkstra_demoPanels places it under the plot, centered
end
end % Ends fcn_INTERNAL_drawScene

%% fcn_INTERNAL_describeStep
function stepLines = fcn_INTERNAL_describeStep(sceneData, stepIndex)
% Says which point was just settled, and which distances it improved
newNode = sceneData.SearchOrder(stepIndex);
distancesNow = sceneData.BestSoFar(:,stepIndex);
if 1 == stepIndex
	distancesBefore = inf(size(distancesNow));
	distancesBefore(1) = 0;
else
	distancesBefore = sceneData.BestSoFar(:,stepIndex-1);
end
changeTexts = {};
for ith_node = find(distancesNow < distancesBefore)'
	if isinf(distancesBefore(ith_node))
		changeTexts{end+1} = sprintf('P%.0f is %.0f away', ith_node, distancesNow(ith_node)); %#ok<AGROW>
	else
		changeTexts{end+1} = sprintf('P%.0f drops from %.0f to %.0f', ith_node, distancesBefore(ith_node), distancesNow(ith_node)); %#ok<AGROW>
	end
end
if isempty(changeTexts)
	changeTexts = {'nothing gets shorter'};
end
stepLines = {sprintf('Settle P%.0f, %.0f from P1. Its lines: %s.', newNode, sceneData.NodeDist(newNode), strjoin(changeTexts, ', '))};
end % Ends fcn_INTERNAL_describeStep

%% script_demo_Dijkstra_oneWayLines
% Demo: lines that can be used one way only, as on a one-way ring road, make
% the way there and the way back different. It also shows how to start the
% search from a point other than the first.
%
% How to run: first run script_demo_Dijkstra from the repo root (it puts
% this repo's folders on the path), then either choose this demo from its
% menu, or type:
%       script_demo_Dijkstra_oneWayLines
% To open it at a chosen panel (as an explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 3; script_demo_Dijkstra_oneWayLines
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
goalText = sprintf('%s: one-way lines change the way there and the way back', demoLabel);
if exist('demoStartPanel','var')
	startPanel = demoStartPanel;
	clear demoStartPanel
else
	startPanel = 1;
end

%% The work: every result the panels show, computed first
% Four corners of a ring road that runs one way: P1 to P2 to P3 to P4 and
% back to P1
nodeXY = [0 0; 4 0; 4 3; 0 3];
oneWayLines = [1 2; 2 3; 3 4; 4 1]; % from, to
numNodes = size(nodeXY,1);
endNode = 4;

% The distance matrix: row m, column n is from Pm to Pn. Each line fills one
% value only, so the matrix is not the same both ways.
p2pdist = inf(numNodes);
p2pdist(1:numNodes+1:end) = 0;
for ith_line = 1:size(oneWayLines,1)
	fromNode = oneWayLines(ith_line,1);
	toNode = oneWayLines(ith_line,2);
	p2pdist(fromNode,toNode) = norm(nodeXY(toNode,:)-nodeXY(fromNode,:));
end

% The way there: from P1 to P4
[distThere, pathThere, colsThere] = fcn_Dijkstra_findShortestPaths(p2pdist);
nodesThere = pathThere(endNode,1:colsThere(endNode));
lengthThere = distThere(endNode);

% The way back: the search always starts at the first point, so put P4
% first, search, then give the points their own numbers again
newOrder = [endNode, setdiff(1:numNodes,endNode)];
[distBack, pathBack, colsBack] = fcn_Dijkstra_findShortestPaths(p2pdist(newOrder,newOrder));
positionOfP1 = find(newOrder==1);
nodesBack = newOrder(pathBack(positionOfP1,1:colsBack(positionOfP1)));
lengthBack = distBack(positionOfP1);

% What the drawing function needs, in one structure
sceneData.NodeXY = nodeXY;
sceneData.OneWayLines = oneWayLines;
sceneData.P2pdist = p2pdist;
sceneData.NodesThere = nodesThere;
sceneData.NodesBack = nodesBack;
sceneData.LengthThere = lengthThere;
sceneData.LengthBack = lengthBack;

%% The panels: one per step of the story
% Each panel's drawing function draws the whole scene up to that panel
% (its "stage"), from scratch, so any panel can be shown again. Panel 3
% has one step per line of the way there.
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex);
textThere = strjoin(compose('P%.0f', nodesThere), ' - ');
textBack = strjoin(compose('P%.0f', nodesBack), ' - ');
panels = [ ...
	fcn_INTERNAL_makePanel({'Panel 1 (goal): go from P1 to P4 and back, on a ring road that runs one way'}, ...
	1, secondsPerStep, drawStage(1)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 2 (setup): %.0f one-way lines. From P4 to P1 is %.0f; from P1 to P4 there is no line, so that distance is Inf.', ...
	size(oneWayLines,1), p2pdist(4,1))}, 1, secondsPerStep, drawStage(2)); ...
	fcn_INTERNAL_makePanel({'Panel 3: the way there, one line at a time'}, ...
	numel(nodesThere)-1, secondsPerStep, drawStage(3)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 4: the way back is %s, only %.0f long', textBack, lengthBack); ...
	'The search always starts at the first point, so the points were put in a new order, P4 first.'}, ...
	1, secondsPerStep, drawStage(4)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 5 (summary): there: %s, %.0f long. Back: %s, %.0f long.', textThere, lengthThere, textBack, lengthBack); ...
	'Notice: the distance matrix need not be the same both ways. Row m, column n is always from m to n.'; ...
	['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
	1, secondsPerStep, drawStage(5))];

%% Play the panels
fcn_Dijkstra_demoPanels(panels, Goal=goalText, FigureTag='script_demo_Dijkstra_oneWayLines', StartPanel=startPanel);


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
% Draws one stage (1 the points, 2 the one-way lines, 3 the way there up to
% line stepIndex, 4 the way back, 5 both ways) into cleared axes
stepLines = {};
nodeXY = sceneData.NodeXY;
thereBlue = [0.1 0.3 0.9];
backOrange = [0.9 0.5 0.1];
axis(demoAxes,'equal');
xlim(demoAxes,[-1.5 5.5]);
ylim(demoAxes,[-1.5 4.5]);
xlabel(demoAxes,'x');
ylabel(demoAxes,'y');

% Stage 2: the lines, each with an arrow at its middle and its length
if stage >= 2
	fcn_INTERNAL_drawArrows(demoAxes, nodeXY, sceneData.OneWayLines, [0.6 0.6 0.6], 2, 'A one-way line');
	middleOfRing = mean(nodeXY,1);
	for ith_line = 1:size(sceneData.OneWayLines,1)
		thisLine = sceneData.OneWayLines(ith_line,:);
		middleXY = mean(nodeXY(thisLine,:),1);
		towardMiddle = (middleOfRing-middleXY)/norm(middleOfRing-middleXY);
		labelXY = middleXY + 0.5*towardMiddle; % inside the ring, clear of the arrow
		text(demoAxes, labelXY(1), labelXY(2), sprintf('%.0f', sceneData.P2pdist(thisLine(1),thisLine(2))), 'HorizontalAlignment', 'center');
	end
end

% Stages 3 and 5: the way there; at stage 3, only the lines so far
if 3 == stage || 5 == stage
	linesThere = [sceneData.NodesThere(1:end-1)' sceneData.NodesThere(2:end)'];
	if 3 == stage
		linesThere = linesThere(1:stepIndex,:);
		lengthSoFar = sum(sceneData.P2pdist(sub2ind(size(sceneData.P2pdist),linesThere(:,1),linesThere(:,2))));
		stepLines = {sprintf('Line %.0f: from P%.0f to P%.0f. The way so far is %.0f long.', stepIndex, linesThere(end,1), linesThere(end,2), lengthSoFar)};
	end
	fcn_INTERNAL_drawArrows(demoAxes, nodeXY, linesThere, thereBlue, 4, 'The way there, P1 to P4');
end

% Stages 4 and 5: the way back
if stage >= 4
	linesBack = [sceneData.NodesBack(1:end-1)' sceneData.NodesBack(2:end)'];
	fcn_INTERNAL_drawArrows(demoAxes, nodeXY, linesBack, backOrange, 4, 'The way back, P4 to P1');
end

% The points, with their names inside
plot(demoAxes, nodeXY(:,1), nodeXY(:,2), 'ko', 'MarkerSize', 24, 'MarkerFaceColor', 'w', 'LineStyle', 'none', 'HandleVisibility', 'off');
for ith_node = 1:size(nodeXY,1)
	text(demoAxes, nodeXY(ith_node,1), nodeXY(ith_node,2), sprintf('P%.0f', ith_node), 'HorizontalAlignment', 'center', 'FontWeight', 'bold');
end

if stage >= 2
	legend(demoAxes); % fcn_Dijkstra_demoPanels places it under the plot, centered
end
end % Ends fcn_INTERNAL_drawScene

%% fcn_INTERNAL_drawArrows
function fcn_INTERNAL_drawArrows(demoAxes, nodeXY, lineList, lineColor, lineWidth, displayName)
% Draws each line, with a filled arrowhead just past its middle that points
% from its first point to its second. One legend entry for all of them.
numLines = size(lineList,1);
lineX = [nodeXY(lineList(:,1),1) nodeXY(lineList(:,2),1) NaN(numLines,1)]';
lineY = [nodeXY(lineList(:,1),2) nodeXY(lineList(:,2),2) NaN(numLines,1)]';
plot(demoAxes, lineX(:), lineY(:), '-', 'Color', lineColor, 'LineWidth', lineWidth, 'DisplayName', displayName);
for ith_line = 1:numLines
	fromXY = nodeXY(lineList(ith_line,1),:);
	toXY = nodeXY(lineList(ith_line,2),:);
	alongXY = (toXY-fromXY)/norm(toXY-fromXY);
	acrossXY = [-alongXY(2) alongXY(1)];
	tipXY = (fromXY+toXY)/2 + 0.2*alongXY;
	arrowXY = [tipXY; tipXY-0.4*alongXY+0.2*acrossXY; tipXY-0.4*alongXY-0.2*acrossXY];
	patch(demoAxes, arrowXY(:,1), arrowXY(:,2), lineColor, 'EdgeColor', lineColor, 'HandleVisibility', 'off');
end
end % Ends fcn_INTERNAL_drawArrows

% script_test_fcn_Dijkstra_findShortestPaths.m
% tests fcn_Dijkstra_findShortestPaths.m
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_Dijkstra_paths
%   % * Wrote the script, with cases for bug B001 (one-way distances, and
%   %   nodes that cannot be reached)
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_Dijkstra_findShortestPaths
%   % * Renamed with its function, and moved to IVSG test script template
%   %   v1.2; added cases for the plot, the empty path of a node that cannot
%   %   be reached, searchOrder, wrong inputs, and fast mode

% TO-DO:
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


%% Set up the workspace
close all

%% Code demos start here
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%   _____                              ____   __    _____          _
%  |  __ \                            / __ \ / _|  / ____|        | |
%  | |  | | ___ _ __ ___   ___  ___  | |  | | |_  | |     ___   __| | ___
%  | |  | |/ _ \ '_ ` _ \ / _ \/ __| | |  | |  _| | |    / _ \ / _` |/ _ \
%  | |__| |  __/ | | | | | (_) \__ \ | |__| | |   | |___| (_) | (_| |  __/
%  |_____/ \___|_| |_| |_|\___/|___/  \____/|_|    \_____\___/ \__,_|\___|
%
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Demos%20Of%20Code
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Figures start with 1

close all;
fprintf(1,'Figure: 1XXXXXX: DEMO cases\n');

%% DEMO case: Four nodes, with direct lines that are not the shortest way
figNum = 10001;
titleString = sprintf('DEMO case: Four nodes, with direct lines that are not the shortest way');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

% The distances: row m, column n is the distance from node m to node n. Inf
% means there is no line between them.
p2pdist = [0   1   4   Inf
           1   0   2   6
           4   2   0   3
           Inf 6   3   0];

% The call, exactly as you would type it:
%   p2pdist - the distances, defined above
%   FigNum  - the figure to plot into (omit it for no plot)
[nodeDist, nodePath, pathCols, searchOrder] = fcn_Dijkstra_findShortestPaths(p2pdist, FigNum=figNum);

sgtitle(figHandle, titleString, 'Interpreter','none');

% For automatic testing only: check the results
% Check variable types
assert(isnumeric(nodeDist));
assert(isnumeric(nodePath));
assert(isnumeric(pathCols));
assert(isnumeric(searchOrder));

% Check variable sizes
assert(isequal(size(nodeDist),[4 1]));
assert(isequal(size(nodePath),[4 4]));
assert(isequal(size(pathCols),[4 1]));
assert(isequal(size(searchOrder),[1 4]));

% Check variable values: the best way to node 4 is 1-2-3-4, length 1+2+3
assert(isequal(nodeDist,[0; 1; 3; 6]));
assert(isequal(pathCols,[1; 2; 3; 4]));
assert(isequal(nodePath,[1 0 0 0; 1 2 0 0; 1 2 3 0; 1 2 3 4]));
assert(isequal(searchOrder,[1 2 3 4]));

% Make sure plot opened up
assert(~isempty(findobj(figHandle,'Type','axes')));

%% DEMO case: The shortest path around a square obstacle
figNum = 10002;
titleString = sprintf('DEMO case: The shortest path around a square obstacle');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

% The obstacle's corners, in order around it
xvert = [1 2 2 1];
yvert = [-1 -1 1 1];

% The points: the start, the obstacle's corners, then the end
xpoints = [0 xvert 3];
ypoints = [0 yvert 0];

% First the distances past the obstacle: it uses corners 1 to 4, and each
% line is tested at steps of 0.01 of its length
p2pdist = fcn_Dijkstra_calcPointToPointDistances(xpoints, ypoints, xvert, yvert, [1 4], 0.01);

% The call, exactly as you would type it:
%   p2pdist - the distances, found above
%   NodeXY  - where each node is, for the plot, one row per node
%   FigNum  - the figure to plot into (omit it for no plot)
[nodeDist, nodePath, pathCols] = fcn_Dijkstra_findShortestPaths(p2pdist, NodeXY=[xpoints' ypoints'], FigNum=figNum);

% The path to the end, node 6
pathToEnd = nodePath(6,1:pathCols(6));

sgtitle(figHandle, titleString, 'Interpreter','none');

% For automatic testing only: check the results. The path goes to a corner,
% along one side, then to the end: sqrt(2) + 1 + sqrt(2), through 4 nodes
assert(abs(nodeDist(6)-(2*sqrt(2)+1))<1e-10);
assert(pathCols(6)==4);
assert(isequal(pathToEnd,[1 2 3 6]) || isequal(pathToEnd,[1 5 4 6]));

% Make sure plot opened up
assert(~isempty(findobj(figHandle,'Type','axes')));


%% Check assertions for basic path operations and function testing
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                              _   _
%      /\                     | | (_)
%     /  \   ___ ___  ___ _ __| |_ _  ___  _ __  ___
%    / /\ \ / __/ __|/ _ \ '__| __| |/ _ \| '_ \/ __|
%   / ____ \\__ \__ \  __/ |  | |_| | (_) | | | \__ \
%  /_/    \_\___/___/\___|_|   \__|_|\___/|_| |_|___/
%
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Assertions
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Figures start with 2

close all;
fprintf(1,'Figure: 2XXXXXX: TEST cases\n');

%% TEST case: Random two-way matrices match MATLAB's own answer
figNum = 20001;
titleString = sprintf('TEST case: 200 random two-way matrices match MATLAB''s own answer');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

randomNumbers = RandStream('mt19937ar','Seed',1);
for ith_matrix = 1:200
    p2pdist = fcn_INTERNAL_makeMatrix(randomNumbers, 2+mod(ith_matrix,9), true);
    fcn_INTERNAL_checkAgainstDigraph(p2pdist);
end

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: One node only
figNum = 20002;
titleString = sprintf('TEST case: One node only');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

[nodeDist, nodePath, pathCols, searchOrder] = fcn_Dijkstra_findShortestPaths(0, FigNum=[]);

assert(isequal(nodeDist,0));
assert(isequal(nodePath,1));
assert(isequal(pathCols,1));
assert(isequal(searchOrder,1));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: A node that cannot be reached has an empty path
figNum = 20003;
titleString = sprintf('TEST case: A node that cannot be reached has an empty path');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

% Nodes 1 and 2 are connected; node 3 is not connected to anything
[nodeDist, nodePath, pathCols, searchOrder] = fcn_Dijkstra_findShortestPaths([0 1 Inf; 1 0 Inf; Inf Inf 0], FigNum=figNum);

assert(isequal(nodeDist,[0; 1; Inf]));
assert(isequal(nodePath,[1 0; 1 2; 0 0]));
assert(isequal(pathCols,[1; 2; 0]));
assert(isequal(searchOrder,[1 2]));

% Make sure plot opened up, and marks the node with an x
assert(~isempty(findobj(figHandle,'Type','line','Marker','x')));

%% TEST case: Wrong inputs are errors, each with its own ID
figNum = 20004;
titleString = sprintf('TEST case: Wrong inputs are errors, each with its own ID');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

badCases = {
    {[0 1 2; 1 0 2]},                      'Dijkstra:findShortestPaths:badDistances'; % not square
    {[]},                                  'Dijkstra:findShortestPaths:badDistances'; % empty
    {'abcd'},                              'Dijkstra:findShortestPaths:badDistances'; % not numbers
    {[0 NaN; 1 0]},                        'Dijkstra:findShortestPaths:badDistances'; % a NaN
    {[0 -1; 1 0]},                         'Dijkstra:findShortestPaths:badDistances'; % a negative distance
    {[0 1; 1 0], 'NodeXY', [0 0]},         'Dijkstra:findShortestPaths:badOption';    % one row for two nodes
    {[0 1; 1 0], 'NodeXY', [0 0; NaN 1]},  'Dijkstra:findShortestPaths:badOption'};   % a NaN
for ith_case = 1:size(badCases,1)
    flag_errored = false;
    try
        fcn_Dijkstra_findShortestPaths(badCases{ith_case,1}{:});
    catch ME
        flag_errored = true;
        assert(strcmp(ME.identifier, badCases{ith_case,2}), 'case %.0f: error ID %s', ith_case, ME.identifier);
    end
    assert(flag_errored, 'case %.0f did not error', ith_case);
end

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));


%% Fast Mode Tests
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%  ______        _     __  __           _        _______        _
% |  ____|      | |   |  \/  |         | |      |__   __|      | |
% | |__ __ _ ___| |_  | \  / | ___   __| | ___     | | ___  ___| |_ ___
% |  __/ _` / __| __| | |\/| |/ _ \ / _` |/ _ \    | |/ _ \/ __| __/ __|
% | | | (_| \__ \ |_  | |  | | (_) | (_| |  __/    | |  __/\__ \ |_\__ \
% |_|  \__,_|___/\__| |_|  |_|\___/ \__,_|\___|    |_|\___||___/\__|___/
%
%
% See: http://patorjk.com/software/taag/#p=display&f=Big&t=Fast%20Mode%20Tests
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Figures start with 8

close all;
fprintf(1,'Figure: 8XXXXXX: FAST mode cases\n');

%% Basic example - NO FIGURE
figNum = 80001;
fprintf(1,'Figure: %.0f: FAST mode, empty figNum\n',figNum);
figure(figNum); close(figNum);

nodeDist = fcn_Dijkstra_findShortestPaths([0 1 5; 1 0 2; 5 2 0], FigNum=[]);
assert(isequal(nodeDist,[0; 1; 3]));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
figure(figNum); close(figNum);

nodeDist = fcn_Dijkstra_findShortestPaths([0 1 5; 1 0 2; 5 2 0], FigNum=-1);
assert(isequal(nodeDist,[0; 1; 3]));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% Compare speeds of normal mode, checks off by environment variable, and fast mode
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode comparisons\n',figNum);
figure(figNum);
close(figNum);

Niterations = 100;
p2pdist = [0 1 5; 1 0 2; 5 2 0];
fprintf(1,'Timing %.0f calls in each of three modes (about 1 s)...\n', Niterations);

% Normal mode
tic;
for ith_test = 1:Niterations
    nodeDist = fcn_Dijkstra_findShortestPaths(p2pdist, FigNum=[]);
end
slow_method = toc;

% Fast mode, FigNum=-1
tic;
for ith_test = 1:Niterations
    nodeDist = fcn_Dijkstra_findShortestPaths(p2pdist, FigNum=-1);
end
fast_method = toc;

% Input checks turned off by environment variable. The code reads these
% variables only when both are set. Save the user's settings and restore
% them afterward, even if a call errors.
old_check_inputs = getenv("MATLABFLAG_DIJKSTRA_FLAG_CHECK_INPUTS");
old_do_debug     = getenv("MATLABFLAG_DIJKSTRA_FLAG_DO_DEBUG");
setenv("MATLABFLAG_DIJKSTRA_FLAG_CHECK_INPUTS","0");
setenv("MATLABFLAG_DIJKSTRA_FLAG_DO_DEBUG","0");
try
    tic;
    for ith_test = 1:Niterations
        nodeDist = fcn_Dijkstra_findShortestPaths(p2pdist, FigNum=[]);
    end
    env_method = toc;
catch ME
    setenv("MATLABFLAG_DIJKSTRA_FLAG_CHECK_INPUTS",old_check_inputs);
    setenv("MATLABFLAG_DIJKSTRA_FLAG_DO_DEBUG",old_do_debug);
    rethrow(ME);
end
setenv("MATLABFLAG_DIJKSTRA_FLAG_CHECK_INPUTS",old_check_inputs);
setenv("MATLABFLAG_DIJKSTRA_FLAG_DO_DEBUG",old_do_debug);

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

% Plot results as bar chart
barFigure = figure(373737);
clf(barFigure);
barAxes = axes('Parent',barFigure);
barLabels = {'Normal mode','Checks off (environment variable)','Fast mode (FigNum=-1)'};
X = categorical(barLabels);
X = reordercats(X,barLabels); % Forces bars to appear in this exact order, not alphabetized
Y = [slow_method env_method fast_method]*1000/Niterations;
bar(barAxes,X,Y)
ylabel(barAxes,'Execution time (Milliseconds)')
fprintf(1,'Average time per call (ms): normal %.3f, checks off by environment variable %.3f, fast mode %.3f\n',Y(1),Y(2),Y(3));


%% BUG cases
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%  ____  _    _  _____
% |  _ \| |  | |/ ____|
% | |_) | |  | | |  __    ___ __ _ ___  ___  ___
% |  _ <| |  | | | |_ |  / __/ _` / __|/ _ \/ __|
% | |_) | |__| | |__| | | (_| (_| \__ \  __/\__ \
% |____/ \____/ \_____|  \___\__,_|___/\___||___/
%
% See: http://patorjk.com/software/taag/#p=display&v=0&f=Big&t=BUG%20cases
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% All bug case figures start with the number 9

%% BUG B001: a one-way line to a node with no way out
fprintf(1,'Figure: 90001: BUG B001, a one-way line, two nodes\n');
% Node 1 reaches node 2 at distance 1, but nothing leaves node 2
nodeDist = fcn_Dijkstra_findShortestPaths([0 1; Inf 0]);
assert(isequal(nodeDist,[0; 1]));

%% BUG B001: random one-way matrices match MATLAB's own answer
fprintf(1,'Figure: 90002: BUG B001, 200 random one-way matrices match MATLAB''s own answer\n');
randomNumbers = RandStream('mt19937ar','Seed',2);
for ith_matrix = 1:200
    p2pdist = fcn_INTERNAL_makeMatrix(randomNumbers, 2+mod(ith_matrix,9), false);
    fcn_INTERNAL_checkAgainstDigraph(p2pdist);
end

%% BUG B001: a group of nodes that cannot be reached
fprintf(1,'Figure: 90003: BUG B001, an unreachable group, nothing printed\n');
% Nodes 1 and 2 are connected, and so are 3 and 4, but not to each other
p2pdist = [0   1   Inf Inf
           1   0   Inf Inf
           Inf Inf 0   1
           Inf Inf 1   0];
printedText = evalc('nodeDist = fcn_Dijkstra_findShortestPaths(p2pdist);');
assert(isequal(nodeDist,[0; 1; Inf; Inf]));
assert(isempty(printedText)); % it used to run to its limit and print 'loopBreaker'

%% Fail conditions
if 1==0

    %% Fails because p2pdist is not square
    fcn_Dijkstra_findShortestPaths([0 1 2; 1 0 2]);

    %% Fails because a distance is negative
    fcn_Dijkstra_findShortestPaths([0 -1; 1 0]);

end

fprintf(1,'ALL CASES PASSED: script_test_fcn_Dijkstra_findShortestPaths\n');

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

%% fcn_INTERNAL_makeMatrix
function p2pdist = fcn_INTERNAL_makeMatrix(randomNumbers, numNodes, flagTwoWay)
% Makes a random distance matrix in which about half of the lines are blocked
p2pdist = 1 + 9*rand(randomNumbers,numNodes);
p2pdist(rand(randomNumbers,numNodes)<0.5) = Inf;
if flagTwoWay
    % Copy the upper half onto the lower half
    p2pdist = triu(p2pdist,1);
    p2pdist = p2pdist + p2pdist';
end
p2pdist(1:numNodes+1:end) = 0;
end % Ends fcn_INTERNAL_makeMatrix

%% fcn_INTERNAL_checkAgainstDigraph
function fcn_INTERNAL_checkAgainstDigraph(p2pdist)
% Compares distances with MATLAB's digraph, adds up each returned path, and
% checks that nodes were settled nearest first
numNodes = size(p2pdist,1);
[nodeDist, nodePath, pathCols, searchOrder] = fcn_Dijkstra_findShortestPaths(p2pdist);

[fromNodes,toNodes] = find(isfinite(p2pdist) & ~eye(numNodes));
lineLengths = p2pdist(sub2ind(size(p2pdist),fromNodes,toNodes));
trueDist = distances(digraph(fromNodes,toNodes,lineLengths,numNodes),1)';

flagsReachable = isfinite(trueDist);
assert(isequal(isfinite(nodeDist),flagsReachable));
assert(all(abs(nodeDist(flagsReachable)-trueDist(flagsReachable))<1e-10));

% The legs of each path must add up to its distance
for ith_node = find(flagsReachable)'
    thisPath = nodePath(ith_node,1:pathCols(ith_node));
    assert(thisPath(1)==1 && thisPath(end)==ith_node);
    legLengths = p2pdist(sub2ind(size(p2pdist),thisPath(1:end-1),thisPath(2:end)));
    assert(abs(sum(legLengths)-nodeDist(ith_node))<1e-10);
end

% A node that cannot be reached has an empty path
assert(all(pathCols(~flagsReachable)==0));
assert(all(nodePath(~flagsReachable,:)==0,'all'));

% Every reachable node is settled once, nearest first
assert(isequal(sort(searchOrder(:)),find(flagsReachable)));
assert(issorted(nodeDist(searchOrder)));
end % Ends fcn_INTERNAL_checkAgainstDigraph

% script_test_fcn_Dijkstra_paths.m
% Tests fcn_Dijkstra_paths, which finds the shortest path from node 1 to
% every other node of a distance matrix.
%
% This script was written on 2026_12_23 by Sean Brennan (drafted with Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_Dijkstra_paths
%   % * Wrote the script, with cases for bug B001 (one-way distances, and
%   %   nodes that cannot be reached)

% TO-DO:
% - Add figure and fast-mode cases if the function gets a FigNum input

%% Set up the workspace
close all

%% DEMO cases: figures start with 1XXXX
% The function draws no figures, so the numbers only label the cases.

%% DEMO case 10001: four nodes in a chain, with shortcuts that cost more
fprintf(1,'Case 10001: four nodes, answer known by hand\n');

% Row m, column n is the distance from node m to node n.
% Inf means there is no straight line between the two nodes.
p2pdist = [0   1   4   Inf
           1   0   2   6
           4   2   0   3
           Inf 6   3   0];

[nodeDist,nodePath,pathCols] = fcn_Dijkstra_paths(p2pdist);

% Check sizes
assert(isequal(size(nodeDist),[4 1]));
assert(isequal(size(pathCols),[4 1]));
assert(size(nodePath,1)==4);

% Check values: the best way to node 4 is 1-2-3-4, with length 1+2+3
assert(isequal(nodeDist,[0; 1; 3; 6]));
assert(isequal(pathCols,[1; 2; 3; 4]));
assert(isequal(nodePath,[1 0 0 0; 1 2 0 0; 1 2 3 0; 1 2 3 4]));

%% TEST cases: figures start with 2XXXX

%% TEST case 20001: around a square obstacle
fprintf(1,'Case 20001: around a square obstacle\n');

% Node 1 is the start, nodes 2 to 5 are the square's corners, node 6 the end
xvert = [1 2 2 1];
yvert = [-1 -1 1 1];
xpoints = [0 xvert 3];
ypoints = [0 yvert 0];
p2pdist = fcn_point_to_point_distances(xpoints,ypoints,xvert,yvert,[1 4],0.01);
[nodeDist,~,pathCols] = fcn_Dijkstra_paths(p2pdist);

% Corner to corner along one side: sqrt(2) + 1 + sqrt(2), through 4 nodes
assert(abs(nodeDist(6)-(2*sqrt(2)+1))<1e-10);
assert(pathCols(6)==4);

%% TEST case 20002: random two-way matrices match MATLAB's own answer
fprintf(1,'Case 20002: 200 random two-way matrices against digraph\n');
randomNumbers = RandStream('mt19937ar','Seed',1);
for ith_matrix = 1:200
    p2pdist = fcn_INTERNAL_makeMatrix(randomNumbers, 2+mod(ith_matrix,9), true);
    fcn_INTERNAL_checkAgainstDigraph(p2pdist);
end

%% TEST case 20003: one node only
fprintf(1,'Case 20003: one node\n');
[nodeDist,nodePath,pathCols] = fcn_Dijkstra_paths(0);
assert(isequal(nodeDist,0));
assert(isequal(nodePath,1));
assert(isequal(pathCols,1));

%% FAST mode cases: figures start with 8XXXX
% None: the function has no figure input and no fast mode.

%% BUG cases: figures start with 9XXXX

%% BUG case 90001 (B001): a one-way line to a node with no way out
fprintf(1,'Case 90001 (B001): one-way line, two nodes\n');
% Node 1 reaches node 2 at distance 1, but nothing leaves node 2
nodeDist = fcn_Dijkstra_paths([0 1; Inf 0]);
assert(isequal(nodeDist,[0; 1]));

%% BUG case 90002 (B001): random one-way matrices match MATLAB's own answer
fprintf(1,'Case 90002 (B001): 200 random one-way matrices against digraph\n');
randomNumbers = RandStream('mt19937ar','Seed',2);
for ith_matrix = 1:200
    p2pdist = fcn_INTERNAL_makeMatrix(randomNumbers, 2+mod(ith_matrix,9), false);
    fcn_INTERNAL_checkAgainstDigraph(p2pdist);
end

%% BUG case 90003 (B001): a group of nodes that cannot be reached
fprintf(1,'Case 90003 (B001): unreachable group, nothing printed\n');
% Nodes 1 and 2 are connected, and so are 3 and 4, but not to each other
p2pdist = [0   1   Inf Inf
           1   0   Inf Inf
           Inf Inf 0   1
           Inf Inf 1   0];
printedText = evalc('nodeDist = fcn_Dijkstra_paths(p2pdist);');
assert(isequal(nodeDist,[0; 1; Inf; Inf]));
assert(isempty(printedText)); % it used to run to its limit and print 'loopBreaker'

%% Fail conditions
if 1==0
    % None yet: the function does not check its inputs
end

fprintf(1,'ALL CASES PASSED: script_test_fcn_Dijkstra_paths\n');

%% Functions follow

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
% Compares distances with MATLAB's digraph, and adds up each returned path
numNodes = size(p2pdist,1);
[~,nodeDist,nodePath,pathCols] = evalc('fcn_Dijkstra_paths(p2pdist)');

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
end % Ends fcn_INTERNAL_checkAgainstDigraph

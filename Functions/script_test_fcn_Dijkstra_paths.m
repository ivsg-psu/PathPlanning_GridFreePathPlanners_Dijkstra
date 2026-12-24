% script_test_fcn_Dijkstra_paths.m
% tests fcn_Dijkstra_paths.m, the old name of fcn_Dijkstra_findShortestPaths:
% it must warn, and give the answers the old function gave.
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_Dijkstra_paths
%   % * Wrote the script, for the old name kept as a forwarder. The tests of
%   %   the search itself are in script_test_fcn_Dijkstra_findShortestPaths

% TO-DO:
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu
% - Remove this file together with fcn_Dijkstra_paths


%% Set up the workspace
close all

%% DEMO cases: figures start with 1XXXX
% None: new code should call fcn_Dijkstra_findShortestPaths

%% TEST cases: figures start with 2XXXX

%% TEST case: The old name warns, and still gives its old answers
fprintf(1,'Figure: 20001: TEST case: The old name warns, and still gives its old answers\n');

% Nodes 1, 2 and 3 are connected; node 4 cannot be reached
p2pdist = [0   1   5   Inf
           1   0   2   Inf
           5   2   0   Inf
           Inf Inf Inf 0];

lastwarn(''); % forget any earlier warning
[nodeDist, nodePath, pathCols] = fcn_Dijkstra_paths(p2pdist);
[~, warningID] = lastwarn;

assert(strcmp(warningID,'Dijkstra:deprecatedName'));
assert(isequal(nodeDist,[0; 1; 3; Inf]));
assert(isequal(nodePath,[1 0 0; 1 2 0; 1 2 3; 1 0 0])); % the old path 1 for node 4
assert(isequal(pathCols,[1; 2; 3; 1]));

%% FAST mode cases: figures start with 8XXXX
% None: the old name has no FigNum option

%% BUG cases: figures start with 9XXXX
% (none yet)

%% Fail conditions
if 1==0
    % (none: the old name does not check its input)
end

fprintf(1,'ALL CASES PASSED: script_test_fcn_Dijkstra_paths\n');

%% Functions follow
% (none)

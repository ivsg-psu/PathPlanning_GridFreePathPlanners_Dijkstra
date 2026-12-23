% script_test_fcn_point_to_point_distances.m
% tests fcn_point_to_point_distances.m, the old name of
% fcn_Dijkstra_calcPointToPointDistances: it must warn, and give the same
% answer.
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_point_to_point_distances
%   % * Wrote the script, for the old name kept as a forwarder. The tests of
%   %   the distances are in
%   %   script_test_fcn_Dijkstra_calcPointToPointDistances

% TO-DO:
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu
% - Remove this file together with fcn_point_to_point_distances


%% Set up the workspace
close all

%% DEMO cases: figures start with 1XXXX
% None: new code should call fcn_Dijkstra_calcPointToPointDistances

%% TEST cases: figures start with 2XXXX

%% TEST case: The old name warns, and gives the same answer as the new one
fprintf(1,'Figure: 20001: TEST case: The old name warns, and gives the same answer as the new one\n');

% A square obstacle between two points
xvert = [1 2 2 1];
yvert = [-1 -1 1 1];
xpoints = [0 xvert 3];
ypoints = [0 yvert 0];

lastwarn(''); % forget any earlier warning
oldAnswer = fcn_point_to_point_distances(xpoints, ypoints, xvert, yvert, [1 4], 0.01);
[~, warningID] = lastwarn;

assert(strcmp(warningID,'Dijkstra:deprecatedName'));
assert(isequal(oldAnswer, fcn_Dijkstra_calcPointToPointDistances(xpoints, ypoints, xvert, yvert, [1 4], 0.01)));
assert(isinf(oldAnswer(1,6)) && abs(oldAnswer(1,2)-sqrt(2))<1e-10);

%% FAST mode cases: figures start with 8XXXX
% None: the old name has no FigNum option

%% BUG cases: figures start with 9XXXX
% (none yet)

%% Fail conditions
if 1==0
    % (none: the old name does not check its inputs)
end

fprintf(1,'ALL CASES PASSED: script_test_fcn_point_to_point_distances\n');

%% Functions follow
% (none)

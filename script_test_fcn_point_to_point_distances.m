% script_test_fcn_point_to_point_distances.m
% Tests fcn_point_to_point_distances, which finds the straight-line distance
% between every pair of points, or Inf where an obstacle blocks the line.
%
% This script was written on 2026_12_23 by Sean Brennan (drafted with Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_point_to_point_distances
%   % * Wrote the script, with cases for bug B002 (step sizes that do not
%   %   divide 1 evenly)

% TO-DO:
% - Add figure and fast-mode cases if the function gets a FigNum input

%% Set up the workspace
close all

%% DEMO cases: figures start with 1XXXX
% The function draws no figures, so the numbers only label the cases.

%% DEMO case 10001: a square obstacle between two points
fprintf(1,'Case 10001: a square obstacle between two points\n');

xvert = [1 2 2 1];        % x of the obstacle's corners, in order around it
yvert = [-1 -1 1 1];      % y of the obstacle's corners
xpoints = [0 xvert 3];    % x of all points: start, corners, end
ypoints = [0 yvert 0];    % y of all points
polysplit = [1 4];        % the obstacle uses corners 1 to 4; one row per obstacle
accuracy = 0.01;          % test each line at steps of 1/100 of its length

p2pdist = fcn_point_to_point_distances(xpoints,ypoints,xvert,yvert,polysplit,accuracy);

% Check size, and that the matrix is the same both ways
assert(isequal(size(p2pdist),[6 6]));
assert(isequal(p2pdist,p2pdist'));

% Check values
assert(all(diag(p2pdist)==0));            % a point to itself
assert(isinf(p2pdist(1,6)));              % start to end goes through the square
assert(isinf(p2pdist(2,4)));              % corner to opposite corner, also through it
assert(abs(p2pdist(1,2)-sqrt(2))<1e-10);  % start to a near corner is free
assert(p2pdist(4,5)==1);                  % along the square's edge is allowed

%% TEST cases: figures start with 2XXXX

%% TEST case 20001: steps that divide 1 evenly all give the same answer here
fprintf(1,'Case 20001: steps of 0.25, 0.1 and 0.02\n');
% A step of 0.5 is too coarse for this map: it tests only the middle of each
% line, and for four blocked lines that point lies on the square's edge, which
% counts as free.
for thisAccuracy = [0.25 0.1 0.02]
    p2pdistOther = fcn_point_to_point_distances(xpoints,ypoints,xvert,yvert,polysplit,thisAccuracy);
    assert(isequal(p2pdistOther,p2pdist));
end

%% FAST mode cases: figures start with 8XXXX
% None: the function has no figure input and no fast mode.

%% BUG cases: figures start with 9XXXX

%% BUG case 90001 (B002): a level line, step 0.3
fprintf(1,'Case 90001 (B002): level line, step 0.3\n');
p2pdist = fcn_point_to_point_distances([0 3],[0 0],xvert,yvert,polysplit,0.3);
assert(isinf(p2pdist(1,2)));  % through the square
p2pdist = fcn_point_to_point_distances([0 3],[5 5],xvert,yvert,polysplit,0.3);
assert(p2pdist(1,2)==3);      % well above the square

%% BUG case 90002 (B002): an upright line, step 0.3
fprintf(1,'Case 90002 (B002): upright line, step 0.3\n');
p2pdist = fcn_point_to_point_distances([1.5 1.5],[-3 3],xvert,yvert,polysplit,0.3);
assert(isinf(p2pdist(1,2)));  % through the square
p2pdist = fcn_point_to_point_distances([5 5],[-3 3],xvert,yvert,polysplit,0.3);
assert(p2pdist(1,2)==6);      % well to the right of the square

%% BUG case 90003 (B002): a slanted line is tested up to its end, step 0.3
fprintf(1,'Case 90003 (B002): slanted line that ends inside an obstacle, step 0.3\n');
% The small square holds the line's end, (10,10), and nothing before (9.5,9.5)
xvertSmall = [9.5 10.5 10.5 9.5];
yvertSmall = [9.5 9.5 10.5 10.5];
p2pdist = fcn_point_to_point_distances([0 10],[0 10],xvertSmall,yvertSmall,[1 4],0.3);
assert(isinf(p2pdist(1,2)));

%% Fail conditions
if 1==0
    % None yet: the function does not check its inputs
end

fprintf(1,'ALL CASES PASSED: script_test_fcn_point_to_point_distances\n');

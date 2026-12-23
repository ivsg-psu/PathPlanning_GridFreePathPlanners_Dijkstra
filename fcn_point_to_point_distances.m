function [p2pdist] = fcn_point_to_point_distances(xpoints,ypoints,xvert,yvert,polysplit,accuracy)
% function for finding distances between points that don't go through
% obstacles

% xpoints - x location of start, vertices, and end points
% ypoints - y location of start, vertices, and end points
% xvert - x location of vertices
% yvert - y location of vertices
% polysplit - xvert and yvert points that correspond with each polytope
% accuracy - how small of a step to take to test whether a line crosses an obstacle,
%            as a fraction of the line's length (0.01 tests 101 points). If it does
%            not divide 1 evenly, the next smaller step that does is used.

% p2pdist - point to point distance matrix with values given from m to n or Inf if unreachable with straight line

% REVISION HISTORY:
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_point_to_point_distances
%   % * Fixed bug B002: a step that does not divide 1 evenly (such as 0.3) gave
%   %   an error on level and upright lines, and left the end of slanted lines
%   %   untested

%s = []; 
%t = [];
%weights = [];
% s,t,weights are for the built in MATLAB function shortestpath().m
p2pdist = ones(length(xpoints))*inf; % start all distances at inf
numTests = ceil(round(1/accuracy,6)) + 1; % number of points to test on each line, both ends included (round removes tiny division errors)
for m = 1:length(xpoints) % check all points
    for n = m:length(xpoints) % only need to go from m to length(xpoints) due to symmetry
        if m == n
            p2pdist(m,n) = 0; % distance from any point to itself is zero
        else
            xtest = linspace(xpoints(m),xpoints(n),numTests); % points to test between the two endpoints
            ytest = linspace(ypoints(m),ypoints(n),numTests);
            valid = 1; % assume valid unless found otherwise
            for obs = 1:size(polysplit,1) % check each obstacle
                [in, on] = inpolygon(xtest,ytest,xvert(polysplit(obs,1):polysplit(obs,2)),yvert(polysplit(obs,1):polysplit(obs,2))); % check for being both in and on
                if min(on-in)<0 % if the line goes through an obstacle (not just along edge)
                    valid = 0; % not valid line
                end
            end
            if valid == 1 % if the line does not go through an obstacle
                p2pdist(m,n) = sqrt((xpoints(m)-xpoints(n))^2+(ypoints(m)-ypoints(n))^2); % point to point distance
                p2pdist(n,m) = p2pdist(m,n); % matrix is symmetric
                %s = [s m];
                %t = [t n];
                %weights = [weights p2pdist(m,n)];
            end
        end
    end
end
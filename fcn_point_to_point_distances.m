function [p2pdist] = fcn_point_to_point_distances(xpoints,ypoints,xvert,yvert,polysplit,accuracy)
% function for finding distances between points that don't go through
% obstacles

% xpoints - x location of start, vertices, and end points
% ypoints - y location of start, vertices, and end points
% xvert - x location of vertices
% yvert - y location of vertices
% polysplit - xvert and yvert points that correspond with each polytope
% accuracy - how small of a step to take to test whether a line crosses an obstacle
 
% p2pdist - point to point distance matrix with values given from m to n or Inf if unreachable with straight line

%s = []; 
%t = [];
%weights = [];
% s,t,weights are for the built in MATLAB function shortestpath().m
p2pdist = ones(length(xpoints))*inf; % start all distances at inf
for m = 1:length(xpoints) % check all points
    for n = m:length(xpoints) % only need to go from m to length(xpoints) due to symmetry
        if m == n
            p2pdist(m,n) = 0; % distance from any point to itself is zero
        else
            if xpoints(m) == xpoints(n)
                xtest = ones(1,1/accuracy + 1)*xpoints(m);
            else
                xtest = xpoints(m):(xpoints(n)-xpoints(m))*accuracy:xpoints(n); % points to test between the two endpoints
            end
            if ypoints(m) == ypoints(n)
                ytest = ones(1,1/accuracy + 1)*ypoints(m);
            else
                ytest = ypoints(m):(ypoints(n)-ypoints(m))*accuracy:ypoints(n);
            end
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
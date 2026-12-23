function [nodeDist,nodePath,pathCols] = fcn_Dijkstra_paths(p2pdist)
% Find the shortest path and distances to each node using the Dikjstra
% alogrithm

% p2pdist - point to point distance matrix with values given from m to n or Inf if unreachable with straight line

% nodeDist - minimum distance from node 1 to any other node
% nodePath - path for minimum distance from node 1 to any other node
% pathCols - number of nodes in each path

% A node that cannot be reached has nodeDist = Inf. Its nodePath is still 1
% and its pathCols is still 1, so check nodeDist before using a path.

% REVISION HISTORY:
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_Dijkstra_paths
%   % * Fixed bug B001: a node that lines enter but none leave was skipped, so
%   %   one-way distances could give a wrong Inf
%   % * The search now stops when no reachable node is left, instead of
%   %   repeating up to a limit and printing 'loopBreaker'


sptSet = 1; % the shortest path tree always starts having node 1
nodeDist = ones(length(p2pdist),1)*Inf; % start all distances at infinity
nodeDist(1) = 0; % node 1 is a distance of 0 from node 1
nodePath = ones(length(p2pdist),1); % all paths start at node 1
pathCols = nodePath; % each path starts with 1 column
endNodes = zeros(1,length(p2pdist)); % nodes that have found their shortest distance

while length(sptSet) < length(p2pdist) % while there are still points that haven't had their shortest distance found
    lowDist = inf; % the lowest distance starts at infinity
    lowNode = []; % there is no lowest distance node yet
    for nextNode = 1:length(p2pdist) % check all possible nodes
        if max(sptSet==nextNode) == 0 % if the node has not been added to the path tree
            if p2pdist(sptSet(end),nextNode) ~= Inf % if there is a path from the last point added to the path tree
                testDist = nodeDist(sptSet(end))+p2pdist(sptSet(end),nextNode); % distance from start to current point through last point added to path tree
                if testDist < nodeDist(nextNode) % if this is the shortest distance found yet
                    nodeDist(nextNode) = testDist; % make this the shortest distance
                    pathCols(nextNode) = pathCols(sptSet(end))+1;
                    nodePath(nextNode,1:pathCols(nextNode)) = [nodePath(sptSet(end),1:pathCols(sptSet(end))) nextNode]; % record path for this distance    
                    if size(nodePath,2)>pathCols(nextNode) % if there's more columns in nodePath than needed for this path
                        nodePath(nextNode,(pathCols(nextNode)+1):size(nodePath,2))=zeros(1,(size(nodePath,2)-pathCols(nextNode))); % add zeros to the end of the path
                    end
                end
                if nodeDist(nextNode) < lowDist % if this is the shortest distance so far
                    lowDist = nodeDist(nextNode); % set as low distance
                    endNodes = [endNodes lowNode]; % add previous lowNode to endNodes
                    lowNode = nextNode; % set as the lowest node
                else
                    endNodes = [endNodes nextNode]; % if not shortest add to the endNodes
                end
            elseif max(endNodes==nextNode)==1 % if there has been a distance given to this node, but not on previous branch
                if nodeDist(nextNode) < lowDist % if this distance is lower than the current low distance
                    lowDist = nodeDist(nextNode); % make lowDist
                    endNodes = [endNodes lowNode]; % add prev lowNode to endNodes
                    lowNode = nextNode; % make lowNode
                %else already part of endNodes
                end
            end
        end
    end
    if isempty(lowNode) % none of the remaining nodes can be reached
        break % stop the search; their distances stay at infinity
    end
    sptSet = [sptSet lowNode]; % add the lowest node to the shortest path tree
end
function [nodeDist, nodePath, pathCols] = fcn_Dijkstra_paths(p2pdist)
% fcn_Dijkstra_paths
% DEPRECATED: use fcn_Dijkstra_findShortestPaths instead. This old name only
% warns, then calls the new function, so that code written before 2026_12_23
% keeps working.
%
% FORMAT:
%
%       [nodeDist, nodePath, pathCols] = fcn_Dijkstra_paths(p2pdist)
%
% INPUTS:
%
%      p2pdist: as in fcn_Dijkstra_findShortestPaths. As before, it is not
%      checked.
%
% OUTPUTS:
%
%      nodeDist, nodePath, pathCols: as in fcn_Dijkstra_findShortestPaths,
%      except that a node that cannot be reached keeps the old answer: the
%      path 1, with 1 node. (The new function gives an empty path.)
%
% DEPENDENCIES:
%
%      fcn_Dijkstra_findShortestPaths
%
% EXAMPLES:
%
%       See the script: script_test_fcn_Dijkstra_paths
%
%       To see which line of your code still uses the old name, read the
%       lines MATLAB prints under the warning. To hide the warning:
%       warning('off','Dijkstra:deprecatedName')
%
% This function was written on 2026_12_23 by S. Brennan (drafted with
% Claude), to keep the name of Seth Tau's original function
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_Dijkstra_paths
%   % * The code moved to fcn_Dijkstra_findShortestPaths; this name now
%   %   warns and calls it

% TO-DO:
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu
% - Remove this file once no other repo calls it

warning('Dijkstra:deprecatedName', ...
    ['fcn_Dijkstra_paths is an old name and will be removed. Use fcn_Dijkstra_findShortestPaths ' ...
    'instead; it takes the same input, but gives an empty path for a node that cannot be reached.']);

% FigNum=-1: no input checks and no plot, as in the old function
[nodeDist, nodePath, pathCols] = fcn_Dijkstra_findShortestPaths(p2pdist, FigNum=-1);

% The old answer for a node that cannot be reached
flagsUnreachable = isinf(nodeDist);
nodePath(flagsUnreachable,1) = 1;
pathCols(flagsUnreachable) = 1;

end % Ends main function

function p2pdist = fcn_point_to_point_distances(xpoints, ypoints, xvert, yvert, polysplit, accuracy)
% fcn_point_to_point_distances
% DEPRECATED: use fcn_Dijkstra_calcPointToPointDistances instead. This old
% name only warns, then calls the new function, so that code written before
% 2026_12_23 keeps working.
%
% FORMAT:
%
%       p2pdist = fcn_point_to_point_distances(xpoints, ypoints, ...
%           xvert, yvert, polysplit, accuracy)
%
% INPUTS:
%
%      As in fcn_Dijkstra_calcPointToPointDistances. As before, they are
%      not checked.
%
% OUTPUTS:
%
%      p2pdist: as in fcn_Dijkstra_calcPointToPointDistances
%
% DEPENDENCIES:
%
%      fcn_Dijkstra_calcPointToPointDistances
%
% EXAMPLES:
%
%       See the script: script_test_fcn_point_to_point_distances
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
% - In fcn_point_to_point_distances
%   % * The code moved to fcn_Dijkstra_calcPointToPointDistances; this name
%   %   now warns and calls it

% TO-DO:
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu
% - Remove this file once no other repo calls it

warning('Dijkstra:deprecatedName', ...
    ['fcn_point_to_point_distances is an old name and will be removed. Use ' ...
    'fcn_Dijkstra_calcPointToPointDistances instead; it takes the same inputs.']);

% FigNum=-1: no input checks and no plot, as in the old function
p2pdist = fcn_Dijkstra_calcPointToPointDistances(xpoints, ypoints, xvert, yvert, polysplit, accuracy, FigNum=-1);

end % Ends main function

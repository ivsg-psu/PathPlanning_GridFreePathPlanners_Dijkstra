function [nodeDist, nodePath, pathCols, searchOrder] = fcn_Dijkstra_findShortestPaths(p2pdist, options)
% fcn_Dijkstra_findShortestPaths
% Finds the shortest path, and its length, from node 1 to every other node,
% using Dijkstra's algorithm on a matrix of point-to-point distances.
%
% FORMAT:
%
%       [nodeDist, nodePath, pathCols, searchOrder] = ...
%           fcn_Dijkstra_findShortestPaths(p2pdist, ...
%           (NodeXY=nodeXY), (FigNum=figNum))
%
%      Optional inputs are given as Name=Value pairs after the required
%      input, in any order. Any option not given takes its default.
%
% INPUTS:
%
%      p2pdist: an N x N matrix of distances. The value in row m, column n
%      is the length of the straight line from node m to node n, zero or
%      more, or Inf if there is no such line. The distance from m to n may
%      differ from the distance from n to m (a one-way line has Inf one
%      way). The values on the diagonal are not used. The function
%      fcn_Dijkstra_calcPointToPointDistances makes such a matrix for
%      points among obstacles.
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      NodeXY: an N x 2 matrix, the x and y of each node, used only to draw
%      the plot. Default is [], which draws the nodes around a circle.
%
%      FigNum: a figure number to plot results. If set to -1, skips any
%      input checking or debugging, no figures will be generated, and sets
%      up code to maximize speed.
%
% OUTPUTS:
%
%      nodeDist: an N x 1 vector, the length of the shortest path from node
%      1 to each node, in the unit of p2pdist. It is Inf for a node that
%      cannot be reached.
%
%      nodePath: a matrix with one row per node: the nodes on the shortest
%      path to it, in order, starting with node 1 and ending with the node
%      itself, then zeros to fill the row. The row is all zeros for a node
%      that cannot be reached.
%
%      pathCols: an N x 1 vector, the number of nodes on each path, so the
%      path to node k is nodePath(k,1:pathCols(k)). It is 0 for a node that
%      cannot be reached.
%
%      searchOrder: a vector of the reachable nodes in the order the search
%      settled them, nearest first, starting with node 1.
%
% DEPENDENCIES:
%
%      (none outside base MATLAB)
%
% EXAMPLES:
%
%       % Three nodes: going through node 2 is shorter than the direct line
%       [nodeDist, nodePath] = fcn_Dijkstra_findShortestPaths([0 1 5; 1 0 2; 5 2 0]);
%
%       See the script:
%       script_test_fcn_Dijkstra_findShortestPaths for a full test suite,
%       and the demos run by script_demo_Dijkstra.
%
% This function was originally written by Seth Tau (2018+, as README.md
% says), under the name fcn_Dijkstra_paths
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%
% 2018+ by Seth Tau
% - Wrote the code, as fcn_Dijkstra_paths (committed 2021_04_15)
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_Dijkstra_paths
%   % * Fixed bug B001: a node that lines enter but none leave was skipped, so
%   %   one-way distances could give a wrong Inf
%   % * The search now stops when no reachable node is left, instead of
%   %   repeating up to a limit and printing 'loopBreaker'
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_Dijkstra_findShortestPaths
%   % * Renamed from fcn_Dijkstra_paths, and moved to IVSG function template
%   %   v1.2: input checks, an optional plot, fast mode. The search itself
%   %   is unchanged
%   % * A node that cannot be reached now has an empty path (all zeros, 0
%   %   nodes); it used to have the path 1, which looks like a real path
%   % * New fourth output, searchOrder

% TO-DO:
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


% Declare the inputs. This block only names the inputs and sets the
% option defaults: it has no class, size, or validator checks, so it
% adds little time to each call. The real input checks are in the
% gated section below, which can be skipped with FigNum=-1 or with
% the MATLABFLAG_DIJKSTRA_FLAG_CHECK_INPUTS environment variable.
arguments
    p2pdist
    options.NodeXY = [] % x and y of each node, for the plot; [] for a circle
    options.FigNum = [] % Figure to plot into; [] for no plot, -1 for fast mode
end

%% Debugging and Input checks

% Check if flag_max_speed set. This occurs if the FigNum option is given
% a value of -1, which is not a valid figure number.
flag_max_speed = 0; % The default. This runs code with all error checking
if isequal(options.FigNum,-1)
    flag_do_debug = 0; % Flag to plot the results for debugging
    flag_check_inputs = 0; % Flag to perform input checking
    flag_max_speed = 1;
else
    % Check to see if we are externally setting debug mode to be "on"
    flag_do_debug = 0; % Flag to plot the results for debugging
    flag_check_inputs = 1; % Flag to perform input checking
    MATLABFLAG_DIJKSTRA_FLAG_CHECK_INPUTS = getenv("MATLABFLAG_DIJKSTRA_FLAG_CHECK_INPUTS");
    MATLABFLAG_DIJKSTRA_FLAG_DO_DEBUG = getenv("MATLABFLAG_DIJKSTRA_FLAG_DO_DEBUG");
    if ~isempty(MATLABFLAG_DIJKSTRA_FLAG_CHECK_INPUTS) && ~isempty(MATLABFLAG_DIJKSTRA_FLAG_DO_DEBUG)
        flag_do_debug = str2double(MATLABFLAG_DIJKSTRA_FLAG_DO_DEBUG);
        flag_check_inputs  = str2double(MATLABFLAG_DIJKSTRA_FLAG_CHECK_INPUTS);
    end
end

% flag_do_debug = 1;

if flag_do_debug % If debugging is on, print on entry/exit to the function
    st = dbstack; %#ok<*UNRCH>
    fprintf(1,'STARTING function: %s, in file: %s\n',st(1).name,st(1).file);
    debug_figNum = 999978; %#ok<NASGU>
else
    debug_figNum = []; %#ok<NASGU>
end

%% check input arguments?
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   _____                   _
%  |_   _|                 | |
%    | |  _ __  _ __  _   _| |_ ___
%    | | | '_ \| '_ \| | | | __/ __|
%   _| |_| | | | |_) | |_| | |_\__ \
%  |_____|_| |_| .__/ \__,_|\__|___/
%              | |
%              |_|
% See: http://patorjk.com/software/taag/#p=display&f=Big&t=Inputs
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if 0==flag_max_speed
    if flag_check_inputs
        % The number of inputs and the option names are checked by the
        % arguments block above

        % Check the p2pdist input: a square matrix, no NaN, none negative
        if ~isnumeric(p2pdist) || ~ismatrix(p2pdist) || isempty(p2pdist) || size(p2pdist,1)~=size(p2pdist,2)
            error('Dijkstra:findShortestPaths:badDistances', ...
                'p2pdist must be a square matrix of numbers, one row and one column per node.');
        end
        if any(isnan(p2pdist(:))) || any(p2pdist(:)<0)
            error('Dijkstra:findShortestPaths:badDistances', ...
                'p2pdist must hold distances of zero or more, or Inf where there is no line (no NaN, no negative numbers).');
        end

        % Check the NodeXY option: one x and y per node, or empty
        nodeXY = options.NodeXY;
        if ~isempty(nodeXY) && (~isnumeric(nodeXY) || ~isequal(size(nodeXY),[size(p2pdist,1) 2]) || any(~isfinite(nodeXY(:))))
            error('Dijkstra:findShortestPaths:badOption', ...
                'The NodeXY option must be an N x 2 matrix of finite numbers, one row per node of p2pdist.');
        end
    end
end

% Does user want to show the plots?
flag_do_plots = 0; % Default is to NOT show plots
if (0==flag_max_speed)
    temp = options.FigNum;
    if ~isempty(temp) % Did the user NOT give an empty figure number?
        figNum = temp;
        flag_do_plots = 1;
    end
end

%% Main code
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   __  __       _
%  |  \/  |     (_)
%  | \  / | __ _ _ _ __
%  | |\/| |/ _` | | '_ \
%  | |  | | (_| | | | | |
%  |_|  |_|\__,_|_|_| |_|
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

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
        if ~any(sptSet==nextNode) % if the node has not been added to the path tree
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
                    endNodes = [endNodes lowNode]; %#ok<AGROW> % add previous lowNode to endNodes
                    lowNode = nextNode; % set as the lowest node
                else
                    endNodes = [endNodes nextNode]; %#ok<AGROW> % if not shortest add to the endNodes
                end
            elseif any(endNodes==nextNode) % if there has been a distance given to this node, but not on previous branch
                if nodeDist(nextNode) < lowDist % if this distance is lower than the current low distance
                    lowDist = nodeDist(nextNode); % make lowDist
                    endNodes = [endNodes lowNode]; %#ok<AGROW> % add prev lowNode to endNodes
                    lowNode = nextNode; % make lowNode
                    % else already part of endNodes
                end
            end
        end
    end
    if isempty(lowNode) % none of the remaining nodes can be reached
        break % stop the search; their distances stay at infinity
    end
    sptSet = [sptSet lowNode]; %#ok<AGROW> % add the lowest node to the shortest path tree
end

% A node that cannot be reached has no path: empty its row, so that it
% cannot be mistaken for a real one
flagsUnreachable = isinf(nodeDist);
nodePath(flagsUnreachable,:) = 0;
pathCols(flagsUnreachable) = 0;

% The nodes in the order the search settled them
searchOrder = sptSet;

%% Plot the results (for debugging)?
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   _____       _
%  |  __ \     | |
%  | |  | | ___| |__  _   _  __ _
%  | |  | |/ _ \ '_ \| | | |/ _` |
%  | |__| |  __/ |_) | |_| | (_| |
%  |_____/ \___|_.__/ \__,_|\__, |
%                            __/ |
%                           |___/
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if flag_do_plots

    % Prep the figure. Every plotting call below is given the figure or
    % axes handle, so nothing can land in another figure, even if MATLAB
    % makes another figure current part way through (it can, in hidden
    % runs)
    figHandle = figure(figNum);
    clf(figHandle);
    axesHandle = axes('Parent',figHandle);
    hold(axesHandle,'on');
    grid(axesHandle,'on');
    axis(axesHandle,'equal');

    % Where to draw each node: as given, or around a circle
    numNodes = size(p2pdist,1);
    nodeXY = options.NodeXY;
    if isempty(nodeXY)
        nodeAngles = 2*pi*(0:numNodes-1)'/numNodes;
        nodeXY = [cos(nodeAngles) sin(nodeAngles)];
    end

    % Every line between two nodes, thin and grey, as one plot object (NaN
    % between the lines) so the legend has one entry
    [fromNodes, toNodes] = find(isfinite(p2pdist) & ~eye(numNodes));
    lineX = [nodeXY(fromNodes,1) nodeXY(toNodes,1) NaN(numel(fromNodes),1)]';
    lineY = [nodeXY(fromNodes,2) nodeXY(toNodes,2) NaN(numel(fromNodes),1)]';
    plot(axesHandle,lineX(:),lineY(:),'-','Color',[0.8 0.8 0.8],'DisplayName','Lines that can be used');

    % The last leg of each shortest path; together they show every path
    legX = [];
    legY = [];
    for ith_node = find(pathCols>=2)'
        lastLeg = nodePath(ith_node,pathCols(ith_node)+(-1:0));
        legX = [legX nodeXY(lastLeg,1)' NaN]; %#ok<AGROW>
        legY = [legY nodeXY(lastLeg,2)' NaN]; %#ok<AGROW>
    end
    plot(axesHandle,legX,legY,'b-','LineWidth',2,'DisplayName','Shortest paths from node 1');

    % The nodes: the start, those reached, and those that cannot be reached
    plot(axesHandle,nodeXY(~flagsUnreachable,1),nodeXY(~flagsUnreachable,2),'b.','MarkerSize',20,'DisplayName','Reached');
    if any(flagsUnreachable)
        plot(axesHandle,nodeXY(flagsUnreachable,1),nodeXY(flagsUnreachable,2),'rx','MarkerSize',12,'LineWidth',2,'DisplayName','Cannot be reached');
    end
    plot(axesHandle,nodeXY(1,1),nodeXY(1,2),'go','MarkerSize',12,'LineWidth',2,'DisplayName','Start (node 1)');

    % Label each node with its number and distance
    for ith_node = 1:numNodes
        text(axesHandle,nodeXY(ith_node,1),nodeXY(ith_node,2),sprintf('  %.0f: %.2f',ith_node,nodeDist(ith_node)));
    end

    title(axesHandle,sprintf('Shortest paths from node 1 to %.0f of %.0f other nodes',nnz(~flagsUnreachable)-1,numNodes-1));
    xlabel(axesHandle,'X');
    ylabel(axesHandle,'Y');
    legend(axesHandle,'Interpreter','none','Location','best');

end

if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',st(1).name,st(1).file);
end

end % Ends main function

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

% (none)

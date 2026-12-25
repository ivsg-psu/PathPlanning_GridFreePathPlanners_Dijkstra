function p2pdist = fcn_Dijkstra_calcPointToPointDistances(xpoints, ypoints, xvert, yvert, polysplit, accuracy, options)
% fcn_Dijkstra_calcPointToPointDistances
% Finds the straight-line distance between every pair of points, or Inf
% where a polygon obstacle blocks the line between them.
%
% FORMAT:
%
%       p2pdist = fcn_Dijkstra_calcPointToPointDistances(...
%           xpoints, ypoints, xvert, yvert, polysplit, ...
%           (FigNum=figNum))
%
%      Optional inputs are given as Name=Value pairs after the required
%      inputs, in any order. Any option not given takes its default.
%
%      Older code also gives a sixth input, accuracy, after polysplit. It
%      may stay there, but is no longer used.
%
% INPUTS:
%
%      xpoints, ypoints: the x and y of the N points, each a vector: usually
%      the start, then every obstacle vertex, then the end. Any unit may be
%      used, as long as all inputs use the same one.
%
%      xvert, yvert: the x and y of the obstacles' vertices, each a vector,
%      one obstacle after the other, in order around each obstacle. An
%      obstacle with no area (one or two vertices) blocks nothing.
%
%      polysplit: an M x 2 matrix, one row per obstacle: the positions in
%      xvert and yvert of its first and last vertex. Use zeros(0,2) for no
%      obstacles.
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      FigNum: a figure number to plot results. If set to -1, skips any
%      input checking or debugging, no figures will be generated, and sets
%      up code to maximize speed.
%
%     (OLD INPUT, still allowed after polysplit)
%
%      accuracy: not used. Until 2026_12_24, lines were tested only at
%      points, and this was the step between them. Any value gives the same
%      answer.
%
% OUTPUTS:
%
%      p2pdist: an N x N matrix. The value in row m, column n is the
%      distance from point m to point n, in the unit of the inputs, or Inf
%      if any part of the line is inside an obstacle, however short. A line
%      along an obstacle's edge, or touching a corner, is not blocked. The
%      matrix is the same both ways, with zeros on its diagonal.
%
% DEPENDENCIES:
%
%      (none outside base MATLAB)
%
% EXAMPLES:
%
%       % Two points with a square between them
%       p2pdist = fcn_Dijkstra_calcPointToPointDistances([0 3], [0 0], ...
%           [1 2 2 1], [-1 -1 1 1], [1 4]);
%
%       See the script:
%       script_test_fcn_Dijkstra_calcPointToPointDistances for a full test
%       suite, and the demos run by script_demo_Dijkstra.
%
% This function was originally written by Seth Tau (2018+, as README.md
% says), under the name fcn_point_to_point_distances
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%
% 2018+ by Seth Tau
% - Wrote the code, as fcn_point_to_point_distances (committed 2021_04_15)
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_point_to_point_distances
%   % * Fixed bug B002: a step that does not divide 1 evenly (such as 0.3) gave
%   %   an error on level and upright lines, and left the end of slanted lines
%   %   untested
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_Dijkstra_calcPointToPointDistances
%   % * Renamed from fcn_point_to_point_distances, and moved to IVSG function
%   %   template v1.2: input checks, an optional plot, fast mode. The
%   %   results are unchanged
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_Dijkstra_calcPointToPointDistances
%   % * The places where a line crosses an obstacle's edges are now
%   %   calculated, instead of testing points along the line, so no thin
%   %   obstacle or cut corner can be missed
%   % * The input accuracy is no longer used, and may be left out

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
    xpoints
    ypoints
    xvert
    yvert
    polysplit
    accuracy = [] %#ok<INUSA> % Not used; kept so that older code still runs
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

        % Check the points: two vectors of the same length, finite numbers
        if ~fcn_INTERNAL_isVectorPair(xpoints,ypoints) || isempty(xpoints)
            error('Dijkstra:calcPointToPointDistances:badPoints', ...
                'xpoints and ypoints must be vectors of finite numbers, both the same length.');
        end

        % Check the vertices: the same, but there may be none
        if ~fcn_INTERNAL_isVectorPair(xvert,yvert)
            error('Dijkstra:calcPointToPointDistances:badVertices', ...
                'xvert and yvert must be vectors of finite numbers, both the same length.');
        end

        % Check polysplit: the first and last vertex of each obstacle
        if ~isempty(polysplit)
            if ~isnumeric(polysplit) || ~ismatrix(polysplit) || size(polysplit,2)~=2 || ...
                    any(polysplit(:)~=round(polysplit(:))) || any(polysplit(:)<1) || ...
                    any(polysplit(:)>numel(xvert)) || any(polysplit(:,1)>polysplit(:,2))
                error('Dijkstra:calcPointToPointDistances:badPolysplit', ...
                    ['polysplit must have two columns, the positions of each obstacle''s first and ' ...
                    'last vertex: whole numbers from 1 to the number of vertices, first not above last.']);
            end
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

% Each obstacle's vertices as [x y] rows, and the box around it
numObstacles = size(polysplit,1);
obstacleXY = cell(numObstacles,1);
lowestXY = zeros(numObstacles,2);
highestXY = zeros(numObstacles,2);
for obs = 1:numObstacles
    theseVertices = polysplit(obs,1):polysplit(obs,2);
    obstacleXY{obs} = [reshape(xvert(theseVertices),[],1) reshape(yvert(theseVertices),[],1)];
    lowestXY(obs,:) = min(obstacleXY{obs},[],1);
    highestXY(obs,:) = max(obstacleXY{obs},[],1);
end

% Distances shorter than this count as zero, so that rounding errors do not
% turn a line along an edge into one that cuts it. It is about 5000 times
% the rounding error of the largest coordinate.
allCoordinates = [xpoints(:); ypoints(:); xvert(:); yvert(:)];
tolerance = 1e-12*max(abs(allCoordinates));

p2pdist = ones(length(xpoints))*inf; % start all distances at inf
for m = 1:length(xpoints) % check all points
    for n = m:length(xpoints) % only need to go from m to length(xpoints) due to symmetry
        if m == n
            p2pdist(m,n) = 0; % distance from any point to itself is zero
        else
            startXY = [xpoints(m) ypoints(m)];
            endXY = [xpoints(n) ypoints(n)];

            % Only obstacles whose box meets the line's box can block it
            nearObstacles = find(all(lowestXY<=max(startXY,endXY) & highestXY>=min(startXY,endXY),2));
            valid = 1; % assume valid unless found otherwise
            for ith_near = 1:numel(nearObstacles) % check each obstacle near the line
                if fcn_INTERNAL_isLineBlocked(startXY, endXY, obstacleXY{nearObstacles(ith_near)}, tolerance)
                    valid = 0; % not valid line
                    break
                end
            end
            if valid == 1 % if the line does not go through an obstacle
                p2pdist(m,n) = sqrt((xpoints(m)-xpoints(n))^2+(ypoints(m)-ypoints(n))^2); % point to point distance
                p2pdist(n,m) = p2pdist(m,n); % matrix is symmetric
            end
        end
    end
end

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

    % The obstacles
    for ith_obstacle = 1:size(polysplit,1)
        theseVertices = polysplit(ith_obstacle,1):polysplit(ith_obstacle,2);
        obstaclePatch = patch(axesHandle,xvert(theseVertices),yvert(theseVertices),[0.6 0.6 0.6],'DisplayName','Obstacles');
        if ith_obstacle>1
            set(obstaclePatch,'HandleVisibility','off'); % one legend entry for all of them
        end
    end

    % The lines that are not blocked, as one plot object (NaN between the
    % lines) so the legend has one entry
    xColumn = xpoints(:);
    yColumn = ypoints(:);
    [fromPoints, toPoints] = find(isfinite(triu(p2pdist,1)) & triu(true(size(p2pdist)),1));
    lineX = [xColumn(fromPoints) xColumn(toPoints) NaN(numel(fromPoints),1)]';
    lineY = [yColumn(fromPoints) yColumn(toPoints) NaN(numel(fromPoints),1)]';
    plot(axesHandle,lineX(:),lineY(:),'g-','DisplayName','Lines that are not blocked');

    % The points, with their numbers
    plot(axesHandle,xColumn,yColumn,'b.','MarkerSize',20,'DisplayName','Points');
    for ith_point = 1:numel(xColumn)
        text(axesHandle,xColumn(ith_point),yColumn(ith_point),sprintf('  %.0f',ith_point));
    end

    title(axesHandle,sprintf('%.0f of %.0f lines are not blocked',numel(fromPoints),numel(xColumn)*(numel(xColumn)-1)/2));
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

%% fcn_INTERNAL_isLineBlocked
function flagIsBlocked = fcn_INTERNAL_isLineBlocked(startXY, endXY, vertexXY, tolerance)
% True when some part of the line from startXY to endXY is inside the
% obstacle whose vertices are the rows of vertexXY.
%
% The line is cut into pieces wherever it meets the obstacle's outline.
% Between two cuts it cannot change from outside to inside, so testing the
% middle of each piece settles the whole piece.
nextXY = vertexXY([2:end 1],:); % the other end of the edge that starts at each vertex
lineLength = norm(endXY-startXY);

if lineLength<=tolerance
    % Both ends are the same place: test that place
    middleXY = (startXY+endXY)/2;
else
    % Each vertex, seen from the line: how far along it, and how far to its
    % side (positive on one side, negative on the other)
    direction = (endXY-startXY)/lineLength;
    fromStart = vertexXY-startXY;
    alongLine = fromStart(:,1)*direction(1) + fromStart(:,2)*direction(2);
    toSide = fromStart(:,1)*direction(2) - fromStart(:,2)*direction(1);
    nextAlongLine = alongLine([2:end 1]);
    nextToSide = toSide([2:end 1]);

    % Cuts at the vertices that lie on the line, and where an edge goes from
    % one side of the line to the other
    flagsOnLine = abs(toSide)<=tolerance;
    flagsCross = (toSide>tolerance & nextToSide<-tolerance) | (toSide<-tolerance & nextToSide>tolerance);
    fractionOfEdge = toSide(flagsCross)./(toSide(flagsCross)-nextToSide(flagsCross));
    crossings = alongLine(flagsCross) + fractionOfEdge.*(nextAlongLine(flagsCross)-alongLine(flagsCross));
    cuts = [alongLine(flagsOnLine); crossings];
    cuts = sort([0; cuts(cuts>0 & cuts<lineLength); lineLength]);

    % The middle of each piece; pieces with no real length are skipped
    flagsRealPiece = diff(cuts)>tolerance;
    middles = (cuts(1:end-1)+cuts(2:end))/2;
    middleXY = startXY + middles(flagsRealPiece)*direction;
end

% A middle that lies on an edge belongs to a piece along that edge, which is
% free. Any other middle inside the obstacle means the line is blocked.
flagIsBlocked = false;
middleXY = middleXY(inpolygon(middleXY(:,1),middleXY(:,2),vertexXY(:,1),vertexXY(:,2)),:);
edgeXY = nextXY-vertexXY;
edgeLengthsSquared = sum(edgeXY.^2,2);
for ith_middle = 1:size(middleXY,1)
    % The distance to the nearest place on each edge
    fromVertex = middleXY(ith_middle,:)-vertexXY;
    fractionOfEdge = sum(fromVertex.*edgeXY,2)./edgeLengthsSquared;
    fractionOfEdge(0==edgeLengthsSquared) = 0; % two equal vertices: an edge with no length
    fractionOfEdge = min(max(fractionOfEdge,0),1);
    distancesToEdges = sqrt(sum((fromVertex-fractionOfEdge.*edgeXY).^2,2));
    if all(distancesToEdges>tolerance)
        flagIsBlocked = true;
        return
    end
end
end % Ends fcn_INTERNAL_isLineBlocked

%% fcn_INTERNAL_isVectorPair
function flagIsPair = fcn_INTERNAL_isVectorPair(xValues, yValues)
% True when both are vectors of finite numbers with the same length. Two
% empty inputs count as a pair (no vertices).
flagIsPair = isnumeric(xValues) && isnumeric(yValues) && ...
    (isvector(xValues) || isempty(xValues)) && (isvector(yValues) || isempty(yValues)) && ...
    numel(xValues)==numel(yValues) && all(isfinite(xValues(:))) && all(isfinite(yValues(:)));
end % Ends fcn_INTERNAL_isVectorPair

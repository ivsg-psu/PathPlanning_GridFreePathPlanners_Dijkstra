% script_test_fcn_Dijkstra_calcPointToPointDistances.m
% tests fcn_Dijkstra_calcPointToPointDistances.m
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_point_to_point_distances
%   % * Wrote the script, with cases for bug B002 (step sizes that do not
%   %   divide 1 evenly)
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_Dijkstra_calcPointToPointDistances
%   % * Renamed with its function, and moved to IVSG test script template
%   %   v1.2; added cases for the plot, no obstacles, two obstacles, wrong
%   %   inputs, and fast mode
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_Dijkstra_calcPointToPointDistances
%   % * Added cases for the exact obstacle test: thin walls, cut and touched
%   %   corners, lines along edges, lines that start or end inside, large
%   %   coordinates, and random obstacles checked by two other methods
%   % * The input accuracy no longer changes the answer, may be left out,
%   %   and is no longer checked

% TO-DO:
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


%% Set up the workspace
close all

%% Code demos start here
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%   _____                              ____   __    _____          _
%  |  __ \                            / __ \ / _|  / ____|        | |
%  | |  | | ___ _ __ ___   ___  ___  | |  | | |_  | |     ___   __| | ___
%  | |  | |/ _ \ '_ ` _ \ / _ \/ __| | |  | |  _| | |    / _ \ / _` |/ _ \
%  | |__| |  __/ | | | | | (_) \__ \ | |__| | |   | |___| (_) | (_| |  __/
%  |_____/ \___|_| |_| |_|\___/|___/  \____/|_|    \_____\___/ \__,_|\___|
%
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Demos%20Of%20Code
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Figures start with 1

close all;
fprintf(1,'Figure: 1XXXXXX: DEMO cases\n');

%% DEMO case: A square obstacle between two points
figNum = 10001;
titleString = sprintf('DEMO case: A square obstacle between two points');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

% The obstacle's corners, in order around it
xvert = [1 2 2 1];
yvert = [-1 -1 1 1];

% The points: the start, the obstacle's corners, then the end
xpoints = [0 xvert 3];
ypoints = [0 yvert 0];

% The call, exactly as you would type it:
%   xpoints, ypoints - the points, defined above
%   xvert, yvert     - the obstacle's corners, defined above
%   polysplit        - [1 4]: the obstacle uses corners 1 to 4 (one row per
%                      obstacle)
%   FigNum           - the figure to plot into (omit it for no plot)
p2pdist = fcn_Dijkstra_calcPointToPointDistances(xpoints, ypoints, xvert, yvert, [1 4], FigNum=figNum);

sgtitle(figHandle, titleString, 'Interpreter','none');

% For automatic testing only: check the results
% Check variable types
assert(isnumeric(p2pdist));

% Check variable sizes, and that the matrix is the same both ways
assert(isequal(size(p2pdist),[6 6]));
assert(isequal(p2pdist,p2pdist'));

% Check variable values
assert(all(diag(p2pdist)==0));            % a point to itself
assert(isinf(p2pdist(1,6)));              % start to end goes through the square
assert(isinf(p2pdist(2,4)));              % corner to opposite corner, also through it
assert(abs(p2pdist(1,2)-sqrt(2))<1e-10);  % start to a near corner is free
assert(p2pdist(4,5)==1);                  % along the square's edge is allowed

% Make sure plot opened up
assert(~isempty(findobj(figHandle,'Type','axes')));


%% Check assertions for basic path operations and function testing
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                              _   _
%      /\                     | | (_)
%     /  \   ___ ___  ___ _ __| |_ _  ___  _ __  ___
%    / /\ \ / __/ __|/ _ \ '__| __| |/ _ \| '_ \/ __|
%   / ____ \\__ \__ \  __/ |  | |_| | (_) | | | \__ \
%  /_/    \_\___/___/\___|_|   \__|_|\___/|_| |_|___/
%
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Assertions
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Figures start with 2

close all;
fprintf(1,'Figure: 2XXXXXX: TEST cases\n');

%% TEST case: The old input accuracy may be given, but changes nothing
% The square obstacle's corners
xvert = [1 2 2 1];
yvert = [-1 -1 1 1];
figNum = 20001;
titleString = sprintf('TEST case: The old input accuracy may be given, but changes nothing');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% Older code gives accuracy as the sixth input. With the test at points, a
% value of 0.5 gave a wrong answer on this map.
p2pdist = fcn_Dijkstra_calcPointToPointDistances([0 xvert 3], [0 yvert 0], xvert, yvert, [1 4]);
for thisAccuracy = {1, 0.5, 0.25, 0.01, []}
    p2pdistOther = fcn_Dijkstra_calcPointToPointDistances([0 xvert 3], [0 yvert 0], xvert, yvert, [1 4], thisAccuracy{1});
    assert(isequal(p2pdistOther,p2pdist));
    p2pdistOther = fcn_Dijkstra_calcPointToPointDistances([0 xvert 3], [0 yvert 0], xvert, yvert, [1 4], thisAccuracy{1}, FigNum=-1);
    assert(isequal(p2pdistOther,p2pdist));
end

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: With no obstacles, every line is free
figNum = 20002;
titleString = sprintf('TEST case: With no obstacles, every line is free');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

p2pdist = fcn_Dijkstra_calcPointToPointDistances([0 3 0], [0 0 4], [], [], zeros(0,2), 0.1);
assert(isequal(p2pdist,[0 3 4; 3 0 5; 4 5 0]));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: Two obstacles, and column vectors
% The square obstacle's corners
xvert = [1 2 2 1];
yvert = [-1 -1 1 1];
figNum = 20003;
titleString = sprintf('TEST case: Two obstacles, and column vectors');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

% A second square, 4 to the right of the first
xvertTwo = [xvert 4+xvert]';
yvertTwo = [yvert yvert]';
p2pdist = fcn_Dijkstra_calcPointToPointDistances([0; 3; 7], [0; 0; 0], xvertTwo, yvertTwo, [1 4; 5 8], 0.02, FigNum=figNum);

% Each square blocks the line through it
assert(isinf(p2pdist(1,2)) && isinf(p2pdist(2,3)) && isinf(p2pdist(1,3)));

% Make sure plot opened up, with both obstacles
assert(2==numel(findall(figHandle,'Type','patch')));

%% TEST case: Wrong inputs are errors, each with its own ID
% The square obstacle's corners
xvert = [1 2 2 1];
yvert = [-1 -1 1 1];
figNum = 20004;
titleString = sprintf('TEST case: Wrong inputs are errors, each with its own ID');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

badCases = {
    {[0 3], 0, xvert, yvert, [1 4], 0.1},            'Dijkstra:calcPointToPointDistances:badPoints';    % lengths differ
    {[0 NaN], [0 0], xvert, yvert, [1 4], 0.1},      'Dijkstra:calcPointToPointDistances:badPoints';    % a NaN
    {[], [], xvert, yvert, [1 4], 0.1},              'Dijkstra:calcPointToPointDistances:badPoints';    % no points
    {[0 3], [0 0], xvert, yvert(1:3), [1 4], 0.1},   'Dijkstra:calcPointToPointDistances:badVertices';  % lengths differ
    {[0 3], [0 0], xvert, yvert, [1 5], 0.1},        'Dijkstra:calcPointToPointDistances:badPolysplit'; % past the last vertex
    {[0 3], [0 0], xvert, yvert, [4 1], 0.1},        'Dijkstra:calcPointToPointDistances:badPolysplit'; % first above last
    {[0 3], [0 0], xvert, yvert, 4, 0.1},            'Dijkstra:calcPointToPointDistances:badPolysplit'}; % one column
for ith_case = 1:size(badCases,1)
    flag_errored = false;
    try
        fcn_Dijkstra_calcPointToPointDistances(badCases{ith_case,1}{:});
    catch ME
        flag_errored = true;
        assert(strcmp(ME.identifier, badCases{ith_case,2}), 'case %.0f: error ID %s', ith_case, ME.identifier);
    end
    assert(flag_errored, 'case %.0f did not error', ith_case);
end

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: A wall blocks the line, however thin it is
figNum = 20005;
titleString = sprintf('TEST case: A wall blocks the line, however thin it is');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

for wallThickness = [0.3 0.01 1e-4 1e-8]
    xvert = 3.14 + [0 wallThickness wallThickness 0];
    yvert = [-2 -2 2 2];
    p2pdist = fcn_Dijkstra_calcPointToPointDistances([0 10], [0 0], xvert, yvert, [1 4], 0.25);
    assert(isinf(p2pdist(1,2)), 'wall %.0e thick was missed', wallThickness);
end

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: A corner that is just cut blocks the line; a touched one does not
% The square obstacle's corners
xvert = [1 2 2 1];
yvert = [-1 -1 1 1];
figNum = 20006;
titleString = sprintf('TEST case: A corner that is just cut blocks the line; a touched one does not');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% A line at 45 degrees past the top left corner, (1,1), moved down (cuts the
% corner), not moved (touches it), and moved up (misses it)
for thisShift = [-0.001 -1e-8 0 1e-8 0.001]
    p2pdist = fcn_Dijkstra_calcPointToPointDistances([0 3], [0 3]+thisShift, xvert, yvert, [1 4], 0.01);
    assert(isequal(isinf(p2pdist(1,2)), thisShift<0), 'shift %.0e', thisShift);
end

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: A line along an edge is free, also at odd angles and past the edge's ends
figNum = 20007;
titleString = sprintf('TEST case: A line along an edge is free, also at odd angles and past its ends');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% A square turned to 100 angles. Its first edge, made longer at both ends,
% touches the square but never enters it. Moved inward a little, it does.
for thisAngle = linspace(0.01,2*pi,100)
    rotation = [cos(thisAngle) sin(thisAngle); -sin(thisAngle) cos(thisAngle)];
    squareXY = [0 0; 1 0; 1 1; 0 1]*rotation + [0.3 0.7];
    alongEdge = [-0.7 0; 1.9 0]*rotation + [0.3 0.7];
    justInside = [-0.7 1e-6; 1.9 1e-6]*rotation + [0.3 0.7];
    testXY = [squareXY; alongEdge];
    p2pdist = fcn_Dijkstra_calcPointToPointDistances(testXY(:,1), testXY(:,2), squareXY(:,1), squareXY(:,2), [1 4], 0.01);
    assert(isfinite(p2pdist(1,2)) && isfinite(p2pdist(2,3)) && isfinite(p2pdist(3,4)) && isfinite(p2pdist(4,1))); % the four edges
    assert(isinf(p2pdist(1,3)) && isinf(p2pdist(2,4)));  % the two diagonals
    assert(abs(p2pdist(5,6)-2.6)<1e-10);                 % along the edge, and past it
    p2pdist = fcn_Dijkstra_calcPointToPointDistances(justInside(:,1), justInside(:,2), squareXY(:,1), squareXY(:,2), [1 4], 0.01);
    assert(isinf(p2pdist(1,2)));
end

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: An L-shaped obstacle: along an inner edge, then into it
figNum = 20008;
titleString = sprintf('TEST case: An L-shaped obstacle: along an inner edge, then into it');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

xvert = [0 2 2 1 1 0];
yvert = [0 0 1 1 2 2];
%          1:right 2:inner corner 3:left 4:above, in the notch 5:notch
xpoints = [3       1              -1     1.5                   3  ];
ypoints = [1       1              1      1.5                   1.5];
p2pdist = fcn_Dijkstra_calcPointToPointDistances(xpoints, ypoints, xvert, yvert, [1 6], 0.01, FigNum=figNum);
assert(p2pdist(1,2)==2);        % along the edge, up to the inner corner
assert(isinf(p2pdist(1,3)));    % along the edge, then on through the L
assert(isinf(p2pdist(2,3)));    % from the inner corner into the L
assert(isfinite(p2pdist(2,4))); % from the inner corner into the notch
assert(p2pdist(4,5)==1.5);      % out of the notch

% Make sure plot opened up
assert(~isempty(findobj(figHandle,'Type','axes')));

%% TEST case: A line that starts, ends or stays inside an obstacle is blocked
% The square obstacle's corners
xvert = [1 2 2 1];
yvert = [-1 -1 1 1];
figNum = 20009;
titleString = sprintf('TEST case: A line that starts, ends or stays inside an obstacle is blocked');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% 1 outside, 2 and 3 inside, 4 the same place as 3, 5 the same place as 1
p2pdist = fcn_Dijkstra_calcPointToPointDistances([0 1.2 1.4 1.4 0], [0 0 0.1 0.1 0], xvert, yvert, [1 4], 0.01);
assert(isinf(p2pdist(1,2)) && isinf(p2pdist(2,1)));  % ends, starts inside
assert(isinf(p2pdist(2,3)));                         % stays inside
assert(isinf(p2pdist(3,4)));                         % no length, inside
assert(p2pdist(1,5)==0);                             % no length, outside
assert(all(diag(p2pdist)==0));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: Large coordinates give the same free and blocked lines
figNum = 20010;
titleString = sprintf('TEST case: Large coordinates give the same free and blocked lines');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% A turned square, near zero and at the size of map (UTM) coordinates in
% meters
rotation = [cos(0.4) sin(0.4); -sin(0.4) cos(0.4)];
squareXY = 5*[0 0; 1 0; 1 1; 0 1]*rotation;
testXY = [-3 2; squareXY; 9 4];
farAway = [259000 4524000];
p2pdist = fcn_Dijkstra_calcPointToPointDistances(testXY(:,1), testXY(:,2), squareXY(:,1), squareXY(:,2), [1 4], 0.01);
p2pdistFar = fcn_Dijkstra_calcPointToPointDistances(testXY(:,1)+farAway(1), testXY(:,2)+farAway(2), ...
    squareXY(:,1)+farAway(1), squareXY(:,2)+farAway(2), [1 4], 0.01);
assert(isequal(isinf(p2pdist),isinf(p2pdistFar)));
assert(isinf(p2pdist(1,6)) && isfinite(p2pdist(2,3)));
assert(max(abs(p2pdist(isfinite(p2pdist))-p2pdistFar(isfinite(p2pdist))))<1e-6);

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: Random obstacles, checked by two other methods
figNum = 20011;
titleString = sprintf('TEST case: Random obstacles, checked by two other methods');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% 40 random obstacles, most with inward corners. Each line is also tested at
% 2001 points with inpolygon. A line found blocked that way must be blocked
% here too. A line blocked only here must have a piece inside the obstacle
% by MATLAB's own polyshape: a piece too short for the points to hit.
randomNumbers = RandStream('mt19937ar','Seed',5); % its own stream, so rand elsewhere is not changed
numBlocked = 0;
numFree = 0;
for ith_map = 1:40
    numVertices = randi(randomNumbers,[4 9]);
    cornerAngles = 2*pi*((1:numVertices)' + 0.8*rand(randomNumbers,numVertices,1))/numVertices;
    cornerRadii = 0.4 + 2.6*rand(randomNumbers,numVertices,1);
    vertexXY = cornerRadii.*[cos(cornerAngles) sin(cornerAngles)];
    testXY = [vertexXY; 8*rand(randomNumbers,4,2)-4];
    p2pdist = fcn_Dijkstra_calcPointToPointDistances(testXY(:,1), testXY(:,2), vertexXY(:,1), vertexXY(:,2), [1 numVertices], 0.01);
    for fromPoint = 1:size(testXY,1)
        for toPoint = fromPoint+1:size(testXY,1)
            % The obstacle's own edges must be free. They are not tested at
            % points: rounding puts some points of an edge "inside"
            if toPoint<=numVertices && any(toPoint-fromPoint==[1 numVertices-1])
                assert(isfinite(p2pdist(fromPoint,toPoint)), 'map %.0f: the edge %.0f to %.0f is blocked', ith_map, fromPoint, toPoint);
                continue
            end
            lineX = linspace(testXY(fromPoint,1),testXY(toPoint,1),2001);
            lineY = linspace(testXY(fromPoint,2),testXY(toPoint,2),2001);
            [in, on] = inpolygon(lineX, lineY, vertexXY(:,1), vertexXY(:,2));
            flagHit = any(in & ~on);
            flagBlocked = isinf(p2pdist(fromPoint,toPoint));
            assert(flagBlocked || ~flagHit, 'map %.0f, line %.0f to %.0f: a blocked line was missed', ith_map, fromPoint, toPoint);
            if flagBlocked && ~flagHit
                insidePieces = intersect(polyshape(vertexXY), testXY([fromPoint toPoint],:));
                assert(size(insidePieces,1)>=2, 'map %.0f, line %.0f to %.0f: a free line was blocked', ith_map, fromPoint, toPoint);
            end
            numBlocked = numBlocked + flagBlocked;
            numFree = numFree + ~flagBlocked;
        end
    end
end
fprintf(1,'   %.0f lines blocked, %.0f free\n', numBlocked, numFree);
assert(numBlocked>100 && numFree>100); % the maps test both answers

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));


%% Fast Mode Tests
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%  ______        _     __  __           _        _______        _
% |  ____|      | |   |  \/  |         | |      |__   __|      | |
% | |__ __ _ ___| |_  | \  / | ___   __| | ___     | | ___  ___| |_ ___
% |  __/ _` / __| __| | |\/| |/ _ \ / _` |/ _ \    | |/ _ \/ __| __/ __|
% | | | (_| \__ \ |_  | |  | | (_) | (_| |  __/    | |  __/\__ \ |_\__ \
% |_|  \__,_|___/\__| |_|  |_|\___/ \__,_|\___|    |_|\___||___/\__|___/
%
%
% See: http://patorjk.com/software/taag/#p=display&f=Big&t=Fast%20Mode%20Tests
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Figures start with 8

close all;
fprintf(1,'Figure: 8XXXXXX: FAST mode cases\n');

%% Basic example - NO FIGURE
% The square obstacle's corners
xvert = [1 2 2 1];
yvert = [-1 -1 1 1];
figNum = 80001;
fprintf(1,'Figure: %.0f: FAST mode, empty figNum\n',figNum);
figure(figNum); close(figNum);

p2pdist = fcn_Dijkstra_calcPointToPointDistances([0 3], [5 5], xvert, yvert, [1 4], 0.1, FigNum=[]);
assert(isequal(p2pdist,[0 3; 3 0]));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% Basic fast mode - NO FIGURE, FAST MODE
% The square obstacle's corners
xvert = [1 2 2 1];
yvert = [-1 -1 1 1];
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
figure(figNum); close(figNum);

p2pdist = fcn_Dijkstra_calcPointToPointDistances([0 3], [5 5], xvert, yvert, [1 4], 0.1, FigNum=-1);
assert(isequal(p2pdist,[0 3; 3 0]));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% Compare speeds of normal mode, checks off by environment variable, and fast mode
% The square obstacle's corners
xvert = [1 2 2 1];
yvert = [-1 -1 1 1];
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode comparisons\n',figNum);
figure(figNum);
close(figNum);

Niterations = 100;
fprintf(1,'Timing %.0f calls in each of three modes (about 1 s)...\n', Niterations);

% Normal mode
tic;
for ith_test = 1:Niterations
    p2pdist = fcn_Dijkstra_calcPointToPointDistances([0 3], [5 5], xvert, yvert, [1 4], 0.1, FigNum=[]);
end
slow_method = toc;

% Fast mode, FigNum=-1
tic;
for ith_test = 1:Niterations
    p2pdist = fcn_Dijkstra_calcPointToPointDistances([0 3], [5 5], xvert, yvert, [1 4], 0.1, FigNum=-1);
end
fast_method = toc;

% Input checks turned off by environment variable. The code reads these
% variables only when both are set. Save the user's settings and restore
% them afterward, even if a call errors.
old_check_inputs = getenv("MATLABFLAG_DIJKSTRA_FLAG_CHECK_INPUTS");
old_do_debug     = getenv("MATLABFLAG_DIJKSTRA_FLAG_DO_DEBUG");
setenv("MATLABFLAG_DIJKSTRA_FLAG_CHECK_INPUTS","0");
setenv("MATLABFLAG_DIJKSTRA_FLAG_DO_DEBUG","0");
try
    tic;
    for ith_test = 1:Niterations
        p2pdist = fcn_Dijkstra_calcPointToPointDistances([0 3], [5 5], xvert, yvert, [1 4], 0.1, FigNum=[]);
    end
    env_method = toc;
catch ME
    setenv("MATLABFLAG_DIJKSTRA_FLAG_CHECK_INPUTS",old_check_inputs);
    setenv("MATLABFLAG_DIJKSTRA_FLAG_DO_DEBUG",old_do_debug);
    rethrow(ME);
end
setenv("MATLABFLAG_DIJKSTRA_FLAG_CHECK_INPUTS",old_check_inputs);
setenv("MATLABFLAG_DIJKSTRA_FLAG_DO_DEBUG",old_do_debug);

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

% Plot results as bar chart
barFigure = figure(373737);
clf(barFigure);
barAxes = axes('Parent',barFigure);
barLabels = {'Normal mode','Checks off (environment variable)','Fast mode (FigNum=-1)'};
X = categorical(barLabels);
X = reordercats(X,barLabels); % Forces bars to appear in this exact order, not alphabetized
Y = [slow_method env_method fast_method]*1000/Niterations;
bar(barAxes,X,Y)
ylabel(barAxes,'Execution time (Milliseconds)')
fprintf(1,'Average time per call (ms): normal %.3f, checks off by environment variable %.3f, fast mode %.3f\n',Y(1),Y(2),Y(3));


%% BUG cases
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%  ____  _    _  _____
% |  _ \| |  | |/ ____|
% | |_) | |  | | |  __    ___ __ _ ___  ___  ___
% |  _ <| |  | | | |_ |  / __/ _` / __|/ _ \/ __|
% | |_) | |__| | |__| | | (_| (_| \__ \  __/\__ \
% |____/ \____/ \_____|  \___\__,_|___/\___||___/
%
% See: http://patorjk.com/software/taag/#p=display&v=0&f=Big&t=BUG%20cases
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% All bug case figures start with the number 9

%% BUG B002: a level line, step 0.3
% The square obstacle's corners
xvert = [1 2 2 1];
yvert = [-1 -1 1 1];
fprintf(1,'Figure: 90001: BUG B002, a level line, step 0.3\n');
p2pdist = fcn_Dijkstra_calcPointToPointDistances([0 3],[0 0],xvert,yvert,[1 4],0.3);
assert(isinf(p2pdist(1,2)));  % through the square
p2pdist = fcn_Dijkstra_calcPointToPointDistances([0 3],[5 5],xvert,yvert,[1 4],0.3);
assert(p2pdist(1,2)==3);      % well above the square

%% BUG B002: an upright line, step 0.3
% The square obstacle's corners
xvert = [1 2 2 1];
yvert = [-1 -1 1 1];
fprintf(1,'Figure: 90002: BUG B002, an upright line, step 0.3\n');
p2pdist = fcn_Dijkstra_calcPointToPointDistances([1.5 1.5],[-3 3],xvert,yvert,[1 4],0.3);
assert(isinf(p2pdist(1,2)));  % through the square
p2pdist = fcn_Dijkstra_calcPointToPointDistances([5 5],[-3 3],xvert,yvert,[1 4],0.3);
assert(p2pdist(1,2)==6);      % well to the right of the square

%% BUG B002: a slanted line is tested up to its end, step 0.3
fprintf(1,'Figure: 90003: BUG B002, a slanted line that ends inside an obstacle, step 0.3\n');
% The small square holds the line's end, (10,10), and nothing before (9.5,9.5)
xvertSmall = [9.5 10.5 10.5 9.5];
yvertSmall = [9.5 9.5 10.5 10.5];
p2pdist = fcn_Dijkstra_calcPointToPointDistances([0 10],[0 10],xvertSmall,yvertSmall,[1 4],0.3);
assert(isinf(p2pdist(1,2)));

%% Fail conditions
if 1==0

    %% Fails because polysplit names a vertex that does not exist
    fcn_Dijkstra_calcPointToPointDistances([0 3], [0 0], [1 2 2 1], [-1 -1 1 1], [1 5]);

end

fprintf(1,'ALL CASES PASSED: script_test_fcn_Dijkstra_calcPointToPointDistances\n');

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

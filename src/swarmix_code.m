
%% ================================================================
%  SWARMIX: COOPERATIVE MULTI-AGENT REINFORCEMENT LEARNING
%
%  Application:
%  Multi-Robot Navigation and Cooperative Task Completion
%
%  Algorithm:
%  Independent Q-Learning (IQL) + Reward Sharing
%
%  Experiments:
%  1. Reward-sharing ablation study
%  2. Multiple independent training runs
%  3. Simultaneous collision resolution
%  4. Individual and team performance analysis
%  5. Multi-robot trajectory visualization
%  6. Convergence analysis
%
%  MATLAB - Self-contained implementation
% ================================================================

clear;
clc;
close all;

rng(42);

%% ================================================================
%  1. ENVIRONMENT CONFIGURATION
% ================================================================

GRID = 10;

N_AGENTS = 3;

N_EPISODES = 600;
MAX_STEPS = 100;

N_ACTIONS = 4;
N_STATES = GRID * GRID;

% Agent start positions [row, column]
START = [
    1 1;
    1 5;
    5 1
];

% Exclusive goal positions
GOAL = [
    1 10;
    10 1;
    10 10
];

% Fixed obstacle positions
OBS = [
    3 3;
    3 4;
    3 5;
    5 7;
    5 8;
    6 2;
    7 5;
    7 6;
    8 8;
    9 3
];

obstacleGrid = false(GRID, GRID);

for k = 1:size(OBS,1)
    obstacleGrid(OBS(k,1), OBS(k,2)) = true;
end

% Action mapping
% 1 = Up
% 2 = Down
% 3 = Left
% 4 = Right

dR = [-1 1 0 0];
dC = [0 0 -1 1];

%% ================================================================
%  2. LEARNING PARAMETERS
% ================================================================

ALPHA = 0.10;
GAMMA = 0.95;

EPS_START = 1.0;
EPS_MIN = 0.01;
EPS_DECAY = 0.995;

R_GOAL = 10;
R_COOP = 3;

R_STEP = -0.10;
R_COLLIDE = -1.0;
R_OBSTACLE = -2.0;

% Reward sharing ablation configurations
SHARE_CONFIGS = [0 0.2 0.4 0.6 0.8];

N_RUNS = 20;

N_CONFIGS = length(SHARE_CONFIGS);

SMOOTH_WINDOW = 20;

EVALUATION_WINDOW = 100;

N_METRICS = 6;

% Metric indices
M_AGENT_REWARD = 1;
M_INDIVIDUAL_SUCCESS = 2;
M_FULL_TEAM_SUCCESS = 3;
M_STEPS = 4;
M_COLLISIONS = 5;
M_OBSTACLE_HITS = 6;

%% ================================================================
%  3. PERFORMANCE TRACKERS
% ================================================================

% Dimensions:
% Runs x Episodes x Agents x Configurations

agentReward = zeros( ...
    N_RUNS, N_EPISODES, N_AGENTS, N_CONFIGS);

individualSuccess = zeros( ...
    N_RUNS, N_EPISODES, N_AGENTS, N_CONFIGS);

sharedReward = zeros( ...
    N_RUNS, N_EPISODES, N_AGENTS, N_CONFIGS);

% Runs x Episodes x Configurations

teamSuccess = zeros(N_RUNS, N_EPISODES, N_CONFIGS);

episodeSteps = zeros(N_RUNS, N_EPISODES, N_CONFIGS);

collisionCount = zeros(N_RUNS, N_EPISODES, N_CONFIGS);

obstacleCount = zeros(N_RUNS, N_EPISODES, N_CONFIGS);

epsilonHistory = zeros(N_RUNS, N_EPISODES, N_CONFIGS);

% Store representative Q-tables
representativeQ = zeros(N_STATES, N_ACTIONS, N_AGENTS);

%% ================================================================
%  4. MAIN EXPERIMENTAL LOOP
% ================================================================

fprintf('\n');
fprintf('============================================\n');
fprintf('       SWARMIX MARL FRAMEWORK\n');
fprintf('============================================\n');

for config = 1:N_CONFIGS

    SHARE_COEFF = SHARE_CONFIGS(config);

    fprintf('\nReward Sharing Coefficient: %.2f\n', ...
        SHARE_COEFF);

    for run = 1:N_RUNS

        % Use a repeatable seed per run and configuration.
        rng(42 + run);

        % Independent Q-table for each agent
        Q = zeros(N_STATES, N_ACTIONS, N_AGENTS);

        epsilon = EPS_START;

        for ep = 1:N_EPISODES

            %% INITIALIZE EPISODE

            pos = START;

            reached = false(1, N_AGENTS);

            epReward = zeros(1, N_AGENTS);
            epShared = zeros(1, N_AGENTS);

            totalCollisions = 0;
            totalObstacleHits = 0;

            %% EPISODE INTERACTION LOOP

            for step = 1:MAX_STEPS

                oldPos = pos;

                actions = zeros(1, N_AGENTS);

                %% A. DECENTRALIZED ACTION SELECTION

                for a = 1:N_AGENTS

                    if reached(a)
                        continue;
                    end

                    state = stateIndex( ...
                        pos(a,:), GRID);

                    actions(a) = selectAction( ...
                        Q(state,:,a), epsilon);

                end

                %% B. SIMULTANEOUS MOVEMENT AND COLLISION RESOLUTION

                [nextPos, rewards, nCollisions, nObstacles] = ...
                    resolveJointMoves( ...
                    oldPos, actions, reached, ...
                    GRID, obstacleGrid, dR, dC, ...
                    R_STEP, R_COLLIDE, R_OBSTACLE);

                totalCollisions = totalCollisions + nCollisions;

                totalObstacleHits = ...
                    totalObstacleHits + nObstacles;

                pos = nextPos;

                %% C. INDIVIDUAL GOAL DETECTION

                newlyReached = false(1, N_AGENTS);

                for a = 1:N_AGENTS

                    if ~reached(a) && ...
                            isequal(pos(a,:), GOAL(a,:))

                        reached(a) = true;

                        newlyReached(a) = true;

                        rewards(a) = rewards(a) + R_GOAL;

                        %% REWARD SHARING

                        if N_AGENTS > 1

                            shareAmount = ...
                                R_GOAL * SHARE_COEFF / ...
                                (N_AGENTS - 1);

                            for b = 1:N_AGENTS

                                if b ~= a

                                    rewards(b) = ...
                                        rewards(b) + shareAmount;

                                    epShared(b) = ...
                                        epShared(b) + shareAmount;

                                end

                            end

                        end

                    end

                end

                %% D. COOPERATIVE COMPLETION BONUS

                % Award the bonus to agents completing their
                % goals during this transition.

                if all(reached)

                    for a = 1:N_AGENTS

                        if newlyReached(a)

                            rewards(a) = ...
                                rewards(a) + R_COOP;

                        end

                    end

                end

                %% E. INDEPENDENT Q-LEARNING UPDATES

                for a = 1:N_AGENTS

                    if actions(a) == 0
                        continue;
                    end

                    state = stateIndex(oldPos(a,:), GRID);

                    nextState = stateIndex(pos(a,:), GRID);

                    % Explicit terminal transition handling
                    if newlyReached(a)

                        target = rewards(a);

                    else

                        target = rewards(a) + ...
                            GAMMA * max(Q(nextState,:,a));

                    end

                    tdError = target - Q(state,actions(a),a);

                    Q(state,actions(a),a) = ...
                        Q(state,actions(a),a) + ...
                        ALPHA * tdError;

                end

                %% F. EPISODE METRICS

                epReward = epReward + rewards;

                if all(reached)
                    break;
                end

            end

            %% END OF EPISODE

            agentReward(run,ep,:,config) = epReward;

            individualSuccess(run,ep,:,config) = ...
                double(reached);

            sharedReward(run,ep,:,config) = epShared;

            teamSuccess(run,ep,config) = all(reached);

            episodeSteps(run,ep,config) = step;

            collisionCount(run,ep,config) = ...
                totalCollisions;

            obstacleCount(run,ep,config) = ...
                totalObstacleHits;

            epsilonHistory(run,ep,config) = epsilon;

            % Exploration decay
            epsilon = max(EPS_MIN, epsilon * EPS_DECAY);

        end

        if run == 1 && config == 3

            representativeQ = Q;

        end

        if mod(run,10) == 0

            fprintf('Sharing %.2f | Run %d/%d completed\n', ...
                SHARE_COEFF, run, N_RUNS);

        end

    end

end

fprintf('\nAll MARL experiments completed.\n');

%% ================================================================
%  5. STATISTICAL ANALYSIS
% ================================================================

meanTeamSuccess = zeros(N_EPISODES,N_CONFIGS);

meanEpisodeSteps = zeros(N_EPISODES,N_CONFIGS);

meanCollisions = zeros(N_EPISODES,N_CONFIGS);

meanObstacles = zeros(N_EPISODES,N_CONFIGS);

meanTeamReward = zeros(N_EPISODES,N_CONFIGS);

stdTeamSuccess = zeros(N_EPISODES,N_CONFIGS);

for config = 1:N_CONFIGS

    meanTeamSuccess(:,config) = reshape( ...
        mean(teamSuccess(:,:,config),1),[],1);

    meanEpisodeSteps(:,config) = reshape( ...
        mean(episodeSteps(:,:,config),1),[],1);

    meanCollisions(:,config) = reshape( ...
        mean(collisionCount(:,:,config),1),[],1);

    meanObstacles(:,config) = reshape( ...
        mean(obstacleCount(:,:,config),1),[],1);

    rewardsThisConfig = ...
        sum(agentReward(:,:,:,config),3);

    meanTeamReward(:,config) = reshape( ...
        mean(rewardsThisConfig,1),[],1);

    stdTeamSuccess(:,config) = reshape( ...
        std(teamSuccess(:,:,config),0,1),[],1);

end

teamSuccessCI = ...
    1.96 * stdTeamSuccess / sqrt(N_RUNS);

%% ================================================================
%  6. FINAL PERFORMANCE SUMMARY
% ================================================================

finalTeamSuccess = zeros(N_CONFIGS,1);

finalIndividualSuccess = zeros(N_CONFIGS,N_AGENTS);

finalReward = zeros(N_CONFIGS,1);

finalSteps = zeros(N_CONFIGS,1);

finalCollisions = zeros(N_CONFIGS,1);

finalObstacles = zeros(N_CONFIGS,1);

for config = 1:N_CONFIGS

    % Evaluate last 100 episodes across all independent runs.
    finalTeamSuccess(config) = mean( ...
        reshape(teamSuccess(:, ...
        end-EVALUATION_WINDOW+1:end,config),[],1))*100;

    finalReward(config) = mean( ...
        meanTeamReward(end-EVALUATION_WINDOW+1:end,config));

    finalSteps(config) = mean( ...
        reshape(episodeSteps(:, ...
        end-EVALUATION_WINDOW+1:end,config),[],1));

    finalCollisions(config) = mean( ...
        reshape(collisionCount(:, ...
        end-EVALUATION_WINDOW+1:end,config),[],1));

    finalObstacles(config) = mean( ...
        reshape(obstacleCount(:, ...
        end-EVALUATION_WINDOW+1:end,config),[],1));

    for a = 1:N_AGENTS

        finalIndividualSuccess(config,a) = mean( ...
            reshape(individualSuccess(:, ...
            end-EVALUATION_WINDOW+1:end,a,config),[],1))*100;

    end

end

%% ================================================================
%  7. FIGURE 1: TEAM LEARNING CURVES
% ================================================================

figure('Name','Team Learning Curves','Color','w');

hold on;

colors = lines(N_CONFIGS);

for config = 1:N_CONFIGS

    plot(1:N_EPISODES, ...
        movmean(meanTeamReward(:,config),SMOOTH_WINDOW), ...
        'LineWidth',2, ...
        'Color',colors(config,:));

end

title('Team Reward During Training');

xlabel('Episodes');
ylabel('Average Team Reward');

legend(compose('Sharing = %.1f',SHARE_CONFIGS), ...
    'Location','best');

grid on;
hold off;

%% ================================================================
%  8. FIGURE 2: FULL TEAM COORDINATION
% ================================================================

figure('Name','Team Coordination','Color','w');

hold on;

for config = 1:N_CONFIGS

    plot(1:N_EPISODES, ...
        movmean(meanTeamSuccess(:,config),SMOOTH_WINDOW)*100, ...
        'LineWidth',2);

end

title('Full Team Goal Completion Rate');

xlabel('Episodes');
ylabel('Episodes with All Agents Successful (%)');

ylim([0 105]);

legend(compose('Sharing = %.1f',SHARE_CONFIGS), ...
    'Location','best');

grid on;
hold off;

%% ================================================================
%  9. FIGURE 3: REWARD SHARING ABLATION
% ================================================================

figure('Name','Reward Sharing Analysis','Color','w');

bar(SHARE_CONFIGS,finalTeamSuccess);

title('Reward Sharing vs Team Coordination');

xlabel('Reward Sharing Coefficient');

ylabel('Final Team Success Rate (%)');

ylim([0 105]);

grid on;

%% ================================================================
%  10. FIGURE 4: COLLISION ANALYSIS
% ================================================================

figure('Name','Collision Analysis','Color','w');

hold on;

for config = 1:N_CONFIGS

    plot(1:N_EPISODES, ...
        movmean(meanCollisions(:,config),SMOOTH_WINDOW), ...
        'LineWidth',2);

end

title('Collision Frequency During Training');

xlabel('Episodes');
ylabel('Average Collision Events');

legend(compose('Sharing = %.1f',SHARE_CONFIGS), ...
    'Location','best');

grid on;
hold off;

%% ================================================================
%  11. FIGURE 5: OBSTACLE INTERACTION ANALYSIS
% ================================================================

figure('Name','Obstacle Analysis','Color','w');

hold on;

for config = 1:N_CONFIGS

    plot(1:N_EPISODES, ...
        movmean(meanObstacles(:,config),SMOOTH_WINDOW), ...
        'LineWidth',2);

end

title('Obstacle Interaction Frequency');

xlabel('Episodes');
ylabel('Average Obstacle Hits');

legend(compose('Sharing = %.1f',SHARE_CONFIGS), ...
    'Location','best');

grid on;
hold off;

%% ================================================================
%  12. FIGURE 6: EPISODE LENGTH
% ================================================================

figure('Name','Episode Efficiency','Color','w');

hold on;

for config = 1:N_CONFIGS

    plot(1:N_EPISODES, ...
        movmean(meanEpisodeSteps(:,config),SMOOTH_WINDOW), ...
        'LineWidth',2);

end

title('Multi-Agent Navigation Efficiency');

xlabel('Episodes');
ylabel('Average Steps per Episode');

legend(compose('Sharing = %.1f',SHARE_CONFIGS), ...
    'Location','best');

grid on;
hold off;

%% ================================================================
%  13. FIGURE 7: INDIVIDUAL AGENT PERFORMANCE
% ================================================================

figure('Name','Individual Agent Performance','Color','w');

bar(finalIndividualSuccess);

title('Individual Goal Achievement Rate');

xlabel('Reward Sharing Configuration');

ylabel('Individual Success Rate (%)');

legend({'Agent 1','Agent 2','Agent 3'}, ...
    'Location','best');

xticklabels(compose('%.1f',SHARE_CONFIGS));

ylim([0 105]);

grid on;

%% ================================================================
%  14. FIGURE 8: EPSILON DECAY
% ================================================================

figure('Name','Exploration Decay','Color','w');

plot(epsilonHistory(1,:,3), ...
    'm','LineWidth',2);

title('Exploration Rate Decay');

xlabel('Episodes');
ylabel('Epsilon');

grid on;

%% ================================================================
%  15. FIGURE 9: LEARNED Q-VALUE HEATMAPS
% ================================================================

figure('Name','Agent Q Value Heatmaps','Color','w');

for a = 1:N_AGENTS

    subplot(1,N_AGENTS,a);

    qMax = max(representativeQ(:,:,a),[],2);

    qMap = reshape(qMax,GRID,GRID);

    imagesc(qMap);

    colormap(gca,'hot');

    colorbar;

    hold on;

    plot(START(a,2),START(a,1),'gs', ...
        'MarkerSize',12,'LineWidth',2);

    plot(GOAL(a,2),GOAL(a,1),'b*', ...
        'MarkerSize',13,'LineWidth',2);

    for k = 1:size(OBS,1)

        plot(OBS(k,2),OBS(k,1),'wx', ...
            'MarkerSize',9,'LineWidth',2);

    end

    title(sprintf('Agent %d',a));

    xlabel('Column');
    ylabel('Row');

    axis equal tight;

    hold off;

end

sgtitle('Learned Q-Value Heatmaps');

%% ================================================================
%  16. FIGURE 10: FINAL MULTI-AGENT TRAJECTORIES
% ================================================================

finalPaths = generateTeamPaths( ...
    representativeQ,START,GOAL, ...
    obstacleGrid,GRID,dR,dC,MAX_STEPS);

figure('Name','Multi Robot Navigation','Color','w');

hold on;

axis equal;

xlim([0.5 GRID+0.5]);
ylim([0.5 GRID+0.5]);

set(gca,'YDir','reverse');

xticks(1:GRID);
yticks(1:GRID);

grid on;

% Draw obstacles
for k = 1:size(OBS,1)

    rectangle('Position', ...
        [OBS(k,2)-0.5 OBS(k,1)-0.5 1 1], ...
        'FaceColor',[0.3 0.3 0.3], ...
        'EdgeColor','none');

end

agentColors = lines(N_AGENTS);

markers = {'o','s','^'};

for a = 1:N_AGENTS

    path = finalPaths{a};

    plot(path(:,2),path(:,1), ...
        '-','Color',agentColors(a,:), ...
        'LineWidth',2);

    plot(START(a,2),START(a,1), ...
        markers{a}, ...
        'MarkerFaceColor',agentColors(a,:), ...
        'MarkerSize',9);

    plot(GOAL(a,2),GOAL(a,1), ...
        'p','Color',agentColors(a,:), ...
        'MarkerFaceColor',agentColors(a,:), ...
        'MarkerSize',14);

end

title('Cooperative Multi-Robot Navigation');

xlabel('Grid Column');
ylabel('Grid Row');

legend({'Agent paths'},'Location','best');

hold off;

%% ================================================================
%  17. FINAL RESULTS TABLE
% ================================================================

ResultsTable = table( ...
    SHARE_CONFIGS', ...
    finalTeamSuccess, ...
    finalIndividualSuccess(:,1), ...
    finalIndividualSuccess(:,2), ...
    finalIndividualSuccess(:,3), ...
    finalReward, ...
    finalSteps, ...
    finalCollisions, ...
    finalObstacles, ...
    'VariableNames',{ ...
    'SharingCoefficient', ...
    'TeamSuccessPercent', ...
    'Agent1SuccessPercent', ...
    'Agent2SuccessPercent', ...
    'Agent3SuccessPercent', ...
    'AverageTeamReward', ...
    'AverageSteps', ...
    'AverageCollisions', ...
    'AverageObstacleHits'});

fprintf('\n=========================================\n');
fprintf('       FINAL MARL RESULTS\n');
fprintf('=========================================\n');

disp(ResultsTable);

%% ================================================================
%  18. CONVERGENCE ANALYSIS
% ================================================================

CONVERGENCE_THRESHOLD = 0.90;
CONVERGENCE_WINDOW = 20;

convergenceEpisode = NaN(N_CONFIGS,1);

for config = 1:N_CONFIGS

    curve = movmean( ...
        meanTeamSuccess(:,config), ...
        CONVERGENCE_WINDOW);

    for ep = 1:N_EPISODES-CONVERGENCE_WINDOW+1

        if all(curve(ep:ep+CONVERGENCE_WINDOW-1) ...
                >= CONVERGENCE_THRESHOLD)

            convergenceEpisode(config) = ep;

            break;

        end

    end

end

ConvergenceTable = table( ...
    SHARE_CONFIGS', ...
    convergenceEpisode, ...
    'VariableNames', ...
    {'SharingCoefficient','ConvergenceEpisode'});

fprintf('\n===== CONVERGENCE ANALYSIS =====\n');

disp(ConvergenceTable);

%% ================================================================
%  19. EXPERIMENT SUMMARY
% ================================================================

fprintf('\n=========================================\n');
fprintf('       SWARMIX EXPERIMENT SUMMARY\n');
fprintf('=========================================\n');

fprintf('Grid Size       : %d x %d\n',GRID,GRID);
fprintf('Number of Agents: %d\n',N_AGENTS);
fprintf('Independent Runs: %d\n',N_RUNS);
fprintf('Episodes per Run: %d\n',N_EPISODES);
fprintf('Reward Configs  : %d\n',N_CONFIGS);

fprintf('\nExperiment completed successfully.\n');

%% ================================================================
%  HELPER FUNCTIONS
% ================================================================

%% A. STATE INDEX

function s = stateIndex(position,GRID)

    s = (position(1)-1)*GRID + position(2);

end

%% B. EPSILON-GREEDY ACTION SELECTION

function action = selectAction(qValues,epsilon)

    if rand < epsilon

        action = randi(length(qValues));

    else

        bestValue = max(qValues);

        candidates = find(abs(qValues-bestValue)<1e-10);

        action = candidates(randi(length(candidates)));

    end

end

%% C. SIMULTANEOUS MOVEMENT AND COLLISION RESOLUTION

function [nextPos,rewards,nCollisions,nObstacles] = ...
    resolveJointMoves(oldPos,actions,reached, ...
    GRID,obstacleGrid,dR,dC,R_STEP, ...
    R_COLLIDE,R_OBSTACLE)

    N = size(oldPos,1);

    candidate = oldPos;

    rewards = zeros(1,N);

    collisionFlags = false(1,N);

    nObstacles = 0;

    % Generate all candidate movements first.
    for a = 1:N

        if reached(a) || actions(a)==0
            continue;
        end

        rewards(a) = R_STEP;

        nr = oldPos(a,1) + dR(actions(a));
        nc = oldPos(a,2) + dC(actions(a));

        nr = max(1,min(GRID,nr));
        nc = max(1,min(GRID,nc));

        if obstacleGrid(nr,nc)

            rewards(a) = rewards(a)+R_OBSTACLE;

            nObstacles = nObstacles+1;

        else

            candidate(a,:) = [nr nc];

        end

    end

    % Resolve simultaneous destination conflicts and swaps.
    % Repeat to account for conflicts caused by reverting agents.

    for iteration = 1:N

        newConflict = false(1,N);

        for a = 1:N

            for b = a+1:N

                sameDestination = ...
                    isequal(candidate(a,:),candidate(b,:));

                positionSwap = ...
                    isequal(candidate(a,:),oldPos(b,:)) && ...
                    isequal(candidate(b,:),oldPos(a,:)) && ...
                    ~isequal(oldPos(a,:),oldPos(b,:));

                if sameDestination || positionSwap

                    newConflict(a) = true;
                    newConflict(b) = true;

                end

            end

        end

        newConflict = newConflict & ~collisionFlags;

        if ~any(newConflict)
            break;
        end

        collisionFlags = collisionFlags | newConflict;

        % Conflicting agents remain in their previous positions.
        candidate(collisionFlags,:) = oldPos(collisionFlags,:);

    end

    % Apply one penalty per agent involved in a collision.
    rewards(collisionFlags) = ...
        rewards(collisionFlags)+R_COLLIDE;

    % Count conflicting agent pairs for reporting.
    nCollisions = 0;

    for a = 1:N

        for b = a+1:N

            if collisionFlags(a) && collisionFlags(b)

                % Count only actual conflicts in final positions.
                sameDestination = ...
                    isequal(oldPos(a,:),oldPos(b,:));

                positionSwap = ...
                    isequal(candidate(a,:),oldPos(b,:)) && ...
                    isequal(candidate(b,:),oldPos(a,:));

                % Collision events are counted through the
                % number of agents involved, avoiding double
                % counting of repeated resolution iterations.
            end

        end

    end

    % Number of agents involved is a robust collision metric.
    % It is intentionally labeled as collision participants.
    nCollisions = sum(collisionFlags);

    nextPos = candidate;

end

%% D. GREEDY TEAM TRAJECTORY GENERATION

function paths = generateTeamPaths( ...
    Q,START,GOAL,obstacleGrid,GRID,dR,dC,MAX_STEPS)

    N = size(START,1);

    pos = START;

    reached = false(1,N);

    paths = cell(N,1);

    for a = 1:N

        paths{a} = START(a,:);

    end

    for step = 1:MAX_STEPS

        actions = zeros(1,N);

        for a = 1:N

            if reached(a)
                continue;
            end

            s = (pos(a,1)-1)*GRID+pos(a,2);

            qValues = Q(s,:,a);

            best = find(abs(qValues-max(qValues))<1e-10);

            actions(a) = best(1);

        end

        [nextPos,~,~,~] = resolveJointMoves( ...
            pos,actions,reached,GRID, ...
            obstacleGrid,dR,dC,-0.1,-1,-2);

        pos = nextPos;

        for a = 1:N

            if ~reached(a)

                paths{a}(end+1,:) = pos(a,:);

                if isequal(pos(a,:),GOAL(a,:))

                    reached(a) = true;

                end

            end

        end

        if all(reached)
            break;
        end

    end

end
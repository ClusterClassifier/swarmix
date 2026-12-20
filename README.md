# Swarmix

### Cooperative Multi-Agent Reinforcement Learning for Autonomous Navigation

`MATLAB` | `Multi-Agent Reinforcement Learning` | `Independent Q-Learning` | `Cooperative Robotics` | `Collision-Aware Navigation`

Swarmix is a MATLAB-based Multi-Agent Reinforcement Learning (MARL) framework that investigates cooperative decision-making and decentralized navigation in a shared grid-world environment.

The framework implements Independent Q-Learning (IQL) with configurable reward sharing to evaluate how cooperative incentives influence individual agent performance, team coordination, collision frequency, and navigation efficiency. Three autonomous agents independently learn navigation policies to reach individually assigned destinations while interacting within a shared environment containing static obstacles.

## Key Results

Evaluated across five reward-sharing configurations with 20 independent runs and 600 training episodes per run (60,000 total episodes).

| Metric                        | Best Observed Configuration | Result       |
|:----------------------------- |:---------------------------:|:------------:|
| Team success rate             | `0.00` / `0.20`             | 100.00%      |
| Highest average team reward   | `0.60`                      | 45.029       |
| Lowest average episode length | `0.00`                      | 16.707 steps |
| Earliest convergence          | `0.00`                      | Episode 157  |
| Lowest average collisions     | `0.00`                      | 0.230        |

**Key finding:** Low reward sharing (`0.20`) increased average team reward by approximately 19.8% over the no-sharing baseline (`28.516` to `34.157`) while retaining 100.00% team success. Excessive reward sharing (`0.80`) reduced team success to 44.10%.

## Tools & Skills Used

- **Tools & Environment:** MATLAB (base numerical computation, matrix operations, and plotting; no dedicated RL toolbox required), Git/GitHub, CSV/MAT data export, and Markdown experiment reporting.
- **Reinforcement Learning & AI:** Multi-Agent Reinforcement Learning (MARL), Independent Q-Learning (IQL), cooperative reward shaping, epsilon-greedy exploration-exploitation.
- **Robotics & Systems:** Decentralized autonomous navigation, simultaneous multi-agent movement, collision-aware conflict resolution, static obstacle avoidance.
- **Evaluation & Visualization:** Multi-run statistical benchmarking, convergence analysis, Q-value heatmaps, and multi-agent trajectory plotting.

## 1. Project Overview

Coordinating multiple autonomous agents in a shared environment involves decentralized decision-making, collision avoidance, individual task completion, and cooperative reward allocation. Swarmix investigates these challenges using Multi-Agent Reinforcement Learning.

Each agent maintains an independent Q-table and learns a navigation policy through interaction with the environment. A configurable reward-sharing mechanism distributes a fraction of an agent's goal reward among its teammates, introducing cooperative incentives into otherwise independent learning processes.

### Project Objectives

- Implement decentralized reinforcement learning using Independent Q-Learning.
- Develop a reward-sharing mechanism for cooperative multi-agent learning.
- Implement simultaneous agent movement and collision resolution.
- Evaluate individual and team-level goal completion.
- Investigate the relationship between reward-sharing strength and navigation efficiency.
- Analyze convergence behavior under different cooperative reward configurations.

### Key Features

- Three independently learning agents with individual goal assignments.
- Separate Q-tables per agent with epsilon-greedy exploration.
- Configurable reward-sharing coefficient across five regimes.
- Collision-aware simultaneous movement resolution and static obstacle avoidance.
- Multi-run experimental benchmarking with quantitative evaluation.
- Automated Q-value heatmaps and navigation trajectory visualizations.

## 2. System Architecture

Swarmix uses a decentralized learning architecture within a shared environment. Each agent independently selects actions from its own Q-table, while the environment manages simultaneous movement, obstacle interactions, collision resolution, goal detection, and reward distribution.

```text
              SHARED GRID ENVIRONMENT
                         |
          +--------------+--------------+
          |              |              |
       AGENT 1         AGENT 2        AGENT 3
          |              |              |
       Q-TABLE         Q-TABLE        Q-TABLE
          |              |              |
      Action Selection (Epsilon-Greedy)
          |              |              |
          +--------------+--------------+
                         |
                Simultaneous Movement
                         |
                Collision Resolution
                         |
                   Goal Detection
                         |
                 Reward Distribution
                         |
                Independent Q-Updates
                         |
                Performance Evaluation
```


## 3. Environment Configuration

The simulation uses a two-dimensional $10 \times 10$ grid-world environment. For detailed specifications, see the [Environment Design](docs/environment_design.md).

### Environment Parameters

| Parameter                     | Value          |
|:----------------------------- |:-------------- |
| Grid dimensions               | $10 \times 10$ |
| Number of agents              | 3              |
| Number of goals               | 3              |
| Number of obstacles           | 10 (static)    |
| Training episodes per run     | 600            |
| Maximum steps per episode     | 100            |
| Independent experimental runs | 20             |
| Reward-sharing configurations | 5              |
| Total training episodes       | 60,000         |

### Agent Configuration

Each agent is assigned an exclusive starting position and destination:

| Agent   | Starting Position | Goal Position |
|:------- |:-----------------:|:-------------:|
| Agent 1 | `(1, 1)`          | `(1, 10)`     |
| Agent 2 | `(1, 5)`          | `(10, 1)`     |
| Agent 3 | `(5, 1)`          | `(10, 10)`    |

### Action Space

Each agent selects one of four discrete actions per step and cannot move beyond grid boundaries or enter obstacle cells:

| Action | Movement |
|:------:|:-------- |
| `1`    | Up       |
| `2`    | Down     |
| `3`    | Left     |
| `4`    | Right    |

## 4. Reinforcement Learning Methodology

The framework implements Independent Q-Learning (IQL). For full algorithmic details, see the [Methodology](docs/methodology.md).

Each agent $i$ maintains an individual action-value function $Q_i(s, a)$, where $s$ is the agent's local grid position and $a$ is its selected action. The Q-table is updated using the Bellman equation:

$$Q_i(s, a) \leftarrow Q_i(s, a) + \alpha \left[ r_i + \gamma \max_{a'} Q_i(s', a') - Q_i(s, a) \right]$$

For terminal goal-reaching transitions, future-state bootstrapping is disabled.

### Learning Parameters

| Parameter                           | Value   |
|:----------------------------------- |:-------:|
| Learning rate ($\alpha$)            | `0.10`  |
| Discount factor ($\gamma$)          | `0.95`  |
| Initial epsilon ($\epsilon_0$)      | `1.00`  |
| Minimum epsilon ($\epsilon_{\min}$) | `0.01`  |
| Epsilon decay                       | `0.995` |
| Goal reward                         | `+10`   |
| Cooperative bonus                   | `+3`    |
| Step penalty                        | `-0.10` |
| Collision penalty                   | `-1.0`  |
| Obstacle penalty                    | `-2.0`  |

![Exploration Decay](results/figures/08_exploration_decay.png)

## 5. Cooperative Reward-Sharing Mechanism

When an agent reaches its assigned goal, a configurable fraction of its goal reward is distributed among its active teammates:

$$R_{\text{shared}} = \beta R_{\text{goal}}$$

where $\beta$ is the reward-sharing coefficient and $R_{\text{goal}}$ is the individual goal reward.

| Configuration         | Sharing Coefficient ($\beta$) |
|:--------------------- |:-----------------------------:|
| Baseline (no sharing) | `0.00`                        |
| Low sharing           | `0.20`                        |
| Moderate sharing      | `0.40`                        |
| High sharing          | `0.60`                        |
| Very high sharing     | `0.80`                        |

## 6. Collision Detection and Resolution

The environment evaluates agent movements simultaneously by computing candidate positions before committing transitions. The resolution mechanism handles:

- Multiple agents attempting to occupy the same destination cell.
- Pairs of agents attempting to swap positions.
- Static obstacle interactions.
- Grid boundary violations.

Agents involved in a collision are reverted to their previous positions and receive a collision penalty (`-1.0`).

![Collision Analysis](results/figures/04_collision_analysis.png)
![Obstacle Analysis](results/figures/05_obstacle_analysis.png)

## 7. Experimental Design

All five reward-sharing configurations are evaluated under identical environment structures and learning hyperparameters.

### Experiment Matrix

| Parameter                          | Value          |
|:---------------------------------- |:--------------:|
| Reward-sharing configurations      | 5              |
| Independent runs per configuration | 20             |
| Episodes per run                   | 600            |
| Total episodes per configuration   | 12,000         |
| Total training episodes            | 60,000         |
| Grid size                          | $10 \times 10$ |
| Number of agents                   | 3              |

### Evaluation Metrics

1. **Team Success Rate:** Percentage of episodes in which all three agents reach their assigned goals.
2. **Individual Agent Success Rate:** Percentage of episodes in which each individual agent reaches its goal.
3. **Average Team Reward:** Mean accumulated team reward per episode.
4. **Average Steps:** Mean number of environment steps per episode.
5. **Average Collisions:** Mean recorded collision events per episode.
6. **Average Obstacle Hits:** Mean recorded obstacle interactions per episode.
7. **Convergence Episode:** First episode meeting the experiment's convergence criterion (`NaN` if not achieved).

## 8. Experimental Results

### 8.1 Overall Performance Comparison

| Sharing ($\beta$) | Team Success (%) | Team Reward | Avg. Steps | Avg. Collisions | Avg. Obstacle Hits |
|:-----------------:|:----------------:|:-----------:|:----------:|:---------------:|:------------------:|
| `0.00`            | 100.00           | 28.516      | 16.707     | 0.230           | 0.1825             |
| `0.20`            | 100.00           | 34.157      | 17.898     | 0.292           | 0.1995             |
| `0.40`            | 99.75            | 40.215      | 18.116     | 0.263           | 0.1860             |
| `0.60`            | 98.30            | 45.029      | 20.931     | 0.688           | 0.2185             |
| `0.80`            | 44.10            | 35.254      | 64.430     | 0.350           | 0.3545             |

![Reward Sharing Analysis](results/figures/03_reward_sharing_analysis.png)

![Episode Efficiency](results/figures/06_episode_efficiency.png)

### 8.2 Individual Agent Success Rates

| Sharing ($\beta$) | Agent 1 (%) | Agent 2 (%) | Agent 3 (%) |
|:-----------------:|:-----------:|:-----------:|:-----------:|
| `0.00`            | 100.00      | 100.00      | 100.00      |
| `0.20`            | 100.00      | 100.00      | 100.00      |
| `0.40`            | 99.95       | 99.95       | 99.85       |
| `0.60`            | 99.95       | 98.80       | 99.50       |
| `0.80`            | 99.95       | 44.15       | 99.85       |

At $\beta = 0.80$, task completion becomes strongly imbalanced: Agent 2 drops to 44.15% success while Agent 1 (99.95%) and Agent 3 (99.85%) remain near 100%.

![Individual Agent Performance](results/figures/07_individual_agent_performance.png)

### 8.3 Convergence Analysis

| Sharing Coefficient ($\beta$) | Convergence Episode  |
|:-----------------------------:|:--------------------:|
| `0.00`                        | 157                  |
| `0.20`                        | 188                  |
| `0.40`                        | 261                  |
| `0.60`                        | 461                  |
| `0.80`                        | Not achieved (`NaN`) |

The no-sharing baseline converges earliest (Episode 157). Increasing reward sharing progressively delays convergence, and the `0.80` configuration fails to satisfy the convergence criterion within 600 episodes.

![Team Learning Curves](results/figures/01_team_learning_curves.png)

![Team Coordination](results/figures/02_team_coordination.png)

## 9. Key Experimental Findings

1. **Low Reward Sharing Improves Team Reward Without Sacrificing Reliability:** At $\beta = 0.20$, average team reward increases from `28.516` to `34.157` (+19.8% over baseline) while maintaining 100.00% team success.
2. **Excessive Reward Sharing Destabilizes Coordination:** At $\beta = 0.80$, team success falls to 44.10%, Agent 2 success drops to 44.15%, average episode length rises to 64.430 steps, and average obstacle hits increase to 0.3545.
3. **Highest Reward Does Not Guarantee Best Navigation:** Although $\beta = 0.60$ achieves the highest average team reward (`45.029`), it yields lower team success (98.30%), longer episodes (20.931 steps), higher collision frequency (0.688), and slower convergence (Episode 461) than the baseline.
4. **Independent Learning Can Produce Agent Imbalance:** The sharp degradation of Agent 2 at $\beta = 0.80$ highlights why individual agent metrics must be evaluated alongside team-level aggregates.

## 10. Learned Policy & Navigation Visualizations

In addition to the training and evaluation plots embedded above, the framework visualizes each agent's learned spatial value function and resulting grid-world navigation trajectories.

![Agent Q-value Heatmaps](results/figures/09_agent_q_value_heatmaps.png)

![Multi-Robot Navigation](results/figures/10_multi_robot_navigation.png)

### Complete Figure Index

| Figure | File                                                  | Description                                            |
|:------:|:----------------------------------------------------- |:------------------------------------------------------ |
| 1      | `results/figures/01_team_learning_curves.png`         | Accumulated team reward curves across configurations   |
| 2      | `results/figures/02_team_coordination.png`            | Full-team goal completion rate over training           |
| 3      | `results/figures/03_reward_sharing_analysis.png`      | Team success rate and reward comparison across $\beta$ |
| 4      | `results/figures/04_collision_analysis.png`           | Average inter-agent collisions per episode             |
| 5      | `results/figures/05_obstacle_analysis.png`            | Average static obstacle interactions per episode       |
| 6      | `results/figures/06_episode_efficiency.png`           | Average episode length (steps) per configuration       |
| 7      | `results/figures/07_individual_agent_performance.png` | Individual success rates for Agents 1, 2, and 3        |
| 8      | `results/figures/08_exploration_decay.png`            | Epsilon-greedy exploration decay schedule              |
| 9      | `results/figures/09_agent_q_value_heatmaps.png`       | Learned Q-value heatmaps across the grid               |
| 10     | `results/figures/10_multi_robot_navigation.png`       | Multi-agent learned navigation trajectories            |

## 11. Installation and Execution

### Requirements

- MATLAB (base installation supporting matrix operations, numerical computation, and plotting). No dedicated reinforcement learning toolbox is required.

### Clone the Repository

```bash
git clone https://github.com/ClusterClassifier/swarmix.git
cd swarmix
```

### Execute the Simulation

Open MATLAB and run:

```matlab
run('src/swarmix_code.m')
```

The script runs all five reward-sharing configurations across 20 independent runs, saves result tables (`results/tables/`), `.mat` data (`results/data/`), and figures (`results/figures/`), and prints the summary and convergence tables.

## 12. Repository Structure

```text
swarmix/
│
├── README.md
├── LICENSE
├── .gitignore
│
├── src/
│   └── swarmix_code.m
│
├── results/
│   ├── data/
│   ├── figures/
│   │   ├── 01_team_learning_curves.png
│   │   ├── 02_team_coordination.png
│   │   ├── 03_reward_sharing_analysis.png
│   │   ├── 04_collision_analysis.png
│   │   ├── 05_obstacle_analysis.png
│   │   ├── 06_episode_efficiency.png
│   │   ├── 07_individual_agent_performance.png
│   │   ├── 08_exploration_decay.png
│   │   ├── 09_agent_q_value_heatmaps.png
│   │   └── 10_multi_robot_navigation.png
│   └── experiment_summary.md
│
└── docs/
    ├── methodology.md
    ├── environment_design.md
    ├── limitations.md
    └── future_hardware_integration.md
```

## 13. Limitations

Swarmix is a discrete grid-world simulation rather than a physical multi-robot deployment. Key constraints include local-only state representation, non-stationarity inherent to independent learners, static obstacles, deterministic movement, and idealized collision handling without sensor noise or communication latency. See [limitations](docs/limitations.md) for details.

## 14. Future Work

Planned extensions cover ROS 2 and Gazebo multi-robot simulation, ESP32/MQTT IoT communication modeling, and advanced MARL algorithms such as Centralized Training with Decentralized Execution (CTDE) and Multi-Agent Actor-Critic methods. See [Future Integration](docs/future_hardware_integration.md) for the roadmap.

## 15. Potential Applications

The concepts explored in Swarmix apply to autonomous warehouse navigation, multi-robot material handling, cooperative mobile robotics, smart manufacturing, distributed autonomous systems, and IoT-enabled industrial automation. These represent conceptual application domains rather than validated hardware deployments.

## Author

**Manu Sharma**


## License

This project is licensed under the MIT License.

# Methodology

Swarmix uses decentralized **Independent Q-Learning (IQL)** with configurable cooperative reward sharing to study multi-agent navigation in a shared grid world.

## 1. Independent Q-Learning (IQL)

Each agent $i \in \{1, 2, 3\}$ maintains an independent action-value table $Q_i(s, a)$, where:

- $s$ is the agent's local $(x, y)$ position on the $10 \times 10$ grid.
- $a \in \{1, 2, 3, 4\}$ is the discrete movement action (Up, Down, Left, Right).

After each transition $(s, a, r_i, s')$, agent $i$ updates its Q-table via the Bellman equation:

$$Q_i(s, a) \leftarrow Q_i(s, a) + \alpha \left[ r_i + \gamma \max_{a'} Q_i(s', a') - Q_i(s, a) \right]$$

For terminal goal-reaching transitions, future-state bootstrapping ($\gamma \max_{a'} Q_i(s', a')$) is disabled.

## 2. Exploration Policy

Agents select actions using an $\epsilon$-greedy policy that decays exponentially per episode:

| Parameter                           | Value   |
|:----------------------------------- |:-------:|
| Learning rate ($\alpha$)            | `0.10`  |
| Discount factor ($\gamma$)          | `0.95`  |
| Initial epsilon ($\epsilon_0$)      | `1.00`  |
| Minimum epsilon ($\epsilon_{\min}$) | `0.01`  |
| Epsilon decay factor                | `0.995` |

## 3. Cooperative Reward Sharing

When an agent reaches its assigned goal, a fraction $\beta$ of its goal reward $R_{\text{goal}}$ is allocated to a shared pool distributed among active teammates:

$$R_{\text{shared}} = \beta R_{\text{goal}}$$

Five sharing regimes are evaluated: $\beta \in \{0.00, 0.20, 0.40, 0.60, 0.80\}$.

## 4. Experimental Protocol & Metrics

Each configuration runs for **20 independent runs × 600 episodes** (12,000 episodes per configuration; 60,000 total) under identical grid geometry and hyperparameters. Performance is measured by:

- **Team & Individual Success Rates (%):** Episodes where all agents (or each specific agent) reach their goals.
- **Average Team Reward & Episode Length:** Mean accumulated team reward and steps per episode.
- **Safety Counters:** Mean inter-agent collisions and obstacle hits per episode.
- **Convergence Episode:** First episode satisfying the convergence criterion (`NaN` if unmet within 600 episodes).

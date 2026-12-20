# Limitations

Swarmix is a discrete grid-world simulation designed to study reward-sharing trade-offs in Independent Q-Learning. Its results reflect simulated multi-agent learning behavior rather than validated physical robot performance.

## 1. Learning & Observability Constraints

- **Local-only state space:** Each agent observes only its own grid coordinates rather than the full joint state of all agents, limiting explicit coordination.
- **Non-stationarity:** Because all three agents update independent Q-tables concurrently, the effective environment dynamics shift during training.
- **Credit-assignment imbalance:** Under very high reward sharing ($\beta = 0.80$), independent learners can exhibit severe performance disparity (Agent 2 drops to 44.15% success while Agents 1 and 3 remain above 99.8%).

## 2. Environment Simplifications

- **Static obstacles:** All 10 obstacles remain fixed throughout training and evaluation; dynamic obstacles are not modeled.
- **Deterministic transitions:** Executed actions always produce exact grid movements unless blocked by boundaries, obstacles, or collisions.
- **Discrete kinematics:** The grid-world abstraction omits continuous motion dynamics, velocity limits, and turning constraints.

## 3. Physical Deployment Gaps

- **No sensor or localization noise:** Agents receive exact position readings without drift, occlusion, or measurement error.
- **No communication impairments:** Reward sharing and coordination assume zero latency, no packet loss, and no bandwidth limits.
- **Idealized collision handling:** Collisions are resolved by reverting agents to prior grid cells rather than through physical safety controllers or kinematic avoidance.

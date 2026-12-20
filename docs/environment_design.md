# Environment Design

Swarmix models multi-agent cooperative navigation in a discrete, deterministic $10 \times 10$ grid world.

## 1. Grid & Episode Parameters

| Parameter | Value |
| :--- | :--- |
| Grid dimensions | $10 \times 10$ |
| Agents | 3 |
| Exclusive goals | 3 |
| Static obstacles | 10 |
| Max steps per episode | 100 |

## 2. Agent Start and Goal Assignments

Each agent is assigned a fixed starting cell and an exclusive destination:

| Agent | Start Cell | Goal Cell |
| :--- | :---: | :---: |
| Agent 1 | `(1, 1)` | `(1, 10)` |
| Agent 2 | `(1, 5)` | `(10, 1)` |
| Agent 3 | `(5, 1)` | `(10, 10)` |

## 3. Action Space

At each step, every active agent selects one of four discrete actions:

| Action ID | Direction |
| :---: | :--- |
| `1` | Up |
| `2` | Down |
| `3` | Left |
| `4` | Right |

Moves that exit the grid boundaries or enter any of the 10 fixed obstacle cells are blocked.

## 4. Simultaneous Movement & Collision Resolution

All agent transitions are evaluated simultaneously by computing candidate next positions before committing state updates:

- **Same-cell conflict:** Multiple agents targeting the same cell are reverted to their previous positions and penalized.
- **Swap conflict:** Two agents attempting to exchange positions are reverted and penalized.
- **Obstacle & boundary checks:** Agents attempting to enter an obstacle cell or leave the grid remain in place and incur the corresponding penalty.

## 5. Reward Structure

| Event | Reward / Penalty |
| :--- | :---: |
| Reaching assigned goal | `+10.0` |
| Cooperative bonus | `+3.0` |
| Step cost | `-0.10` |
| Inter-agent collision | `-1.0` |
| Obstacle interaction | `-2.0` |

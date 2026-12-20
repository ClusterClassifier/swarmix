# Key Findings

- Low reward sharing ($\beta = 0.20$) boosts average team reward by 19.8% over the no-sharing baseline (`28.516` to `34.157`) while adding only `1.19` steps per episode (`16.707` to `17.898`).

- High reward sharing ($\beta = 0.60$) reaches the peak average team reward (`45.029`), but comes with the highest collision rate (`0.688` vs. `0.230` at baseline) and longer paths (`20.931` steps).

- Stronger reward sharing monotonically delays convergence, progressing from Episode `157` ($\beta = 0.00$) to `188` ($\beta = 0.20$), `261` ($\beta = 0.40$), and `461` ($\beta = 0.60$), before failing to converge within 600 episodes at $\beta = 0.80$.

- Excessive reward sharing ($\beta = 0.80$) destabilizes navigation, collapsing team success to `44.10%`, inflating average episode length to `64.430` steps, and driving obstacle hits up to `0.3545`.

- Over-sharing under Independent Q-Learning creates severe agent asymmetry at $\beta = 0.80$, dropping Agent 2 to `44.15%` goal completion while Agent 1 (`99.95%`) and Agent 3 (`99.85%`) remain nearly unaffected.

> The 100% team success rate observed at $\beta = 0.00$ and $\beta = 0.20$ reflects the controlled simulation setup, a deterministic $10 \times 10$ grid with fixed start/goal positions, static obstacles, idealized collision rollback, and zero sensor noise or communication latency, and does not guarantee 100% reliability in dynamic, stochastic, or real-world robotic deployments.

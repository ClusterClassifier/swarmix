# Future Hardware Integration

Extending Swarmix from a discrete MATLAB grid-world simulation to physical multi-robot systems requires upgrades across simulation, embedded communication, and learning algorithms.

## 1. Robotics & Physics Simulation

- **ROS 2 middleware:** Transition agent policies into modular ROS 2 nodes for decentralized execution and standardized topic-based messaging.
- **Gazebo multi-robot simulation:** Validate navigation policies in continuous 3D physics before physical deployment.
- **Differential-drive modeling:** Replace discrete four-direction grid steps with continuous wheel-velocity kinematics and collision-avoidance controllers.
- **Physical robot experiments:** Benchmark trained policies on mobile robot platforms under real sensor noise and localization uncertainty.

## 2. Embedded & IoT Communication Layer

- **ESP32 controllers:** Deploy lightweight inference and telemetry loops on ESP32-based embedded robot controllers.
- **MQTT messaging:** Implement inter-agent reward sharing and state synchronization over an MQTT broker.
- **Network impairment testing:** Measure policy robustness under realistic Wi-Fi latency, packet loss, and intermittent link failures.

## 3. Algorithmic Extensions

- **Centralized Training with Decentralized Execution (CTDE):** Mitigate non-stationarity while preserving decentralized onboard execution.
- **Function approximation:** Scale beyond tabular Q-learning using Independent Deep Q-Networks (IDQN) or Multi-Agent Actor-Critic methods for continuous state-action spaces.
- **Communication-aware & dynamic policies:** Learn explicit communication protocols and support dynamic goal/task allocation in changing environments.

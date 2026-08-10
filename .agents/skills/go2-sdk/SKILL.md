---
name: go2-sdk
description: Use when working with the Unitree Go2 SDK, network bindings, sensors (LiDAR/IMU), or DDS topics.
---

# Unitree Go2 SDK Concept & Documentation Index

This skill provides a Knowledge Graph and Concept Map indexing the original developer documentation in `Go2_Documentation/`. Future agents must use this map to target files exactly rather than loading the entire documentation directory.

> [!TIP]
> If any local documentation details are vague, ambiguous, or conflict with each other, future agents should reference the official [Unitree Developer Portal](https://support.unitree.com/home/en/developer/about_Go2) for the most up-to-date and accurate descriptions.

---

## 1. Documentation Dependency Graph

```
[System Overview] (Hardware & Base Setup)
       │
       ▼
[Application Development] (Compiling, Network Settings, Orin NX)
       │
       ▼
[SDK Concepts] (DDS Architecture, LiDAR Distortion, Gait Profiles)
       │
       ▼
[Software Interface Services] (DDS IDLs, Motion Switcher, SLAM APIs)
       │
       ▼
[Case Reference] (C++ Code Examples, Telemetry, Safety Loop Framework)
```

---

## 2. LLM-Friendly Concept Index

### 📂 System Overview (Basic Setup)

* **`Go2_Documentation/System_Overview/01_about_go2.md`**
  * *Concepts:* AIR/PRO/MAX/EDU model comparison, motor torque, joint ranges, battery voltage parameters.
* **`Go2_Documentation/System_Overview/02_debugging_and_wiring.md`**
  * *Concepts:* Pilot LED blink codes, expansion dock power wiring, NoMachine setup, SSH interface access.
* **`Go2_Documentation/System_Overview/03_faq.md`**
  * *Concepts:* Clock synchronization issues (1970 system clock resets), WiFi connection troubleshooting.

### 📂 Application Development (Environment)

* **`Go2_Documentation/Application_Development/01_sdk_installation.md`**
  * *Concepts:* Build dependencies (`libusb-dev`), network card interface binding (`enp3s0`), static IP assignment (`192.168.123.222`).
* **`Go2_Documentation/Application_Development/02_custom_apps.md`**
  * *Concepts:* Custom C++ app compilation directives, standard CMake configurations, DDS configuration file paths.
* **`Go2_Documentation/Application_Development/03_dock_and_jetson.md`**
  * *Concepts:* Jetson Orin NX/Orin Nano hardware specs, recovery procedures, USB 3.0 Type-A device tree upgrades.
* **`Go2_Documentation/Application_Development/04_payload_integration.md`**
  * *Concepts:* Expansion dock pin definitions, auxiliary camera/sensor structural mounts, power load limits.
* **`Go2_Documentation/Application_Development/05_app_and_rc.md`**
  * *Concepts:* Mobile App connection binding, remote control button combinations.

### 📂 SDK Concepts (Core Middleware)

* **`Go2_Documentation/SDK_Concepts/01_system_architecture.md`**
  * *Concepts:* DDS middleware layer, high-level control vs. low-level control channels.
* **`Go2_Documentation/SDK_Concepts/02_network_topology.md`**
  * *Concepts:* Robot internal subnets (`192.168.123.X` and `192.168.8.X`), wireless bridge connections, 4G cloud fallbacks.
* **`Go2_Documentation/SDK_Concepts/03_lidar_and_vision.md`**
  * *Concepts:* Unitree L1 4D LiDAR specs, motion distortion correction, 2.5D height mapping, 3D voxel grids.
* **`Go2_Documentation/SDK_Concepts/04_locomotion_states.md`**
  * *Concepts:* Locomotion state machine transitions, coordinate reference frames (X-forward, Y-left, Z-up).
* **`Go2_Documentation/SDK_Concepts/05_uwb_and_diagnostics.md`**
  * *Concepts:* UWB tag positioning vectors, robot diagnostics error code tables.

### 📂 Software Interface Services (APIs)

* **`Go2_Documentation/Software_Interface_Services/01_low_level_interface.md`**
  * *Concepts:* `LowState` and `LowCmd` IDL schemas, direct joint motor torque commands.
* **`Go2_Documentation/Software_Interface_Services/02_motion_control_modes.md`**
  * *Concepts:* **Motion Switcher Lease Lock**, releasing sport mode control (`SetSilent(true)`).
* **`Go2_Documentation/Software_Interface_Services/03_slam_and_navigation.md`**
  * *Concepts:* RPC API JSON commands (Start Mapping `1801`, Save PCD `1802`, Target Pose Nav `1102`).
* **`Go2_Documentation/Software_Interface_Services/04_perception_and_odom.md`**
  * *Concepts:* Odometry topics, obstacle proximity detection arrays, avoidance parameters.
* **`Go2_Documentation/Software_Interface_Services/05_developer_bridges.md`**
  * *Concepts:* ROS 2 node setup guides, Python binding interfaces, CycloneDDS XML configuration paths.
* **`Go2_Documentation/Software_Interface_Services/06_manipulator_and_payloads.md`**
  * *Concepts:* D1 robotic arm kinematics, payload trigger signals.

### 📂 Case Reference (Code Examples)

* **`Go2_Documentation/Case_reference/01_dds_communication.md`**
  * *Concepts:* DDS publisher/subscriber C++ classes.
* **`Go2_Documentation/Case_reference/02_low_level_control.md`**
  * *Concepts:* Low-level joint-space sinusoidal swing code, motor diagnostics loops.
* **`Go2_Documentation/Case_reference/03_high_level_locomotion.md`**
  * *Concepts:* `SportClient` stance control, Euler orientation offsets, circle trajectory tracking.
* **`Go2_Documentation/Case_reference/04_debugging_framework.md`**
  * *Concepts:* **Safety Checks**, multithreaded debugging, projected gravity vector fallbacks (`DAMPING` state).
* **`Go2_Documentation/Case_reference/05_auxiliary_services.md`**
  * *Concepts:* Face light LED controller overrides, Isaac Gym reinforcement learning gaits.

---

## 3. High-Priority Hardware & SDK Parameters

### Coordinate Transformations ($T_{Dog2Lidar}$)

#### Livox Mid-360 LiDAR (L1 option)

Mounted at translation `(0.1870, 0.0, 0.0803)` meters and tilted `13.0°` pitch:
$$
\begin{bmatrix}
0.9743701 & 0.0 & 0.2249511 & 0.1870 \\
0.0 & 1.0 & 0.0 & 0.0 \\
-0.2249511 & 0.0 & 0.9743701 & 0.0803 \\
0.0 & 0.0 & 0.0 & 1.0
\end{bmatrix}
$$

#### Hesai XT16 LiDAR (L2 option)

Mounted at translation `(0.1710, 0.0, 0.0908)` meters with zero rotation:
$$
\begin{bmatrix}
1.0 & 0.0 & 0.0 & 0.1710 \\
0.0 & 1.0 & 0.0 & 0.0 \\
0.0 & 0.0 & 1.0 & 0.0908 \\
0.0 & 0.0 & 0.0 & 1.0
\end{bmatrix}
$$

### DDS Telemetry Topics (Read-Only)

* **`/utlidar/cloud`** or **`rt/unitree/slam_mapping/points`**: LiDAR point cloud sweeps.
* **`/utlidar/imu`**: LiDAR-embedded 6-axis IMU states (250 Hz).
* **`rt/sportmodestate`**: High-level state telemetry (odometer position and Euler orientation).

---

## 4. Safety Gates & Control Warnings

* **The Motion Switcher Lease Lock:** In standard configuration, the default background motion service (`mcf` or `sport_mode`) holds a control lease. Writing custom joint-space programs without releasing the lease via the `MotionSwitcherClient` or calling `SetSilent(true)` causes joint shaking and hardware damage.
* **Low-Level Motor Command Restriction:** During the SLAM development phase, writing raw joint torque commands is strictly prohibited. All validation must be non-intrusive.

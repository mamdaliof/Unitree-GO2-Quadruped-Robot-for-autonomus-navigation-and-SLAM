# Codebase Memory Graph Architecture Summary

This document summarizes the codebase structure and module relationships retrieved from the `codebase-memory-mcp` knowledge graph.

---

## 📊 Graph Summary Statistics
* **Total Nodes:** 21,943
* **Total Edges:** 55,178
* **Languages in Workspace:**
  * **C:** 219 files
  * **C++:** 90 files
  * **Python:** 26 files
  * **YAML:** 13 files
  * **Bash:** 5 files

---

## 🎯 Key Entry Points (ROS 2 & SDK Executables)

### Base Autonomy Node Entry Points
* **Local Planner:** `3rdparty/autonomy_stack_go2/src/base_autonomy/local_planner/src/localPlanner.cpp` (Node: `localPlanner`)
* **Path Follower:** `3rdparty/autonomy_stack_go2/src/base_autonomy/local_planner/src/pathFollower.cpp` (Node: `pathFollower`)
* **Terrain Analysis:** `3rdparty/autonomy_stack_go2/src/base_autonomy/terrain_analysis/src/terrainAnalysis.cpp` (Node: `terrainAnalysis`)
* **Sensor Scan Generation:** `3rdparty/autonomy_stack_go2/src/base_autonomy/sensor_scan_generation/src/sensorScanGeneration.cpp` (Node: `sensorScanGeneration`)
* **Vehicle Simulator:** `3rdparty/autonomy_stack_go2/src/base_autonomy/vehicle_simulator/src/vehicleSimulator.cpp` (Node: `vehicleSimulator`)

### Route Planning & SLAM Nodes
* **FAR Planner:** `3rdparty/autonomy_stack_go2/src/route_planner/far_planner/src/far_planner.cpp` (Node: `far_planner`)
* **Laser Mapping (SLAM):** `3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar/src/laserMapping.cpp` (Node: `laserMapping`, based on Point-LIO)
* **IMU Calibration:** `3rdparty/autonomy_stack_go2/src/utilities/calibrate_imu/src/calibrate_imu.cpp` (Node: `calibrate_imu`)

---

## 🔄 Module Boundaries & Coupling

### 1. SDK-Autonomy Bridge
* **`unitree_sdk2` ──► `autonomy_stack_go2`**
  * Call Count: **445 interactions** (DDS subscriber topics feeding laser points and high-level posture states).
* **`autonomy_stack_go2` ──► `unitree_sdk2`**
  * Call Count: **334 interactions** (Locomotion commands, velocity commands, and motion switcher requests).

### 2. High-Frequency Library Call Hotspots
* Iterators and JSON parsers (`nlohmann::json`) in the local planner.
* DDS Instance handle operations (`dds::core::operator*` / `TInstanceHandleImpl`) in `unitree_sdk2`.

---

## 📁 Key Workspace Subdirectories
* **`3rdparty/autonomy_stack_go2/`**: Contains the core CMU mapping and navigation packages.
* **`3rdparty/unitree_sdk2/`**: Official SDK bindings and example files for communicating with the Unitree low-level and sport mode interfaces.
* **`Go2_Documentation/`**: Local restructurings of SDK wiring, networking, API IDLs, and locomotion references.

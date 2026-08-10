# Codebase Concept-to-Code Architecture & SLAM Modularity Graph

This document presents a comprehensive **Concept-to-Code Relationship Mapping** for the Unitree Go2 autonomy stack. It maps high-level robotic concepts down to specific ROS 2 packages, files, functions, and code blocks.

It includes a deep-dive analysis of the **SLAM** subsystem (`point_lio_unilidar`) and provides a **3-Tier Modularity Matrix** detailing what code must be **removed/replaced**, **partially modified**, or **kept unchanged** when swapping the SLAM algorithm (e.g., replacing Point-LIO with A-LOAM).

---

## 1. High-Level Concept Map of the Entire Codebase

```mermaid
graph TD
    %% Styling Definitions
    classDef hardwareStyle fill:#1e3a8a,stroke:#60a5fa,stroke-width:2px,color:#fff;
    classDef manualStyle fill:#854d0e,stroke:#facc15,stroke-width:2px,color:#fff;
    classDef slamStyle fill:#6b21a8,stroke:#c084fc,stroke-width:2px,color:#fff;
    classDef navStyle fill:#065f46,stroke:#34d399,stroke-width:2px,color:#fff;
    classDef simStyle fill:#374151,stroke:#9ca3af,stroke-width:2px,color:#fff;
    classDef uiStyle fill:#831843,stroke:#f472b6,stroke-width:2px,color:#fff;

    subgraph SYSTEM_CONCEPTS ["<b>Unitree Go2 System Concepts Overview</b>"]
        direction TB
        
        C_HW["<b>1. Hardware & Calibration</b><br/>UDP Sensors, IMU Calib, Extrinsics"]:::hardwareStyle
        C_MAN["<b>2. Manual Control & Teleop</b><br/>RViz Drive Panel, Joystick Override"]:::manualStyle
        C_SLAM["<b>3. State Estimation & SLAM</b><br/>Point-LIO, Pose & Map Estimation"]:::slamStyle
        C_NAV["<b>4. Autonomous Navigation</b><br/>Terrain Analysis, Local & Route Planner"]:::navStyle
        C_SIM["<b>5. Simulation & Testing</b><br/>Vehicle Simulator, Unity TCP Bridge"]:::simStyle
        C_UI["<b>6. UI & RViz Visualization</b><br/>Goalpoint, Waypoint & Markers"]:::uiStyle
    end

    %% High-level communication channels between concepts
    C_HW -->|"Raw Cloud & IMU Streams"| C_SLAM
    C_HW -->|"SDK Motion API"| C_MAN
    C_SLAM -->|"/aft_mapped_to_init (Odometry)"| C_NAV
    C_SLAM -->|"/cloud_registered (Point Cloud)"| C_NAV
    C_MAN -->|"/cmd_vel (Joystick Override)"| C_NAV
    C_NAV -->|"/cmd_vel (Autonomy Velocity)"| C_HW
    C_SIM -.->|"Emulates Hardware & Sensors"| C_SLAM
    C_UI -->|"Publish Goals / Waypoints"| C_NAV
    C_SLAM -->|"Visualization Topics"| C_UI
```

---

## 2. SLAM Concept-to-Code Mapping & Algorithm Swap Graph

This graph details the internal sub-concepts of the **State Estimation & SLAM** module ([point_lio_unilidar](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar)), breaking down the exact source files and functions.

Node colors indicate what happens when replacing **Point-LIO** with another SLAM algorithm (such as **A-LOAM**):
* 🔴 **Red (Algorithm-Specific):** REMOVE / REPLACE COMPLETELY.
* 🟡 **Yellow (Adapter / Wrapper):** PARTIALLY MODIFY.
* 🟢 **Green (Reusable Core):** KEEP UNCHANGED.

```mermaid
graph TD
    %% Styling Definitions
    classDef removeStyle fill:#991b1b,stroke:#f87171,stroke-width:2px,color:#fff;
    classDef modifyStyle fill:#854d0e,stroke:#facc15,stroke-width:2px,color:#fff;
    classDef keepStyle fill:#065f46,stroke:#34d399,stroke-width:2px,color:#fff;
    classDef conceptStyle fill:#1e3a8a,stroke:#60a5fa,stroke-width:2px,color:#fff;

    %% Visual Legend Subgraph
    subgraph MODULARITY_LEGEND ["<b>Algorithm Swap Modularity Legend (Point-LIO ➔ A-LOAM)</b>"]
        direction LR
        L_Remove["🔴 REMOVE / REPLACE COMPLETELY<br/>(Point-LIO Specific Math & Data Structures)"]:::removeStyle
        L_Modify["🟡 PARTIALLY MODIFY<br/>(ROS 2 Adapter, Feature Extraction, Config)"]:::modifyStyle
        L_Keep["🟢 KEEP UNCHANGED<br/>(Topic Names, Frame IDs, Buffering, Nav Interface)"]:::keepStyle
    end

    %% Main SLAM Sub-concepts Container
    subgraph SLAM_CONCEPT ["<b>State Estimation & SLAM Sub-Concepts (point_lio_unilidar)</b>"]
        direction TB

        %% Sub-Concept 1: Data Ingestion & Sync
        subgraph SUB1 ["1. Data Ingestion & Thread Buffering"]
            F_Buffer["lidar_buffer & imu_deque (C++ Deques)"]:::keepStyle
            F_CBK["standard_pcl_cbk() & imu_cbk()<br/><i>laserMapping.cpp</i>"]:::keepStyle
            F_Sync["sync_packages()<br/><i>laserMapping.cpp</i>"]:::keepStyle
        end

        %% Sub-Concept 2: Scan Preprocessing & Deskewing
        subgraph SUB2 ["2. Scan Preprocessing & Deskewing"]
            F_Preproc["Preprocess::process()<br/><i>preprocess.cpp</i>"]:::modifyStyle
            F_Handlers["hesai_handler() / unilidar_handler()<br/><i>preprocess.cpp</i>"]:::modifyStyle
            F_Deskew["Deskewing & Blind-spot Voxel Filter<br/><i>preprocess.cpp</i>"]:::modifyStyle
        end

        %% Sub-Concept 3: IMU Calibration & Propagation
        subgraph SUB3 ["3. IMU Processing & State Prediction"]
            F_IMUInit["ImuProcess::IMU_init()<br/><i>IMU_Processing.hpp</i>"]:::modifyStyle
            F_IMUProp["ImuProcess::Predict()<br/><i>IMU_Processing.hpp</i>"]:::removeStyle
            F_IKFoM["IKFoM Manifold State Prediction<br/><i>IKFoM library</i>"]:::removeStyle
        end

        %% Sub-Concept 4: Core State Estimation Engine
        subgraph SUB4 ["4. Core Estimation Engine & Spatial Search"]
            F_Estimator["Estimator.cpp & Estimator.h<br/><i>LIKF Iterated Filter</i>"]:::removeStyle
            F_IKDTree["ikd-Tree Engine<br/><i>ikd_Tree.h / ikd_Tree.cpp</i>"]:::removeStyle
            F_Math["so3_math.h & pointBodyToWorld()<br/><i>laserMapping.cpp</i>"]:::removeStyle
        end

        %% Sub-Concept 5: Global Map Maintenance
        subgraph SUB5 ["5. Global Map Maintenance"]
            F_MapInc["map_incremental()<br/><i>laserMapping.cpp</i>"]:::removeStyle
            F_FOV["lasermap_fov_segment()<br/><i>laserMapping.cpp</i>"]:::modifyStyle
        end

        %% Sub-Concept 6: ROS 2 Broadcast & TF
        subgraph SUB6 ["6. ROS 2 Broadcast Adapter & TF"]
            F_PubOdom["publish_odometry() -> /aft_mapped_to_init<br/><i>laserMapping.cpp</i>"]:::keepStyle
            F_PubCloud["publish_frame_world() -> /cloud_registered<br/><i>laserMapping.cpp</i>"]:::keepStyle
            F_TF["TF Broadcaster (camera_init -> body)<br/><i>laserMapping.cpp</i>"]:::keepStyle
        end
    end

    %% Data Flow Connections
    F_CBK --> F_Buffer --> F_Sync
    F_Sync --> F_Preproc
    F_Handlers & F_Deskew --> F_Preproc
    F_Preproc --> F_IMUInit
    F_IMUInit --> F_IMUProp --> F_IKFoM
    F_IKFoM --> F_Estimator
    F_Estimator <--> F_IKDTree
    F_Estimator --> F_Math --> F_MapInc & F_FOV
    F_MapInc --> F_PubOdom & F_PubCloud & F_TF

    %% Downstream Autonomous Navigation Connection
    subgraph NAV_STACK ["Downstream Autonomous Navigation Stack (base_autonomy)"]
        N_ScanGen["sensorScanGenerationNode"]:::keepStyle
        N_Terrain["terrainAnalysisNode"]:::keepStyle
        N_Planner["localPlannerNode & route_planner"]:::keepStyle
    end

    F_PubCloud --> N_ScanGen
    F_PubOdom --> N_ScanGen & N_Terrain & N_Planner
```

---

## 3. Detailed Modularity Matrix for Swapping SLAM Algorithms

If you replace **Point-LIO** with **A-LOAM** (or another 3D LiDAR SLAM algorithm like FAST-LIO or LIO-SAM):

| Modularity Category | Files & Code Blocks | Rationale & Action Plan |
| :--- | :--- | :--- |
| 🔴 **REMOVE / REPLACE COMPLETELY** | • [Estimator.cpp](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar/src/Estimator.cpp)<br/>• [Estimator.h](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar/src/Estimator.h)<br/>• [IKFoM/](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar/include/IKFoM)<br/>• [ikd-Tree/](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar/include/ikd-Tree)<br/>• [so3_math.h](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar/include/so3_math.h)<br/>• [IMU_Processing.hpp](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar/src/IMU_Processing.hpp#L100-L250) (LIKF continuous propagation)<br/>• `laserMapping.cpp` (LIKF update loop lines 450–750) | **Point-LIO Specific Math Engine:**<br/>Point-LIO relies on an Iterated Error-State Kalman Filter on manifolds (`IKFoM`) and a dynamic `ikd-Tree` for point-to-plane matching. A-LOAM uses Ceres-based non-linear optimization and feature extraction (sharp edges & flat surfaces). Replace with A-LOAM scan matcher and Ceres solver. |
| 🟡 **PARTIALLY MODIFY** | • [laserMapping.cpp](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar/src/laserMapping.cpp#L946-L1060) (`main()` execution loop & parameters)<br/>• [preprocess.cpp](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar/src/preprocess.cpp)<br/>• [parameters.cpp](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar/src/parameters.cpp)<br/>• Config YAMLs & Launch files | **Adapter & Feature Extraction Layer:**<br/>Keep the ROS 2 node wrapper in `laserMapping.cpp`, but replace the internal function calls to point-to-plane LIKF with calls to A-LOAM feature matching. Update `preprocess.cpp` to extract curvature features (edge & surface points) required by A-LOAM. |
| 🟢 **KEEP UNCHANGED** | • Input Topics (`/unilidar/cloud`, `/unilidar/imu`) & `standard_pcl_cbk()` / `imu_cbk()` thread buffers<br/>• Output Topic Names (`/aft_mapped_to_init`, `/cloud_registered`, `/path`)<br/>• Frame IDs (`camera_init`, `body`)<br/>• Entire Navigation Stack (`sensor_scan_generation`, `terrain_analysis`, `local_planner`, `route_planner`)<br/>• Manual Teleop & Hardware Drivers | **Algorithm-Agnostic Interface Contracts:**<br/>As long as the new SLAM node publishes `nav_msgs/msg/Odometry` on `/aft_mapped_to_init` and deskewed `sensor_msgs/msg/PointCloud2` on `/cloud_registered` in frame `camera_init`, the downstream navigation, terrain analysis, route planner, and manual teleop WILL WORK WITHOUT ANY CODE CHANGES. |

---

## 4. Code References & Key Function Locations

1. **ROS 2 Node Startup & Parameters:**
   - [laserMapping.cpp:L946-L990](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar/src/laserMapping.cpp#L946-L990) (`main()` and `readParameters()`)
2. **Sensor Callbacks & Timestamp Alignment:**
   - `standard_pcl_cbk()`: [laserMapping.cpp:L103](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar/src/laserMapping.cpp#L103)
   - `imu_cbk()`: [laserMapping.cpp:L130](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar/src/laserMapping.cpp#L130)
   - `sync_packages()`: [laserMapping.cpp:L173](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar/src/laserMapping.cpp#L173)
3. **Point Cloud Preprocessing & Voxel Downsampling:**
   - [preprocess.cpp:L15-L120](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar/src/preprocess.cpp#L15-L120) (`process()`, `hesai_handler()`, `unilidar_handler()`)
4. **State Estimator & Iterated Kalman Filter (LIKF):**
   - [Estimator.cpp:L1-L200](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar/src/Estimator.cpp)
   - LIKF loop in [laserMapping.cpp:L450-L750](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar/src/laserMapping.cpp#L450-L750)
5. **Output Publishers (`/aft_mapped_to_init`, `/cloud_registered`, `/path`):**
   - [laserMapping.cpp:L300-L370](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar/src/laserMapping.cpp#L300-L370)

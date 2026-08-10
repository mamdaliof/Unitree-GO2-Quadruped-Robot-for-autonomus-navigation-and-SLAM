# Point-LIO Architecture Diagrams

These diagrams provide a comprehensive, explainable overview of the `point_lio_unilidar` architecture and its integration into the complete Unitree Go2 autonomy stack (`base_autonomy`).

> [!NOTE]
> For concept-to-code mapping and SLAM algorithm swap modularity (Point-LIO ➔ A-LOAM), see [concept_code_slam_modularity_graph.md](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/docs/architecture/concept_code_slam_modularity_graph.md).

---

## 1. System Architecture & ROS 2 Topic Graph

This ROS 2-oriented diagram shows the full data pipeline across sensor drivers, the `laserMapping` SLAM node, downstream navigation nodes, and the motion controller.

```mermaid
graph TD
    %% ================================================================
    %% STYLING DEFINITIONS (Unified Palette)
    %% ================================================================
    classDef nodeStyle fill:#6b21a8,stroke:#c084fc,stroke-width:2px,color:#fff;
    classDef subStyle fill:#1e3a8a,stroke:#60a5fa,stroke-width:2px,color:#fff;
    classDef pubStyle fill:#065f46,stroke:#34d399,stroke-width:2px,color:#fff;
    classDef cbStyle fill:#854d0e,stroke:#facc15,stroke-width:2px,color:#fff;
    classDef msgStyle fill:#374151,stroke:#9ca3af,stroke-width:1.5px,color:#fff;
    classDef paramStyle fill:#831843,stroke:#f472b6,stroke-width:2px,color:#fff;
    classDef navStyle fill:#1e293b,stroke:#94a3b8,stroke-width:2px,color:#fff;

    %% ================================================================
    %% VISUAL LEGEND
    %% ================================================================
    subgraph LEGEND ["<b>Visual Legend & Node Guide</b>"]
        L_Node["ROS 2 Executable Node"]
        L_SubTopic[/"Input Topic (Subscription)"/]
        L_PubTopic[/"Output Topic (Publisher)"/]
        L_Callback{{"Callback Handler"}}
        L_MsgType(("ROS 2 Message Type"))
        L_Param[\"YAML Parameter"\]
        L_NavNode["Navigation / External Node"]
        
        class L_Node nodeStyle;
        class L_SubTopic subStyle;
        class L_PubTopic pubStyle;
        class L_Callback cbStyle;
        class L_MsgType msgStyle;
        class L_Param paramStyle;
        class L_NavNode navStyle;
    end

    %% ================================================================
    %% HARDWARE & DRIVER LAYER
    %% ================================================================
    subgraph HARDWARE_LAYER ["1. Unitree Go2 Hardware & Driver Layer"]
        L1_Driver["Unitree L1 / Hesai XT16 Driver"]
        IMU_Driver["Unitree Onboard IMU Driver"]
        
        T_RawCloud[/"common.lid_topic<br/>(/unilidar/cloud)"/]
        T_RawIMU[/"common.imu_topic<br/>(/unilidar/imu)"/]
        
        M_CloudIn(("sensor_msgs/msg/PointCloud2"))
        M_IMUIn(("sensor_msgs/msg/Imu"))
        
        L1_Driver --> T_RawCloud
        IMU_Driver --> T_RawIMU
        
        T_RawCloud -.-> M_CloudIn
        T_RawIMU -.-> M_IMUIn
    end

    %% ================================================================
    %% SLAM CORE NODE (laserMapping)
    %% ================================================================
    subgraph SLAM_LAYER ["2. Point-LIO SLAM Core (laserMapping.cpp)"]
        Node_LaserMapping["<b>laserMapping Node</b><br/><i>(State Estimation & Mapping)</i>"]
        
        %% Subscriptions & Callbacks
        CB_Cloud{{"standard_pcl_cbk()<br/><i>Buffers LiDAR scans</i>"}}
        CB_IMU{{"imu_cbk()<br/><i>Buffers IMU readings</i>"}}
        
        %% Parameters
        P_Common[\"common.lid_topic / imu_topic"\]
        P_Pre[\"preprocess.lidar_type / blind / scan_line"\]
        P_Map[\"mapping.filter_size_surf / max_iteration / extrinsic_T_R"\]
        
        P_Common & P_Pre & P_Map -.-> Node_LaserMapping

        %% 7 Output Topics
        T_CloudRegistered[/"/cloud_registered<br/><i>(Deskewed scan in World frame)</i>"/]
        T_CloudBody[/"/cloud_registered_body<br/><i>(Deskewed scan in Body frame)</i>"/]
        T_CloudEffected[/"/cloud_effected<br/><i>(Effective feature points in LIKF)</i>"/]
        T_LaserMap[/"/Laser_map<br/><i>(Global accumulated ikd-Tree map)</i>"/]
        T_Odom[/"/aft_mapped_to_init<br/><i>(6-DoF Odometry Pose & Velocity)</i>"/]
        T_Path[/"/path<br/><i>(Historical trajectory path)</i>"/]
        T_Normal[/"/planner_normal<br/><i>(Surface normal markers)</i>"/]
        
        %% Message Types for Outputs
        M_PCL_Reg(("sensor_msgs/msg/PointCloud2"))
        M_PCL_Body(("sensor_msgs/msg/PointCloud2"))
        M_PCL_Eff(("sensor_msgs/msg/PointCloud2"))
        M_PCL_Map(("sensor_msgs/msg/PointCloud2"))
        M_Odom(("nav_msgs/msg/Odometry"))
        M_Path(("nav_msgs/msg/Path"))
        M_Marker(("visualization_msgs/msg/Marker"))
        
        T_CloudRegistered -.-> M_PCL_Reg
        T_CloudBody -.-> M_PCL_Body
        T_CloudEffected -.-> M_PCL_Eff
        T_LaserMap -.-> M_PCL_Map
        T_Odom -.-> M_Odom
        T_Path -.-> M_Path
        T_Normal -.-> M_Marker
    end

    %% Subscriptions Flow
    T_RawCloud --> CB_Cloud --> Node_LaserMapping
    T_RawIMU --> CB_IMU --> Node_LaserMapping

    %% Publishers Flow
    Node_LaserMapping --> T_CloudRegistered
    Node_LaserMapping --> T_CloudBody
    Node_LaserMapping --> T_CloudEffected
    Node_LaserMapping --> T_LaserMap
    Node_LaserMapping --> T_Odom
    Node_LaserMapping --> T_Path
    Node_LaserMapping --> T_Normal

    %% ================================================================
    %% NAVIGATION & AUTONOMY STACK (base_autonomy)
    %% ================================================================
    subgraph NAV_LAYER ["3. Autonomy & Navigation Stack (base_autonomy)"]
        Node_ScanGen["sensorScanGenerationNode<br/><i>Processes registered scans</i>"]
        Node_Terrain["terrainAnalysisNode<br/><i>Generates local traversability map</i>"]
        Node_Planner["localPlannerNode & pathFollowerNode<br/><i>Obstacle avoidance & tracking</i>"]
        
        T_TerrainMap[/"/terrain_map<br/><i>(Local obstacle grid)</i>"/]
        T_CmdVel[/"/cmd_vel<br/><i>(Robot motion command)</i>"/]
        
        M_TerrainMap(("sensor_msgs/msg/PointCloud2"))
        M_Twist(("geometry_msgs/msg/Twist"))
        
        T_TerrainMap -.-> M_TerrainMap
        T_CmdVel -.-> M_Twist
    end

    %% Connections from SLAM to Navigation
    T_CloudRegistered --> Node_ScanGen
    T_Odom --> Node_ScanGen
    T_Odom --> Node_Terrain
    T_Odom --> Node_Planner
    
    Node_ScanGen --> Node_Terrain
    Node_Terrain --> T_TerrainMap --> Node_Planner
    
    %% Output to Robot Locomotion Controller
    subgraph CONTROL_LAYER ["4. Robot Motion Controller"]
        Node_SportClient["Unitree Go2 SportClient / High-Level SDK"]
    end
    
    Node_Planner --> T_CmdVel --> Node_SportClient

    %% ================================================================
    %% CLASS ASSIGNMENTS
    %% ================================================================
    class Node_LaserMapping nodeStyle;
    class T_RawCloud,T_RawIMU subStyle;
    class T_CloudRegistered,T_CloudBody,T_CloudEffected,T_LaserMap,T_Odom,T_Path,T_Normal,T_TerrainMap,T_CmdVel pubStyle;
    class CB_Cloud,CB_IMU cbStyle;
    class M_CloudIn,M_IMUIn,M_PCL_Reg,M_PCL_Body,M_PCL_Eff,M_PCL_Map,M_Odom,M_Path,M_Marker,M_TerrainMap,M_Twist msgStyle;
    class P_Common,P_Pre,P_Map paramStyle;
    class L1_Driver,IMU_Driver,Node_ScanGen,Node_Terrain,Node_Planner,Node_SportClient navStyle;
```

---

## 2. Detailed Data Flow & Thread Synchronization Graph

This sequence diagram details how **DDS Network Threads**, **ROS 2 `spin_some()` Dispatching**, and the **Main Mapping Loop** synchronize via `mtx_buffer` locks and `sync_packages()` condition checks.

```mermaid
sequenceDiagram
    autonumber
    participant DDS as CycloneDDS / Network Layer<br/>(Hardware Packets)
    participant ROS_Queue as ROS 2 RMW Queue<br/>(Internal Middleware Buffers)
    participant MainLoop as Main Mapping Thread<br/>(while rclcpp::ok())
    participant CB_Lidar as standard_pcl_cbk()<br/>(Lidar Callback)
    participant CB_Imu as imu_cbk()<br/>(IMU Callback)
    participant Cpp_Buf as Shared C++ Buffers<br/>(lidar_buffer / imu_deque)

    Note over DDS, ROS_Queue: Hardware continuously pushes UDP packets into ROS RMW Buffers
    DDS->>ROS_Queue: Ingest raw sensor packets

    loop High-Frequency Control Loop (5000 Hz Rate)
        MainLoop->>ROS_Queue: rclcpp::spin_some(node)<br/><i>(Step 2: Poll & dispatch pending ROS messages)</i>
        
        alt LiDAR Packet Available in RMW Queue
            ROS_Queue->>CB_Lidar: Execute standard_pcl_cbk(msg)
            CB_Lidar->>Cpp_Buf: Lock mtx_buffer -> Push scan & timestamp
            CB_Lidar->>MainLoop: sig_buffer.notify_all()<br/><i>(Signal condition variable)</i>
            CB_Lidar-->>ROS_Queue: Return from callback
        end

        alt IMU Packet Available in RMW Queue
            ROS_Queue->>CB_Imu: Execute imu_cbk(msg)
            CB_Imu->>Cpp_Buf: Lock mtx_buffer -> Push IMU measurement
            CB_Imu->>MainLoop: sig_buffer.notify_all()<br/><i>(Signal condition variable)</i>
            CB_Imu-->>ROS_Queue: Return from callback
        end

        MainLoop->>Cpp_Buf: Call sync_packages(Measures)<br/><i>(Lock mtx_buffer & check timestamp gate)</i>

        alt Check 1: Buffers Empty OR Check 2: (last_imu_time < lidar_end_time)
            Cpp_Buf-->>MainLoop: Return false (Incomplete package)
            MainLoop->>ROS_Queue: rate.sleep() & continue loop<br/><i>(Sleep briefly, then jump back to Step 2: spin_some)</i>
        else Both Buffers Ready AND (last_imu_time >= lidar_end_time)
            Cpp_Buf-->>MainLoop: Return true (Pop & package Measures)
            MainLoop->>MainLoop: Pass Measures to SLAM Pipeline (Graph 3)
            MainLoop->>MainLoop: Publish Odometry, Path, and Maps
        end
    end
```

---

## 3. Core SLAM Pipeline (End-to-End State Machine)

This flowchart details the complete, end-to-end state machine starting from **raw sensor publishing on hardware** all the way through preprocessing, IMU calibration, state estimation, map updates, and **output broadcast to navigation**.

```mermaid
graph TD
    %% ================================================================
    %% STYLING DEFINITIONS
    %% ================================================================
    classDef startEnd fill:#065f46,stroke:#34d399,stroke-width:2px,color:#fff;
    classDef decision fill:#854d0e,stroke:#facc15,stroke-width:2px,color:#fff;
    classDef action fill:#6b21a8,stroke:#c084fc,stroke-width:2px,color:#fff;
    classDef param fill:#831843,stroke:#f472b6,stroke-width:2px,color:#fff;
    classDef sensor fill:#1e3a8a,stroke:#60a5fa,stroke-width:2px,color:#fff;
    classDef waitState fill:#991b1b,stroke:#f87171,stroke-width:2px,color:#fff;

    %% ================================================================
    %% GRAPH 3 VISUAL LEGEND
    %% ================================================================
    subgraph LEGEND3 ["<b>Graph 3 Legend & State Machine Shapes</b>"]
        L3_Sensor[/"Sensor Stream / Ingestion"/]
        L3_Decision{"State Check / Decision Gate"}
        L3_Action["Algorithmic / Processing Action"]
        L3_Param>"Effective YAML Parameter Note"]
        L3_Wait(["Wait / Early Return State"])
        L3_Start(["Output Broadcast / Completion State"])
        
        class L3_Sensor sensor;
        class L3_Decision decision;
        class L3_Action action;
        class L3_Param param;
        class L3_Wait waitState;
        class L3_Start startEnd;
    end

    %% ================================================================
    %% STAGE 1: SENSOR DATA PUBLISHING & INGESTION
    %% ================================================================
    subgraph STAGE1 ["Stage 1: Sensor Publishing & Data Ingestion"]
        Sensors[/"Unitree L1/L2 LiDAR & Onboard IMU Streams<br/>(Publishing on /unilidar/cloud & /unilidar/imu)"/]
        Callbacks["standard_pcl_cbk() & imu_cbk()<br/>(Lock mtx_buffer & push to C++ queues)"]
        SyncCheck{"sync_packages(Measures)<br/>Both buffers non-empty & IMU time >= Lidar end?"}
        SyncFail(["Incomplete Package: rate.sleep() & spin_some()<br/>(Wait for more data)"])
        
        Sensors --> Callbacks --> SyncCheck
        SyncCheck -->|No| SyncFail
        SyncFail -.->|Loop back to spin_some| Sensors
    end

    %% ================================================================
    %% STAGE 2: POINT CLOUD PREPROCESSING
    %% ================================================================
    subgraph STAGE2 ["Stage 2: Point Cloud Preprocessing (preprocess.cpp)"]
        Preprocess["Filter Blind Spots & Voxel Downsample Scan"]
        Note_Preprocess>"Effective Params: filter_size_surf_min, DET_RANGE, fov_deg, blind"]
        Preprocess -.-> Note_Preprocess
    end

    SyncCheck -->|Yes| Preprocess
    Preprocess --> CheckInit

    %% ================================================================
    %% STAGE 3: IMU CALIBRATION & PROPAGATION
    %% ================================================================
    subgraph STAGE3 ["Stage 3: IMU Calibration & Kinematic Propagation (IMU_Processing.hpp)"]
        CheckInit{"Is IMU Initialized?<br/>(imu_need_init_ == false?)"}
        
        IMUInit["IMU_init(): Accumulate IMU frames<br/>Update mean gravity vector & gyro bias"]
        Note_Init>"Effective Params: imu_en, MAX_INI_COUNT"]
        IMUInit -.-> Note_Init

        CheckSampleCount{"init_iter_num > MAX_INI_COUNT?"}
        
        WaitIncomplete(["Calibration Incomplete: Return early<br/>(imu_need_init_ remains true)"])
        InitComplete["Calibration Complete!<br/>Set imu_need_init_ = false & Return early"]

        IMUProp["IMU Forward Propagation<br/>Predict State (Velocity, Position, Orientation)"]
        Note_IMU>"Effective Params: imu_meas_acc_cov, imu_meas_omg_cov"]
        IMUProp -.-> Note_IMU

        CheckInit -->|"No (imu_need_init_ == true)"| IMUInit --> CheckSampleCount
        
        CheckSampleCount -->|"No"| WaitIncomplete
        WaitIncomplete -.->|Early return: Loop back for next scan| Sensors

        CheckSampleCount -->|"Yes"| InitComplete
        InitComplete -.->|Early return: Next scan will hit CheckInit = Yes| Sensors

        CheckInit -->|"Yes (imu_need_init_ == false)"| IMUProp
    end

    %% ================================================================
    %% STAGE 4: STATE ESTIMATION & LIKF
    %% ================================================================
    subgraph STAGE4 ["Stage 4: LIKF State Estimation & Map Matching (Estimator.cpp)"]
        Transform["Transform Point Cloud to World Frame<br/>using predicted state (pointBodyToWorld)"]
        KDTreeSearch["ikd-Tree Nearest Neighbor Search<br/>Find surface plane matches"]
        LIKFUpdate["Iterated Error-State Kalman Filter Update<br/>Compute Jacobians & Residuals"]
        
        CheckIter{"Has it iterated max_iteration times?"}
        Note_State>"Effective Params: max_iteration"]
        CheckIter -.-> Note_State

        IMUProp --> Transform --> KDTreeSearch --> LIKFUpdate --> CheckIter
        CheckIter -->|No| Transform
        CheckIter -->|Yes| MapUpdate
    end

    %% ================================================================
    %% STAGE 5: MAP UPDATE & BROADCAST TO NAVIGATION
    %% ================================================================
    subgraph STAGE5 ["Stage 5: Global Map Expansion & Output Broadcast (laserMapping.cpp)"]
        MapUpdate["map_incremental(): Add new transformed points to ikd-Tree map"]
        Note_Map>"Effective Params: filter_size_map_min, cube_len"]
        MapUpdate -.-> Note_Map
        
        Broadcast(["Broadcast 7 Output Topics<br/>(/aft_mapped_to_init, /path, /Laser_map, /cloud_registered, etc.)"])
        
        MapUpdate --> Broadcast
    end

    %% ================================================================
    %% CLASS ASSIGNMENTS
    %% ================================================================
    class SyncFail,WaitIncomplete,InitComplete waitState;
    class Sensors sensor;
    class SyncCheck,CheckInit,CheckSampleCount,CheckIter decision;
    class Callbacks,Preprocess,IMUInit,IMUProp,Transform,KDTreeSearch,LIKFUpdate,MapUpdate action;
    class Note_Preprocess,Note_Init,Note_IMU,Note_State,Note_Map param;
    class Broadcast startEnd;
```

---

## 4. Detailed `laserMapping` Function Graph (Comprehensive Implementation & Call Topology)

This diagram details the exact function-level execution of `laserMapping.cpp`, fully integrated with sensor subscriptions, async callbacks, buffering, core SLAM subroutines, publishing functions, 7 output ROS 2 topics, and downstream navigation nodes.

```mermaid
graph TD
    %% ================================================================
    %% STYLING DEFINITIONS (Standardized Palette)
    %% ================================================================
    classDef nodeStyle fill:#6b21a8,stroke:#c084fc,stroke-width:2px,color:#fff;
    classDef subStyle fill:#1e3a8a,stroke:#60a5fa,stroke-width:2px,color:#fff;
    classDef pubStyle fill:#065f46,stroke:#34d399,stroke-width:2px,color:#fff;
    classDef cbStyle fill:#854d0e,stroke:#facc15,stroke-width:2px,color:#fff;
    classDef msgStyle fill:#374151,stroke:#9ca3af,stroke-width:1.5px,color:#fff;
    classDef paramStyle fill:#831843,stroke:#f472b6,stroke-width:2px,color:#fff;
    classDef navStyle fill:#1e293b,stroke:#94a3b8,stroke-width:2px,color:#fff;
    classDef waitState fill:#991b1b,stroke:#f87171,stroke-width:2px,color:#fff;

    %% ================================================================
    %% VISUAL LEGEND
    %% ================================================================
    subgraph LEGEND4 ["<b>Visual Legend & Node Guide</b>"]
        L4_Node["Function / Executable Node"]:::nodeStyle
        L4_SubTopic[/"Input Topic / Sensor Stream"/]:::subStyle
        L4_PubTopic[/"Output Topic (Publisher)"/]:::pubStyle
        L4_Callback{{"Callback / Event Handler"}}:::cbStyle
        L4_MsgType(("Data Buffer / Struct / Topic Msg")):::msgStyle
        L4_Param[\"YAML Config / Parameter"\]:::paramStyle
        L4_NavNode["External Module / Downstream Nav"]:::navStyle
        L4_Wait(["Wait / Early Return / Retry State"]):::waitState
    end

    %% ================================================================
    %% STAGE 1: HARDWARE SENSORS & INPUT TOPICS
    %% ================================================================
    subgraph SENSORS ["1. Hardware Sensors & ROS 2 Subscriptions"]
        HW_Lidar["Unitree L1 / Hesai XT16 LiDAR"]:::navStyle
        HW_IMU["Unitree Onboard IMU"]:::navStyle
        
        T_Lidar[/"/unilidar/cloud<br/>(sensor_msgs/msg/PointCloud2)"/]:::subStyle
        T_IMU[/"/unilidar/imu<br/>(sensor_msgs/msg/Imu)"/]:::subStyle
        
        HW_Lidar --> T_Lidar
        HW_IMU --> T_IMU
    end

    %% ================================================================
    %% STAGE 2: CALLBACKS & BUFFERING
    %% ================================================================
    subgraph CALLBACK_LAYER ["2. Async Callbacks & Thread Buffering"]
        CB_Lidar{{"standard_pcl_cbk()<br/>(Lidar Callback)"}}:::cbStyle
        CB_IMU{{"imu_cbk()<br/>(IMU Callback)"}}:::cbStyle
        
        Buf_Lidar(("lidar_buffer<br/>(std::deque<PointCloud2>)")):::msgStyle
        Buf_IMU(("imu_deque<br/>(std::deque<sensor_msgs::Imu>)")):::msgStyle
        Mutex(("mtx_buffer<br/>(std::mutex Thread Lock)")):::msgStyle
        
        CB_Lidar -->|"Lock mtx_buffer & Push scan"| Buf_Lidar
        CB_IMU -->|"Lock mtx_buffer & Push IMU"| Buf_IMU
        CB_Lidar & CB_IMU -.->|"sig_buffer.notify_all()"| Mutex
    end

    %% ================================================================
    %% STAGE 3: MAIN ORCHESTRATOR & CONFIGURATION
    %% ================================================================
    subgraph MAIN_ORCHESTRATOR ["3. main() Loop Orchestration (laserMapping.cpp)"]
        Init["main(): Node Init & readParameters()"]:::nodeStyle
        P_Yaml[\"readParameters(): Load YAML Config<br/>(lid_topic, imu_topic, filter_size, etc.)"\]:::paramStyle
        Init -.-> P_Yaml

        Spin["rclcpp::spin_some(node)<br/>(Dispatch pending ROS messages)"]:::nodeStyle
        
        SyncCall["sync_packages(Measures)<br/>(Align LiDAR scan & IMU window)"]:::nodeStyle
        
        CheckSync{"Packages Synced?<br/>(sync_packages == true?)"}:::nodeStyle
        WaitSleep(["rate.sleep() & continue<br/>(Incomplete package: Back off)"]):::waitState
        
        Init --> Spin --> SyncCall --> CheckSync
        CheckSync -->|"No"| WaitSleep
        WaitSleep -.->|"Loop back to spin_some"| Spin
    end

    %% ================================================================
    %% STAGE 4: EXTERNAL CORE PROCESSING MODULES
    %% ================================================================
    subgraph CORE_MODULES ["4. Algorithmic Modules & Subroutines"]
        Preproc["preprocess.cpp (p_pre->process)<br/>Voxel downsample & blind-spot removal"]:::navStyle
        
        IMU_Proc["IMU_Processing.hpp (p_imu->Process)<br/>Gravity init calibration & Forward Kinematic Propagation"]:::navStyle
        
        FOV_Seg["lasermap_fov_segment()<br/>Dynamic local map FOV slicing for ikd-Tree"]:::nodeStyle
        
        Estimator["Estimator.cpp & pointBodyToWorld()<br/>Iterated Error-State Kalman Filter (LIKF) Update"]:::navStyle
        
        MapInc["map_incremental()<br/>Insert newly registered points into global ikd-Tree map"]:::nodeStyle
        
        Preproc --> IMU_Proc --> FOV_Seg --> Estimator --> MapInc
    end

    %% ================================================================
    %% STAGE 5: PUBLISHING SUITE & ROS 2 TOPICS
    %% ================================================================
    subgraph PUBLISHING_SUITE ["5. Output Publishers & ROS 2 Topics"]
        direction TB
        
        PubOdomFunc["publish_odometry()"]:::pubStyle
        PubPathFunc["publish_path()"]:::pubStyle
        PubWorldFunc["publish_frame_world()"]:::pubStyle
        PubBodyFunc["publish_frame_body()"]:::pubStyle
        PubEffectFunc["publish_frame_effect()"]:::pubStyle
        PubMapFunc["publish_map()"]:::pubStyle
        
        T_OutOdom[/"/aft_mapped_to_init<br/>(nav_msgs/msg/Odometry)"/]:::pubStyle
        T_OutPath[/"/path<br/>(nav_msgs/msg/Path)"/]:::pubStyle
        T_OutWorld[/"/cloud_registered<br/>(sensor_msgs/msg/PointCloud2)"/]:::pubStyle
        T_OutBody[/"/cloud_registered_body<br/>(sensor_msgs/msg/PointCloud2)"/]:::pubStyle
        T_OutEffect[/"/cloud_effected<br/>(sensor_msgs/msg/PointCloud2)"/]:::pubStyle
        T_OutMap[/"/Laser_map<br/>(sensor_msgs/msg/PointCloud2)"/]:::pubStyle
        T_OutNormal[/"/planner_normal<br/>(visualization_msgs/msg/Marker)"/]:::pubStyle

        PubOdomFunc --> T_OutOdom
        PubPathFunc --> T_OutPath
        PubWorldFunc --> T_OutWorld
        PubBodyFunc --> T_OutBody
        PubEffectFunc --> T_OutEffect
        PubMapFunc --> T_OutMap
    end

    %% ================================================================
    %% STAGE 6: DOWNSTREAM NAVIGATION & AUTONOMY
    %% ================================================================
    subgraph DOWNSTREAM ["6. Downstream Autonomy Stack (base_autonomy)"]
        Nav_ScanGen["sensorScanGenerationNode"]:::navStyle
        Nav_Terrain["terrainAnalysisNode"]:::navStyle
        Nav_Planner["localPlannerNode & pathFollowerNode"]:::navStyle
        Nav_SportClient["Unitree Go2 SportClient Controller"]:::navStyle
        
        Nav_ScanGen --> Nav_Terrain --> Nav_Planner --> Nav_SportClient
    end

    %% ================================================================
    %% INTER-STAGE CONNECTIONS (EXPLICIT PIPELINE FLOW)
    %% ================================================================
    %% Stage 1 -> Stage 2
    T_Lidar -->|"Triggers Callback"| CB_Lidar
    T_IMU -->|"Triggers Callback"| CB_IMU

    %% Stage 2 -> Stage 3
    Buf_Lidar & Buf_IMU -->|"Pulls & synchronizes queued measurements"| SyncCall

    %% Stage 3 -> Stage 4
    CheckSync -->|"Yes: Measures Ready"| Preproc

    %% Stage 4 -> Stage 5
    MapInc -->|"Trigger Publishers"| PubOdomFunc & PubPathFunc & PubWorldFunc & PubBodyFunc & PubEffectFunc & PubMapFunc
    MapInc --> T_OutNormal

    %% Stage 5 -> Stage 6
    T_OutWorld --> Nav_ScanGen
    T_OutOdom --> Nav_ScanGen & Nav_Terrain & Nav_Planner

    %% Class Assignments
    class Init,Spin,SyncCall,FOV_Seg,MapInc nodeStyle;
    class T_Lidar,T_IMU subStyle;
    class PubOdomFunc,PubPathFunc,PubWorldFunc,PubBodyFunc,PubEffectFunc,PubMapFunc,T_OutOdom,T_OutPath,T_OutWorld,T_OutBody,T_OutEffect,T_OutMap,T_OutNormal pubStyle;
    class CB_Lidar,CB_IMU cbStyle;
    class Buf_Lidar,Buf_IMU,Mutex msgStyle;
    class P_Yaml paramStyle;
    class HW_Lidar,HW_IMU,Preproc,IMU_Proc,Estimator,Nav_ScanGen,Nav_Terrain,Nav_Planner,Nav_SportClient navStyle;
    class WaitSleep waitState;
```

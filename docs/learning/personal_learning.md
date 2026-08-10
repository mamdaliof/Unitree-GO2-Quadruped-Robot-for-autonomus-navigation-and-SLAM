# 📓 Personal Learning Journal: Robotics, SLAM & C++

This document serves as your central repository for advanced C++ features, ROS 2 mechanisms, and SLAM/mathematics concepts discovered during code inspection.

---

## 🗺️ Topics Map

* [[#Advanced C++ Concepts]]
  * [[#C++ extern Linkage for Global Variables]]
  * [[#C++ Mutex stdmutex as Voluntary Signaling  Thread Protection]]
* [[#ROS 2 Framework & DDS Mechanics]]
* [[#SLAM & Robotics Algorithms]]
  * [[#Point Cloud Pre-Processing & LiDAR Undistortion Prep]]
  * [[#Standard Point Cloud Callback (standard_pcl_cbk) & Chronological Sub-framing]]
  * [[#LiDAR Ingestion Strategies: Adapting Frame Buffering to SLAM Requirements]]
  * [[#Temporal Barrier Synchronization  Zero-Copy Architecture sync_packages]]
  * [[#Incremental Map Maintenance  Virtual Voxel Spatial Downsampling map_incremental]]
  * [[#World-Frame Point Cloud Publishing  PCD Map Serialization publish_frame_world]]
  * [[#Point-LIO Valid Surface Point Gating  Map Bootstrap point_selected_surf]]
* [[#❓ Open Questions & Future Explorations]]

---

## Advanced C++ Concepts

> [!NOTE]
> This section logs advanced C++ features (e.g., templates, move semantics, smart pointers, Eigen matrix structures, lambdas) found in the codebase.

### C++ extern Linkage for Global Variables
* **File/Line Reference:** [parameters.h:L37](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar/src/parameters.h#L37)
* **💡 High-Level Analogy:** Declaring a variable with `extern` in a header file is like listing a guest's name on a restaurant RSVP list. It tells the host (compiler) that the guest exists and is coming, but the guest's physical presence (memory allocation) is defined when they actually walk in the door (definition in a `.cpp` file).
* **⚙️ How it Works:** The `extern` keyword declares a symbol to have external linkage, allowing other files that include the header to refer to it. The compiler leaves placeholders for the variable's memory address. The variable itself must be defined exactly once in a `.cpp` file (without `extern`). During linking, all placeholders are replaced with the address of the single defined instance.
* **🚀 Why it is Used:** Allows shared global state/parameters across different translation units (source files) without causing compiler errors (for undeclared variables) or linker errors (for duplicate definitions).
* **💻 Minimal Example:**
  ```cpp
  // header.h
  #pragma once
  #include <memory>
  class Worker;
  extern std::shared_ptr<Worker> global_worker; // Declaration only
  
  // source1.cpp
  #include "header.h"
  std::shared_ptr<Worker> global_worker; // Definition (allocates memory)
  void init() { global_worker.reset(new Worker()); }
  
  // source2.cpp
  #include "header.h"
  void use() { global_worker->doWork(); } // Accesses same global object
  ```

### C++ Mutex (`std::mutex`) as Voluntary Signaling & Thread Protection
* **File/Line Reference:** [laserMapping.cpp:L548-L563](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar/src/laserMapping.cpp#L548-L563)
* **💡 High-Level Analogy:** A mutex is like a single physical key to a rest area fitting room. Holding the key (`mtx.lock()`) doesn't physically lock your clothes or variables; it simply signals to anyone else waiting outside that the room is occupied. If another person checks the door lock, they voluntarily wait outside until you return the key (`mtx.unlock()`). However, if someone ignores the key system entirely and walks right through the back window (accessing variables without calling `lock()`), they will crash into you (race condition / memory corruption).
* **⚙️ How it Works:** 
  * C++ does **NOT** automatically know which variables are protected by a `std::mutex`, nor does it lock variables automatically based on line order.
  * Mutex locking relies strictly on **developer discipline**: every thread (callbacks and worker loops) must explicitly acquire the mutex (`mtx_buffer.lock()`) before reading or modifying shared containers (such as `imu_deque`, `lidar_buffer`, or `time_buffer`).
  * If Thread A locks `mtx_buffer`, any other thread that calls `mtx_buffer.lock()` is paused by the operating system kernel until Thread A calls `mtx_buffer.unlock()`.
* **🚀 Why it is Used:** Prevents race conditions and segmentation faults when high-frequency ROS 2 callback threads (producers) insert data into shared containers at the same time the main SLAM worker thread (consumer) pops data out for EKF updates.
* **💻 Minimal Example:**
  ```cpp
  #include <mutex>
  #include <deque>

  std::mutex mtx_buffer;                     // Signal lock
  std::deque<double> shared_sensor_data;      // Shared container (NOT thread-safe by itself)

  // Thread 1: ROS Callback (Producer)
  void callback(double val) {
      mtx_buffer.lock();                     // Acquire signal
      shared_sensor_data.push_back(val);     // Safe modification
      mtx_buffer.unlock();                   // Release signal
  }

  // Thread 2: SLAM Worker (Consumer - Recommended RAII style)
  void process() {
      std::lock_guard<std::mutex> lock(mtx_buffer); // Automatically locks & unlocks at scope exit
      if (!shared_sensor_data.empty()) {
          double val = shared_sensor_data.front();
          shared_sensor_data.pop_front();
      }
  }
  ```

---

## ROS 2 Framework & DDS Mechanics

> [!NOTE]
> This section logs ROS 2 specific configurations, quality of service (QoS) setups, DDS transport settings, multi-threading executors, and callback groups.

*No ROS 2 concepts ingested yet. Use the `learning-journal` skill to append explanations here!*

---

## SLAM & Robotics Algorithms

> [!NOTE]
> This section logs the mathematical and algorithmic techniques (e.g., Iterative Kalman Filtering, point cloud downsampling, voxel grids, KD-Trees, covariance computation).

### Point Cloud Pre-Processing & LiDAR Undistortion Prep
* **File/Line Reference:** [preprocess.cpp:L49](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar/src/preprocess.cpp#L49)
* **💡 High-Level Analogy:** Think of raw LiDAR scans as a heap of raw vegetables from a garden. Pre-processing cleans off the dirt (blind-spot filtering of the robot's body), stamps each vegetable with its harvest time (attaching point-wise timestamps to curvature), and slices them into portions (sub-frames) ready for cooking (SLAM state estimation).
* **⚙️ How it Works:** Parses raw `PointCloud2` sensor data and matches it to a LiDAR-specific handler (e.g., `unilidar_handler`). It performs distance filtering based on a `blind` threshold to filter out self-reflections, scales individual point times, and maps each point's offset time relative to the scan start into the point's `.curvature` field.
* **🚀 Why it is Used:** Eliminates close-range self-reflections from the robot chassis and provides accurate relative timestamps per point, which is essential for continuous-time IMU state propagation and motion undistortion in LIO systems.
* **💻 Minimal Example:**
  ```cpp
  // From Point-LIO's preprocess.cpp:
  added_pt.x = pl_orig.points[i].x;
  added_pt.y = pl_orig.points[i].y;
  added_pt.z = pl_orig.points[i].z;
  added_pt.intensity = pl_orig.points[i].intensity;
  // Use curvature to store the relative point time offset
  added_pt.curvature = pl_orig.points[i].time * time_unit_scale; 
  
  // Filter out self-reflections within blind radius
  if (added_pt.x * added_pt.x + added_pt.y * added_pt.y + added_pt.z * added_pt.z > (blind * blind)) {
      pl_surf.points.push_back(added_pt);
  ```

### Standard Point Cloud Callback (`standard_pcl_cbk`) & Chronological Sub-framing
* **File/Line Reference:** [laserMapping.cpp:L347-L430](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar/src/laserMapping.cpp#L347)
* **💡 High-Level Analogy:** Imagine receiving a full movie reel (a 360° LiDAR sweep) every 100ms. Instead of waiting for the full reel to finish before reacting, `standard_pcl_cbk` cuts the reel into short 20ms video clips (sub-frames) and queues them up. This allows the viewer (EKF estimator) to track motion continuously in near real-time instead of at a laggy 10 Hz rate.
* **⚙️ How it Works:** 
  1. **Preprocessing:** Receives raw `PointCloud2` ROS messages, checks timestamps to prevent loopbacks, and invokes `p_pre->process()` to apply range filtering (`blind` radius) and store relative point timestamps in `curvature`.
  2. **Chronological Sorting:** If `cut_frame` is enabled, sorts points by timestamp offset using `std::sort(..., time_list)` where `time_list` compares `x.curvature < y.curvature`.
  3. **Sub-frame Slicing & Deep Copying:** Iterates point-by-point, accumulating points into `ptr_div`. When the elapsed sub-frame time exceeds `cut_frame_time_interval`, it makes a deep copy of `ptr_div` into a new heap object `ptr_div_i` (preventing buffer memory corruption on `clear()`) and pushes it to `lidar_buffer`.
  4. **L1 vs L2 Behavior:**
     * **Unitree L1 (Onboard UniLiDAR):** Publishes high-frequency packets (~25 Hz). `cut_frame` is set to `false` because incoming messages are already short-duration sub-frames.
     * **Hesai XT16 (L2 LiDAR):** Publishes full 100ms (10 Hz) 360° sweeps. `cut_frame` is set to `true` to slice the sweep into smaller sub-frames for higher EKF update rates (20–50 Hz).
* **🚀 Why it is Used:** Enables high-rate Extended Kalman Filter updates for rapid quadruped motion tracking, decouples driver publishing frequencies from estimator update frequencies, and ensures precise IMU-LiDAR temporal alignment.
* **💻 Minimal Example:**
  ```cpp
  // Chronological sorting by point time offset
  sort(ptr->points.begin(), ptr->points.end(), time_list);

  for (int i = 0; i < ptr->size(); i++) {
      ptr_div->push_back(ptr->points[i]);

      if (ptr->points[i].curvature / 1000.0 + msg_time - time_div > cut_frame_time_interval) {
          if (ptr_div->size() < 1) continue;

          // Deep copy required so clear() does not erase buffered data
          PointCloudXYZI::Ptr ptr_div_i(new PointCloudXYZI());
          *ptr_div_i = *ptr_div;

          lidar_buffer.push_back(ptr_div_i);
          time_buffer.push_back(time_div);
          time_div += ptr->points[i].curvature / 1000.0;
          ptr_div->clear();
      }
  }
  ```
* **🔬 Architectural Optimization Suggestions:**
  * **Option 1: Single-Pass Bucket Sort ($O(N)$ vs $O(N \log N)$)**
    Instead of calling `std::sort` ($O(N \log N)$) followed by linear loop accumulation, calculate target bucket indices directly: `bucket_idx = static_cast<int>(t_point / cut_frame_time_interval)`. Assign points into pre-allocated bucket clouds in a single $O(N)$ pass. This completely eliminates full array sorting, avoids point-by-point manual copying, and lowers time complexity from $O(N \log N)$ to $O(N)$.
  * **Option 2: Binary Search (`std::upper_bound` - $O(\log N)$)**
    Once `std::sort` is executed, use `std::upper_bound` to binary-search the cutoff iterators `[it_start, it_end)` for each time interval in $O(\log N)$ time, assigning range blocks `ptr_div_i->points.assign(it_start, it_end)` instead of checking condition bounds per point in a manual `for` loop.

### LiDAR Ingestion Strategies: Adapting Frame Buffering to SLAM Requirements
* **File/Line Reference:** [laserMapping.cpp:L375-L431](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar/src/laserMapping.cpp#L375)
* **💡 High-Level Analogy:** Think of reading LiDAR data like managing water supply from a pipe. Depending on the appliance (SLAM algorithm requirements), you might need a steady trickle (Frame Slicing), a large storage bucket (Frame Concatenation), or a direct garden hose pipe (Pass-Through Direct Buffering).
* **⚙️ How it Works:** 
  LiDAR drivers publish raw `PointCloud2` messages at fixed hardware frequencies. However, SLAM state estimators require different data ingestion techniques based on their sensor type and mathematical backend:
  1. **Frame Cutting / Slicing (`cut_frame = true`):**
     * *Mechanism:* Slices 1 incoming large LiDAR message (e.g., a 10 Hz 100ms 360° Hesai/Velodyne sweep) into multiple smaller time-bounded sub-frames (e.g., 20ms chunks).
     * *Why:* Keeps the time window $\Delta t$ uniform and small so the Extended Kalman Filter (EKF) can run at 50 Hz instead of 10 Hz for low latency and agile quadruped motion tracking.
  2. **Frame Concatenation (`con_frame = true`):**
     * *Mechanism:* Combines $N$ incoming small LiDAR packets (e.g. 5 consecutive 100 Hz packets) into 1 large accumulated mega-frame.
     * *Why:* Reduces EKF computational load by ~80% (saving CPU on embedded Orin), prevents geometric degeneracy by providing enough points and wall features, and expands the Field of View (FOV) for non-repetitive scanning LiDARs (Livox/UniLiDAR).
  3. **Direct Pass-Through (`cut_frame = false`, `con_frame = false`):**
     * *Mechanism:* Pushes incoming ROS messages directly to `lidar_buffer` without modification.
     * *Why:* Used when the LiDAR driver (like Unitree L1 UniLiDAR) already streams packets at an optimal rate and point density (~25 Hz).
* **🚀 Key Engineering Insight:** Point cloud buffering strategies must be tailored to the SLAM backend requirements. Point-LIO prioritizes **time uniformity ($\Delta t$)** over fixed point counts ($N$) because EKF state propagation and IMU noise integration rely strictly on exact physical time steps.

### Temporal Barrier Synchronization & Zero-Copy Architecture (`sync_packages`)
* **File/Line Reference:** [laserMapping.cpp:L574-L673](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar/src/laserMapping.cpp#L574-L673)
* **💡 High-Level Analogy:** Think of `sync_packages` as a security turnstile at an airport gate. The turnstile doesn't carry passengers onto the plane itself; it simply checks whether a passenger's passport timestamp matches the flight schedule. If the passport system is lagging behind, the gate remains closed (`return false`). Once the timestamp gate clears, passengers walk through directly onto the plane without being moved in a separate shuttle bus (Zero-Copy).
* **⚙️ How it Works:** 
  1. **Temporal Gatekeeping:** Inspects the front LiDAR scan in `lidar_buffer`, calculates its exact completion time ($t_{\text{end}} = t_{\text{beg}} + \text{max\_curvature} / 1000.0$), and blocks execution (`return false`) until the async IMU subscriber thread has received data up to $t_{\text{end}}$.
  2. **Phase-Dependent IMU Extraction:**
     * **Phase 1: IMU Calibration (`p_imu->imu_need_init_ = true`):** Copies IMU samples into `meas.imu` to calculate static accelerometer/gyroscope biases and gravity vector alignment.
     * **Phase 2: Map Initialization (`!init_map`):** Pre-appends `imu_last_ptr` (the last IMU reading from the previous scan) to `meas.imu` to ensure continuous IMU integration across scan boundaries before KD-Tree construction.
     * **Phase 3: Active SLAM (`init_map = true`):** Stops copying IMU readings into `meas.imu` inside `sync_packages`. Instead, `sync_packages` acts purely as a time barrier, allowing Point-LIO's continuous-time EKF estimator (`p_imu->Process`) to access `imu_deque` directly (zero-copy).
* **🚀 Architectural Motivations:**
  * **Zero-Copy Memory Efficiency:** In active SLAM (high-rate 200–500 Hz IMU data), bypassing vector allocation and data copying keeps the CPU cache warm and minimizes heap allocations on embedded compute (Jetson Orin NX).
  * **Continuous-Time Point-Wise State Propagation:** Point-LIO does not run a frame-level batch deskew pass (unlike FAST-LIO2). Instead, it propagates the EKF state to each point's exact timestamp $t_i$ during the measurement update, requiring direct, un-drained access to `imu_deque`.
  * **Buffer Cleanup & State Retention:** Pops processed LiDAR scans to prevent memory leaks while holding `lidar_pushed` state across thread yields to avoid re-calculating scan duration.

### Incremental Map Maintenance & Virtual Voxel Spatial Downsampling (`map_incremental`)
* **File/Line Reference:** [laserMapping.cpp:L680-L745](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar/src/laserMapping.cpp#L680-L745)
* **💡 High-Level Analogy:** Imagine placing furniture in a room with a grid floor layout. Before bringing in a new chair, you check if a chair already occupies that exact grid tile. If a chair is already there, you throw the new one away so the room doesn't get cluttered. If the tile is empty (or in a brand new unexplored room), you place the chair down.
* **⚙️ How it Works:** 
  1. **Virtual Voxel Boundary Math:** For each new point $P_i$ in the current scan frame, it calculates the center coordinates (`mid_point`) of a virtual 3D bounding box of side length `filter_size_map_min` (e.g. 0.5m). Note: voxels are NOT stored in memory as data structures; they are virtual mathematical rulers.
  2. **Fast-Path $O(1)$ Distance Shortcut (`points_near[0]`):** Evaluates the single closest existing map point. If it lies further than $\sqrt{3} \times \text{voxel\_size} \approx 1.732 \times \text{voxel\_size}$ (the 3D diagonal of the voxel), it is mathematically impossible for any point to sit inside the voxel. The point bypasses expensive checks and is queued into `PointNoNeedDownsample` for direct map insertion.
  3. **Exact Voxel Occupancy Filter:** If nearby points exist within range, it checks if any point sits strictly within the $\pm 0.5 \times \text{voxel\_size}$ bounding box:
     * **Occupied (`need_add = false`):** A map point already represents that physical voxel. The new point is discarded to save RAM and keep map density uniform.
     * **Vacant (`need_add = true`):** No map point exists inside the voxel. The point is queued into `PointToAdd`.
  4. **Dynamic iKD-Tree Update:** Calls `ikdtree.Add_Points()` to insert new points into the global 3D map tree in $O(\log N)$ time.
* **🚀 Architectural Motivations:**
  * **Bounded RAM & Search Speed:** Prevents infinite point accumulation when a quadruped robot remains stationary or navigates back-and-forth across the same environment.
  * **$O(1)$ Early Exit Optimization:** Uses the $\sqrt{3}$ bounding-box threshold to skip inner loop iterations when mapping unexplored terrain, significantly reducing CPU cycles on Jetson Orin NX.

### World-Frame Point Cloud Publishing & PCD Map Serialization (`publish_frame_world`)
* **File/Line Reference:** [laserMapping.cpp:L760-L810](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar/src/laserMapping.cpp#L760-L810)
* **💡 High-Level Analogy:** Think of `publish_frame_world` as a dual-purpose photo studio. Every frame, it takes a clean snapshot of current transformed points (`feats_down_world`), posts a digital copy to the display board (ROS 2 `/Laser_map` topic for RViz), and if requested, glues the photo into a physical photo album (`pcl_wait_save`) to save to a file folder (`.pcd` files) after accumulating $N$ photos.
* **⚙️ How it Works & Core Concepts:**
  1. **Body Frame vs. World Frame Representation:**
     * **`feats_down_body`**: Stores 3D points expressed relative to the moving **Robot/IMU body center**.
     * **`feats_down_world`**: Stores the exact same physical points from the exact same sub-frame, but transformed into the fixed global **World frame (`camera_init`)** via $P_{\text{world}} = \mathbf{R}_{\text{est}} \cdot P_{\text{body}} + \mathbf{p}_{\text{est}}$.
  2. **Thread Safety & Snapshot Allocation:**
     * Rather than passing global pointer `*feats_down_world` directly into `pcl::toROSMsg()` (which would cause segmentation faults if the main EKF thread resizes `feats_down_world` concurrently), `publish_frame_world` allocates a local, thread-isolated container `laserCloudWorld(size, 1)` to safely copy point coordinates before serialization.
  3. **Periodic PCD Map Accumulation (`pcd_save_en`):**
     * When map saving is enabled (`pcd_save_en = true`), sub-frame points are appended (`+=`) into global accumulator `pcl_wait_save`.
     * Every `pcd_save_interval` frames (e.g. 20 scans), `pcl::PCDWriter::writeBinary()` serializes the cumulative cloud to disk (e.g., `ROOT_DIR/PCD/scans_1.pcd`) and clears `pcl_wait_save`.
  4. **Legacy Throttling Artifacts:**
     * Includes `publish_count -= PUBFRAME_PERIOD;`, a legacy LOAM throttling counter left over from ROS 1 implementations (where `publish_count` was incremented in `imu_cbk` to cap publisher frequency).

### Point-LIO Valid Surface Point Gating & Map Bootstrap (`point_selected_surf`)
* **File/Line Reference:** [Estimator.h:L22](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar/src/Estimator.h#L22), [laserMapping.cpp:L971](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar/src/laserMapping.cpp#L971), [laserMapping.cpp:L1159-L1183](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar/src/laserMapping.cpp#L1159-L1183)
* **💡 High-Level Analogy:** Imagine a quality inspector on an assembly line. Before an incoming component (a LiDAR point) is used to assemble a machine (the EKF pose calculation), the inspector checks whether the component fits a smooth flat surface template (plane fitting against nearest map neighbors). If the component is deformed or floating in thin air, the inspector marks it `false` (throws it out). During initial startup before the factory opens (the very first LiDAR scan), the inspector pauses checks completely (`!init_map`), gathers enough initial raw materials into stock, builds the initial storage template (`ikdtree.Build`), and then starts normal operations.
* **⚙️ How it Works:**
  1. **Binary Gating Mask:** `point_selected_surf` is a global 100,000-element boolean array acting as a validity flag for each point $i$ in a scan frame.
  2. **Plane Residual Evaluation:** For point $i$, 5 nearest neighbors are searched in the ikd-Tree map. If $<5$ neighbors exist, neighbor distance $>5\text{m}$, or plane fitting residual exceeds noise thresholds, `point_selected_surf[i]` is set to `false`. Otherwise, it is marked `true`.
  3. **Observation Matrix Filtering:** During EKF measurement update, only points with `point_selected_surf[i] == true` are used to compute measurement residual $z$ and observation Jacobian $H$.
  4. **Initial Scan Bypass (`!init_map`):** For the first scan(s), since no map points exist in ikd-Tree, EKF matching is bypassed (`continue`). Scans are accumulated into `init_feats_world` to build the initial ikd-Tree spatial index before activating `init_map = true`.
* **🚀 Why it is Used:** Eliminates LiDAR sensor noise, dynamic obstacle clutter, and non-planar outliers from breaking EKF convergence, guaranteeing robust robot state estimation.
* **💻 Minimal Example:**
  ```cpp
  // 1. Reset selection mask per scan frame
  memset(point_selected_surf, true, sizeof(point_selected_surf));

  // 2. Map Bootstrap (Bypasses EKF on startup)
  if (!init_map) {
      if (init_feats_world->size() >= init_map_size) {
          ikdtree.Build(init_feats_world->points);
          init_map = true;
      }
      continue; // Skip residual calculation for initial scans
  }

  // 3. Selective EKF Innovation
  for (int j = 0; j < scan_points; j++) {
      if (point_selected_surf[j]) {
          // Compute point-to-plane residual z & Jacobian H
      }
  }
  ```

---

## ❓ Open Questions & Future Explorations

> [!NOTE]
> This section tracks open questions, design unknowns, and topics for deeper math/algorithm investigation.

* **How does the Kalman Filter state estimation function in this project?**
  * *Context:* Point-LIO declares two Error-State Iterative Kalman Filter instances: `kf_input` (dimension 24) and `kf_output` (dimension 30) defined in [Estimator.h](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar/src/Estimator.h) using the **IKFoM** (Iterative Kalman Filter on Manifolds) framework.
  * *Questions to resolve:*
    * What is the division of labor between `kf_input` and `kf_output`? How do they coordinate?
    * How are the state propagation equations (IMU dynamic model) and their Jacobians mathematically formulated?
    * How does the iterated measurement update step map LiDAR point-to-plane correspondences to update the manifold state vector?

* **How can we monitor IMU and LiDAR buffer occupancy & detect packet loss?**
  * *Context:* Inside [laserMapping.cpp:L1060](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar/src/laserMapping.cpp#L1060), `rclcpp::spin_some(node)` asynchronously pushes messages into `imu_deque` and `lidar_buffer`. If EKF updates lag behind or DDS drops packets, buffers can overflow or accumulate timestamp gaps.
  * *Questions to resolve:*
    * How to inspect `imu_deque.size()` and `lidar_buffer.size()` safely under `mtx_buffer` lock without introducing mutex contention?
    * How to track inter-packet timestamp deltas (dt) in `imu_cbk` and `standard_pcl_cbk` to log warnings when message drop events occur?

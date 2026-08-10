# ⚙️ Hyperparameters & Performance Variables Registry

This registry tracks important configuration variables, thresholds, and hyperparameters that control the performance, speed, and accuracy of navigation and SLAM algorithms.

---

## 🧭 Active Parameters Index

| Parameter | File & Line | Category | Purpose / Impact |
| :--- | :--- | :--- | :--- |
| `PUBFRAME_PERIOD` | [laserMapping.cpp:L37](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar/src/laserMapping.cpp#L37) | QoS & Communication | Legacy frame throttling period (value: `20`). Used to throttle topic publishing frequency relative to incoming IMU rates. |
| `P_init` / `P_init_output` | [laserMapping.cpp:L1008](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar/src/laserMapping.cpp#L1008) | Optimization & Solvers | Initial EKF state error covariance matrix (`0.01`, `0.001`, `0.0001`). Defines initial sensor & state parameter uncertainty. |

---

## 🗄️ Detailed Parameter Catalog

### `PUBFRAME_PERIOD` & `publish_count`
* **File Reference:** [laserMapping.cpp:L37](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar/src/laserMapping.cpp#L37), [laserMapping.cpp:L787](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar/src/laserMapping.cpp#L787)
* **Type & Default Value:** `int` | `20`
* **Category:** `QoS & Communication`
* **⚙️ How it Works:** `imu_cbk` increments `publish_count` per incoming IMU message (+1), while `publish_frame_world` and `publish_frame_body` subtract `PUBFRAME_PERIOD` (-20). In current Point-LIO code, `publish_count` is unused in publishing conditionals, but can be reactivated to throttle topic publishing.
* **🎯 Tuning Impact:**
  * **Increase (e.g. 50):** Reduces ROS 2 topic publishing frequency, lowering network bandwidth and CPU load on visualization clients (RViz).
  * **Decrease (e.g. 5):** Increases publishing frequency up to raw sensor rate for higher visual update responsiveness.

### `P_init` & `P_init_output` (Initial EKF State Covariance)
* **File Reference:** [laserMapping.cpp:L1008-L1019](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/3rdparty/autonomy_stack_go2/src/slam/point_lio_unilidar/src/laserMapping.cpp#L1008-L1019)
* **Type & Default Value:** `Eigen::Matrix<double, 24, 24>` & `Eigen::Matrix<double, 30, 30>` | Diagonal Identity: `0.01`, Pose/Vel blocks: `0.0001`, Bias/Extrinsics blocks: `0.001`
* **Category:** `Optimization & Solvers`
* **⚙️ How it Works:** Initializes the diagonal state error covariance matrix $P$ for the manifold IKFoM models (`kf_input` and `kf_output`). Diagonal values represent the initial uncertainty (variance) of estimated state parameters (position, orientation, velocity, IMU gyro/accel biases, and LiDAR-IMU extrinsic transforms).
* **🎯 Tuning Impact:**
  * **Increase (Higher Initial Variance / Lower Confidence):** EKF places higher trust in initial LiDAR measurements relative to initial state estimates, leading to faster initial pose alignment but higher sensitivity to early sensor noise/outliers.
  * **Decrease (Lower Initial Variance / High Confidence):** EKF places higher trust in initial prior state estimates (assuming zero initial velocity/bias errors). Reduces initial estimation jitter from sensor noise, but causes slow convergence or filter divergence if the actual initial pose or bias is off.



#!/bin/bash

# Configuration
JETSON_IP="192.168.8.122"
JETSON_USER="unitree"
ROBOT_BOARD_IP="192.168.123.161"
L1_LIDAR_IP="192.168.123.20"
L2_HESAI_IP="192.168.123.201" # Default Hesai target IP

echo "=========================================================="
echo "          Go2 Connection & Sensor Diagnostic              "
echo "=========================================================="
echo ""

# 1. Check local connection to Jetson
echo "[1/3] Pinging Onboard Jetson ($JETSON_IP) from Host..."
if ping -c 2 -W 2 "$JETSON_IP" > /dev/null; then
    echo "  --> JETSON IS REACHABLE (ONLINE)"
else
    echo "  --> ERROR: JETSON IS UNREACHABLE (OFFLINE)"
    echo "      Please check your ethernet cables and subnet settings."
    exit 1
fi
echo ""

# 2. Check internal connections THROUGH Jetson
echo "[2/3] Checking internal robot subnets through Jetson SSH..."
ssh -o ConnectTimeout=5 -o StrictHostKeyChecking=no "${JETSON_USER}@${JETSON_IP}" bash -s << EOF
    echo ""
    echo "--- Pinging Robot Board ($ROBOT_BOARD_IP) from Jetson ---"
    if ping -c 2 -W 2 "$ROBOT_BOARD_IP" > /dev/null; then
        echo "  --> ROBOT BOARD IS ONLINE"
    else
        echo "  --> ERROR: ROBOT BOARD IS OFFLINE"
    fi

    echo ""
    echo "--- Pinging L1 LiDAR ($L1_LIDAR_IP) from Jetson ---"
    if ping -c 2 -W 2 "$L1_LIDAR_IP" > /dev/null; then
        echo "  --> L1 LIDAR IS ONLINE"
    else
        echo "  --> L1 LIDAR IS OFFLINE"
    fi

    echo ""
    echo "--- Pinging L2 Hesai XT16 LiDAR ($L2_HESAI_IP) from Jetson ---"
    if ping -c 2 -W 2 "$L2_HESAI_IP" > /dev/null; then
        echo "  --> L2 HESAI XT16 LIDAR IS ONLINE"
    else
        echo "  --> L2 HESAI XT16 LIDAR IS OFFLINE (Check L2 IP address config)"
    fi
EOF
echo ""

# 3. Check ROS 2 / DDS topic status
echo "[3/3] Checking ROS 2 / DDS Topics on Jetson..."
ssh -o ConnectTimeout=5 -o StrictHostKeyChecking=no "${JETSON_USER}@${JETSON_IP}" bash -s << 'EOF'
    # Source ROS 2 environment
    if [ -f /opt/ros/foxy/setup.bash ]; then
        source /opt/ros/foxy/setup.bash
    elif [ -f /opt/ros/humble/setup.bash ]; then
        source /opt/ros/humble/setup.bash
    fi

    if command -v ros2 &> /dev/null; then
        echo "ROS 2 environment successfully sourced."
        echo "Listing active topics (checking for /utlidar/cloud, /utlidar/imu, rt/sportmodestate):"
        echo "--------------------------------------------------------"
        ros2 topic list
        echo "--------------------------------------------------------"
    else
        echo "WARNING: ros2 CLI command not found. Please ensure ROS 2 is installed and sourced."
    fi
EOF

echo ""
echo "Diagnostics complete."

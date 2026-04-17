# ARM Mac Setup (Apple Silicon)

This setup runs the multi-robot stack inside an ARM64 Docker container using ROS Noetic.

## Why this setup

The original project targets Ubuntu 18.04 + ROS Melodic. On Apple Silicon macOS, running a Linux ARM64 container is the most practical route.

## Prerequisites

1. Install Docker Desktop for Mac (Apple Silicon).
2. For GUI tools (Gazebo/RViz), install XQuartz and log out/in after install.
3. Start XQuartz and allow network clients.

## Build the container

From this folder:

```bash
cd /workspaces/ros/arm_mac_setup
# If running from host shell, use your local path:
# cd ~/Documents/ros/arm_mac_setup

docker compose build
```

## Enter container

```bash
docker compose run --rm ros-arm64 bash
```

Inside the container, your workspace root is:

```bash
/workspaces/ros
```

## Bootstrap catkin workspace

Inside container:

```bash
cd /workspaces/ros
chmod +x arm_mac_setup/scripts/*.sh
./arm_mac_setup/scripts/bootstrap_catkin_ws.sh
```

## Build

Inside container:

```bash
cd /workspaces/ros
./arm_mac_setup/scripts/build_catkin_ws.sh
source catkin_ws/devel/setup.bash
```

## Run example

Inside container after sourcing:

```bash
roslaunch multi_robot_simulation mav_sim_powerplant_three.launch
```

In additional container shells:

```bash
source /opt/ros/noetic/setup.bash
source /workspaces/ros/catkin_ws/devel/setup.bash
roslaunch multi_robot_global_planner mrp_global_planner_powerplant.launch
```

## Notes and limits on macOS ARM

1. Some upstream dependencies may have partial Noetic/ARM support. Build may require package-by-package fixes.
2. Gazebo in X11 on macOS is slower than native Linux.
3. If a package is unavailable as `ros-noetic-*`, build from source in `catkin_ws/src`.
4. For multi-machine ROS, set `ROS_MASTER_URI` and `ROS_IP` exactly as in upstream docs.

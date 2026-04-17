#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
WS_DIR="${ROOT_DIR}/catkin_ws"
SRC_DIR="${WS_DIR}/src"

mkdir -p "${SRC_DIR}"

link_repo() {
  local repo_name="$1"
  local src_path="${ROOT_DIR}/${repo_name}"
  local dst_path="${SRC_DIR}/${repo_name}"

  if [[ ! -d "${src_path}" ]]; then
    echo "[WARN] Missing repo: ${src_path}"
    return 0
  fi

  rm -rf "${dst_path}"
  ln -s "${src_path}" "${dst_path}"
  echo "[OK] Linked ${repo_name}"
}

link_repo "multi_robot_coordination"
link_repo "pose_graph_backend"
link_repo "vins_client_server"
link_repo "voxblox_multi_agent"

# Some ARM Noetic apt repos do not provide tf_conversions; build it from source.
if [[ ! -d "${SRC_DIR}/geometry" ]]; then
  git clone --depth 1 --branch noetic-devel https://github.com/ros/geometry.git "${SRC_DIR}/geometry"
fi

source /opt/ros/noetic/setup.bash

if [[ ! -f "${WS_DIR}/.catkin_tools/profiles/default/config.yaml" ]]; then
  catkin init --workspace "${WS_DIR}"
fi

catkin config --workspace "${WS_DIR}" --extend /opt/ros/noetic
catkin config --workspace "${WS_DIR}" --cmake-args \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_CXX_FLAGS=-Wno-error=class-memaccess\ -Wno-error=deprecated-copy
catkin config --workspace "${WS_DIR}" --merge-devel

# Ignore known unused package from upstream instructions.
if [[ -d "${SRC_DIR}/mav_control_rw/mav_linear_mpc" ]]; then
  touch "${SRC_DIR}/mav_control_rw/mav_linear_mpc/CATKIN_IGNORE"
fi

# Remove packages known to create conflicts in this stack.
rm -rf "${SRC_DIR}/ewok/catkin_simple" || true
rm -rf "${SRC_DIR}/ewok/mav_comm" || true
rm -rf "${SRC_DIR}/ewok/rotors_simulator" || true
# Keep only the multi-agent voxblox fork to avoid package-name collisions.
rm -rf "${SRC_DIR}/voxblox" || true

# Patch legacy dependencies for modern ARM/GCC toolchains.
AGAST_CMAKE="${SRC_DIR}/ethzasl_brisk/agast/CMakeLists.txt"
if [[ -f "${AGAST_CMAKE}" ]]; then
  sed -i 's/-Wextra -Wall -Werror -pedantic/-Wextra -Wall -pedantic/' "${AGAST_CMAKE}"
fi

POSE_GRAPH_CMAKE="${SRC_DIR}/vins_client_server/pose_graph/CMakeLists.txt"
if [[ -f "${POSE_GRAPH_CMAKE}" ]]; then
  sed -i '/-mssse3/d' "${POSE_GRAPH_CMAKE}"
fi

# Skip optional/demo packages that are not required for the core planner stack.
for pkg in \
  "${SRC_DIR}/ethzasl_brisk/brisk_ros_demo" \
  "${SRC_DIR}/ewok/ewok_optimization" \
  "${SRC_DIR}/ewok/ewok_ring_buffer" \
  "${SRC_DIR}/mav_control_rw/mav_control_interface" \
  "${SRC_DIR}/rotors_simulator/rotors_hil_interface"; do
  if [[ -d "${pkg}" ]]; then
    touch "${pkg}/CATKIN_IGNORE"
  fi
done

echo "[DONE] Workspace prepared at ${WS_DIR}"

#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
WS_DIR="${ROOT_DIR}/catkin_ws"
SRC_DIR="${WS_DIR}/src"

source /opt/ros/noetic/setup.bash

if [[ ! -d "${WS_DIR}" ]]; then
  echo "[ERROR] Missing workspace: ${WS_DIR}"
  echo "Run scripts/bootstrap_catkin_ws.sh first."
  exit 1
fi

# Re-apply workspace hygiene and ARM patches in case dependencies were updated.
"${ROOT_DIR}/arm_mac_setup/scripts/bootstrap_catkin_ws.sh"

# Remove duplicate package trees that break rosdep/catkin package discovery.
rm -rf "${SRC_DIR}/ewok/catkin_simple" || true
rm -rf "${SRC_DIR}/ewok/mav_comm" || true
rm -rf "${SRC_DIR}/ewok/rotors_simulator" || true
rm -rf "${SRC_DIR}/voxblox" || true

# Pull and install missing rosdep dependencies where available.
rosdep update || true
rosdep install --from-paths "${WS_DIR}/src" --ignore-src -r -y || true

catkin build --workspace "${WS_DIR}" --continue-on-failure

echo "[DONE] Build finished. To use it: source ${WS_DIR}/devel/setup.bash"

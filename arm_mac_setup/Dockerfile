FROM ros:noetic-ros-base-focal

SHELL ["/bin/bash", "-c"]
ENV DEBIAN_FRONTEND=noninteractive

# Core tooling + ROS deps adapted from melodic instructions to noetic naming.
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    ca-certificates \
    clang-format \
    git \
    libatlas-base-dev \
    libglm-dev \
    libgoogle-glog-dev \
    liblapacke-dev \
    libnlopt-dev \
    libode-dev \
    libompl-dev \
    libopenexr-dev \
    libsuitesparse-dev \
    libv4l-dev \
    net-tools \
    protobuf-compiler \
    python3-catkin-tools \
    python3-matplotlib \
    python3-numpy \
    python3-osrf-pycommon \
    python3-pip \
    python3-rosdep \
    python3-wstool \
    ros-noetic-hector-gazebo-plugins \
    ros-noetic-cv-bridge \
    ros-noetic-angles \
    ros-noetic-joy \
    ros-noetic-image-transport \
    ros-noetic-interactive-markers \
    ros-noetic-mavros \
    ros-noetic-mavros-extras \
    ros-noetic-octomap-ros \
    ros-noetic-pcl-conversions \
    ros-noetic-pcl-ros \
    ros-noetic-rviz \
    ros-noetic-sophus \
    && rm -rf /var/lib/apt/lists/*

RUN rosdep init || true

WORKDIR /workspaces

# Convenience shell setup for interactive sessions.
RUN echo "source /opt/ros/noetic/setup.bash" >> /root/.bashrc

CMD ["bash"]

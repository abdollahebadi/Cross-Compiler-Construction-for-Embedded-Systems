#!/usr/bin/env bash
# =============================================================================
# Part 0 — Host Setup
# 01-install-deps.sh
#
# Installs all required dependencies and sets up Docker with multi-architecture
# support for cross-compiled binary testing on an Ubuntu 24.04 LTS host.
#
# This script covers:
#   - All build tool prerequisites for Parts 1-4
#   - Docker Engine (from the official Docker repository)
#   - QEMU user-mode emulation for ARM/AArch64 binary testing
#   - Docker Buildx multi-platform build support
#
# Usage:
#   chmod +x 01-install-deps.sh
#   ./01-install-deps.sh
#
# Reference: Part 0, Chapter 2 — Setting Up the Development Environment
#
# Tested on: Ubuntu 24.04 LTS (Noble Numbat)
# =============================================================================

set -e

echo ""
echo "================================================================="
echo " Cross-Compiler Construction for Embedded Systems"
echo " Host Environment Setup"
echo "================================================================="
echo ""

# =============================================================================
# SECTION 1 — BUILD TOOL PREREQUISITES
# =============================================================================

echo "===> [1/4] Installing build tool prerequisites..."

sudo apt-get update

sudo apt-get install -y \
    build-essential \
    gcc \
    g++ \
    gperf \
    bison \
    flex \
    texinfo \
    help2man \
    make \
    libncurses5-dev \
    python3-dev \
    python3-pip \
    autoconf \
    automake \
    libtool \
    libtool-bin \
    gawk \
    wget \
    bzip2 \
    xz-utils \
    unzip \
    patch \
    libstdc++6 \
    rsync \
    git \
    meson \
    ninja-build \
    cmake \
    file \
    curl \
    ca-certificates \
    gnupg \
    lsb-release \
    libssl-dev \
    libgmp-dev \
    libmpfr-dev \
    libmpc-dev \
    zlib1g-dev

echo "===> Build tool prerequisites installed."
echo ""

# =============================================================================
# SECTION 2 — WORKSPACE DIRECTORY STRUCTURE
# =============================================================================

echo "===> [2/4] Creating workspace directory structure..."

# All cross-compiler work lives under ~/cross
# This mirrors the structure used throughout the book
mkdir -p ~/cross/src        # Downloaded source tarballs
mkdir -p ~/cross/build      # Out-of-tree build directories
mkdir -p ~/cross/x-tools    # Installed toolchain output
mkdir -p ~/cross/sysroot    # Target sysroot

echo "===> Workspace directories created:"
echo "       ~/cross/src       — source tarballs"
echo "       ~/cross/build     — build directories"
echo "       ~/cross/x-tools   — toolchain output"
echo "       ~/cross/sysroot   — target sysroot"
echo ""

# =============================================================================
# SECTION 3 — DOCKER ENGINE
# =============================================================================

echo "===> [3/4] Installing Docker Engine..."

# Remove any old or distribution-packaged Docker installations
# The Ubuntu default package (docker.io) lags behind and can cause issues
sudo apt-get remove -y docker docker-engine docker.io containerd runc 2>/dev/null || true

# Add Docker's official GPG key
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | \
    sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg

# Add the official Docker repository
echo \
    "deb [arch=$(dpkg --print-architecture) \
    signed-by=/etc/apt/keyrings/docker.gpg] \
    https://download.docker.com/linux/ubuntu \
    $(lsb_release -cs) stable" | \
    sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

sudo apt-get update

# Install Docker Engine, CLI, containerd, and the buildx and compose plugins
sudo apt-get install -y \
    docker-ce \
    docker-ce-cli \
    containerd.io \
    docker-buildx-plugin \
    docker-compose-plugin

# Add the current user to the docker group so Docker can be run without sudo
# Note: this is a security tradeoff — docker group membership is equivalent
# to passwordless sudo for Docker operations. Acceptable in a VM environment.
sudo usermod -aG docker "$USER"

echo "===> Docker Engine installed."
echo ""

# =============================================================================
# SECTION 4 — MULTI-ARCHITECTURE SUPPORT
# =============================================================================

echo "===> [4/4] Enabling multi-architecture support (QEMU + binfmt_misc)..."

# Apply the docker group membership without requiring a full logout
# newgrp spawns a subshell — we use sg to run subsequent docker commands
# in the context of the docker group within this script
sg docker -c "

    # Verify Docker daemon is running
    docker run hello-world > /dev/null 2>&1 && \
        echo '    Docker daemon: OK' || \
        echo '    Docker daemon: FAILED — check service status'

    # Register QEMU user-mode interpreters for all supported architectures
    # via binfmt_misc. This allows the kernel to transparently hand off
    # ARM, AArch64, RISC-V and other foreign ELF binaries to the correct
    # QEMU translator at execution time.
    #
    # What binfmt_misc does:
    #   When the kernel encounters a binary it cannot execute natively,
    #   it checks the binfmt_misc registry. If a matching entry exists,
    #   it invokes the registered interpreter instead of failing.
    #   The tonistiigi/binfmt container registers QEMU for all ARM variants.
    docker run --privileged --rm tonistiigi/binfmt --install all

    # Create a Docker Buildx builder instance with multi-platform support
    # This is the build driver used in the toolchain containerisation chapters
    docker buildx create --name multiarch-builder --use 2>/dev/null || \
        docker buildx use multiarch-builder

    # Bootstrap the builder and verify ARM support is active
    docker buildx inspect --bootstrap

    echo ''
    echo '    Verifying multi-architecture support...'

    # Run a minimal ARMv7-A container to confirm ARM binary execution works
    ARMV7_RESULT=\$(docker run --rm --platform linux/arm/v7 \
        arm32v7/ubuntu:24.04 uname -m 2>/dev/null || echo 'FAILED')

    # Run a minimal AArch64 container to confirm AArch64 binary execution works
    AARCH64_RESULT=\$(docker run --rm --platform linux/arm64 \
        arm64v8/ubuntu:24.04 uname -m 2>/dev/null || echo 'FAILED')

    echo \"    ARMv7-A (arm32v7): \$ARMV7_RESULT\"
    echo \"    AArch64 (arm64v8): \$AARCH64_RESULT\"

    if [ \"\$ARMV7_RESULT\" = 'armv7l' ] && [ \"\$AARCH64_RESULT\" = 'aarch64' ]; then
        echo '    Multi-architecture support: OK'
    else
        echo '    Multi-architecture support: FAILED — see above for details'
        echo '    Try re-running: docker run --privileged --rm tonistiigi/binfmt --install all'
    fi
"

# =============================================================================
# DONE
# =============================================================================

echo ""
echo "================================================================="
echo " Setup complete."
echo ""
echo " Directory structure:"
echo "   ~/cross/src       — place source tarballs here"
echo "   ~/cross/build     — out-of-tree builds go here"
echo "   ~/cross/x-tools   — toolchain output lands here"
echo "   ~/cross/sysroot   — target sysroot lives here"
echo ""
echo " IMPORTANT: Docker group membership requires a fresh login to"
echo " take effect for your normal shell sessions. Either log out and"
echo " back in, or run: newgrp docker"
echo ""
echo " Next step: Part 0, Chapter 2 — proceed to snapshot your VM."
echo "================================================================="
echo ""

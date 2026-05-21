# Cross-Compiler Construction for Embedded Systems
## Companion Code Repository

[![Book on Leanpub](https://img.shields.io/badge/Book-Leanpub-orange)](https://leanpub.com/cross-compilerconstructionforembeddedsystemsahands-onguidewithgccclanganddocker)
[![License](https://img.shields.io/badge/License-MIT-blue)](LICENSE)
[![Author](https://img.shields.io/badge/Author-Abdollah%20Ebadi-green)](https://abdollahebadi.github.io)

This repository contains all build scripts, Dockerfiles, crosstool-NG configurations, and toolchain verification scripts from **Cross-Compiler Construction for Embedded Systems** — ARM Systems Programming Series, Book 1.

Every script is organised to mirror the book's chapter structure exactly. In chapters with multiple scripts, numeric prefixes enforce the correct execution order. In chapters with a single script, the file is named descriptively without a prefix.

---

## 📖 The Book

**Cross-Compiler Construction for Embedded Systems**
*A Hands-On Guide with GCC, Clang, and Docker*

> You have used a cross-compiler. But have you ever built one? This book takes you from first principles to a production-matched, containerised GCC and Clang toolchain — the hands-on deep-dive that the embedded Linux world has been missing.

🛒 **Available on Leanpub:** https://leanpub.com/cross-compilerconstructionforembeddedsystemsahands-onguidewithgccclanganddocker

---

## 🎯 Target Hardware

| Board | SoC | Architecture | Triple |
| --- | --- | --- | --- |
| TinkerBoard S R2.0 | Rockchip RK3288 | ARMv7-A, 32-bit | `arm-linux-gnueabihf` |
| Raspberry Pi 4 | Broadcom BCM2711 | ARMv8-A, 64-bit | `aarch64-linux-gnu` |
| BeagleBone Black | TI AM335x | ARMv7-A, 32-bit | `arm-linux-gnueabihf` |

> **No hardware?** Chapter 2 of Part 0 in the book walks through setting up a Docker-based ARM testing environment so you can run cross-compiled binaries without a physical board.

---

## 📁 Repository Structure

The repository mirrors the book's part and chapter structure. Part folders are named descriptively since there are only five of them. Chapter folders use number-only names (`ch01`, `ch02` etc.) for brevity — the book is the reference for what each chapter covers.

Scripts are named descriptively when a chapter folder contains a single script. When a chapter folder contains multiple scripts that must be run in sequence, a numeric prefix (`01-`, `02-` etc.) enforces the correct execution order.

```
cross-compiler-construction/
│
├── part0-foundations/
│   └── ch02/
│       └── install-deps.sh
│
├── part1-crosstool-ng/
│   ├── ch03/
│   │   └── armv7-tinkerboard.config
│   └── ch04/
│       └── inspect-sysroot.sh
│
├── part2-manual-gcc/
│   ├── ch02/
│   │   ├── 01-build-binutils.sh
│   │   ├── 02-build-gcc-stage1.sh
│   │   ├── 03-build-glibc-headers.sh
│   │   ├── 04-build-gcc-stage2.sh
│   │   └── 05-build-glibc-full.sh
│   ├── ch03/
│   │   ├── 01-build-binutils.sh
│   │   ├── 02-build-gcc-stage1.sh
│   │   ├── 03-build-musl-headers.sh
│   │   ├── 04-build-gcc-stage2.sh
│   │   └── 05-build-musl-full.sh
│   └── ch04/
│       └── armv8-rpi4-musl.config
│
├── part3-clang-llvm/
│   ├── ch02/
│   │   └── build-llvm.sh
│   └── ch03/
│       └── build-kernel-clang.sh
│
├── part4-docker/
│   ├── ch02/
│   │   ├── Dockerfile.armv7-gcc
│   │   └── Dockerfile.armv8-gcc
│   └── ch03/
│       └── Dockerfile.clang
│
└── part5-deployment/
    ├── ch04/
    │   └── Dockerfile.target
    └── ch07/
        └── build-base-image.sh
```

---

## 🚀 Getting Started

### Prerequisites

All builds in this book are performed on an **Ubuntu 24.04 LTS** host inside a KVM virtual machine — see Part 0, Chapter 2 of the book for the full rationale and VM configuration guide.

Run the host setup script to install all required build dependencies, create the workspace directory structure, install Docker Engine, and enable multi-architecture ARM support:

```bash
cd part0-foundations/ch02/
chmod +x install-deps.sh
./install-deps.sh
```

Full setup instructions including VM configuration, the `~/cross/` directory structure, and a walkthrough of what the script does at each step are covered in **Part 0, Chapter 2** of the book.

### Directory Structure Convention

All builds use a consistent directory layout under `~/cross/`:

```
~/cross/
├── src/          ← downloaded source tarballs
├── build/        ← out-of-tree build directories
├── x-tools/      ← installed toolchain output
└── sysroot/      ← target sysroot
```

---

## 📋 How to Use This Repository

Each script corresponds directly to a step in the book. In chapter folders with multiple scripts, the numeric prefix tells you the execution order:

```bash
# Example: Part 2, Chapter 2 — ARMv7-A manual GCC build
cd part2-manual-gcc/ch02/

./01-build-binutils.sh
./02-build-gcc-stage1.sh
./03-build-glibc-headers.sh
./04-build-gcc-stage2.sh
./05-build-glibc-full.sh
```

In chapter folders with a single script, just run it directly:

```bash
# Example: Part 0, Chapter 2 — host setup
cd part0-foundations/ch02/
./install-deps.sh
```

> **Important:** Do not skip steps or run them out of order. The three-stage GCC bootstrap has strict ordering requirements — each script depends on the output of the previous one. The book explains why at each stage.

---

## 🔧 Toolchains Built

By following the book and running the scripts in this repository you will have built:

- **ARMv7-A GCC toolchain** — generic, glibc 2.28, targets TinkerBoard S R2.0 and BeagleBone Black
- **ARMv8-A GCC toolchain** — CPU-specific (Cortex-A72), musl, targets Raspberry Pi 4
- **Clang/LLVM cross-compiler** — reusing the GCC sysroot, targets both ARM boards
- **Containerised versions** of all three toolchains via Docker, versioned and distributable

---

## 🏗️ Parts Overview

| Part | Topic | Key Output |
| --- | --- | --- |
| Part 0 | Foundations + host setup | Working build environment |
| Part 1 | Crosstool-NG | Automated ARMv7-A toolchain |
| Part 2 | Manual GCC | Hand-built GCC toolchains for ARMv7-A and ARMv8-A |
| Part 3 | Clang/LLVM | Clang cross-compiler for both targets |
| Part 4 | Docker | Containerised, versioned toolchains |
| Part 5 | Where to Go Next | — |

---

## ✍️ Author

**Abdollah Ebadi** — Software and embedded systems engineer with 17+ years of experience across robotics, IoT, mobile development, and low-level systems programming.

- 🌐 Website: https://abdollahebadi.github.io
- 📚 Book: https://leanpub.com/cross-compilerconstructionforembeddedsystemsahands-onguidewithgccclanganddocker

---

## 📄 License

The code in this repository is licensed under the **MIT License** — see the [LICENSE](LICENSE) file for details.

The book content itself is copyright © 2026 Abdollah Ebadi. All rights reserved.

---

## 🤝 Contributing

Found an error in a script? Have a suggestion? Open an issue or submit a pull request. If you find a bug that corresponds to an error in the book itself, please mention the part and chapter so it can be tracked and fixed in the next update.

---

*ARM Systems Programming Series — Book 1*

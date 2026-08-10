---
name: code-formatter
description: Standardized ROS 2 C++ code style and automatic formatting rules for this project.
---

# ROS 2 Code Formatter Skill

This skill enforces the official **ROS 2 C++ Code Style** across all C++ packages in this workspace.

---

## 🎨 ROS 2 Style Guidelines

1. **Indentation:** 2 spaces (never use tabs).
2. **Column Limit:** 120 characters per line.
3. **Naming Conventions:**
   - **Functions & Methods:** `snake_case` (e.g., `sync_packages()`, `publish_frame_world()`).
   - **Variables & Fields:** `snake_case` (e.g., `lidar_end_time`, `imu_deque`).
   - **Types & Classes:** `PascalCase` (e.g., `MeasureGroup`, `ImuProcess`).
   - **Constants & Enums:** `ALL_CAPS` (e.g., `MOV_THRESHOLD`).
4. **Pointer Alignment:** `PointerAlignment: Left` (e.g., `PointCloudXYZI::Ptr ptr`).
5. **Brace Style:** `Allman` or `Attach` (Standard ROS 2 uses attached braces `{` on same line for functions/classes).
6. **Consecutive Assignments Alignment:** `AlignConsecutiveAssignments: Consecutive` (aligns `=` signs vertically across consecutive assignment lines).

---

## ⚙️ Project `.clang-format` Config

To format any C++ source file automatically using this standard, run:
```bash
clang-format -i path/to/file.cpp
```

A standard `.clang-format` file is maintained at the repository root.

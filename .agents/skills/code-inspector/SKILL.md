---
name: code-inspector
description: Use when the user wants to inspect, walk through, or analyze a source code file or module.
---

# Code Inspector Skill

This skill guides the agent through systematic, non-overwhelming code walkthroughs. It is optimized for a user who knows C++ basics but wants to learn advanced patterns, and prefers a guided, step-by-step exploration without giant automatic summaries.

---

## 🔍 Core Execution Workflow

### Step 1: Initial Scan & Dependencies (No Summary)
When the user asks to inspect a file (e.g. `laserMapping.cpp`):
1. **Identify and Scan Dependencies first:** Check the `#include` directives and local helper imports. For each dependency, state **clearly** what its purpose is in the context of the program (e.g., `"Uses Estimator.h for Iterative Kalman Filtering"` or `"Uses Eigen/Geometry for coordinate transformations"`).
2. **Identify Topics of Interest:** List specific aspects found in the file:
   * **Advanced C++ Techniques:** (e.g., smart pointers, concurrency, template structs, STL algorithms).
   * **ROS 2 Mechanics:** (e.g., QoS profiles, callback groups, custom message definitions).
   * **SLAM/Math Algorithms:** (e.g., point cloud downsampling, covariance estimation, ICP).
   * **Hyperparameters/Variables:** (e.g., filter sizes, thresholds).
3. **Present the Menu:** Show this list/menu to the user. **DO NOT** generate a high-level summary or describe how the whole file works.
4. **Ask for Guidance:** Ask the user: *"Which dependency, concept, or section/function would you like to start reading?"*

### Step 2: User-Guided Walkthrough
* Let the user guide which sections or line ranges of the file to show.
* When presenting code blocks:
  * Keep the snippet length reasonable (typically 20–50 lines).
  * Focus explanations on *why* a specific trick/command is used (e.g., why a template is used, why a particular STL algorithm was selected, why a filter is applied).
  * Avoid dry line-by-line syntax translations; explain the logic and design intent.

### Step 3: Enforcing the Shallow-Depth Boundary
When the code calls a class or function defined in an external file (e.g., calling a method of the `Estimator` class or a function in `preprocess.cpp`):
1. **Explain the Interface Only:** State:
   * What the class or function is for (its high-level responsibility).
   * The inputs (arguments) and their physical/logical meaning.
   * The outputs (returns/mutations).
2. **Do NOT Drill Down:** Do not show the implementation code of that external function, and do not explain its internal steps unless the user explicitly requests to *"drill down into [function name]"*.

---

## 📝 Learning & Parameter Hooks
* If the user says they want to save a concept or technique you discussed, guide them to trigger the **`learning-journal`** skill (e.g. by saying *"Let's ingest this concept into the journal"* or when they say *"ingest previous concept"*).
* If you encounter an important parameter, threshold, or performance-affecting variable, guide the user to log it using the **`parameter-tracker`** skill.

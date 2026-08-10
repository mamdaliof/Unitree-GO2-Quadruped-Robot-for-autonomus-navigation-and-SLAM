---
name: parameter-tracker
description: Use when a performance parameter, threshold, or configuration variable is identified or updated during code walkthroughs.
---

# Parameter Tracker Skill

This skill manages the Hyperparameters & Performance Variables Registry in [hyperparameters_registry.md](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/docs/learning/hyperparameters_registry.md). It formats and logs key variables controlling algorithm speed, accuracy, and resource usage.

---

## 🛠️ Ingestion & Formatting Workflow

When a hyperparameter is identified for logging:

### Step 1: Gather Parameter Properties
Extract the following details from the code:
1. **Name:** Exact variable name (e.g., `filter_size_surf`, `MAX_ITERATION`).
2. **File & Line Reference:** File path and line number where defined/loaded.
3. **Type & Default Value:** The variable type and its default value in code or config.
4. **Category:** Choose one of the following:
   * `Filtering & Downsampling` (e.g. voxel grids, point reductions)
   * `Optimization & Solvers` (e.g. iteration limits, convergence thresholds)
   * `Hardware Limits` (e.g. buffer sizes, max range)
   * `QoS & Communication` (e.g. queue depth, DDS settings)
5. **Tuning Impact:** The trade-offs when increasing or decreasing the parameter:
   * *Increasing* -> Speed vs. Accuracy effect.
   * *Decreasing* -> Speed vs. Accuracy effect.

### Step 2: Format the Detailed Entry
Create a detailed entry using the following template:

```markdown
### `[PARAMETER_NAME]`
* **File Reference:** `path/to/file:L123`
* **Type & Default Value:** `[Type]` | `[Default Value]`
* **Category:** `[Category]`
* **🎯 Tuning Impact:**
  * **Increase:** e.g., Higher accuracy/density, but increases computational load and latency.
  * **Decrease:** e.g., Reduces CPU load and speeds up matching, but lowers estimation accuracy.
```

### Step 3: Update the Registry File
1. Read [hyperparameters_registry.md](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/docs/learning/hyperparameters_registry.md).
2. Check if the parameter already exists in the detailed catalog:
   * **If new:**
     * Append the detailed entry at the bottom of the file.
     * Add a row for the parameter to the **🧭 Active Parameters Index** table. (If the table doesn't exist yet, initialize it under the header).
   * **If existing:**
     * Replace the old detailed entry with the updated information.
     * Update the default value or short impact summary in the index table.
3. Write the updated content back to the file.
4. Tell the user: *"Successfully registered parameter '[PARAMETER_NAME]' in your hyperparameters registry."* (Keep it short, do not re-paste details).

---

## 📋 Table Initialization Template
If initializing the Active Parameters Index table for the first time, use this header:

```markdown
| Parameter Name | Target Node/File | Category | Default Value | Short Tuning Trade-off |
| :--- | :--- | :--- | :--- | :--- |
| `[PARAMETER_NAME]` | `[file_basename]` | `[Category]` | `[Default]` | `[Short summary of impact]` |
```

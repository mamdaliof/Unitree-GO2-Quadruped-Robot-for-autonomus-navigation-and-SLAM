---
name: learning-journal
description: Use when the user wants to explain, save, or ingest a C++ concept, ROS 2 mechanic, or algorithm, or when they say "ingest previous concept".
---

# Learning Journal Skill

This skill manages the Personal Learning Journal in [personal_learning.md](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/docs/learning/personal_learning.md). It ensures explanations of C++ techniques, ROS 2 mechanics, and robotics math are structured, clear, and tailored to a developer with basic C++ knowledge.

---

## 🛠️ Ingestion & Formatting Workflow

When the user says **"ingest previous concept"** (or requests to save a concept):

### Step 1: Identify the Concept
Look at the immediate conversation history and extract the concept discussed (e.g., `std::move`, `callback groups`, `Iterative Extended Kalman Filter`).

### Step 2: Categorize the Concept
Determine which section of [personal_learning.md](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/docs/learning/personal_learning.md) it belongs to:
1. **Advanced C++ Concepts**
2. **ROS 2 Framework & DDS Mechanics**
3. **SLAM & Robotics Algorithms**

### Step 3: Format the Explanation
Write a clean, structured entry using the following template:

```markdown
### [Concept Name]
* **File/Line Reference:** `path/to/file.cpp:L123`
* **💡 High-Level Analogy:** A simple, real-world analogy explaining the concept (e.g., comparing `std::move` to handing over the keys of a box rather than copying the box).
* **⚙️ How it Works:** A simple breakdown of the programming or mathematical mechanics.
* **🚀 Why it is Used:** The engineering rationale (e.g., avoids expensive copies, guarantees thread safety, reduces latency).
* **💻 Minimal Example:**
  ```cpp
  // A minimal, readable code snippet showing the pattern
  ```
```

### Step 4: Append to Journal
1. Read [personal_learning.md](file:///home/mamdaliof/Documents/GitHub/mamdaliof-obsidian/02-Projects/learning-factory-project/docs/learning/personal_learning.md).
2. Locate the corresponding section header.
3. Append the formatted entry under that section (replacing the placeholder if it's the first entry).
4. Update the **🗺️ Topics Map** at the top of the file to include a wikilink to the new concept (e.g., `* [[#Concept Name]]`).
5. Write the updated content back to the file.
6. Tell the user: *"Successfully ingested the concept '[Concept Name]' into your personal learning journal."* (Keep it short, do not re-paste the explanation).

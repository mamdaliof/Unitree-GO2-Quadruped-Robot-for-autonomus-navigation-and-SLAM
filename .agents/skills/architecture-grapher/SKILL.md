---
name: architecture-grapher
description: Generates, updates, and maintains comprehensive, explainable Mermaid architecture diagrams (state machines, multithreading sequence graphs, component topologies) with standardized styling.
---

# `architecture-grapher` Skill

Use this skill whenever the user requests a visualization of code architecture, multithreading behavior, state machines, or ROS 2/IPC communication graphs. 

## Core Principles

1. **Abstraction Guidelines**: Select the right graph level based on the user's request:
   - System-level topics / IPC -> `ros2-topic-graph.md`
   - Data flow and thread synchronization -> `multithreading-sequence-graph.md`
   - End-to-end algorithmic pipeline -> `state-machine-graph.md`
   - Deep dive into function logic -> `detailed-call-graph.md`

2. **Mandatory Legend Rule**: EVERY generated diagram MUST include a visual legend explaining shapes, colors, and arrow types using the provided standardization classes. See `references/legend-and-styling-standards.md`.

3. **Explanation Levels**: Tailor natural language explanations to the user's request:
   - **No specific request (Default)**: Keep it extremely brief; just mention what each block does in a few words inside the node label.
   - **"Block explain"**: Add brief natural language explanations *inside* the diagram blocks to clarify what the code is doing.
   - **"Complete explain"**: Keep the graph clean but write a detailed, separate written guide *outside* the graph to explain the flow comprehensively.

4. **Parameter Annotation Rule**: Algorithmic nodes should explicitly list controlling configuration parameters (e.g., YAML keys, CLI args, or config macros) if applicable.

5. **Code Accuracy Check**: ALWAYS verify the logic against the source code before rendering. Ensure loops, early returns (`return;`), threading constructs (locks, condition variables), and event dispatching logic accurately reflect the codebase you are analyzing. *Do not guess; read the code.*

6. **Mermaid Syntax Rules**: Link text and labels containing parentheses `()` or brackets `[]` MUST be wrapped in double quotes `""` to prevent Mermaid parsing errors (e.g., `Node["Callback()"]`).

## Available Reference Templates
Before generating a graph, read the corresponding reference file to understand the expected layout, abstraction level, and styling requirements:
- `references/legend-and-styling-standards.md`
- `references/ros2-topic-graph.md`
- `references/multithreading-sequence-graph.md`
- `references/state-machine-graph.md`
- `references/detailed-call-graph.md`

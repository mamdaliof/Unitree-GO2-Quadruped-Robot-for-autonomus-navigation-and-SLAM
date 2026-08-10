# Legend and Styling Standards

To maintain visual consistency across all generated architecture graphs, ALWAYS append this CSS class definition block at the top of your Mermaid graph, and use the provided classes for your nodes.

## CSS Class Definitions (Insert at top of graph)

```mermaid
%% Standardized Architecture Graph Styling
classDef nodeStyle fill:#f9f9f9,stroke:#333,stroke-width:2px,color:#333
classDef subStyle fill:#e1f5fe,stroke:#0288d1,stroke-width:2px,color:#000
classDef pubStyle fill:#fff3e0,stroke:#f57c00,stroke-width:2px,color:#000
classDef cbStyle fill:#e8f5e9,stroke:#388e3c,stroke-width:2px,color:#000
classDef msgStyle fill:#f3e5f5,stroke:#7b1fa2,stroke-width:2px,color:#000
classDef paramStyle fill:#fff9c4,stroke:#fbc02d,stroke-width:2px,color:#000
classDef navStyle fill:#eceff1,stroke:#607d8b,stroke-width:2px,color:#000
classDef waitState fill:#ffebee,stroke:#d32f2f,stroke-width:2px,color:#000,stroke-dasharray: 5 5
```

## Node Classification Guidelines

*   **`nodeStyle` (Default Grey/White):** Use for standard executable nodes, core algorithms, primary loops, or generic processes.
*   **`subStyle` (Light Blue):** Use for Data Ingestion, Inputs, Subscribers, or Incoming API Sockets.
*   **`pubStyle` (Light Orange):** Use for Data Outputs, Publishers, or Outgoing API Responses.
*   **`cbStyle` (Light Green):** Use for Event Handlers, Middleware Callbacks, or Interrupt Service Routines.
*   **`msgStyle` (Light Purple):** Use for Data Structures, Message Definitions, or Shared Memory Buffers/Queues.
*   **`paramStyle` (Light Yellow):** Use for Configuration Parameters, YAML loaded variables, or dynamic configuration nodes.
*   **`navStyle` (Blue Grey):** Use for External Dependencies, Downstream Systems, Hardware Drivers, or OS-level components outside the immediate module scope.
*   **`waitState` (Light Red, Dashed):** Use for Blocking calls, `sleep()` / `yield()` states, early return loops (e.g. `return;` waiting for more data), or thread synchronization blocks waiting on condition variables.

## Required Legend Subgraph

At the bottom of every graph, you MUST include a legend subgraph so the user understands the colors.

```mermaid
subgraph Legend ["🎨 Legend"]
    direction TB
    L1["Executable / Core Logic"]:::nodeStyle
    L2["Inputs / Subscribers"]:::subStyle
    L3["Outputs / Publishers"]:::pubStyle
    L4["Event Handlers / Callbacks"]:::cbStyle
    L5["Data Structures / Buffers"]:::msgStyle
    L6["Configuration Params"]:::paramStyle
    L7["External / Downstream Systems"]:::navStyle
    L8["Wait States / Early Returns"]:::waitState
end
```

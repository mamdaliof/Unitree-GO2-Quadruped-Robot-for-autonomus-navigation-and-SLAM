# State Machine Graph Guidelines

**Purpose:** To illustrate the end-to-end algorithmic pipeline, decision logic, state transitions, and early-return loops within a single computational thread or module.

## Abstraction Level
*   **Do not** show mutex locks or IPC topic names.
*   **Do** show logical states (Ingestion, Preprocessing, Calibration, Core Execution, Output).
*   **Do** explicitly model decision gates (diamonds) and conditional loops that reject data or wait for initialization.

## Template Example

```mermaid
graph TD
    %% Insert standard CSS classDef here

    Start((Start Spin Loop)) --> Ingest

    subgraph Pipeline ["Processing Pipeline"]
        direction TB
        
        Ingest["Stage 1: Read Shared Buffers"]:::cbStyle
        Ingest --> CheckData{Enough Data?}
        
        CheckData -->|No| WaitState["Back-off / Sleep"]:::waitState
        WaitState --> EndLoop
        
        CheckData -->|Yes| Preprocess["Stage 2: Preprocess"]:::nodeStyle
        
        Preprocess --> CheckInit{System Initialized?}
        
        CheckInit -->|No| InitStage["Stage 3: Calibration / Init"]:::nodeStyle
        InitStage --> EndLoop
        
        CheckInit -->|Yes| Core["Stage 4: Core Execution Algorithm"]:::nodeStyle
        Core --> Output["Stage 5: Format & Broadcast"]:::pubStyle
        Output --> EndLoop
    end
    
    EndLoop((End of Iteration)) --> Start

    %% Insert standard Legend here
```

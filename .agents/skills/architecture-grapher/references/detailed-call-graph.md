# Detailed Call Graph Guidelines

**Purpose:** To provide deep, code-level function tracing for a specific module or component. This is meant for understanding the "guts" of a single thread or file.

## Abstraction Level
*   **Do not** show top-level system architecture or node-to-node topics unless directly called.
*   **Do** map function calls within a file or class.
*   **Do** use subgraphs to group related operations (e.g., "Math Utilities", "Buffer Management").
*   **Do** include natural language explanations inside the blocks or nodes based on the user's requested explanation level (Default, Block explain, or Complete explain).

## Template Example

```mermaid
graph TD
    %% Insert standard CSS classDef here

    subgraph MainThread ["Main Thread Execution"]
        direction TB
        
        Start["main()"]:::nodeStyle
        
        LoopStart(("Start Loop"))
        Start --> LoopStart
        
        LoopStart --> Fetch["fetchData() <br> <i>(Pulls from mutex-protected deque)</i>"]:::cbStyle
        
        Fetch --> Calc["calculateMath() <br> <i>(Performs heavy matrix operations)</i>"]:::nodeStyle
        
        Calc --> Util["Utils::normalize() <br> <i>(External util call)</i>"]:::navStyle
        
        Util --> Log["ROS_INFO(Result)"]:::pubStyle
        
        Log --> LoopStart
    end

    %% Insert standard Legend here
```

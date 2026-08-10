# ROS 2 / IPC Topic Graph Guidelines

**Purpose:** To map the high-level communication ecosystem, showing how nodes interact through publish/subscribe, services, actions, or standard IPC mechanisms.

## Abstraction Level
*   **Do not** show inner thread logic or detailed loops.
*   **Do** show Nodes, Topics, Message Types, and external system boundaries.
*   **Do** show which configuration parameters dictate topic names or QoS settings, if relevant.

## Template Example

```mermaid
graph LR
    %% Insert standard CSS classDef here

    subgraph Hardware ["Hardware Layer"]
        Driver["Sensor Driver"]:::navStyle
    end

    subgraph CoreNode ["My Core Processing Node"]
        direction TB
        
        %% Inputs
        Sub1["Input Topic A"]:::subStyle
        Sub2["Input Topic B"]:::subStyle
        
        %% Params
        Param1>Config: config.yaml]:::paramStyle
        
        %% Processing
        MainProc["Core Algorithm Processor"]:::nodeStyle
        
        %% Outputs
        Pub1["Output Topic X"]:::pubStyle
        
        %% Connections inside node
        Param1 -.-> MainProc
        Sub1 --> MainProc
        Sub2 --> MainProc
        MainProc --> Pub1
    end
    
    subgraph Downstream ["Downstream Systems"]
        Nav["Navigation Stack"]:::navStyle
    end

    %% External Connections
    Driver -->|"sensor_msgs/msg/Data"| Sub1
    Pub1 -->|"nav_msgs/msg/Result"| Nav

    %% Insert standard Legend here
```

# Multithreading Sequence Graph Guidelines

**Purpose:** To visualize asynchronous data flow, thread synchronization, locking mechanisms, and race-condition prevention across multiple actors.

## Abstraction Level
*   **Do not** show deep algorithmic math or state machine initialization steps.
*   **Do** show specific thread actors (Main Thread, Callback/Event Threads, Worker Threads).
*   **Do** highlight shared memory, mutexes, condition variables, and wait/yield loops.

## Template Example

```mermaid
sequenceDiagram
    autonumber
    
    participant HW as Hardware/Middleware
    participant CB as Event Loop / Callback Thread
    participant Buf as Shared Buffer (Mutex Protected)
    participant Main as Main Processing Thread

    Note over Main: Enters Processing Loop
    loop Infinite Loop
        Main->>Main: Check/Yield (e.g., spin_some, sleep)
        
        HW->>CB: Incoming Data Interrupt
        activate CB
        
        CB->>Buf: Acquire lock & push data
        Note right of Buf: Mutex locked by CB
        CB-->>Buf: Release lock
        
        CB->>Main: Notify Condition Variable (if applicable)
        deactivate CB
        
        Main->>Buf: Acquire lock & extract data
        Note left of Buf: Mutex locked by Main
        
        alt Data Complete?
            Main->>Main: Process Data
        else Data Incomplete?
            Main->>Main: Back-off / Early Return (WaitState)
        end
        Main-->>Buf: Release lock
    end
```

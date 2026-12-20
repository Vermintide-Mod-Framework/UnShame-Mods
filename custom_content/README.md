# Custom Missions Support

## How a level is registered

```mermaid
sequenceDiagram
    participant VMF
    participant Mod as Level mod
    participant Registry as registry
    participant ModLevels
    participant Level
    participant Record as RegisteredLevel
    participant Game

    rect rgba(127, 127, 127, 0.1)
    Note over VMF,Game: Mods load
    VMF->>Registry: creates a mod
    Registry->>ModLevels: new
    ModLevels-->>Mod: mod.levels
    Mod->>ModLevels: add
    ModLevels->>Level: new
    ModLevels->>Game: puts its settings in LevelSettings
    ModLevels-->>Mod: the level
    end

    rect rgba(127, 127, 127, 0.1)
    Note over VMF,Game: All mods loaded
    VMF->>Registry: on_all_mods_loaded
    Registry->>ModLevels: closes it, gets its levels
    Registry->>Record: new, for each level
    Registry->>Game: adds the level's missions, events and statistics
    end

    rect rgba(127, 127, 127, 0.1)
    Note over VMF,Game: The level is played
    Mod->>Level: increment_achievement
    Level->>Record: finds the achievement
    Level->>Game: counts it
    end
```

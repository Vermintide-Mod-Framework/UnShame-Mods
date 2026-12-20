# Custom Missions Support

## The registry

```mermaid
flowchart LR
    subgraph VMF
        init["VMFMod.init"]
        loaded["on_all_mods_loaded"]
    end

    subgraph mod["Level mod"]
        script["script"]
    end

    subgraph registryfolder["Custom Missions: registry/"]
        registry["registry.lua"]
        ModLevels["ModLevels<br/>one per mod"]
        Level["Level<br/>one per level, public"]
        Record["RegisteredLevel<br/>one per level, internal"]
    end

    subgraph Game
        settings["LevelSettings"]
        tables["missions, terror events,<br/>statistics"]
    end

    init -- "hooked" --> registry
    loaded --> registry
    registry -- "makes" --> ModLevels
    script -- "mod.levels:add" --> ModLevels
    ModLevels -- "makes" --> Level
    ModLevels -- "early" --> settings
    registry -- "makes" --> Record
    registry --> settings
    registry --> tables
    script -- "increment_achievement" --> Level
    Level -- "finds" --> Record
```

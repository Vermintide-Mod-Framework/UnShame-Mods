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

    registry -- "hooks" --> init
    init -- "gives each mod a" --> ModLevels
    loaded -- "calls register_all" --> registry
    script -- "mod.levels:add" --> ModLevels
    ModLevels -- "makes" --> Level
    ModLevels -- "writes at once" --> settings
    registry -- "makes, at register_all" --> Record
    registry -- "writes" --> settings
    registry -- "adds to" --> tables
    script -- "increment_achievement" --> Level
    Level -- "reads achievements from" --> Record
```

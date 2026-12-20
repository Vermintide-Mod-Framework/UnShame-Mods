# Custom Missions Support

## How a level is registered

```mermaid
sequenceDiagram
    participant VMF
    participant LevelMod as Level mod
    participant Registry as registry.lua
    participant ModLevels
    participant Level
    participant RegisteredLevel
    participant Game

    Note over VMF,Game: Loading mods. Custom Missions loads before the level mods.
    VMF->>Registry: VMFMod.init(mod), hooked
    Registry->>ModLevels: ModLevels.new(mod)
    Registry-->>LevelMod: mod.levels

    LevelMod->>ModLevels: mod.levels:add(name, definition)
    ModLevels->>Level: Level.new(mod, name, definition)
    Note right of Level: key = Workshop id .. "_" .. name
    ModLevels->>RegisteredLevel: definition_problem(definition)
    ModLevels->>RegisteredLevel: settings(key, definition)
    ModLevels->>Game: LevelSettings[key]
    Note right of Game: Early, so a mod's level can be the starting level
    ModLevels-->>LevelMod: level
    LevelMod->>ModLevels: update(name, fields) or remove(name)
    ModLevels->>Game: LevelSettings[key] again, or cleared

    Note over VMF,Game: All mods loaded
    VMF->>Registry: on_all_mods_loaded, register_all()
    loop each mod's ModLevels, in load order
        Registry->>ModLevels: close(), levels()
        loop each Level
            Registry->>RegisteredLevel: definition_problem(level.definition)
            Registry->>RegisteredLevel: RegisteredLevel.new(level, GAME_TABLE_LOOKUPS)
            Note right of RegisteredLevel: Works out settings, achievements<br/>with statistics, network names<br/>and dialogue lines
            Registry->>Game: LevelSettings, Missions, MissionTemplates,<br/>TerrorEventBlueprints, conflict and game tables,<br/>DialogueSettings, statistics, QuestSettings, pictures
            Registry->>Registry: mod._registered_levels[key] = record
        end
    end

    Note over VMF,Game: Playing
    LevelMod->>Level: level:increment_achievement(id, part_id)
    Level->>Registry: mod._registered_levels[key]
    Level->>RegisteredLevel: record:achievement(id), record:achievement_part(...)
    Level->>Game: increment_stat, rpc_increment_stat to clients
```

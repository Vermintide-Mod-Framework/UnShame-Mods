# Custom Missions Support

How Custom Missions connects level mods, VMF and the game.

```mermaid
flowchart LR
    subgraph levelmod["Level mod"]
        script["mod script"]
        files["level.lua, missions, terror events,<br/>achievements, localization"]
    end

    subgraph vmf["VMF"]
        vmfinit["VMFMod.init"]
        vmfloc["vmf.initialize_mod_localization"]
        vmfevents["on_all_mods_loaded, on_unload"]
        vmfnet["network_register, on_user_joined"]
        modmanager["ModManager._reload_mods"]
    end

    subgraph cm["Custom Missions"]
        subgraph registryfolder["registry/"]
            ModLevels["ModLevels<br/>(mod.levels)"]
            Level["Level<br/>(public handle)"]
            RegisteredLevel["RegisteredLevel<br/>(internal record)"]
            registry["registry.lua"]
        end
        texts["texts.lua"]
        lookups["lookups.lua"]
        lobbyhash["lobby_hash.lua"]
        missing["missing.lua"]
        map["map.lua"]
        questbook["quest_book.lua"]
        progress["progress.lua"]
        ending["ending.lua"]
        packages["level_packages.lua"]
        reload["reload.lua"]
    end

    subgraph game["Game"]
        levelsettings["LevelSettings"]
        gametables["Missions, MissionTemplates,<br/>TerrorEventBlueprints, conflict<br/>and game tables, DialogueSettings"]
        stats["StatisticsDefinitions,<br/>QuestSettings"]
        localizer["LocalizationManager"]
        networklookup["NetworkLookup,<br/>LobbyAux network hash"]
        lobby["LobbyHost, LobbyClient,<br/>LobbyInternal"]
        votes["VoteManager, lobby browser,<br/>matchmaking, StateLoading"]
        mapui["StartGameWindow...Console,<br/>ActPresentationUI, MissionVotingUI,<br/>LoadingView"]
        book["HeroViewStateAchievements,<br/>AchievementManager"]
        completion["StatisticsUtil, pickups"]
        gamemode["GameModeAdventure"]
        transition["LevelTransitionHandler"]
    end

    vmfinit -- "hook: gives every mod" --> ModLevels
    script -- "mod.levels:add" --> ModLevels
    ModLevels -- "returns" --> Level
    script -- "increment_achievement" --> Level
    files --> script
    ModLevels -- "early settings" --> levelsettings

    vmfevents -- "on_all_mods_loaded" --> registry
    registry -- "asks for levels" --> ModLevels
    registry -- "creates" --> RegisteredLevel
    Level -- "finds its record" --> RegisteredLevel
    registry --> levelsettings
    registry --> gametables
    registry --> stats
    registry -- "hooks" --> mapui

    vmfloc -- "hook: localization tables" --> texts
    registry -- "level mod's texts" --> texts
    texts -- "append_backend_localizations" --> localizer

    RegisteredLevel -- "network names" --> lookups
    lookups --> networklookup
    lookups -- "hooks" --> lobby
    lobbyhash -- "hooks" --> lobby

    vmfnet --> missing
    missing -- "hooks" --> votes

    RegisteredLevel --> map
    map -- "hooks" --> mapui
    RegisteredLevel --> questbook
    questbook -- "hooks" --> book
    progress -- "hooks" --> completion
    ending -- "hooks" --> gamemode
    packages -- "hooks" --> transition
    modmanager -- "hooked by" --> reload
```

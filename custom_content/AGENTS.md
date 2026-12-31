# Working on Custom Missions Support

Custom Missions Support is a mod that other level mods build on. It adds their levels to the game, shows them on the
map, saves which difficulties the player beat them on, and lets players with different sets of level mods play
together. It is its own mod for now. If it works out, it can move into VMF.

Paths to game code are relative to the game's `scripts` folder. What is still to do is in `PLAN.md`.

## Registering levels

Every mod has `mod.levels`, the way VMF's own features are on the mod object (`mod:command`, `mod:network_register`).
One mod can add any number of levels:

```lua
local my_level = mod.levels:add("my_level", {
	display_name = "my_level_name",
	description_text = "my_level_description",
	level_name = "levels/my_level/world",
	level_image = "my_level_image",
	level_image_material = "materials/ui/level_images/my_level",
	group = "my_group_name",
})

mod.levels:add("my_other_level", {
	display_name = "my_other_level_name",
	level_name = "levels/my_other_level/world",
	group = "my_group_name",
	group_order = 2,
})
```

- `mod.levels:add(name, definition)` adds a level and returns it. The level is a table with `name`, `key`, `mod` and
  `definition`. `key` is the key the game knows it by. It is a table so that more can be added to it later.
- `mod.levels:get(name)` returns a level the mod added.
- The levels are registered in `on_all_mods_loaded`, as nothing in the game needs a level before that point. After that
  they can't be added, and trying logs an error.
- There's no `update` or `remove`. No mod used them, and they made the registry track changes.
- This mod gives each mod its `levels` object by hooking `VMFMod.init`, which VMF runs before a mod's script. So it has
  to load before the level mods. In the launcher, level mods go below it. A level mod checks for `mod.levels` and logs
  an error without it.
- Levels aren't declared in a `_data.lua` field. VMF drops the data fields it doesn't know, so this mod would have to
  hook how VMF reads them. VMF also doesn't keep the data table after it reads it, so a separate mod can't see the data
  of mods that loaded before it. That option comes back if this moves into VMF.
- If this moves into VMF, `mod.levels` becomes one of VMF's and the load order no longer matters.
- This mod's files share nothing through `mod`. The registry of the levels is `registry.lua`, and the files that need
  the levels require it. `custom_content.lua` makes the other parts.

### Level keys

- The game knows each level by its key. It uses the key in `LevelSettings`, the network lookups, the lobby data, the
  statistics and the saved progress.
- A custom level's key is its mod's Workshop id and the name the mod gave the level, joined by an underscore. An
  example is `3846702734_test_level`.
- The Workshop id is unique, so modders don't have to make sure their keys don't collide with other mods'. Saved
  progress stays with the mission when its mod is renamed.
- The mod manager reads the Workshop id from Steam. VMF keeps it as the mod's `workshop_id`, from when it creates the
  mod.
- The level `mod.levels:add` returns has its full key, for example for a chat command that starts the level.

## Level definitions

- A definition has `level_settings`, a table of the level's `LevelSettings` fields, and fields only this mod reads. A
  level's settings are all in one place, in `level_settings`.
- Other fields are left alone, so a level made for a later version of this mod still loads in this one.

### In `level_settings`

- `display_name` is the mission's name. It is required.
- `level_name` is the level's resource path. It is required.
- `description_text` is the text in the mission panel. Without it the panel shows no description.
- `level_image` is the mission's picture. The map, the victory screen, the score screen, the lobby browser and the
  mission vote show it. It can be one of the game's pictures, or a GUI texture of the level mod's own. Without it the
  game's generic mission picture is shown.
- `small_level_image` is the mission's small picture, which the lobby browser's list of games shows. It is 97 by 58,
  with a black edge 2 pixels wide, as the game's are. Without it, or when the game doesn't know the texture's name
  (`LevelHelper.get_small_level_image`), the list shows a "?" picture.
- `mechanism` is "adventure" unless the level sets it. The game gives its own levels this in a loop when it starts
  (`settings/level_settings.lua`), before a mod can add a level. The loading screen picks its music by it
  (`StateLoading._trigger_loading_view`). Without it a custom mission's loading screen has no music.

### Fields only this mod reads

- `level_image_material` is the material that holds a picture of the mod's own.
  - This mod registers the picture with VMF. It adds the material to every UI renderer that draws mission pictures.
  - VMF knows a renderer by the file that creates it. `ingame_ui` is the in-game UI, which draws the map, the victory
    screen, the lobby browser and the mission vote. `level_end_view_base` is the score screen.
  - A renderer without the material crashes when it draws the picture. So level mods don't add the picture to
    renderers themselves.
  - The mission vote and the game settings windows size the picture by its atlas settings
    (`UIAtlasHelper.get_atlas_settings_by_texture_name`). A picture of a mod's own doesn't have them, and those windows
    crashed. While they set the picture, this mod gives it the size of the game's mission pictures (`level_image_any`,
    168 by 168).
- `small_level_image_material` is the material that holds a small picture of the mod's own. This mod adds the material
  to the in-game UI's renderer.
  - It adds the picture to the game's atlas textures, as an atlas of one picture (`UIAtlasHelper._ui_atlas_settings`).
    The game doesn't count VMF's custom textures as its own, and it only masks atlas textures.
  - The material file also has a masked material, `<small_level_image>_masked`, as the big picture's does (see "The
    entries"). With it, the lobby browser's list cuts the picture off when it's scrolled. vmb writes it for new levels.
  - Levels made with vmb 2.0.0 don't have the masked material, and drawing with a missing material crashes. So when the
    lobby browser opens, this mod looks for it in the browser's renderer (`Gui.material`). A picture without it is drawn
    unmasked, past the list's edge.
  - A level doesn't declare the masked material.
- `group` is the text id of the map row the mission is in. Missions of any mods with the same id share the row, named
  by the id's text. Without it, the mission is in its mod's row, named after the mod.
- `group_order` sorts the missions in a group. Missions without it come first, then they are sorted by key.
- `hidden` keeps the mission off the map. Hub levels like the inn need it.
- `terror_events` and `weighted_random_terror_events` are the level's terror events and random chunks. They are the two
  tables a game level's `terror_events_<level>.lua` returns.
  - This mod puts them into `TerrorEventBlueprints` and `WeightedRandomTerrorEvents` by the level's key. It sets up the
    chunks' weights, as the game does for its own levels (`settings/terror_event_blueprints.lua`).
  - The game reads them by the level's key whenever it needs them. The terror event mixer, the conflict director and
    the enemy package loader read them. The loader preloads the breeds they spawn.
  - Where the game stops on a random chunk that names an event the level doesn't have, this mod logs an error.
  - `no_terror_events` is left alone. The game only reads it at boot, to pick which levels' terror event files to load.
- `missions` holds the level's missions, by name. This mod adds them to `Missions`, named as the game names its own
  (`settings/missions.lua`).
- `mission_templates` holds the level's own mission templates, by name, for its missions' `mission_template_name`. This
  mod adds them to `MissionTemplates` (`entity_system/systems/mission/mission_templates.lua`). A template is a table of
  functions (`init`, `update`, `evaluate_mission` and others). A level's file can return it like any other table.
- `conflict_settings` holds the entries the level adds to the game's conflict tables, by table and then by entry name.
  - The tables are the ones whose set-up this mod does as the game does (`settings/horde_compositions.lua`,
    `settings/conflict_settings.lua`). They are set up in this order: `horde_compositions` (`HordeCompositions`),
    `horde_compositions_pacing`, `horde_wave_compositions`, `patrol_formations` and `conflict_directors`.
  - `patrol_formations` is the game's DLC key for `PatrolFormationSettings`.
  - They are the conflict tables the game looks entries up in by name (2026-12-17).
  - A director's horde, pacing, intensity, boss, specials, roaming and pack spawning settings are only read from the
    director (`conflict_director.lua`). So a level puts them straight into the director, and there are no tables for
    them.
  - There's no `pack_distributions` table. The game only reads `PackDistributions` under a fixed name
    (`spawn_zone_baker.lua`).
  - The game builds the dice of horde and pack spawning settings only for those in its named tables
    (`conflict_settings.lua`). So this mod builds them for a director's own when it sets up the director.
  - Each key is the game table's name in snake_case, like the keys of the level's other files.
  - Only these tables are added to. Any other key is left alone, so a level made for a later version still loads.
  - `BreedPacks` is left out. Its set-up uses a function private to `breed_packs.lua`.
  - An entry replaces one of the same name, as a DLC's would. Names aren't checked.
  - The level picks one of its directors in `conflict_settings` in `level_settings`. A path marker's `roaming_set`
    picks one for a zone.
  - The entries are data the level returns, not code that writes into the game's tables. So this mod knows which
    entries are new and sets up only those.
- `game_tables` holds the level's entries in the game's other tables, in the same form.
  - It takes `area_damage_templates` (`AreaDamageTemplates.templates`), such as a level's poison cloud.
  - It takes `explosion_templates` (`ExplosionTemplates`), which the Trigger Explosion flow node takes by name. This
    mod gives each explosion template its name. That is the game's only set-up for them (`explosion_templates.lua`).
  - It takes `buff_templates` and `group_buff_templates`. The Add Group Buff flow node takes a group buff by name and
    gives every hero its buff. Bogenhafen's city level gives `blightreaper_curse` that way. A level's buff uses the
    game's buff functions, perks and icons.
  - The other tables were checked and left out, as vmb's `AGENTS.md` lists. A level can't reach them, or they need more
    set-up than an entry.
  - The game sends the names of these entries as indices in a network lookup. So this mod puts the level's names in
    that lookup itself, and the level doesn't list them in `network_names`.
  - It is a field of its own, not part of `conflict_settings`, as these aren't conflict settings. It is named
    `game_tables`, as not every table it may take is a template.
- `dialogue` holds the level's dialogue. `files` lists dialogue files. `block_auto_load_files` keeps the game's
  dialogue for every level out of this one.
  - This mod puts them in `DialogueSettings.level_specific_load_files` and `DialogueSettings.blocked_auto_load_files`
    by the level's key. The dialogue system reads them when the level starts (`dialogue_system.lua`).
  - A game DLC adds the same through its `dialogue_settings` and `blocked_auto_load_files`.
- `loading_screen` is the material of the level's own loading screen, which the level mod's package has. This mod
  hooks the loading view to show it.
- `on_reload` is a function this mod calls when a mod reload is asked for in the level. It is called in place of the
  reload, which this mod calls off in every custom level (see "Reloading the mods").
- `package` is a package of the level mod that holds the level.
  - vmb puts every level mod's levels in one package, `resource_packages/<mod>/levels`, and `levels.lua` sets this
    field.
  - This mod loads it when one of those levels loads, and unloads it when the level is left (`level_packages.lua`).
  - It's loaded after the game's packages for the level and the game's global packages. With
    `externalize_dependencies`, vmb leaves the game's resources out of the package. The game crashes when a package
    uses a resource that isn't loaded yet.
  - The game calls `LevelTransitionHandler._level_packages_loaded` every frame while it loads a level, and waits until
    it returns true. The package is loaded from there, so the game waits for it too.
  - It's unloaded before the game's packages, since it uses them.

### Texts

- `display_name`, `description_text` and `group` are text ids in the level mod's own localization file.
- When a mod declares levels, this mod adds every text of its file to the game with
  `LocalizationManager:append_backend_localizations`. That is the table `Localize` checks before the game's strings
  files. The game puts the store's texts there. So the mod's missions' and locations' texts work too.
- Each text is picked as VMF picks it, in the player's language or else in English.
- This mod gets each file's table by hooking `vmf.initialize_mod_localization`, as it loads before the level mods.
- The options menu makes a new localization manager on a language change, so the texts are added to it again.
- This mod's own file is added whole when it loads.
- Each level mod's name gets a text id, `custom_content_mod_name_<mod>`. It names the map group of a mod without
  `group`, and Okri's Challenges names its part with it.

### Setting up each level

- This mod fills in the `LevelSettings` fields the level leaves out. The defaults suit a level whose resources come
  with its mod, in the mod's own package or in its `package` field.
- It sets `level_id` to the key, like the game does for its own levels.
- It adds the level to `NetworkLookup.level_keys` and `NetworkLookup.mission_ids`. It adds the level's other names to
  the network lookups (see "The other names").
- It creates the statistics the game keeps for every level in `UnlockableLevels`
  (`managers/backend/statistics_definitions*.lua`). These are the completions per hero, the completions per career and
  difficulty (`completed_career_levels`), the highest difficulty beaten, the collectibles, and the mission streak of
  the careers that have one.
- Fields that only this mod reads are removed before the settings go into `LevelSettings`.

## Ending a mission

- In a custom level, players in the end areas complete the level after a countdown, like the game's portal end zones
  (`EndZoneSettings.end_zone_timer`, 3 seconds).
- The game's own check would win as soon as every player who isn't down is in an end area.
- An end area only counts once the level's flow turns it on with the "End of Level Area" node, such as when a coach's
  door closes.
- If a player leaves, or the area is turned off, the countdown starts over.
- Completing the level also sends the areas' units their `lua_level_completed_triggered` flow event, which the game's
  adventure levels never get.

## Reloading the mods

- `LevelSettings` keeps the levels through a mod reload, and they are added again once every mod has loaded.
- In between, the level mods' packages are unloaded, and with them the materials of the levels' pictures. The map can
  be opened in that time. It crashed drawing the selected mission's picture
  (`Material level_image_well_watch not found in Gui`).
- So when this mod unloads, the levels get the game's picture, `level_image_any`. They get no small picture, which the
  game shows as its "any" one.
- When this mod unloads, the Custom Missions area is taken out, since it has no levels until they are added again. A
  saved area that is missing falls back to Helmgart.
- A client that reloads in the host's game takes the host's order again from the host's lobby. This mod keeps the
  host's lobby through the reload. With its own order and other level mods than the host's, the client's votes and
  counts would point at other levels.
- A reload asked for while a custom level is loaded is called off, with "Leave the custom mission to reload mods." in
  chat (`reload.lua`). The reload unloads every mod's packages, and the level is in its mod's package.
- A level whose definition has `on_reload` gets that function called instead, to reload its own way. The Red Moon Inn
  goes to the Pilgrimage Chamber, reloads there and comes back.

## Playing together with different level mods

### The lobby hash

- `LobbyAux.create_network_hash` (`network/lobby_aux.lua`) mixes the number of entries in `NetworkLookup.level_keys`
  into the hash.
- Lobby hosts, clients and finders make the hash after mods load. The lobby finder and the join code drop lobbies with
  a different hash. So any mod that adds a level would hide its players from everyone who doesn't have it, in every
  lobby.
- This mod gives the hash the number of levels from before its own levels were added. Players then find each other
  whatever level mods they have.
- The game already hides lobbies on levels the player doesn't have (`level_exists_locally` in `network/lobby_aux.lua`).

### The second hash

- Players without this mod see lobbies with the game's hash, and a custom level in one crashes them (2026-12-07).
- The lobby finder only checks one mission, `selected_mission_id or mission_id`. A host in a custom hub with a game
  mission selected passes that check. Then the lobby browser looks the hub up in `NetworkLookup.mission_ids`, which
  throws (`LobbyBrowserConsoleUI._remove_invalid_lobbies`).
- An invite or a friend join would load a level they don't have.
- So a host publishes a second hash while it has anything to do with a custom level, and the game's hash otherwise. It
  has to do with a custom level in these cases:
  - Its current level is a custom one.
  - Its selected mission is a custom one.
  - Its hub is a custom one, even while it plays a game mission. Otherwise players without the hub could join during
    the mission and be taken to the hub after it. The hub is the mechanism's starting level
    (`Managers.mechanism:get_starting_level()`).
- The second hash is made from the game's hash, so everyone with this mod has the same one whatever level mods they
  have.
- Players without this mod don't see those lobbies in the browser or in matchmaking. An invite or a friend join fails
  with the game's own hash mismatch popup.
- A host with a custom hub that is turned off, like Red Moon Inn's Replace The Keep, is in the game's keep and
  publishes the game's hash. Nothing is hidden then.
- The host writes `network_hash` into the lobby data when the lobby is made (`LobbyHost.update`), and it stays there.
  After each `LobbyHost.update`, this mod compares the lobby's hash with the one it should have and sets it.
- Players with this mod read the second hash as their own in the places the game reads a lobby's hash:
  - the lobby finder's lobbies (`LobbyInternal.get_lobby`);
  - a joined lobby's data (`LobbyClient.lobby_data`), which `MatchmakingStateRequestJoinGame` checks;
  - a lobby's data by id (`LobbyInternal.get_lobby_data_from_id_by_key`), which `StateLoading` checks;
  - a lobby's whole data by id (`LobbyInternal.get_lobby_data_from_id`). Invites and friend joins start from it, and
    `StateLoading` falls back on it.
- Quickplay asks Steam only for lobbies with the player's own hash (`MatchmakingManager.setup_filter_requirements`).
  Steam can't be asked for one of two values. So the hash is taken out of what Steam is asked
  (`LobbyInternal.add_filter_requirements`), and quickplay searches both hashes.
- The lobby finder still drops lobbies with another hash. The lobby browser's search relies on that, as it never asks
  Steam for the hash.
- These cases aren't handled, since they aren't worth it:
  - A host takes players to a custom hub they don't have when it turns the hub on while they are in its game, by Red
    Moon Inn's Replace The Keep. A player with this mod leaves with the chat message of "A client in a level it doesn't
    have". A player without it crashes.
  - A player with this mod but without the host's hub can join the host during a game mission. The lobby looks like
    any other, as both its missions are the game's. After the mission the host goes to the hub, and the player leaves
    with the same chat message.
  - Quickplay can pick a host in a custom hub with a game mission selected for a player who doesn't have the hub, as
    the lobby finder checks only the selected mission. The join then fails with the missing mission popup.

### The level indices

- The level the host loads and the lobby's mission are sent by name.
- Some messages send a level as its index in the lookup. These are the client telling the host it loaded the level,
  every vote, and the matchmaking mission sync. So the indices of the custom levels have to match between the host and
  each client.
- Every player's lookups start with the same entries. The game's levels come first, then levels from mods that don't
  use this mod. This mod's levels come after them, in a part this mod owns.
- Levels added by mods that don't use this mod stay where they are in the lookups. Players need the same mods in the
  same order for those levels.
- When a player hosts, they fill that part with their own levels, sorted by key.
- The host puts the list of its custom levels, in order, into the lobby data.
- When a client connects to the host's game, it rebuilds its part to match the host slot by slot. Where it lacks the
  host's level, it puts a placeholder name that no level uses. Its own extra levels go after the host's.
- The tables are changed in place, so all game code that reads them sees the new indices.
- The client reads the lobby data when the game makes its network client (`NetworkClient.init`), which starts the
  connection to the host's game. Every join gets there, whether it started from matchmaking, an invite or the friends
  list.
- It isn't done when the client joins the Steam lobby. The game joins that lobby while the player is still in their own
  game, and then runs its checks. A join that failed a check would leave the player in their own game with the other
  host's order (found in the code, 2026-12-13).
- None of the messages sent before the network client is made send a level or one of the other names as an index.

### The other names

- A level brings other names that the game sends as indices in a lookup. This mod adds them to the lookups and keeps
  them in the host's order the same way, with a list in the lobby data for each lookup.
- It only changes the lookups a custom level brings names for. Other mods' entries in other lookups, such as weapons'
  and careers', stay where they are.
- When a level is registered, this mod collects its names by lookup. It takes the names the level lists in
  `network_names`. It also takes the names the game takes from a level itself (`network_lookup/network_lookup.lua`),
  from the same places:
  - `terror_flow_events` gets the flow events of the custom levels' terror events, except those with
    `disable_network_send`. The host sends them to the clients when a terror event triggers one.
  - `locations` gets the custom levels' `locations`, which the level's location volumes send between players.
  - `music_group_states` gets the custom levels' `music_won_state`, which the game adds to its music states.
- It also takes names from the level's own fields:
  - `mission_names` gets the names of the missions the level declares in its `missions` field.
  - `area_damage_templates`, `explosion_templates`, `buff_templates` and `group_buff_templates` get the entries in the
    level's `game_tables`.
- Everything else a level brings is in tables the game doesn't keep per level, such as `Pickups`. So a level lists
  those names in its `network_names` field, by lookup:

  ```lua
  network_names = {
  	sound_events = { "my_level_stinger" },
  },
  ```

- A level can bring nearly anything the game has. That includes missions, sounds, effects, pickups, items such as a
  torch, hazards and objectives.
- New enemies are out of scope. A level uses the game's enemies.
- New buffs are only those made of the game's parts, in `game_tables`.
- So every lookup can be listed in `network_names` except those of players' loadouts, which a level never adds to.
  These are `traits`, `properties`, `weapon_skins`, `cosmetics`, `hero_names` and `equipment_slots`. They are left to
  the mods that add weapons and careers. Names a level lists for them are left out with an error.
- The host's lobby data lists the lookups it has names for under `custom_content_lookups`. It lists each one's names
  under `custom_content_<lookup>`.
- A client fills the lookups it or the host has names for.
- This mod saves a lookup's length the first time it adds names to it, and later puts its names after that length.
  Entries a mod adds to such a lookup itself after that are replaced.
- That length, the base length, can differ between players. A mod that adds weapons or careers adds to `buff_templates`
  or `sound_events` too, and one player can have it while another doesn't. Then the custom names sit at other indices
  for the host and the client.
- The custom names aren't lined up after the host's base length. That doesn't work when the client has more entries
  than the host, since the client's own entries are in the way.
- The lookups have size limits, set by the network messages that carry them (see `NETWORK_LOOKUPS.md`). A client's
  lookup holds the host's names, including slots for the ones it lacks, then its own.

### The dialogue lines

- The host sends a line that a hero speaks to the clients as its index in `NetworkLookup.dialogues`
  (`dialogue_system.lua`). The game fills that lookup from its own lines when it starts. A level's own line isn't in
  it. The host crashed on Well Watch when one was picked (2026-12-17).
- The lines are kept in the host's order like the other names, with one difference. A level has hundreds of lines, and
  a lobby data value holds at most 8 KB. The five Vermintide 1 levels' line names come to about 7 KB. So the lines go
  in blocks, one for each level, and the lobby data lists blocks, not lines.
- When a level is registered, this mod reads its dialogue files (`dialogue.files`) the way the dialogue system does
  (`tag_query_loader.lua`). It keeps the names of their lines, sorted. A file that isn't loaded then is skipped, such
  as a game file whose lines the lookup already has.
- A level's block is its lines that the game doesn't have. The blocks go after the game's entries, sorted by level key.
- The host lists each block under `custom_content_dialogues` as `<level key>:<number of lines>:<hash>`. The hash is
  the start of `Application.make_hash` of the block's line names.
- A client fills each of the host's blocks with its own block of the same id. Without it, the block is filled with
  placeholders. The client's other blocks go after the host's.
- A level can't list `dialogues` in `network_names`. Its lines come from its dialogue files.
- A player whose copy of a level has other lines than the host's gets placeholders for the host's block. The host's
  lines then don't play for them. The dialogue system logs a line it doesn't have and skips it.
- A line in two levels' blocks isn't handled. Its name points at the later block's slot, so a client without the later
  level doesn't hear it. Levels of one mod come together, and a line is a sound event in the mod's own bank. So two
  mods sharing lines isn't a real case.

### Players missing a level

- The game hides lobbies on levels the player doesn't have. A player can still end up with a host who is going to one.
  That happens through an invite, or when the host picks the level after the player joined. The host's vote would then
  send an index the client can't load.
- The lobby hash doesn't count custom levels, so players without this mod at all can join a host who has it. They are
  covered too. A player who never says which custom levels they have has none.

#### Which levels each player has

- VMF pings each player when they are added to the game. It fires `on_user_joined` on both sides once the other side,
  with this mod, answers. There each player sends the other the keys of their custom levels, with `mod:network_send`.
- A message can't carry a string longer than 500 characters. So the keys are sent in parts of at most 400 characters,
  and the first part replaces what the player sent before.
- The host forgets a player's keys when the player leaves its game (`ProfileSynchronizer.clear_peer_data`). So a
  player who comes back without this mod has none.
- VMF's `on_user_left` also comes when a level changes, so it isn't used.
- The keys are kept through a mod reload, since the players don't send them again then.
- The game doesn't clear a player's data when the host itself leaves its game. So the keys are kept with the id of
  the lobby they were sent in, and a new lobby starts with none. A player who joined the host's earlier game counts as
  still joining until they send their keys again.

#### Votes

- Every mission vote goes through the host's `VoteManager.can_start_vote`, with the mission in the vote's data. The
  data has `mission_id`, or `level_key` for the vote that switches the game mode.
- For a custom mission that one of the players in the lobby doesn't have, the host refuses the vote the way the game's
  vote templates do (`_trigger_can_vote_fail_reply`). The player who started it gets a popup naming the players
  without the mission.
- The lobby's members are checked, not the game's players. A player who is still joining is in the lobby before the
  game adds them as a player, and their missions come after that. So a vote for a custom mission is refused while a
  player is joining, and the popup names them as still joining.

#### A client's vote for a mission the host doesn't have

- Any player can start a vote from the map. A client's vote sends the mission as its index.
- A host without the mission can't look it up (`NetworkLookup.mission_ids[index]` in `vote_templates.lua` throws), so
  the host would crash. That goes for a host without this mod, and for one with it but without that level.
- So a client doesn't send the vote (`VoteManager.request_vote`) for a custom mission that isn't in the host's
  `custom_content` lobby data. It gets the same popup as a refused vote, with "The host doesn't have this mission."

#### The lobby browser

- The game leaves out lobbies on missions the player doesn't have. It does this in the lobby finder
  (`LobbyAux.verify_lobby_data`) and again in the browser's list (`LobbyBrowserConsoleUI._remove_invalid_lobbies`).
- The browser lists them anyway when the missing mission is one of the host's custom missions (the `custom_content`
  lobby data) and has a Workshop id. Only the browser's own lobby finder keeps them. Matchmaking's still leaves them
  out.
- The game's other checks and texts read the mission's level settings. So they run on a copy of the lobby with the
  missing missions replaced by the keep.
- The list and the details show "Mission Not Downloaded" as the mission, and the join button says "Download".
- The button opens the mission's Workshop page in the Steam overlay. It also opens the game's popup with the "needs
  restart" title (`popup_needs_restart_topic`). The popup says "Restart the game after subscribing to the mod on Steam
  Workshop." and has an OK button.
- Only the current UI's browser is changed (`StartGameWindowLobbyBrowserConsole`), not the legacy one.

#### Joining

- Matchmaking hides lobbies on missions the player doesn't have (`LobbyAux.verify_lobby_data`). Invites and joins
  through the friends list don't.
- A join made in a game goes through `MatchmakingStateRequestJoinGame`, which checks the lobby's network hash once the
  player is in the Steam lobby. Right after that check, this mod checks the lobby's `mission_id` and
  `selected_mission_id` the same way `LobbyAux.verify_lobby_data` does. If the player doesn't have them, it fails the
  join with a popup for invites and friend joins and a chat message.
- A join that the loading screen makes doesn't go through matchmaking. An invite accepted while the game was closed is
  one (`Friends.boot_invite` in `state_loading_restart_network.lua`).
- The loading screen checks the lobby in `StateLoading._verify_joined_lobby`, before it makes the network client. This
  mod checks the two missions before that. It reads them from the same places that function reads the hash, in the
  same order. These are the lobby's data by its id, the data the join started from, and the joined lobby.
- A missing mission ends the join as the loading screen's own checks do. The lobby is left, the popup "You don't have
  the mission this game is on." is shown, and the player starts their own game.

#### A client in a level it doesn't have

- If the host still loads one, for example with a chat command, the client would load it and crash.
  `LevelTransitionHandler.load_current_level` asserts that the level is in `LevelSettings`.
- `StateIngame` starts the load before it looks at a `leave_game` transition. So on a client
  `LevelTransitionHandler.needs_level_load` says no for a level it doesn't have, and
  `GameModeManager.wanted_transition` returns `leave_game`.
- The chat says why, with the Workshop id from the level's key, so the player can find the mod.

## The map

- This mod works with the current UI's map (`start_game_window_layout_console.lua`). Its windows are
  `StartGameWindowAreaSelectionConsoleV2` and `StartGameWindowMissionSelectionConsole`. The legacy UI's map is only
  used with the "PC menu layout" option.
- The area window shows `AreaSettings` sorted by `sort_order`, skipping `exclude_from_area_selection`, in a grid of 15
  slots.
- The mission window takes the levels in `UnlockableLevels` whose `act` is one of the area's `acts`. It only shows acts
  that are in `MapPresentationActs`, as rows placed by the act's `sorting` in `ActSettings`. It has 20 level slots.
- Players see the levels as missions, like the game's own, so every text players see says "missions".

### The area tile

- This mod adds a Workshop Missions area. Players see it named "Custom Missions", as the mod is. Its description says
  the missions come from the Steam Workshop.
- Its tile sits to the right of the area grid, the same size as the Campaign tile on the left, with its name under it.
  The area screen's grid leaves the area out (`exclude_from_area_selection`), and this mod adds the tile and its label
  itself.
- The tile's frame shows the lowest difficulty that every mission was beaten on, like the other areas' frames. Without
  missions the tile's frame is the plain one (difficulty 0).
- The tile's picture is vmb's default Workshop preview as it is. `tools/make_area_picture.py` cuts it to the Test Level
  picture's octagon.
- The tool's copy of the preview is `tools/area_picture_source.png`. The mod's own preview (`item_preview.png`) is a
  screenshot of the tile on the area screen.
- The area screen draws the picture at 168/180 of the tile. It draws the frame over it. The frame is `map_frame_04`,
  with wood 18 of its 180 pixels deep. It covers about 13 of the picture's 180 pixels on each side.
- So the preview is scaled to 150 pixels, which keeps its text inside the frame. Its edge is mirrored out to the
  picture's 180.
- The picture is drawn as a level's own picture is. It is a VMF custom texture, and its material in this mod's package
  is injected into the in-game UI's renderer.
- The tile shows even when no mod has missions to show in it. Picking it then opens one of the game's pop-ups
  (`Managers.popup:queue_popup`) instead of the mission screen.
- The pop-up is titled "No Custom Missions Found". It says "To play custom missions, subscribe to a mission mod on the
  Steam Workshop, enable it in the launcher and put it below the Custom Missions Support mod."
- Its buttons are Open Workshop and Back (`menu_back`). The pop-up closes on either.
- Open Workshop opens the game's Workshop page (`https://steamcommunity.com/app/552500/workshop/`) in the Steam
  overlay. It uses `Steam.open_url`, as the area screen opens a DLC's store page. Mission mods have no Workshop tag of
  their own to filter by.
- The area screen takes no input while the pop-up is open. The pop-up is cancelled if the area screen closes.
- Hovering or picking an area plays its `menu_sound_event`, a music sting. This area plays Bogenhafen's
  (`Play_hud_menu_area_bogenhafen`), which the Carousel, Celebrate and Dwarf Fest areas use too.
- The area screen draws a black rectangle over the map's 3D background, and the presented area's video over that.
  This area has no video. While it is presented, the black rectangles are made clear, and the area screen shows the
  same 3D background as the mission screen.
- The rectangles are `background` and `foreground`. The screen fades `foreground` out when a video starts.
- The area screen's dark edges (`left_fade`, `window_fade`) stay on top. Presenting another area makes the rectangles
  black again.
- `left_fade` starts at the left edge of the screen's 1920 by 1080 frame. On a screen wider than 16:9 the frame doesn't
  reach the screen's edge. The 3D background would show left of the fade, cut off where it starts. So this mod covers
  the screen left of the frame with a black rectangle, on the fade's layer. The other areas' videos are already black
  outside the frame.

### The mission screen

- The area's mission screen is the game's mission window with a different way of filling it.
- Missions are grouped by their `group` field. Each group starts a new row with the group's name as the row label,
  where the game shows the act. Rows hold up to four missions.
- Groups are matched by their `group` id, so several mods can add missions to one row by using the same id. Only one
  of them needs its text. A different wording or a missing translation in one mod doesn't split the row.
- Okri's book makes its parts from the same groups (`level_groups.lua`).
- Groups are sorted by their names, and two groups with the same name by their ids.
- The game starts each act's levels right after the act's label. This mod starts every row's missions right after the
  label that ends furthest right, so the columns line up on every page.
- A label can end at most where four missions still fit before the mission panel. That is about 200 pixels from where
  the game starts a label.
- The pager is centered under the columns.
- A label that doesn't fit there on one line goes through these steps:
  1. It starts further left, as far as the left edge of the menu area. That is 126 pixels further left than the game's
     labels.
  2. If it still doesn't fit, it is split into lines where the game starts a label.
  3. If that takes more than three lines, the lines start further left too.
  4. If it still takes more than three lines, the third line is cut short.
- The game's act labels are one line. These labels wrap at their width, with the lines this mod splits them into.
- The window has room for four rows, so the rows are split into pages. A pager under the rows turns them, like the one
  in the cosmetics inventory. Its arrows or the gamepad triggers turn the page.
- The custom levels are not added to `UnlockableLevels` or `GameActs`, so the game's progression code doesn't see
  them.

### The mission panel

- The panel on the right shows these for the mission under the cursor:
  - the name and the description;
  - the completed difficulty, as for the game's missions;
  - "Completed With", the careers the player beat the mission with, and on which difficulty;
  - the loot counters the mission's `loot_objectives` name, and the painting scrap counter for a mission that spawns
    scraps (see "Recording it");
  - a Mod Page button, which opens the Workshop page of the mod the mission comes from in the Steam overlay;
  - a Challenges button under it, for a mission that has achievements, with how many of them are complete (see
    "Achievements in Okri's book").
- The game's window only shows the completed difficulty and "Completed With" for missions with `loot_objectives`
  (`_setup_mission_data`). For a custom mission without them this mod shows both, without the loot counters.
- The difficulty window, play button and vote are the game's own.

The Mod Page button:

- It opens the page with `Steam.open_url` and the owning mod's `workshop_id`.
- It is the game's "redirect" icon (`icon_redirect`, 42 by 42), a box with an arrow pointing out of it. The icon is in
  the frames atlas, which the panel's own frame comes from. Under the cursor it is `icon_redirect_hover`.
- Hovering also shows "Open Workshop Page" as a tooltip.
- It is in the panel's top right corner, 20 pixels in from each edge, beside the mission's picture.
- It isn't in the grid of loot counters, which is for tomes and grimoires. The bottom of the panel has "Completed
  With", where the window's layout keeps a place for a select button (`select_button`).
- It plays the game's button sounds (`play_gui_lobby_button_01_difficulty_confirm_hover` and `_click`), as the legacy
  mission window's select button does.
- It is shown only on the Custom Missions area, for a mission whose key has a Workshop id.
- With a gamepad it is hidden, as the game hides widgets marked `disable_with_gamepad`.

### The end screen

- When a mission is won, the victory screen shows the mission's picture, name and act, and the frame for the
  difficulty it was beaten on (`ui/act_presentation/act_presentation_ui.lua`).
- For a level that isn't in an act, the screen skips its setup but still draws. So it shows the placeholder texts
  "Catacombs" and "ACT IV".
- For custom missions this mod fills it in, with the mission and its group's name in the act's place.

## What the player beat

### Recording it

- When a mission is won, `StatisticsUtil.register_complete_level` (`managers/backend/statistics_util.lua`) records it.
  It records the completion per hero, the collectibles, the highest difficulty, the completion per career and
  difficulty, and the mission streak.
- It returns early for levels that aren't in `UnlockableLevels`, so it would record nothing for custom missions.
- This mod puts the custom mission into `UnlockableLevels` while that function runs, and takes it out afterwards. The
  game's own code then records it, into the statistics this mod creates for each level.
- Keeping custom missions out of `UnlockableLevels` the rest of the time matters. The game sends a mission's index in
  that list to the backend as the last played mission, and quests and achievements count the missions in it.
- Painting scraps are recorded when one is picked up, not when the mission is won
  (`InteractionDefinitions.pickup_object.client.stop`, `unit_extensions/generic/interactions.lua`).
- Every scrap counts toward the weekly quests (`collected_painting_scraps_unlimited`).
- A scrap counts toward the level's scraps (`collected_painting_scraps`) and toward all scraps
  (`collected_painting_scraps_generic`) only on a level in `UnlockableLevels`. The mission panel's scrap counter shows
  the level's scraps. The painting achievements `gecko_scraps_generic_*` count all scraps.
- This mod puts the custom mission in `UnlockableLevels` while the pickup is recorded, as it does for a won mission. So
  a custom level's scraps unlock paintings as the game's own do.
- The level's own scrap achievements (`gecko_scraps_<level>_*`) are only made for the game's levels, and the counter
  takes its total from them. A custom level's counter would have none, and show "x0" in green with the check mark, as
  if complete.
- So a custom level that spawns scraps gets the total the game's levels show. That is the most scraps a level counts,
  the last of `QuestSettings.scrap_count_level`, 30. The counter reads "0/30".
- A custom level that spawns none gets no scrap counter.
- A level spawns scraps with `painting_scrap` in its `pickup_settings` and a pickup spawner that allows them. It shows
  the counter with `loot_objectives`, which is `{}` for none of the others.

### Keeping it

- The game rebuilds the player's statistics every time a level loads. `StateIngame` removes the local player when it
  exits. The next level adds them again, and registers their statistics with the backend's values
  (`managers/player/player_manager.lua`, `add_player`).
- A statistic gets a value there only if it has a `database_name` and the backend has a value under that name. Without
  one it starts at 0 again. A won mission would be recorded in the mission and lost on the way back to the keep.
- So every custom mission statistic has a `database_name`, and the game keeps it as it keeps its own.
- The name is the statistic's path, for example `completed_career_levels/es_mercenary/<level key>/hard`. No other
  statistic has that path. Level keys hold the Workshop id, so the values stay with the mission whatever else changes.
- The statistics also have `source = "player_data"`, which is what the game gives the statistics of its DLC levels.
- Each player's game keeps that player's own statistics, on a host and on a client alike.

### Saving it

- Since 6.14 the Modded Realm has a local backend (`use_offline_backend`), which stands in for the game's servers.
- When the game saves the player's statistics, it sends the changed ones that have a `database_name`
  (`BackendInterfaceStatisticsPlayFab.save`). The local backend stores them under their names, whatever they are, in
  the game's own save. It gives them all back when the game starts (`savePlayerStatistics3` and `loadPlayerStatistics`
  in `settings/offline_backend_playfab/cloud_script/cloud_scripts.lua`).
- So this mod saves nothing itself. It has no save file of its own. The `custom_content` file that older versions kept
  in the game's save folder isn't read, and what it holds isn't copied over.
- The game's save is on this PC only. Its `settings.ini` has `disable_cloud_save = true`
  (`managers/save/save_manager.win32.lua`).
- "Update offline data" on the title screen clears the local backend's statistics and copies the official realm's over
  them (`PlayfabBackendSaveDataUtils.update_offline_data`). The official realm has none of the custom ones. So a player
  who uses it loses their custom mission progress and challenges, with the rest of their Modded Realm progress. This is
  accepted.

## Achievements

- A level mod can give its levels achievements, such as Well Watch's "both wells survive" from Vermintide 1. They are
  in the game's quest book, Okri's Challenges (see "Achievements in Okri's book").

### Declaring them

- A level lists its achievements in an `achievements` field, in the order the book shows them. Each one has these
  fields:
  - It has an id, unique within the level.
  - `name` and `desc` are text ids. `desc` is optional.
  - `goal` is how many times it has to happen. The default is 1. With a goal above 1 the book shows the progress.
  - `requirements` are its named parts, a list of `{ id, name }` with the name a text id. The achievement is complete
    once each part has been counted. The book lists the parts under it, each checked once done, as the game's own
    achievements with parts. Its goal is the number of parts, so with more than one the book shows how many are done.
    It can't have a `goal` too.
  - `icon` is one of the game's achievement icons (`gui_achievement_icons_atlas`). Without one the book shows the
    level's map picture.
  - `display_completion_ui` means that when it is counted to its goal during the level, the game tells each player who
    hasn't completed it to finish the level to complete it.
  - `time_limit` is in seconds, for one that the level's terror events time. `difficulty` is the easiest difficulty it
    counts on (see "Triggering them").
  - `reward` is what the player can claim in the book once it's complete (see "Rewards"). It is a table with the fields
    of the game's items (`ItemMasterList`), so a modder can copy them from one:
    - `display_name` and `inventory_icon` are required. The icon is one of the game's, or one in an atlas
      the mod adds with VMF, such as an icon it already has for an item (see "Rewards").
    - `item_type`, `information_text` and `description` are optional text ids. `item_type` says what it is, as the
      game's `frame` does with "Portrait Frame". It is "Reward" without one.
    - `rarity` is one of the game's, and picks the icon's background and the name's colour. It is `plentiful` without
      one.
- vmb's levels keep the list in `achievements.lua`, which `level.lua` loads, so vmb's Toolcenter files can read it too.
- `name`, `desc`, `icon`, `display_completion_ui` and `requirements` are named and work as the fields of the game's own
  achievement templates.
- The game has no hidden achievements, so there's no `hidden` field.
- A level can have any number of them.
- If any of a level's achievements is wrong, an error says so and the level is added without them. An achievement is
  wrong when it has no id, an id twice, no name, a goal below 1 or not a whole number, a part without an id or a name,
  a part id twice, or both a goal and parts. A reward without a `display_name` or an
  `inventory_icon`, or with a rarity the game doesn't have, makes it wrong too.

### Keeping count

- Each achievement counts in its own player statistic, `<mod>_<level>_<id>`. That is the mod's name, the level's name
  as the mod gave it, and the achievement's id.
- Each part counts in its own, `<mod>_<level>_<id>/<part id>`. The slash keeps an achievement `gates` with a part
  `left` apart from an achievement `gates_left`.
- No two loaded mods have the same name, since the framework refuses the second (`duplicate_mod_name`). So no two
  levels' statistics do.
- vmb names them the same way in a Toolcenter test run, so a level's flow and terror events can use the full name and
  it works in both. The name doesn't start with the level's key, which has the Workshop id in the game and not in
  Toolcenter.
- An achievement is complete when its count reaches its goal. One with parts counts how many of its parts have been
  counted.
- These statistics are created, kept and saved like the statistics for what the player beat.
- Their names go into the `statistics` network lookup with the level's other names, so the host can send them to
  clients.

### Triggering them

The host adds to the count for every player at once. There are three ways to count:

- From the level's flow, with the game's "increment all players stats" node
  (`flow_callback_increment_all_players_stats`). The node is given the statistic's name, `<mod>_<level>_<id>`, or
  `<mod>_<level>_<id>/<part id>` for a part.
- From Lua, with `level:increment_achievement(id)` on the level `mod.levels:add` returned, or
  `level:increment_achievement(id, part_id)` for a part. It counts for the host and sends `rpc_increment_stat` to the
  clients, as the flow node does. On a client it does nothing, so level code can call it everywhere.
- From the level's terror events, for an achievement with a `time_limit`, as the game's own timed challenges. The step
  `set_time_challenge` starts the time, and `has_completed_time_challenge` counts it if it's within the limit. Both
  take `time_challenge_name`, which is the statistic's full name `<mod>_<level>_<id>`, as the flow node does.

For the timed ones:

- This mod doesn't take an achievement's id in `time_challenge_name`, and doesn't rewrite the level's terror events.
- The game reads the limit from `QuestSettings[<statistic>]`. It reads the difficulties it runs on from
  `QuestSettings.allowed_difficulties[<statistic>]`. The step crashes without them.
- So this mod adds both. The difficulties are the achievement's `difficulty` and the harder ones, or every difficulty
  without one. Fields are taken as given, with no check.

`level:achievement_completed(id)` says whether the player on this machine has completed an achievement, from the same
statistic the book reads.

### Counted during the level

- As with the game's own challenges, an achievement can be counted as soon as its goal is met, and is kept only if the
  level is won.
- The game saves statistics when a level is won and when one is lost (`stats_interface:save()` in
  `state_ingame_running.lua`). On a loss it first puts back every persistent statistic the level raised
  (`statistics_db:reset_persistant_stats()`, to `persistent_value_mirror`). A player who leaves the level saves
  nothing.
- The custom statistics are saved by the game with its own, so they follow the same rules.
- With `display_completion_ui`, the achievement is on the game's own list. The achievement manager checks those that
  aren't complete through the level (`setup_incompleted_achievements`, `_check_for_completed_achievements`).
- When one's `completed` turns true, the manager shows its "finish the level to complete the challenge" chat message
  (`finish_level_to_complete_challenge`) to the player on that machine. This mod doesn't show that message itself.

### Well Watch and Waterfront

- Well Watch's achievements (Vermintide 1 Mini-Missions) are Vermintide 1's "Not On Your Watch (Nightmare)" and
  "(Cataclysm)", for winning on that difficulty or higher without a well being poisoned.
- The mod counts them in Lua. When the players win, the host checks that neither well's health is dead, and counts the
  achievements for the difficulty.
- Waterfront's are Vermintide 1's "Coordinated Assault (Nightmare)" and "(Cataclysm)", for escaping the second
  warehouse within 45 seconds of the first and then winning. The mod times the level's hidden speed run mission for
  them.
- Waterfront's "objectives achieved" chat message is the game's own, from `display_completion_ui`.

### Testing them

- `/achievement <level> <achievement> [count]` changes the local player's own count of any custom level's achievement.
- It marks the statistic as changed, so the game saves it. In the keep that happens at once. In a mission it's kept if
  the mission is won, as a real count is.
- Without a count it makes an incomplete achievement complete, and a complete one 0 again. With a count it sets that
  count.
- The level is its key or the name its mod gave it, such as `well_watch`. When two mods have a level of that name, it
  needs the key.
- An achievement that is no longer complete has its reward unclaimed again.
- Without a known achievement id it lists the level's ids.
- It counts for this player only, without the host. So it is for checking the book, not the counting.
- The command is only added when the Developer Tools mod (`dev_tools`) is loaded, once all mods have loaded.

## Achievements in Okri's book

- The custom levels' achievements are in the game's quest book, Okri's Challenges, under a "Custom Missions" category.
- The mission panel has a Challenges button beside the Mod Page button for a mission with achievements. It opens the
  book at them.
- The code is `QuestBook.lua`, and the button is in `Map.lua`.
- The book's code was checked in the shipped Lua (decompiled `hero_view_state_achievements.lua`,
  `achievement_manager.lua`, `achievements_outline.lua`, `backend_interface_loot_playfab.lua`). It is the same as the
  6.12.1 source there.

### The category

- The book's layout is `AchievementOutline` (`managers/achievements/achievements_outline.lua`). It is one table the
  game reads whenever the book opens.
- Once all mods have added their levels, this mod adds a category named as the map's area. Its name is "Custom
  Missions" (`custom_content_area_name`).
- The category has a part for each of the map's groups that has levels with achievements. The book's Levels category
  has a part for each of the game's campaigns in the same way.
- The parts are in the map's order, by group name. Each lists its levels' achievements in the map's order too
  (`group_order`). The parts are filled when the book is set up.
- The book looks a part's name up as a text id. A part's name is its group's text id, or `custom_content_mod_name_<mod>`
  for a mod's own row.
- The category is not on the book's summary page (`present_progression = false`).
- The book makes its category tabs from the outline each time it opens, so one more fits.
- A tab's list has 11 items for its category's parts (`CATEGORY_LIST_LIMIT`), and the game fills one for each part. So
  a twelfth group would crash the book.
- The Custom Missions tab gets an item for each part, copied from the first, before the game fills them. The list is
  as tall as its parts, and the book scrolls its tabs.
- Every entry's widget has the definition's own list of passes, since `UIWidget.init` doesn't copy it. So an entry
  that shows a level's picture gets a list of its own before its icon pass is changed.
- A mod reload takes the category and the templates out and puts them back.
- The achievement manager of a level keeps its own lists of templates. `_templates` has every template for the
  platform, made when the manager is created. `_incompleted_achievements` has the ones with `display_completion_ui`
  that aren't complete, made when the level starts.
- The manager checks one of each list each frame. It crashed on a custom template taken out between a reload's unload
  and the next setup (`_achievement_completed`, 2026-12-13).
- So the custom templates are taken out of those lists too, and out of `_achievement_data`.
- A setup while a manager runs puts them in as the manager would. They go into `_templates` where it lists every
  template, which is the `debug` platform, since a custom template has no platform id. They go into
  `_incompleted_achievements` when they have `display_completion_ui` and aren't complete.
- The game's list of parts wraps a name too long for its line onto a second one, which runs over the next part. In
  Custom Missions' list a name stays on one line.
- Its font is made smaller until it fits (`dynamic_font_size`, as the book's title does). It has to fit in the part's
  width less 40 pixels on each side.
- The styles are shared by whichever category a tab shows. So `_populate_tab` sets this for Custom Missions, and puts
  the game's settings and font size back for the others.

### The entries

- Each achievement is an `AchievementTemplates.achievements` template named after its statistic, `<mod>_<level>_<id>`.
- The template has the achievement's `name`, `desc`, `icon` and `display_completion_ui`. It is `completed` when its
  statistic reaches its goal. It has `progress`, the count and goal, when its goal is above 1.
- The template needs an icon. One that names none gets `achievement_trophy_01`, and its entry shows the level's map
  picture instead.
- The book draws with the in-game UI's renderer, which has the level pictures' materials.
- A level picture is a standalone texture, which the game draws without the list's mask
  (`UIRenderer.script_draw_bitmap`). An entry scrolled half out of the list would show its picture past the list's
  edge, and in the wrong place. The game only masks an atlas texture, with its atlas's masked material.
- So each level picture's material file also has a masked material, `<level_image>_masked`. Its shader is
  `gui_gradient:DIFFUSE_MAP:MASKED`, as in the game's own masked materials. vmb writes it for new levels.
- Every level is taken to have the masked material. A level doesn't declare it.
- This mod adds an atlas entry of one picture for the book, `<level_image>_book` (`UIAtlasHelper._ui_atlas_settings`).
  It is drawn with the picture's material, and when masked with its masked one.
- A level without a picture of its own shows the game's, which is an atlas texture already.
- The picture is drawn 153 by 153 over the frame's dark opening. The opening is 127 by 128 in `achievement_left`. It
  is an octagon with its corners cut 26 pixels at 45 degrees.
- The picture's octagon cuts its corners more than the opening does, so at that size the corners close.
- The book draws an entry's icon over its frame, and the opening is solid black, so the picture can't go under the
  frame. The picture's sides would go over the frame, so it is cut to the opening in code.
- The icon's pass is given a pass type of this mod's, `UIPasses.custom_content_level_picture`. It draws the picture as
  27 rectangles of it, one for each pixel of the corners' cut. Each is narrower and taller than the one before.
  Together they cover the opening's octagon (`UIRenderer.draw_texture_uv`, with the picture's part as UVs).
- Each rectangle is drawn with the picture's masked material, so scrolling still cuts it off.
- The game looks a pass's draw up by its type each time it draws, and each entry's passes are its own. So only custom
  entries change.
- Templates without a Steam id aren't checked for Steam unlocks.
- A part lists several levels' achievements, so their descriptions name the level. Waterfront's say "on Waterfront"
  again.

### Rewards

- The achievement manager asks the backend for every entry's reward and whether it was claimed. For an id the backend
  doesn't know, both are nil.
- Completed ones aren't sent to the backend (`AchievementManager.STORE_COMPLETED_LEVEL` is false).
- The book shows a completed, unclaimed entry as waiting to be claimed, and claiming would send the backend its id. So
  after `_setup_achievement_data`, the entry of a custom achievement without a reward counts as claimed once it is
  complete. The book shows it done.
- The backend isn't hooked. Modded play uses either the PlayFab or the local loot backend.
- An achievement with a `reward` waits to be claimed, as the game's do. The level mod decides what claiming gives. The
  game's own items, chests and currency can't be given, since the game's server hands those out.
- `level:on_reward_claimed(id, func, call_on_launch)` sets the function a claim calls. The reward in `achievements.lua`
  is only data, since Toolcenter test runs read that file too and have no mods. The function runs on the claiming
  player's machine.
- With `call_on_launch`, the function also runs each time the game starts once the reward is claimed. That is for a
  reward the mod has to give again then, such as an item it adds. It runs when the player first enters `StateIngame`,
  since the game loads the player's statistics there. It doesn't run again with each level.
- After a mod reload it runs as soon as the mods have loaded, since the level mod has started over.
- `level:reward_claimed(id)` says whether this player has claimed it. It is false until the player is in `StateIngame`.
- Each claim is kept in a statistic, `<mod>_<level>_<id>//claimed`, so it is saved with the player's account. The two
  slashes keep it apart from a part with the id `claimed`. It has no network lookup name, since other players are never
  told about a claim.
- An achievement that gets a reward later can be claimed by players who have already completed it.
- `AchievementManager.claim_reward` and `claim_multiple_rewards` are hooked. Custom achievements are claimed there, and
  only the game's go on to the backend. With only custom ones, the book gets an id the backend has no loot for.
- A claim is saved (`Managers.backend:commit()`) before the level mod's function is called.
- After the book has shown what the backend gave (`_setup_reward_presentation`), it shows the custom rewards in one
  pop-up.
- The entry shows the reward's icon and background, and the game's item tooltip for it.
- That tooltip shows an item's `information_text` only for some of the game's item types. So its drawing is hooked
  (`UITooltipPasses.item_information_text`), and a custom reward's is drawn as a portrait frame's, whatever its type.
- A mod's own icon needs nothing made for the reward. It has to be in a VMF atlas (`custom_atlas`) with a `size`, and
  the atlas's material has to be injected into `ingame_ui`, whose renderer draws the book.
- The book draws icons masked, and drawing with a missing material crashes. So as the entries are made, this mod looks
  for the atlas's masked material in the book's renderer (`Gui.material`), as for the lobby browser's small pictures.
  An icon without it is drawn unmasked, past the list's edge.
- The game draws a claimed reward's icon with its atlas's masked saturated material. VMF has no way to give one. So
  this mod uses the atlas's masked material then, and a mod's own icon keeps its colours once claimed.
- `item_type` shouldn't be a type of the game's that needs more than these fields, such as `weapon_skin`, `deed` or
  `loot_chest`. The tooltip reads the item's other data for those.
- Without a reward, the entry's slot would show the game's placeholder, a red X. So after the book makes its entries
  (`_create_entries`), the slot is drawn see-through. That covers its background, swirl, icon and hover.
- For one without a reward, where a claimed one says "Reward Claimed", a complete one says "Completed"
  (`custom_content_achievement_completed`), on the game's banner.
- The entry's progress frame is a box on the right. The widget draws it while `draw_bar` is true, its default. It is
  turned off for an achievement whose goal is 1, which has no progress to show.

### The button

- The Challenges button is the skull book of the book's own Quests button (`achievement_button_icon_quests`, 90 by 90,
  shown 42 by 42). It is white line art like the Mod Page button's icon.
- Under the cursor it shows its glowing version (`achievement_button_icon_quests_glow`). Its tooltip is "Okri's
  Challenges" (`achv_menu_title`).
- It is 10 pixels under the Mod Page button. Left of it is an X/Y count of the mission's complete achievements, green
  when all are complete.
- The count is part of the button. Hovering either turns the count the game's hovered-text orange (`font_title`).
  Clicking either opens the book.
- The button's width is set to the count's before each draw pass, which places it by its width.
- The count and the button only show when the mission has achievements in the book.
- The icon is cropped from the shipped `gui_menus_atlas`, decoded from BC7 with `texture2ddecoder`. The source's atlas
  coordinates are older than the shipped ones.
- The map's renderers have the menus atlas (`ingame_ui_settings.lua`).
- It plays the Mod Page button's sounds, and is hidden while a gamepad is in use, as that button is.

### Opening the book

- A click opens the book as the game's own pop-ups open it at a tab (`common_popup_settings.lua`). It uses
  `hero_view_force`, with the `achievements` state and the start state
  `{ { layout_name = "achievements" }, { tab_index = <the category's index> } }`. That opens the category at its first
  part.
- When the book's state has entered, this mod picks the part of the level's group (`_on_tab_list_pressed`).
- Opening the book closes the map.

## The test plan

- The checks to make in the game are in `TEST_PLAN.md`. It has the cases for a host and its clients. They come from
  "Playing together with different level mods", and from what the host does for the clients in "What the player beat"
  and "Achievements".
- It has no cases for one player.

## No flow node for challenges

- A level counts a challenge by calling the method on its level, `level:increment_achievement`. That is the design.
- This mod has no flow node of its own for it. This section records what the node would have been, so the question
  doesn't have to be worked out again.

### What it would be for

- A level can count a challenge from its flow with the game's "Increment All Players Statistics" node and the
  statistic's full name, `<mod>_<level>_<id>`. An example is `mini_missions_v1_port_well_watch_no_deaths`.
- That has two problems:
  - A name with a typo, or a name the game doesn't know, stops the game with an error when the node fires
    (`StatisticsDatabase._create_stat`).
  - The game's node stops the game on a client (`send_rpc_clients` asserts it is the host). So the level's flow has to
    make sure only the host fires it.
- No level counts a challenge from flow yet. Well Watch and Waterfront count theirs from Lua
  (`level:increment_achievement`), which has none of these problems.

### The node

- It would be a node of this mod's own, in the level editor's flow menu.
- Its name would be "Count Challenge", but the name is open. Its category would be "Custom Missions".
- Its inputs would be `challenge`, the achievement's id, and `part`, a part's id, for an achievement with parts.
- It would do what `level:increment_achievement(id, part_id)` does, for the level that is running. The host counts for
  every player, a client does nothing, and an unknown id logs an error and counts nothing.

### What it takes

- A node is defined in a `.script_flow_nodes` file and names a Lua function. The engine calls the function when the
  node fires.
- Three things need the node, each in a different place:
  1. The game. The function has to exist when the node fires. This mod would define it as a global, as the game
     defines its own flow functions. It is a few lines, next to `Level:increment_achievement`.
  2. The level editor. It lists the nodes of the `.script_flow_nodes` files in its project, which is the Modding Tools
     Content. So the file has to be in the Content. vmb already keeps files of its own there for levels, and would add
     this one.
  3. The compiler. vmb's notes say a flow doesn't compile without its nodes' definitions, which is why every build
     stages the game's `global.script_flow_nodes`. So the file also has to be in each level mod's staged source. vmb
     would write it there, as it writes `bundle_stripping.sjson`.
- Test runs need one more thing. A Toolcenter test run has no mods, so the function is missing there. vmb's files in
  the Content would define one for test runs that does nothing, as they stand in for the rest of this mod.
- So it is a small change to this mod. In vmb it is the file in two places, and the function for test runs.
- A modder who doesn't use vmb would have to place the file by hand.

### For and against

For:

- A level's flow holds only the challenge's id, not the full name.
- A wrong id is an error in the log, not a stopped game.
- The node can sit anywhere in the flow. It ignores clients itself.
- The node is in the editor's menu under this mod's name, with its two inputs named.

Against:

- Nothing needs it today. Both levels with challenges count them from Lua.
- vmb has to keep one more file in the Content and one in every staged build, and they must match the function this
  mod has. A level built with an older vmb, or loaded with an older version of this mod, would name a function that
  isn't there.
- Levels made with the node need this mod's function forever. The node's name and inputs can't change later without
  opening every level that uses it.

### A smaller way

- Keep the game's node, and make this mod accept the short name. The game's node can be given a name that is no
  statistic. When `<mod>_<level>_<name>` for the running level is one of its challenge statistics, this mod would
  count that one, on the host only.
- That is a hook on the game's `flow_callback_increment_all_players_stats`, in this mod alone, with no file for vmb to
  place.
- It removes the problem on clients. A name the game doesn't know still stops the game. The node is still the game's,
  with one input for both the id and the part (`<id>/<part id>`). A test run would need vmb to do the same.

### Not checked

Each of these decides whether the node could work at all. None has been checked.

1. The editor lists a node from a `.script_flow_nodes` file that vmb put in the Content, after Refresh. The docs say
   such files can be anywhere in the project.
2. A level that uses the node compiles in vmb's staged build with the file staged beside it. Staged builds already
   hold one such file from a subfolder of the Content (`script_flow_nodes/bulldozer/enemy_variations`), so subfolders
   seem to be read.
3. In the game, the node calls this mod's global function. The docs say the function is looked up when the node fires,
   so a function a mod defines at load should be found.
4. In a test run without the function, what the engine does when the node fires. This decides whether vmb has to
   define one there.
5. For the smaller way, whether a hook on the global `flow_callback_increment_all_players_stats` is called, or the
   engine keeps the function it found first.

# Custom Missions Support

A mod that other level mods build on. It adds their levels to the game, shows them on the map, saves which
difficulties the player beat them on, and lets players with different sets of level mods play together. It starts as
its own mod; if it works out, it can move into VMF.

Paths to game code are relative to the game's `scripts` folder.

## 1. Registering levels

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

- `mod.levels:add(name, definition)` adds a level and returns it: a table with `name`, `key` (the key the game knows
  it by), `mod` and `definition`. It is a table so that more can be added to it later.
- `mod.levels:get(name)` returns a level the mod added.

The levels are registered in `on_all_mods_loaded`, as nothing in the game needs a level before that point. After that
they can't be added, and trying logs an error. `update` and `remove` were taken out on 2026-12-20 (the user asked):
no mod used them, and they made the registry track changes.

This mod gives each mod its `levels` object by hooking `VMFMod.init`, which VMF runs before a mod's script. So it has to
load before the level mods: in the launcher, level mods go below it. A level mod checks for `mod.levels` and logs an
error without it. A `_data.lua` field was considered too, but VMF drops the data fields it doesn't know, so this mod
would have to hook how VMF reads them. If this moves into VMF, `mod.levels` becomes one of VMF's and the load order no
longer matters.

This mod's files share nothing through `mod`. `custom_content.lua` makes the registry and the other parts and passes
the registry to the ones that need the levels.

### Level keys

The game knows each level by its key: in `LevelSettings`, the network lookups, the lobby data, the statistics and the
saved progress. A custom level's key is its mod's Workshop id and the key the mod declared, joined by an underscore:
`3846702734_test_level`. The Workshop id is unique, so modders don't have to make sure their keys don't collide with
other mods', and saved progress stays with the mission when its mod is renamed.

The mod manager reads the Workshop id from Steam and VMF keeps it as the mod's `workshop_id`, from when it creates the
mod. The level `mod.levels:add` returns has its full key, for example for a chat command that starts the level.

### Fields

A definition has `level_settings`, a table of the level's `LevelSettings` fields, and fields only this mod reads. Other
fields are left alone, so a level made for a later version of this mod still loads in this one. The user asked for one
place for a level's settings (2026-12-14). Before, the definition's other fields were `LevelSettings` fields too, and
won over `level_settings`.

In `level_settings`:

- `display_name` (required): the mission's name.
- `level_name` (required): the level's resource path.
- `description_text`: the text in the mission panel. Without it the panel shows no description.
- `level_image`: the mission's picture on the map, the victory screen, the score screen, the lobby browser and the
  mission vote. It can be one of the game's pictures, or a GUI texture of the level mod's own. Without it the game's
  generic mission picture is shown.
- `small_level_image`: the mission's small picture (97 by 58, with a black edge 2 pixels wide, as the game's are), which
  the lobby browser's list of games shows. Without it, or when the game doesn't know the texture's name
  (`LevelHelper.get_small_level_image`), the list shows a "?" picture.
- `mechanism`: "adventure" unless the level sets it. The game gives its own levels this in a loop when it starts
  (`settings/level_settings.lua`), before a mod can add a level. The loading screen picks its music by it
  (`StateLoading._trigger_loading_view`), so without it a custom mission's loading screen had no music.

The fields only this mod reads:

- `level_image_material`: the material that holds a picture of the mod's own. This mod registers the picture with
  VMF and adds the material to every UI renderer that draws mission pictures. VMF knows a renderer by the file that
  creates it: `ingame_ui` for the in-game UI, which draws the map, the victory screen, the lobby browser and the
  mission vote, and `level_end_view_base` for the score screen. A renderer without the material crashes when it
  draws the picture, so level mods don't add the picture to renderers themselves. The mission vote and the game
  settings windows size the picture by its atlas settings (`UIAtlasHelper.get_atlas_settings_by_texture_name`), which a
  picture of a mod's own doesn't have, and crashed. While they set the picture, this mod gives it the size of the
  game's mission pictures (`level_image_any`, 168 by 168).
- `small_level_image_material`: the material that holds a small picture of the mod's own. This mod adds the picture's
  name to the game's textures that aren't in an atlas (`UIAtlasHelper.add_standalone_texture_by_name`), as VMF's
  custom textures aren't counted there, and adds the material to the in-game UI's renderer.
- `group`: the text id of the map row the mission is in. Missions of any mods with the same id share the row, named by
  the id's text. Without it, the mission is in its mod's row, named after the mod.
- `group_order`: sorts the missions in a group. Missions without it come first, then they are sorted by key.
- `hidden`: keeps the mission off the map, which is what hub levels like the inn need.
- `terror_events` and `weighted_random_terror_events`: the level's terror events and random chunks, the two tables a
  game level's `terror_events_<level>.lua` returns. This mod puts them into `TerrorEventBlueprints` and
  `WeightedRandomTerrorEvents` by the level's key and sets up the chunks' weights, as the game does for its own levels
  (`settings/terror_event_blueprints.lua`). The game reads them by the level's key whenever it needs them: the terror
  event mixer, the conflict director and the enemy package loader, which preloads the breeds they spawn. Where the game
  stops on a random chunk that names an event the level doesn't have, this mod logs an error. `no_terror_events` is
  left alone: the game only reads it at boot, to pick which levels' terror event files to load.
- `missions`: the level's missions, by name. This mod adds them to `Missions`, named as the game names its own
  (`settings/missions.lua`).
- `mission_templates`: the level's own mission templates, by name, for its missions' `mission_template_name`. This mod
  adds them to `MissionTemplates` (`entity_system/systems/mission/mission_templates.lua`). A template is a table of
  functions (`init`, `update`, `evaluate_mission` and others), which a level's file can return like any other table.
- `conflict_settings`: the entries the level adds to the game's conflict tables, by table and then by entry name. The
  tables are the ones whose set-up this mod does as the game does (`settings/horde_compositions.lua`,
  `settings/conflict_settings.lua`), set up in this order: `horde_compositions` (`HordeCompositions`),
  `horde_compositions_pacing`, `horde_wave_compositions`, `patrol_formations` (`PatrolFormationSettings`, the game's
  DLC key for it) and `conflict_directors`. They are the conflict tables the game looks entries up in by name
  (2026-12-17). A director's horde, pacing, intensity, boss, specials, roaming and pack spawning settings are only read
  from the director (`conflict_director.lua`), so a level puts them straight into it, and the user had those tables
  removed. So was `pack_distributions`: the game only reads `PackDistributions` under a fixed name
  (`spawn_zone_baker.lua`). The game builds the dice of horde and pack spawning settings only for those in its named
  tables (`conflict_settings.lua`), so this mod builds them for a director's own when it sets up the director. Each key is
  the game table's name in snake_case, like the keys of the level's other files. Only these tables are added to, as the
  user asked (2026-12-14). Any other key is left alone, so a level made for a later version still loads. `BreedPacks` is left out: its
  set-up uses a function private to `breed_packs.lua`. An entry replaces one of the same name, as a DLC's would: the
  user didn't want names checked. The level picks one of its directors in `conflict_settings` in `level_settings`, and
  a path marker's `roaming_set` picks one for a zone. The entries are data the level returns, not code that writes into
  the game's tables, so this mod knows which entries are new and sets up only those.
- `game_tables`: the level's entries in the game's other tables, in the same form (2026-12-17). It takes
  `area_damage_templates` (`AreaDamageTemplates.templates`), such as a level's poison cloud, and `explosion_templates`
  (`ExplosionTemplates`), which the Trigger Explosion flow node takes by name. Each explosion template gets its name, the
  game's only set-up for them (`explosion_templates.lua`). It also takes `buff_templates` and `group_buff_templates`
  (the user, 2026-12-17). The flow node Add Group Buff takes a group buff by name, which gives every hero its buff, as
  Bogenhafen's city level gives `blightreaper_curse`. A level's buff uses the game's buff functions, perks and icons.
  The other tables were checked and left out, as vmb's
  `AGENTS.md` lists: a level can't reach them, or they need more set-up than an entry. The game sends their names
  as indices in a network lookup, so this mod puts the level's names in that lookup itself, and the level doesn't list
  them in `network_names`. The user chose a field of its own over `conflict_settings`, as these aren't conflict
  settings, and the name `game_tables`, as not every table it may take is a template.
- `dialogue`: the level's dialogue. `files` lists dialogue files, and `block_auto_load_files` keeps the game's dialogue
  for every level out of this one. This mod puts them in `DialogueSettings.level_specific_load_files` and
  `DialogueSettings.blocked_auto_load_files` by the level's key, which the dialogue system reads when the level starts
  (`dialogue_system.lua`). A game DLC adds the same through its `dialogue_settings` and `blocked_auto_load_files`.

`display_name`, `description_text` and `group` are text ids in the level mod's own localization file. When a mod
declares levels, this mod adds every text of its file to the game with `LocalizationManager:append_backend_localizations`,
the table `Localize` checks before the game's strings files (the game puts the store's texts there). So its missions'
and locations' texts work too. Each text is picked as VMF picks it: the player's language, else English. This mod
gets each file's table by hooking `vmf.initialize_mod_localization`, as it loads before the level mods. The options menu
makes a new localization manager on a language change, so the texts are added to it again. This mod's own file is
added whole when it loads, and each level mod's name gets a text id (`custom_content_mod_name_<mod>`) for the map
group of a mod without `group`, which Okri's Challenges names its part with. Until 2026-12-20 a hook on
`LocalizationManager._base_lookup` searched the mods' files on every `Localize` call, and this mod added its own texts
one id at a time and made up the book's part names at runtime; the user had both replaced.

- `loading_screen`: the material of the level's own loading screen, which the level mod's package has. This mod hooks
  the loading view to show it.
- `on_reload`: a function this mod calls when a mod reload is asked for in the level, in place of the reload, which it
  calls off in every custom level (see "Reloading the mods" below).
- `package`: a package of the level mod that holds the level. vmb puts every level mod's levels in one package,
  `resource_packages/<mod>/levels`, and `levels.lua` sets this field. This mod loads it when one of those levels loads,
  and unloads it when the level is left (`level_packages.lua`).
  - It's loaded after the game's packages for the level and the game's global packages. With
    `externalize_dependencies`, vmb leaves the game's resources out of the package. The game crashes when a package
    uses a resource that isn't loaded yet.
  - The game calls `LevelTransitionHandler._level_packages_loaded` every frame while it loads a level, and waits until
    it returns true. The package is loaded from there, so the game waits for it too.
  - It's unloaded before the game's packages, since it uses them.

### Ending a mission

In a custom level, players in the end areas complete the level after a countdown, like the game's portal end zones
(`EndZoneSettings.end_zone_timer`, 3 seconds). The game's own check would win as soon as every player who isn't down
is in an end area. An end area only counts once the level's flow turns it on with the "End of Level Area" node, such
as when a coach's door closes. If a player leaves, or the area is turned off, the countdown starts over. Completing
the level also sends the areas' units their `lua_level_completed_triggered` flow event, which the game's adventure
levels never get.

A `_data.lua` field would be nicer, but VMF doesn't keep the data table after it reads it, so a separate mod can't see
the data of mods that loaded before it. That option comes back if this moves into VMF.

For each level, this mod:

- fills in the `LevelSettings` fields the level leaves out, with defaults that suit a level whose resources come with
  its mod, in the mod's own package or in its `package` field, and sets `level_id` to the key, like the game does for
  its own levels;
- adds the level to `NetworkLookup.level_keys` and `NetworkLookup.mission_ids`, and its other names to the network
  lookups (see "The other names" in part 2);
- creates the statistics the game keeps for every level in `UnlockableLevels` (`managers/backend/statistics_definitions*.lua`):
  completions per hero, per career and difficulty (`completed_career_levels`), the highest difficulty beaten, the
  collectibles, and the mission streak of the careers that have one.

Fields that only this mod reads are removed before the settings go into `LevelSettings`.

**Reloading the mods.** `LevelSettings` keeps the levels through a mod reload, and they are added again once every mod
has loaded. In between, the level mods' packages are unloaded, and with them the materials of the levels' pictures.
The map could be opened in that time, and it crashed drawing the selected mission's picture
(`Material level_image_well_watch not found in Gui`). So when this mod unloads, the levels get the game's pictures
(`level_image_any`, and no small picture, which the game shows as its "any" one), and the Custom Missions area is
taken out, since it has no levels until they are added again. A saved area that is missing falls back to Helmgart.
A client that reloads in the host's game takes the host's order again from the host's lobby, which this mod keeps
through the reload. Before, it went back to its own order, so with other level mods than the host's its votes and
counts pointed at other levels (2026-12-19).

A reload asked for while a custom level is loaded is called off, with "Leave the custom mission to reload mods." in
chat (`reload.lua`, the user asked, 2026-12-19). The reload unloads every mod's packages, and the level is in its mod's
package. A level whose definition has `on_reload` gets that function called instead, to reload its own way: the Red
Moon Inn goes to the Pilgrimage Chamber, reloads there and comes back. Before, only the inn kept reloads out of its
level, with a reload hook of its own.

Levels added by mods that don't use this mod stay where they are in the lookups. Players then need the same mods in
the same order for those levels, as before.

## 2. Playing together with different level mods

### The lobby hash

`LobbyAux.create_network_hash` (`network/lobby_aux.lua`) mixes the number of entries in `NetworkLookup.level_keys`
into the hash. Lobby hosts, clients and finders make the hash after mods load, and the lobby finder and the join code
drop lobbies with a different hash. So any mod that adds a level hides its players from everyone who doesn't have it,
in every lobby.

This mod gives the hash the number of levels from before its own levels were added. Players then find each other
whatever level mods they have. The game already hides lobbies on levels the player doesn't have
(`level_exists_locally` in `network/lobby_aux.lua`).

### The second hash

Players without this mod see lobbies with the game's hash, and a custom level in one crashes them (2026-12-07). The
lobby finder only checks one mission, `selected_mission_id or mission_id`. A host in a custom hub with a game mission
selected passes it, and then the lobby browser looks the hub up in `NetworkLookup.mission_ids`, which throws
(`LobbyBrowserConsoleUI._remove_invalid_lobbies`). An invite or a friend join would load a level they don't have.

So a host publishes a second hash while it has anything to do with a custom level (the user's design), and the game's
hash otherwise:

- its current level is a custom one,
- or its selected mission is a custom one,
- or its hub is a custom one (the user agreed), even while it plays a game mission. Otherwise players without the hub
  could join during the mission and be taken to the hub after it. The hub is the mechanism's starting level
  (`Managers.mechanism:get_starting_level()`).

The second hash is made from the game's hash, so everyone with this mod has the same one whatever level mods they
have. Players without this mod don't see those lobbies in the browser or in matchmaking, and an invite or a friend join
fails with the game's own hash mismatch popup.

A host with a custom hub that is turned off, like Red Moon Inn's Replace The Keep, is in the game's keep and publishes
the game's hash. Nothing is hidden then.

How it's done:

- The host writes `network_hash` into the lobby data when the lobby is made (`LobbyHost.update`), and it stays there.
  After each `LobbyHost.update`, this mod compares the lobby's hash with the one it should have and sets it.
- Players with this mod read the second hash as their own, in the places the game reads a lobby's hash: the lobby
  finder's lobbies (`LobbyInternal.get_lobby`), a joined lobby's data (`LobbyClient.lobby_data`, checked by
  `MatchmakingStateRequestJoinGame`), a lobby's data by id (`LobbyInternal.get_lobby_data_from_id_by_key`, checked by
  `StateLoading`) and a lobby's whole data by id (`LobbyInternal.get_lobby_data_from_id`, which invites and friend
  joins start from, and `StateLoading` falls back on).
- Quickplay asks Steam only for lobbies with the player's own hash (`MatchmakingManager.setup_filter_requirements`).
  Steam can't be asked for one of two values, so the hash is taken out of what Steam is asked
  (`LobbyInternal.add_filter_requirements`, the user agreed to searching both). The lobby finder still drops lobbies
  with another hash, as the lobby browser's search, which never asks Steam for the hash, relies on.

Not checked in the game yet.

Not handled, and left that way (the user decided, 2026-12-07: not worth handling):

- A host takes players to a custom hub they don't have: it turns the hub on while they are in its game, by Red Moon
  Inn's Replace The Keep. A player with this mod leaves with the chat message. A player without it would crash.
- A player with this mod but without the host's hub joins the host during a game mission. The lobby looks like any
  other, as both its missions are the game's. After the mission the host goes to the hub and the player leaves with the
  chat message.
- Quickplay can pick a host in a custom hub with a game mission selected for a player who doesn't have the hub, as the
  lobby finder checks only the selected mission. The join then fails with the missing mission popup.

### The level indices

The level the host loads and the lobby's mission are sent by name. Some messages send a level as its index in the
lookup: the client telling the host it loaded the level, every vote, the matchmaking mission sync. So the indices of
the custom levels have to match between the host and each client.

- Every player's lookups start with the same entries: the game's levels, then levels from mods that don't use this
  mod. This mod's levels come after them, in a part this mod owns.
- When a player hosts, they fill that part with their own levels, sorted by key.
- The host puts the list of its custom levels, in order, into the lobby data.
- When a client connects to the host's game, it rebuilds its part to match the host slot by slot. Where it lacks the
  host's level, it puts a placeholder name that no level uses. Its own extra levels go after the host's.
- The tables are changed in place, so all game code that reads them sees the new indices.

The client reads the lobby data when the game makes its network client (`NetworkClient.init`), which starts the
connection to the host's game. Every join gets there, whether it started from matchmaking, an invite or the friends
list. It first did this when the client joined the Steam lobby. But the game joins that lobby while the player is
still in their own game, and then runs its checks. A join that failed a check left the player in their own game with
the other host's order (found in the code, 2026-12-13). None of the messages sent before the network client is made
send a level or one of the other names as an index.

### The other names

A level brings other names that the game sends as indices in a lookup. This mod adds them to the lookups and keeps
them in the host's order the same way, with a list in the lobby data for each lookup. It only changes the lookups a
custom level brings names for: other mods' entries in other lookups, such as weapons' and careers', stay where they
are.

When a level is registered, this mod collects its names by lookup: those it lists in `network_names`, and those the
game takes from a level itself (`network_lookup/network_lookup.lua`), which this mod takes from the same places:

- `terror_flow_events`: the flow events of the custom levels' terror events, except those with
  `disable_network_send`. The host sends them to the clients when a terror event triggers one.
- `locations`: the custom levels' `locations`, which the level's location volumes send between players.
- `music_group_states`: the custom levels' `music_won_state`, which the game adds to its music states.

- `mission_names`: the names of the missions the level declares in its `missions` field.
- `area_damage_templates`, `explosion_templates`, `buff_templates` and `group_buff_templates`: the entries in the
  level's `game_tables`.

Everything else a level brings is in tables the game doesn't keep per level, such as `Pickups`, so a level lists the
names in its `network_names` field, by lookup. A level can bring nearly anything the game has: missions, sounds,
effects, pickups, items such as a torch, hazards and objectives. New enemies are out of scope (the user, 2026-12-17):
a level uses the game's, as The Last Stronghold's Balrog is the game's Minotaur. New buffs are only those made of the
game's parts, in `game_tables`. So
every lookup can be listed there except those of players' loadouts, which a level never adds to: `traits`,
`properties`, `weapon_skins`, `cosmetics`, `hero_names` and `equipment_slots`. They are left to the mods that add
weapons and careers, and names a level lists for them are left out with an error:

```lua
network_names = {
	sound_events = { "my_level_stinger" },
},
```

The host's lobby data lists the lookups it has names for under `custom_content_lookups`, and each one's names under
`custom_content_<lookup>`. A client fills the lookups it or the host has names for. This mod saves a lookup's length the
first time it adds names to it, and later puts its names after that length, so entries a mod adds to such a lookup
itself after that are replaced.

That length, the base length, can differ between players: a mod that adds weapons or careers adds to `buff_templates`
or `sound_events` too, and one player may have it while another doesn't. Then the custom names sit at other indices
for the host and the client. Lining them up after the host's base length was tried and taken out (2026-12-18): it
doesn't work when the client has more entries than the host, since the client's own entries are in the way.

The lookups have size limits, set by the network messages that carry them (see this mod's `NETWORK_LOOKUPS.md`), and a
client's lookup holds the host's names, including slots for the ones it lacks, then its own.

### The dialogue lines

The host sends a line that a hero speaks to the clients as its index in `NetworkLookup.dialogues`
(`dialogue_system.lua`). The game fills that lookup from its own lines when it starts. A level's own line isn't in it,
so the host crashed when one was picked (Well Watch, 2026-12-17).

The lines are kept in the host's order like the other names, with one difference. A level has hundreds of lines, and a
lobby data value holds at most 8 KB: the five Vermintide 1 levels' line names come to about 7 KB. So the lines go in
blocks, one for each level, and the lobby data lists blocks, not lines.

- When a level is registered, this mod reads its dialogue files (`dialogue.files`) the way the dialogue system does
  (`tag_query_loader.lua`), and keeps the names of their lines, sorted. A file that isn't loaded then is skipped, such
  as a game file whose lines the lookup already has.
- A level's block is its lines that the game doesn't have. The blocks go after the game's entries, sorted by level key.
- The host lists each block under `custom_content_dialogues` as `<level key>:<number of lines>:<hash>`. The hash is the
  start of `Application.make_hash` of the block's line names.
- A client fills each of the host's blocks with its own block of the same id. Without it, the block is filled with
  placeholders. The client's other blocks go after the host's.
- A level can't list `dialogues` in `network_names`. Its lines come from its dialogue files.

A player whose copy of a level has other lines than the host's gets placeholders for the host's block. The host's lines
then don't play for them: the dialogue system logs a line it doesn't have and skips it.

- [x] Not an issue (the user, 2026-12-18): a line in two levels' blocks. Its name points at the later block's slot, so
  a client without the later level wouldn't hear it. Levels of one mod come together, and a line is a sound event in
  the mod's own bank, so two mods sharing lines isn't a real case.

### Players missing a level

The game hides lobbies on levels the player doesn't have. A player can still end up with a host who is going to one:
through an invite, or when the host picks the level after the player joined. The host's vote would then send an index
the client can't load.

Since the lobby hash no longer counts custom levels, players without this mod at all can join a host who has it, so
they are covered too: a player who never says which custom levels they have has none.

**Which levels each player has.** VMF pings each player when they are added to the game and fires `on_user_joined`
on both sides once the other side, with this mod, answers. There each player sends the other the keys of their
custom levels, with `mod:network_send`. A message can't carry a string longer than 500 characters, so the keys are
sent in parts of at most 400 characters, and the first part replaces what the player sent before. The host forgets a
player's keys when the player leaves its game (`ProfileSynchronizer.clear_peer_data`), so a player who comes back
without this mod has none. VMF's `on_user_left` also comes when a level changes, so it isn't used. The keys are kept
through a mod reload, since the players don't send them again then.

**Votes.** Every mission vote goes through the host's `VoteManager.can_start_vote`, with the mission in the vote's
data (`mission_id`, or `level_key` for the vote that switches the game mode). For a custom mission that one of the
players in the lobby doesn't have, the host refuses the vote the way the game's vote templates do
(`_trigger_can_vote_fail_reply`): the player who started it gets a popup naming the players without the mission. The
lobby's members are checked, not the game's players, since a player who is still joining is in the lobby before the
game adds them as a player. Until their missions come, they count as having none.

**A client's vote for a mission the host doesn't have** (2026-12-07). Any player can start a vote from the map. A
client's vote sends the mission as its index, and a host without the mission can't look it up
(`NetworkLookup.mission_ids[index]` in `vote_templates.lua` throws), so the host would crash. That goes for a host
without this mod, and for one with it but without that level. So a client doesn't send the vote
(`VoteManager.request_vote`) for a custom mission that isn't in the host's `custom_content` lobby data, and gets the
same popup as a refused vote, with "The host doesn't have this mission." Not checked in the game yet.

**The lobby browser.** The game leaves out lobbies on missions the player doesn't have, in the lobby finder
(`LobbyAux.verify_lobby_data`) and again in the browser's list (`LobbyBrowserConsoleUI._remove_invalid_lobbies`). The
browser lists them anyway when the missing mission is one of the host's custom missions (the `custom_content` lobby
data) and has a Workshop id. Only the browser's own lobby finder keeps them; matchmaking's still leaves them out. The
game's other checks and texts read the mission's level settings, so they run on a copy of the lobby with the missing
missions replaced by the keep. The list and the details show "Mission Not Downloaded" as the mission, and the join
button says "Download" (the user chose both texts). It opens the mission's Workshop page in the Steam overlay, and with
it the game's popup with the "needs restart" title (`popup_needs_restart_topic`): "Restart the game after subscribing to
the mod on Steam Workshop.", with an OK button. Only the browser of the default menu
layout is changed (`StartGameWindowLobbyBrowserConsole`), not the older one.

**Joining.** Matchmaking hides lobbies on missions the player doesn't have (`LobbyAux.verify_lobby_data`). Invites and
joins through the friends list don't. A join made in a game goes through `MatchmakingStateRequestJoinGame`, which
checks the lobby's network hash once the player is in the Steam lobby. Right after that check, this mod checks the
lobby's `mission_id` and `selected_mission_id` the same way `LobbyAux.verify_lobby_data` does, and fails the join if
the player doesn't have them, with a popup for invites and friend joins and a chat message.

A join that the loading screen makes doesn't go through matchmaking. An invite accepted while the game was closed is
one (`Friends.boot_invite` in `state_loading_restart_network.lua`). The loading screen checks the lobby in
`StateLoading._verify_joined_lobby`, before it makes the network client. This mod checks the two missions before that,
reading them from where that function reads the hash: the lobby's data by its id, the data the join started from, then
the joined lobby. A missing mission ends the join as the loading screen's own checks do: the lobby is left, the popup
"You don't have the mission this game is on." is shown, and the player starts their own game. The first version only
had the matchmaking check (found in the code, 2026-12-13).

**A client in a level it doesn't have.** If the host still loads one, for example with a chat command, the client
would load it and crash: `LevelTransitionHandler.load_current_level` asserts that the level is in `LevelSettings`.
`StateIngame` starts the load before it looks at a `leave_game` transition, so on a client
`LevelTransitionHandler.needs_level_load` says no for a level it doesn't have, and `GameModeManager.wanted_transition`
returns `leave_game`. The chat says why, with the Workshop id from the level's key, so the player can find the mod.

## 3. The map

The game has two map layouts. The default one, also used on PC, is in `start_game_window_layout_console.lua`: its
windows are `StartGameWindowAreaSelectionConsoleV2` and `StartGameWindowMissionSelectionConsole`. The older PC layout
is only used with the "PC menu layout" option, so this mod works with the default one.

- The area window shows `AreaSettings` sorted by `sort_order`, skipping `exclude_from_area_selection`, in a grid of
  15 slots.
- The mission window takes the levels in `UnlockableLevels` whose `act` is one of the area's `acts`. It only shows acts
  that are in `MapPresentationActs`, as rows placed by the act's `sorting` in `ActSettings`, and has 20 level slots.

Players see the levels as missions, like the game's own, so every text players see says "missions".

### The area tile

This mod adds a Workshop Missions area. Its tile sits to the right of the area grid, the same size as the Campaign
tile on the left, with its name under it. The area screen's grid leaves the area out (`exclude_from_area_selection`),
and this mod adds the tile and its label itself. The tile's frame shows the lowest difficulty that every mission was
beaten on, like the other areas' frames. Players see it named "Custom Missions", as the mod is (the user decided);
its description says the missions come from the Steam Workshop.

The tile's picture is vmb's default Workshop preview as it is (the user chose it), cut to the Test Level picture's
octagon by `tools/make_area_picture.py`. The tool's copy is `tools/area_picture_source.png`: since 2026-12-04 the mod's
own preview (`item_preview.png`) is a screenshot of the tile on the area screen (the user's). The area screen draws the picture at 168/180
of the tile and the frame (`map_frame_04`, wood 18 of its 180 pixels deep) over it, which covers about 13 of the
picture's 180 pixels on each side. So the preview is scaled to 150 pixels, which keeps its text inside the frame, and
its edge is mirrored out to the picture's 180. It is drawn as a level's own picture is: a VMF custom texture, and its material in this
mod's package, injected into the in-game UI's renderer.

The tile shows even when no mod has missions to show in it (the user asked, 2026-12-13; before, the area was left out).
Picking it then opens one of the game's pop-ups (`Managers.popup:queue_popup`) instead of the mission screen, titled
"No Custom Missions Found" (the user's title): "To play custom missions, subscribe to a mission mod on the Steam Workshop, enable it in the launcher
and put it below the Custom Missions Support mod." Its buttons are Open Workshop, which opens the game's Workshop page
(`https://steamcommunity.com/app/552500/workshop/`) in the Steam overlay (`Steam.open_url`, as the area screen opens a
DLC's store page), and Back (`menu_back`); the pop-up closes on either. Mission mods have no Workshop tag of their own
to filter by. The area screen takes no input while the pop-up is open, and the pop-up is cancelled if the area screen
closes. Without missions the tile's frame is the plain one (difficulty 0).

Hovering or picking an area plays its `menu_sound_event`, a music sting. This area plays Bogenhafen's
(`Play_hud_menu_area_bogenhafen`), which the Carousel, Celebrate and Dwarf Fest areas use too.

The area screen draws a black rectangle over the map's 3D background, and the presented area's video over that. This
area has no video, so while it is presented the black rectangles (`background`, and `foreground`, which the screen
fades out when a video starts) are made clear, and the area screen shows the same 3D background as the mission
screen (the user asked). The area screen's dark edges (`left_fade`, `window_fade`) stay on top. Presenting another
area makes them black again.

`left_fade` starts at the left edge of the screen's 1920 by 1080 frame. On a screen wider than 16:9 the frame doesn't
reach the screen's edge, so the 3D background showed left of the fade, cut off where it starts (the user saw it,
2026-12-04). The mod covers the screen left of the frame with a black rectangle, on the fade's layer. The other areas'
videos are already black outside the frame.

### The mission screen

The area's mission screen is the game's mission window with a different way of filling it:

- Missions are grouped by their `group` field. Each group starts a new row with the group's name as the row label,
  where the game shows the act. Rows hold up to four missions.
- Groups are matched by their `group` id, so several mods can add missions to one row by using the same id, and only
  one of them needs its text. Before, they were matched by the id's text, so a different wording or a missing
  translation in one mod split the row; the user asked for ids (2026-12-16). Okri's book makes its parts from the same
  groups (`mod._level_groups`). Groups are sorted by their names, and two groups with the same name by their ids.
- The game starts each act's levels right after the act's label. This mod starts every row's missions right after
  the label that ends furthest right, so the columns line up on every page. A label can end at most where four
  missions still fit before the mission panel, about 200 pixels from where the game starts a label. The pager is
  centered under the columns.
- A label that doesn't fit there on one line:
  1. starts further left, as far as the left edge of the menu area, 126 pixels further left than the game's labels;
  2. if it still doesn't fit, is split into lines where the game starts a label;
  3. if that takes more than three lines, the lines start further left too;
  4. if it still takes more than three lines, the third line is cut short.

  The game's act labels are one line; these labels wrap at their width, with the lines this mod splits them into.
- The window has room for four rows, so the rows are split into pages. A pager under the rows, like the one in the
  cosmetics inventory, turns them: its arrows, or the gamepad triggers.
- The custom levels are not added to `UnlockableLevels` or `GameActs`, so the game's progression code doesn't see them.

### The mission panel

The panel on the right shows, for the mission under the cursor:

- the name and the description;
- the completed difficulty, as for the game's missions;
- "Completed With": the careers the player beat the mission with, and on which difficulty;
- the loot counters the mission's `loot_objectives` name, and the painting scrap counter for a mission that spawns
  scraps (part 4);
- a "Mod Page" button (the user asked), which opens the Workshop page of the mod the mission comes from in the Steam
  overlay;
- a Challenges button under it, with how many of the mission's achievements are complete, for a mission that has
  achievements (part 7).

The game's window only shows the completed difficulty and "Completed With" for missions with `loot_objectives`
(`_setup_mission_data`). For a custom mission without them this mod shows both, without the loot counters.

The button is the game's "redirect" icon (`icon_redirect`, 42 by 42, in the frames atlas, which the panel's own frame
comes from), a box with an arrow pointing out of it, and `icon_redirect_hover` under the cursor (the user chose it).
Hovering also shows "Open Workshop Page" as a tooltip. It is in the panel's top right corner, 20 pixels in from each edge,
beside the mission's picture. The grid of loot counters is for tomes and grimoires, and the bottom of the panel, where
the window's layout keeps a place for a select button (`select_button`), has "Completed With" (the user said not to use
the grid). It plays the game's button sounds (`play_gui_lobby_button_01_difficulty_confirm_hover` and `_click`), as
the older mission window's select button does. It is shown only on the Custom Missions area, for a mission whose key
has a Workshop id. With a gamepad it is hidden, as the game hides widgets marked `disable_with_gamepad`.

The difficulty window, play button and vote are the game's own.

### The end screen

When a mission is won, the victory screen shows the mission's picture, name and act, and the frame for the difficulty
it was beaten on (`ui/act_presentation/act_presentation_ui.lua`). For a level that isn't in an act, the screen skips
its setup but still draws, so it shows the placeholder texts "Catacombs" and "ACT IV". For custom missions this mod
fills it in with the mission and its group's name in the act's place.

## 4. What the player beat

### Recording it

When a mission is won, `StatisticsUtil.register_complete_level` (`managers/backend/statistics_util.lua`) records it:
the completion per hero, the collectibles, the highest difficulty, the completion per career and difficulty, and the
mission streak. It returns early for levels that aren't in `UnlockableLevels`, so nothing is recorded for custom
missions.

This mod puts the custom mission into `UnlockableLevels` while that function runs, and takes it out afterwards. The
game's own code then records it, into the statistics from part 1. Keeping custom missions out of `UnlockableLevels`
the rest of the time matters: the game sends a mission's index in that list to the backend as the last played mission,
and quests and achievements count the missions in it.

Painting scraps are recorded when one is picked up, not when the mission is won
(`InteractionDefinitions.pickup_object.client.stop`, `unit_extensions/generic/interactions.lua`). Every scrap counts
toward the weekly quests (`collected_painting_scraps_unlimited`). It counts toward the level's scraps
(`collected_painting_scraps`, which the mission panel's scrap counter shows) and toward all scraps
(`collected_painting_scraps_generic`, which the painting achievements `gecko_scraps_generic_*` count) only on a level
in `UnlockableLevels`. This mod puts the custom mission there while the pickup is recorded, as it does for a won
mission, so a custom level's scraps unlock paintings as the game's own do (the user asked, 2026-12-13). The level's
own scrap achievements (`gecko_scraps_<level>_*`) are only made for the game's levels, and the counter takes its
total from them, so a custom level's counter had none and showed "x0" in green with the check mark, as if complete. A
custom level that spawns scraps gets the total the game's levels show, the most scraps a level counts (the last of
`QuestSettings.scrap_count_level`, 30), so it reads "0/30". A custom level that spawns none gets no scrap counter
(found in a review, 2026-12-18). A level spawns scraps with `painting_scrap` in its `pickup_settings` and a
pickup spawner that allows them, and shows the counter with `loot_objectives` (`{}` for none of the others). Whether
the modded backend gives the achievements' rewards is to check in the game.

### Keeping it

The game rebuilds the player's statistics every time a level loads: `StateIngame` removes the local player when it
exits, and the next level adds them again, registering their statistics with the backend's values
(`managers/player/player_manager.lua`, `add_player`). A statistic gets a value there only if it has a
`database_name` and the backend has a value under that name. Without one it starts at 0 again, so a won mission would
be recorded in the mission and lost on the way back to the keep.

So every custom mission statistic has a `database_name`, and the game keeps it as it keeps its own (the user chose
this, 2026-12-13). The name is the statistic's path, for example
`completed_career_levels/es_mercenary/<level key>/hard`. No other statistic has that path, and level keys hold the
Workshop id, so the values stay with the mission whatever else changes. The statistics also have
`source = "player_data"`, which is what the game gives the statistics of its DLC levels.

Each player's game keeps that player's own statistics, on a host and on a client alike.

### Saving it

Since 6.14 the Modded Realm has a local backend (`use_offline_backend`), which stands in for the game's servers. When
the game saves the player's statistics, it sends the changed ones that have a `database_name`
(`BackendInterfaceStatisticsPlayFab.save`). The local backend stores them under their names, whatever they are, in the
game's own save, and gives them all back when the game starts (`savePlayerStatistics3` and `loadPlayerStatistics` in
`settings/offline_backend_playfab/cloud_script/cloud_scripts.lua`). So this mod saves nothing itself.

The game's save is on this PC only: its `settings.ini` has `disable_cloud_save = true`
(`managers/save/save_manager.win32.lua`).

**"Update offline data" clears it.** That option on the title screen clears the local backend's statistics and copies
the official realm's over them (`PlayfabBackendSaveDataUtils.update_offline_data`). The official realm has none of the
custom ones, so a player who uses it loses their custom mission progress and challenges, with the rest of their Modded
Realm progress. The user accepted this (2026-12-13).

**Before.** Up to 2026-12-13 the statistics had no `database_name`. This mod kept the local player's values itself:
it copied them when the game saved its statistics, put them back whenever the statistics were registered, and saved
them to its own file, `custom_content`, in the game's save folder. That file is no longer read or written, and what it
holds is not copied over.

**To check in the game:** a won custom mission is still marked complete after the game restarts, and a challenge
counted in a won mission is still in Okri's Challenges after it restarts.

## 5. The Workshop page

- Opening the level's Workshop page: `Steam.open_url` with the owning mod's `workshop_id`.
- Showing its title, description and update time: `Managers.curl` with Steam's `GetPublishedFileDetails` web API, which
  needs no key.

**To check in the game:** whether `Managers.curl` can reach Steam's API in the modded realm. Preview images ship inside
the mod; there is no way to make a texture from downloaded bytes.

## 6. Achievements

A level mod can give its levels achievements, such as Well Watch's "both wells survive" from Vermintide 1. They are in
the game's quest book, Okri's Challenges (part 7).

**Declaring them.** A level lists its achievements in an `achievements` field, in the order the book shows them. Each
one has:

- an id, unique within the level;
- `name` and `desc`, as text ids. `desc` is optional;
- `goal`, how many times it has to happen. The default is 1. With a goal above 1 the book shows the progress;
- `requirements`, its named parts: a list of `{ id, name }`, the name a text id. It is complete once each part has been
  counted, and the book lists the parts under it, each checked once done, as the game's own achievements with parts.
  Its goal is the number of parts, so with more than one the book shows how many are done. It can't have a `goal` too;
- `icon`, one of the game's achievement icons (`gui_achievement_icons_atlas`). Without one the book shows the level's
  map picture;
- `display_completion_ui`: when it is counted to its goal during the level, the game tells each player who hasn't
  completed it to finish the level to complete it;
- `time_limit`, in seconds, for one the level's terror events time, and `difficulty`, the easiest difficulty it counts
  on (see below).

vmb's levels keep the list in `achievements.lua`, which `level.lua` loads, so vmb's Toolcenter files can read it too
(2026-12-20).

`name`, `desc`, `icon`, `display_completion_ui` and `requirements` are named and work as the fields of the game's own
achievement templates (the user asked, 2026-12-13; `desc` was `description` before). The game has no hidden
achievements, so the `hidden` field that showed one only once complete was taken out (the user asked, 2026-12-13).

A level can have any number of them. If any of a level's achievements is wrong (no id, an id twice, no name, a goal
below 1 or not a whole number, a part without an id or a name, a part id twice, or both a goal and parts), an error
says so and the level is added without them.

**Keeping count.** Each achievement counts in its own player statistic, `<mod>_<level>_<id>`: the mod's name, the
level's name as the mod gave it and the achievement's id. Each part counts in its own, `<mod>_<level>_<id>/<part id>`.
No two loaded mods have the same name (the framework refuses the second, `duplicate_mod_name`), so no two levels'
statistics do. vmb names them the same way in a Toolcenter test run, so a level's flow and terror events can use the
full name and it works in both (the user asked, 2026-12-20). Before that the name started with the level's key, which
has the Workshop id in the game and not in Toolcenter. Achievements counted before then start again. The slash keeps
an achievement `gates` with a part `left` apart from an achievement `gates_left`. It was an underscore before
2026-12-18, so parts counted before then start again. An achievement is complete when its count
reaches its goal; one with parts counts how many of its parts have been counted. These statistics are created, kept
and saved like the statistics for what the player beat (part 4). Their names go into the `statistics` network lookup
with the level's other names (part 2), so the host can send them to clients.

**Triggering them.** The host adds to the count for every player at once:

- from the level's flow, with the game's "increment all players stats" node
  (`flow_callback_increment_all_players_stats`), given the statistic's name, `<mod>_<level>_<id>`, or
  `<mod>_<level>_<id>/<part id>` for a part;
- from Lua, with `level:increment_achievement(id)` on the level `mod.levels:add` returned, or
  `level:increment_achievement(id, part_id)` for a part. It counts for the host and sends `rpc_increment_stat` to the
  clients, as the flow node does. On a client it does nothing, so level code can call it everywhere;
- from the level's terror events, for one with a `time_limit`, as the game's own timed challenges (the user asked,
  2026-12-20). The step `set_time_challenge` starts the time and `has_completed_time_challenge` counts it if it's
  within the limit. Both take `time_challenge_name`, the statistic's full name, `<mod>_<level>_<id>`, as the flow
  node does. Until 2026-12-20 this mod also took the achievement's id and rewrote it to the full name in the level
  mod's own terror events table; the user had that taken out. The game reads the limit from
  `QuestSettings[<statistic>]` and the difficulties it runs on from `QuestSettings.allowed_difficulties[<statistic>]`,
  so this mod adds both: the achievement's `difficulty` and the harder ones, or every difficulty without one. The step
  crashes without them. Fields are taken as given, with no check.

`level:achievement_completed(id)` says whether the player on this machine has completed an achievement, from the same
statistic the book reads.

**Counted during the level.** As the game's own challenges, an achievement can be counted as soon as its goal is met,
and is kept only if the level is won. The game saves statistics when a level is won and when one is lost
(`stats_interface:save()` in `state_ingame_running.lua`), but on a loss it first puts back every persistent statistic
the level raised (`statistics_db:reset_persistant_stats()`, to `persistent_value_mirror`). A player who leaves the
level saves nothing. The custom statistics are saved by the game with its own (part 4), so they follow the same
rules.

With `display_completion_ui`, the achievement is on the game's own list: the achievement manager checks those that
aren't complete through the level (`setup_incompleted_achievements`, `_check_for_completed_achievements`) and, when
one's `completed` turns true, shows its "finish the level to complete the challenge" chat message
(`finish_level_to_complete_challenge`) to the player on that machine. A short-lived `level:show_finish_level_message`
did this by hand; it was taken out for this (2026-12-13).

**The mission panel** had an Achievements counter in its grid of loot counters, and listed the achievements in place
of the description, with scrolling (`achievements_panel.lua`). Both were taken out on 2026-12-13, when the achievements
moved into Okri's Challenges and the painting scrap counter took the counter's place (part 7).

**Well Watch's achievements** (Vermintide 1 Mini-Missions) are Vermintide 1's "Not On Your Watch (Nightmare)" and
"(Cataclysm)", for winning on that difficulty or higher without a well being poisoned. The mod counts them in Lua: when
the players win, the host checks that neither well's health is dead, and counts the achievements for the difficulty.
Waterfront's are Vermintide 1's "Coordinated Assault (Nightmare)" and "(Cataclysm)", for escaping the second warehouse
within 45 seconds of the first and then winning; the mod times the level's hidden speed run mission for them.

**Testing them.** `/achievement <level> <achievement> [count]` changes the local player's own count of any custom
level's achievement. It marks the statistic as changed, so the game saves it: at once in the keep, and with the
mission's result in a mission. Without a count it makes an incomplete achievement complete, and a complete one 0
again; with a count it sets that count. The level is its key or the name its mod gave it, such as `well_watch`; when
two mods have a level of that name, it needs the key. Without a known achievement id it lists the level's ids. It
counts for this player only, without the host, so it is for checking the book, not the counting. The command is only
added when the Developer Tools mod (`dev_tools`) is loaded (the user asked), once all mods have loaded.

**Not the game's achievements.** They don't go into `AchievementTemplates`: the game's `AchievementManager` asks the
backend about rewards for every template, and the quest book shows only the game's categories. Part 7 moves them into
the quest book after all (the user asked, 2026-12-13).

## 7. Achievements in Okri's book

The custom levels' achievements are in the game's quest book, Okri's Challenges, under a "Custom Missions" category
(the user asked, 2026-12-13). The mission panel has a Challenges button beside the Mod Page button for a mission with
achievements, which opens the book at them (the user asked, as the painting scrap counter took the old counter's place
in the panel's grid). The code is `QuestBook.lua`, and the button is in `Map.lua`. Checked in the shipped Lua
(decompiled `hero_view_state_achievements.lua`, `achievement_manager.lua`, `achievements_outline.lua`,
`backend_interface_loot_playfab.lua`), which is the same as the 6.12.1 source there.

- **The category.** The book's layout is `AchievementOutline` (`managers/achievements/achievements_outline.lua`), one
  table the game reads whenever the book opens. Once all mods have added their levels, this mod adds a category named
  as the map's area ("Custom Missions", `custom_content_area_name`), with a part for each of the map's groups that has
  levels with achievements, as the book's Levels category has a part for each of the game's campaigns (the user asked:
  the first version had a part for each level). The parts are in the map's order, by group name, and each lists its
  levels' achievements in the map's order too (`group_order`). The book looks a part's name up as a text id, so each
  group's name is given one, `custom_content_book_group_<n>` (`mod._set_text`). It is not on the book's summary page
  (`present_progression = false`). The book makes its category tabs from the outline each time it
  opens, so one more fits. A tab's list has 11 items for its category's parts (`CATEGORY_LIST_LIMIT`), and the game
  fills one for each part, so a twelfth group would crash the book. The Custom Missions tab gets an item for each
  part, copied from the first, before the game fills them. The list is as tall as its parts and the book scrolls its
  tabs. Every entry's widget has the definition's own list of passes (`UIWidget.init` doesn't copy it), so an entry
  that shows a level's picture gets a list of its own before its icon pass is changed. A mod reload takes the
  category and the templates out and puts them back. The achievement manager of a level keeps its own lists of templates: `_templates`, every template for the platform, made when it is
  created, and `_incompleted_achievements`, the ones with `display_completion_ui` that aren't complete, made when the
  level starts. It checks one of each each frame, and it crashed on a custom template taken out between a reload's
  unload and the next setup (`_achievement_completed`, 2026-12-13). So the custom templates are taken out of those
  lists too (and out of `_achievement_data`), and a setup while a manager runs puts them in as the manager would: into
  `_templates` where it lists every template (the `debug` platform; a custom template has no platform id), and into
  `_incompleted_achievements` when it has `display_completion_ui` and isn't complete.
  The list of parts wraps a name too long for its line onto a second one, which ran over the next part (seen with a
  test group's long name). In Custom Missions' list a name stays on one line, and its font is made smaller until it
  fits (`dynamic_font_size`, as the book's title does), in the part's width less 40 pixels on each side. The styles
  are shared by whichever category a tab shows, so `_populate_tab` sets this for Custom Missions and puts the game's
  settings and font size back for the others.
- **The entries.** Each achievement is an `AchievementTemplates.achievements` template named after its statistic,
  `<mod>_<level>_<id>`: its `name`, `desc`, `icon` and `display_completion_ui`, `completed` when its statistic reaches
  its goal, and `progress` (count and goal) when its goal is above 1. The template needs an icon, so one that names none gets
  `achievement_trophy_01`, and its entry shows the level's map picture instead (the user asked, 2026-12-13). The book
  draws with the in-game UI's renderer, which has the level pictures' materials (part 3). A level picture is a
  standalone texture, which the game draws without the list's mask (`UIRenderer.script_draw_bitmap`): an entry
  scrolled half out of the list showed its picture past the list's edge, and in the wrong place. The game only masks an
  atlas texture, with its atlas's masked material. So each level picture's material file also has a masked material,
  `<level_image>_masked` (shader `gui_gradient:DIFFUSE_MAP:MASKED`, as the game's own masked materials; vmb writes it
  for new levels, and the user's level mods have it added), and this mod adds an atlas entry of one picture for the
  book, `<level_image>_book` (`UIAtlasHelper._ui_atlas_settings`), drawn with the picture's material and, masked, with
  its masked one (the user asked, 2026-12-13). Every level is taken to have the masked material: the user didn't want
  it declared. A level without a picture of its own shows the game's, an atlas texture already. The picture is drawn
  153 by 153 over the frame's dark opening (127 by 128 in `achievement_left`, an octagon with its corners cut 26
  pixels at 45 degrees). Its octagon cuts its corners more than the opening does, so at that size the corners close.
  The book draws an entry's icon over its frame, and the opening is solid black, so the picture can't go under the
  frame. Its sides went over the frame, so it is cut to the opening in code (the user asked, 2026-12-13): the icon's
  pass is given a pass type of this mod's (`UIPasses.custom_content_level_picture`), which draws the picture as 27
  rectangles of it, one for each pixel of the corners' cut, each narrower and taller than the one before, which
  together cover the opening's octagon (`UIRenderer.draw_texture_uv`, with the picture's part as UVs). Each is drawn
  with the picture's masked material, so scrolling still cuts it off. The game looks a pass's draw up by its type each
  time it draws, and each entry's passes are its own, so only custom entries change.
  Templates without a Steam id aren't checked for Steam unlocks. Each group's part lists its levels' achievements in
  the map's order, filled when the book is set up. As a part lists several levels'
  achievements, their descriptions name the level (Waterfront's says "on Waterfront" again).
- **Rewards.** The achievement manager asks the backend for every entry's reward and whether it was claimed. For an
  id the backend doesn't know, both are nil, and completed ones aren't sent to the backend
  (`AchievementManager.STORE_COMPLETED_LEVEL` is false). But the book shows a completed, unclaimed entry as waiting to
  be claimed, and claiming would send the backend its id. So after `_setup_achievement_data`, a custom achievement's
  entry counts as claimed once it is complete, and the book shows it done. The backend isn't hooked: modded play uses
  either the PlayFab or the local loot backend.
- **No reward shown** (the user asked, 2026-12-13). The entry's reward slot showed the game's placeholder (a red X).
  After the book makes its entries (`_create_entries`), a custom achievement's reward slot is drawn see-through (its
  background, swirl, icon and hover), and where a claimed one says "Reward Claimed", a complete one says "Completed"
  (`custom_content_achievement_completed`), on the game's banner. A box stayed on the right: the entry's progress
  frame, which the widget draws while `draw_bar` is true, its default. It is turned off for an achievement whose goal
  is 1, which has no progress to show.
- **The button.** The skull book of the book's own Quests button (`achievement_button_icon_quests`, 90 by 90, shown 42
  by 42), white line art like the Mod Page button's icon, with its glowing version under the cursor
  (`achievement_button_icon_quests_glow`), and "Okri's Challenges" (`achv_menu_title`) as its tooltip, 10 pixels under
  the Mod Page button, with an X/Y count of the mission's complete achievements left of it, green when all are
  complete (the user asked, 2026-12-13). The count is part of the button: hovering either turns the count the game's
  hovered-text orange (`font_title`) and clicking either opens the book. The button's width is set to the count's
  before each draw pass, which places it by its width. The count and the button only show when the mission has achievements in
  the book. The user chose it from the icons, cropped from the shipped `gui_menus_atlas` (decoded from
  BC7 with `texture2ddecoder`; the source's atlas coordinates are older than the shipped ones). The map's renderers
  have the menus atlas (`ingame_ui_settings.lua`). It plays the Mod Page button's sounds and is hidden while a gamepad
  is in use, as that button is.
- **Opening the book.** A click opens it as the game's own pop-ups open it at a tab (`common_popup_settings.lua`):
  `hero_view_force`, with the `achievements` state and the start state
  `{ { layout_name = "achievements" }, { tab_index = <the category's index> } }`, which opens the category at its first
  part. When the book's state has entered, this mod picks the part of the level's group (`_on_tab_list_pressed`).
  Opening the book closes the map.
- **What stays:** the statistics, counting from Lua or flow, `Level:achievement_completed`, and `/achievement`.
  Waterfront's "objectives achieved" chat message is the game's own now (`display_completion_ui`, part 6).
- [ ] For the user in the game: the category and each group's part, completed ones shown done without a claim
  button, one with parts listing them, and the button opening the book at the level's group.

## 8. The test plan

The checks to make in the game are in `TEST_PLAN.md`: the cases for a host and its clients, from part 2 and from what
the host does for the clients in parts 4 and 6. It has no cases for one player (the user asked for the host and client
cases only, 2026-12-13).

## 9. A design choice: no flow node for challenges

A level counts a challenge by calling the method on its level, `level:increment_achievement` (part 6). That is the
design. A flow node of this mod's own was looked at on 2026-12-13 and is not built (the user's choice). This part
records what it would have been, so the question doesn't have to be worked out again.

### What it would be for

A level can count a challenge from its flow today, with the game's "Increment All Players Statistics" node and the
statistic's full name, `<mod>_<level>_<id>`, for example `mini_missions_v1_port_well_watch_no_deaths` (part 6). That
has two problems:

- A name with a typo, or a name the game doesn't know, stops the game with an error when the node fires
  (`StatisticsDatabase._create_stat`).
- The game's node stops the game on a client (`send_rpc_clients` asserts it is the host), so the level's flow has to
  make sure only the host fires it.

Until 2026-12-20 the name started with the level's key, so it had the Workshop id typed into the level, and it wasn't
a statistic in a Toolcenter test run, where the key has no Workshop id.

No level counts a challenge from flow yet. Well Watch and Waterfront count theirs from Lua
(`level:increment_achievement`), which has none of these problems.

### The node

A node of this mod's own, in the level editor's flow menu:

- Name: "Count Challenge" (the name is open). Category: "Custom Missions".
- Inputs: `challenge`, the achievement's id, and `part`, a part's id, for an achievement with parts.
- It does what `level:increment_achievement(id, part_id)` does, for the level that is running: the host counts for
  every player, a client does nothing, and an unknown id logs an error and counts nothing.

### What it takes

A node is defined in a `.script_flow_nodes` file and names a Lua function, which the engine calls when the node
fires. Three things need the node, each in a different place:

1. **The game.** The function has to exist when the node fires. This mod defines it as a global, as the game defines
   its own flow functions. A few lines, next to `Level:increment_achievement`.
2. **The level editor.** It lists the nodes of the `.script_flow_nodes` files in its project, which is the Modding
   Tools Content. So the file has to be in the Content. vmb already keeps files of its own there for levels, and would
   add this one.
3. **The compiler.** vmb's notes say a flow doesn't compile without its nodes' definitions, which is why every build
   stages the game's `global.script_flow_nodes`. So the file also has to be in each level mod's staged source. vmb
   would write it there, as it writes `bundle_stripping.sjson`.

And one more for test runs: a Toolcenter test run has no mods, so the function is missing there. vmb's files in the
Content would define one for test runs that does nothing, as they stand in for the rest of this mod.

So this is a change to this mod (small) and to vmb (the file in two places, and the function for test runs). A
modder who doesn't use vmb would have to place the file by hand.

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

Keep the game's node, and make this mod accept the short name: when the game's node is given a name that is no
statistic, and `<mod>_<level>_<name>` for the running level is one of its challenge statistics, count that one, on
the host only. That is a hook on the game's `flow_callback_increment_all_players_stats`, in this mod alone, with no
file for vmb to place. It removes the client problem. It leaves the others: the node is still the game's, with one
input for both the id and the part (`<id>/<part id>`), and a test run would need vmb to do the same.

### Not checked

Each of these decides whether the node could work at all. None has been checked.

1. The editor lists a node from a `.script_flow_nodes` file that vmb put in the Content, after Refresh. The docs say
   such files can be anywhere in the project.
2. A level that uses the node compiles in vmb's staged build with the file staged beside it. Staged builds already
   hold one such file from a subfolder of the Content (`script_flow_nodes/bulldozer/enemy_variations`), so subfolders
   seem to be read.
3. In the game, the node calls this mod's global function. The docs say the function is looked up when the node
   fires, so a function a mod defines at load should be found.
4. In a test run without the function, what the engine does when the node fires. This decides whether vmb has to
   define one there.
5. For the smaller way: whether a hook on the global `flow_callback_increment_all_players_stats` is called, or the
   engine keeps the function it found first.

## Status

Done:

- Registering levels, the lobby hash and the level indices. `test_level` uses this mod.
- Level keys from Workshop ids.
- `test_level` declares every field: its picture (made from its Workshop preview, cut to the map's octagon), a
  description and a group.
- The area tile and the mission screen with its rows and pager.
- The mission panel's completed difficulty and "Completed With", the end screen, and recording what the player beat,
  with the statistics for careers and the mission streak.
- Keeping and saving what the player beat.
- Players missing a level: sharing which missions each player has, refusing votes, failing joins, and leaving a
  level the player doesn't have. The lobby browser lists lobbies on missing missions with their Workshop page.
- The second hash, which hides lobbies that have to do with a custom level from players without this mod.
- The levels' terror events, and their other names in the host's order: missions, flow events, locations and area
  damage templates. Vermintide 1 Mini-Missions uses them.
- The levels' dialogue lines in the host's order, in a block for each level (2026-12-17). To check in the game: a
  level's own lines play for the host and a client.
- Achievements: declaring them, their statistics, counting them from Lua or flow, and showing them in Okri's
  Challenges, opened from the mission panel's Challenges button. Well Watch and Waterfront have Vermintide 1's two each.
- The Workshop page: the mission panel's Mod Page button opens the mission's mod's page.
- Red Moon Inn is on this mod.

To check in the game: every case in `TEST_PLAN.md`.

# Custom Levels

A mod that other level mods build on. It adds their levels to the game, shows them on the map, saves which
difficulties the player beat them on, and lets players with different sets of level mods play together. It starts as
its own mod; if it works out, it can move into VMF.

Paths to game code are relative to the game's `scripts` folder.

## 1. Registering levels

A level mod declares its levels in a table on its mod object:

```lua
mod.custom_levels = {
	my_level = {
		display_name = "level_name_my_level",
		level_name = "levels/my_level/world",
		hidden = true,
	},
}
```

This mod collects these tables from `vmf.mods` in `on_all_mods_loaded`, so the load order of the mods doesn't matter.
Nothing in the game needs a level before that point.

A `_data.lua` field would be nicer, but VMF doesn't keep the data table after it reads it, so a separate mod can't see
the data of mods that loaded before it. That option comes back if this moves into VMF.

For each level, this mod:

- fills in the `LevelSettings` fields the level leaves out, with defaults that suit a level whose resources are in its
  mod's own package, and sets `level_id` to the key, like the game does for its own levels;
- adds the level to `NetworkLookup.level_keys` and `NetworkLookup.mission_ids`;
- creates the statistics the game reads for every level, so the level-end and completion code works.

`hidden` keeps the level off the map, which is what hub levels like the inn need. Fields that only this mod reads
are removed before the settings go into `LevelSettings`.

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

### The level indices

The level the host loads and the lobby's mission are sent by name. Some messages send a level as its index in the
lookup: the client telling the host it loaded the level, every vote, the matchmaking mission sync. So the indices of
the custom levels have to match between the host and each client.

- Every player's lookups start with the same entries: the game's levels, then levels from mods that don't use this
  mod. This mod's levels come after them, in a part this mod owns.
- When a player hosts, they fill that part with their own levels, sorted by key.
- The host puts the list of its custom levels, in order, into the lobby data.
- When a client joins the lobby, it rebuilds its part to match the host slot by slot. Where it lacks the host's level,
  it puts a placeholder name that no level uses. Its own extra levels go after the host's.
- The tables are changed in place, so all game code that reads them sees the new indices.

The client reads the lobby data when it joins the Steam lobby, before it connects to the host's game. Invites and
friend joins also join the lobby, so they get the list too.

### Players missing a level

The lobby browser hides lobbies on levels the player doesn't have. A player can still end up with a host who is going
to one: through an invite, or when the host picks the level after the player joined. The host's vote would then send an
index the client can't load.

- The players tell each other which custom levels they have, through `mod:network_register`.
- The host can't start a vote for a level that one of the players doesn't have.
- A client who ends up in a level they don't have leaves the game.

## 3. The map

The game has two map layouts. The default one, also used on PC, is in `start_game_window_layout_console.lua`: its
windows are `StartGameWindowAreaSelectionConsoleV2` and `StartGameWindowMissionSelectionConsole`. The older PC layout
is only used with the "PC menu layout" option, so this mod works with the default one.

- The area window shows `AreaSettings` sorted by `sort_order`, skipping `exclude_from_area_selection`, in a grid of
  15 slots.
- The mission window takes the levels in `UnlockableLevels` whose `act` is one of the area's `acts`. It only shows acts
  that are in `MapPresentationActs`, as rows placed by the act's `sorting` in `ActSettings`, and has 20 level slots.

This mod adds a Workshop Levels area. Its tile sits to the right of the area grid, the same size as the Campaign tile
on the left. The area screen's grid leaves the area out (`exclude_from_area_selection`), and this mod adds the tile and
its label itself.

The area's mission screen is the game's mission window with a different way of filling it:

- Levels are grouped by their `group` field, which defaults to the name of the level's mod. Each group starts a new
  row with the group's name as the row label, where the game shows the act. Rows hold up to four levels.
- The window has room for four rows, so the rows are split into pages. A pager under the rows, like the one in the
  cosmetics inventory, turns them: its arrows, or the gamepad triggers.
- The custom levels are not added to `UnlockableLevels` or `GameActs`, so the game's progression code doesn't see them.

The difficulty window, play button and vote are the game's own.

## 4. Saving what the player beat

The level statistics from part 1 have no `database_name`, so the game doesn't save them. This mod saves them itself
and loads them back into the statistics when a player is registered. The map's completed-difficulty marks then work
with no UI changes.

`Managers.save:auto_save(file, data, cb, force_local)` saves through Steam Cloud when `Cloud.enabled()`, and to a local
file otherwise. Other mods already save their own files this way.

**To check in the game:** whether `Cloud.enabled()` is true. The game's own save is in AppData and not in Steam's
cloud folder, but the cloud folder does have a file from another mod.

## 5. The Workshop page

- Opening the level's Workshop page: `Steam.open_url` with the owning mod's `workshop_id`.
- Showing its title, description and update time: `Managers.curl` with Steam's `GetPublishedFileDetails` web API, which
  needs no key.

**To check in the game:** whether `Managers.curl` can reach Steam's API in the modded realm. Preview images ship inside
the mod; there is no way to make a texture from downloaded bytes.

## Order of work

1. Registering levels, the lobby hash and the level indices. Move `test_level` onto this mod.
2. Players missing a level.
3. Saving what the player beat.
4. The map.
5. The Workshop page.
6. Move Red Moon Inn onto this mod.

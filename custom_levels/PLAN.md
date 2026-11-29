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

The map is built from data: the area window lists `AreaSettings`, and the mission window lists `UnlockableLevels`
grouped into acts. A "Custom levels" area would reuse the game's difficulty window, play button and vote.

**Needs custom code:** the mission window lays out each act as a row with a few fixed spots, which doesn't fit a list of
any length. The custom area would need its own level list. What else reads `UnlockableLevels` still has to be checked
before adding levels to it.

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
4. The map. Its custom level list needs a go-ahead first.
5. The Workshop page.
6. Move Red Moon Inn onto this mod.

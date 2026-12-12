# The game's network lookups

Paths to game code are relative to the game's `scripts` folder. How this mod keeps the lookups in step is in its
`PLAN.md` (part 2) and `scripts/mods/custom_content/lookups.lua`.

## What they are

The game keeps lookup tables, `NetworkLookup.<name>` (`network_lookup/network_lookup.lua`), for things like levels,
missions, terror flow events, locations and interactions. Each table pairs a name with an index. Some network
messages send a thing as its index in the table instead of by name: the level a client says it loaded, votes,
a mission starting, a terror event's flow event, a player's location. Other things are sent by name, such as the level
the host loads and the lobby's mission.

The game builds the tables once when it starts, from its own settings. A mod that adds a mission, a terror event with a
flow event, a location or a level adds entries to the end of these tables after that. The host and every client then
need the same entries at the same indices, or an index points at the wrong thing or at nothing, and the game errors.
Mods that add nothing to the tables don't affect this, whatever their order.

## How this mod handles them

Level mods leave the lookups to this mod. It adds each custom level's names after the game's entries and keeps them
at the host's indices:

- The levels themselves, in `level_keys` and `mission_ids`.
- What the game takes from a level: its terror events' flow events (`terror_flow_events`), its `locations` and its
  `music_won_state` (`music_group_states`), the missions in its `missions` field (`mission_names`), and its
  achievements' statistics (`statistics`), which `rpc_increment_stat` sends.
- Anything else a level lists in its `network_names` field, by lookup: area damage templates, sounds, effects,
  pickups, buffs, breeds and so on. Only the loadout lookups are refused (`traits`, `properties`, `weapon_skins`,
  `cosmetics`, `hero_names`, `equipment_slots`).

Only the lookups a custom level has names for are changed, so other mods' entries elsewhere stay where they are. The
host lists its names in the lobby data, one list per lookup, and a client copies them slot by slot when it joins, with
a placeholder for each name it doesn't have and its own extra names after the host's.

The number of levels is also mixed into the lobby hash (`LobbyAux.create_network_hash`, `network/lobby_aux.lua`), so a
mod that adds a level hides its players from everyone without it. This mod gives the hash the count from before its own
levels. A mod that adds a level without this mod still counts, as the Red Moon Inn does for now.

## Their size limits

Each table's limit is the size of the index in the network message that carries it. The message types are in the
game's compiled network config, `global.network_config`, in the bundle `9e13b2414b41b842`. It holds 275 types, each
with a hashed name, a kind and a bit width, and the messages (RPCs), each with its name and the types of its
parameters. The type names are the top 32 bits of the engine's 64-bit murmur hash, so they were matched against the
words in the game's Lua.

| Lookup | Type, and the message it was read from | Limit | In use |
|---|---|---|---|
| `interactions` | `interaction_lookup`, 6 bits | 64 | about 58 `InteractionDefinitions` in the source |
| `mutator_templates` | `mutator_lookup`, 7 bits | 128 | not counted |
| `terror_flow_events` | `terror_flow_event`, 9 bits (`rpc_terror_event_trigger_flow`) | 512 | about 370 `flow_event_name`s in the source, some of them not sent |
| `level_keys` | `weight_array`, its largest size (`network_lookup/network_constants.lua` checks it) | 1024 | 583 with the Red Moon Inn |
| `level_keys` in messages | `lookup`, 12 bits (`rpc_level_loaded`) | 4096 | `weight_array` is reached first |
| `mission_names` | `lookup`, 12 bits (`rpc_start_mission`) | 4096 | not counted |
| `locations` | `location`, 12 bits (`rpc_set_current_location`) | 4096 | not counted |
| `objective_lists` and objective names | `objective_name_lookup`, 8 bits | 256 | about 57 `ObjectiveLists` in the source |
| `sound_events` | `sound_event`, 9 bits | 512 | not counted |
| music states, with each level's `music_won_state` | `music_group_states`, 7 bits | 128 | not counted |
| `statistics_path_names` | `statistics_path_lookup`, 10 bits | 1024 | not counted |
| `statistics` | `rpc_increment_stat`'s parameter; its type wasn't read | ? | about 60 in the source |
| `area_damage_templates` | a field of a game object; its type wasn't matched | ? | ? |

`interactions` is the only one known to be close to full. `terror_flow_events` has room for about 140 more, shared by
every mod that adds terror events. A client's lookup holds the host's names, including a placeholder for each one it
doesn't have, and then its own, so it can be longer than either player's would be alone.

What is read from the config and what is assumed:

- The bit widths and the types of each message's parameters are read from the config.
- The limit is 2 to the power of the bits. Most lookup types have 1 in the byte after the bit width, which is read here
  as the smallest value, as the tables' indices start at 1. That reading is not confirmed.
- The "in use" counts with "about" are counted in the source, not in the game, and the game adds some entries in loops
  and DLC files that a text search misses.

The exact counts come from the game's console:

```lua
for _, n in ipairs({"interactions","mutator_templates","terror_flow_events","level_keys","mission_ids","mission_names","locations","objective_lists","sound_events","statistics_path_names","statistics","area_damage_templates"}) do print(n, #NetworkLookup[n]) end
```

## Reading the config again

`unreal_tournament/tools/game_data/bundles.py` reads the bundles. The config is the resource named `global` of type
`network_config`. Its first 32 bytes are a header, with the number of types at byte 28. The types follow, 24 bytes
each:

| Bytes | What |
|---|---|
| 0 to 3 | the name's hash |
| 8 to 11 | a float: the precision of a float type |
| 12 | the kind: 1 is an integer, 3 a float, 9 an array |
| 13 | an integer's bits |
| 16 to 19 | an integer's smallest value; an array's element type |
| 20 to 23 | an array's largest size |

A message is its name in 64 bytes, then the number of its parameters and their type indices, 4 bytes each.

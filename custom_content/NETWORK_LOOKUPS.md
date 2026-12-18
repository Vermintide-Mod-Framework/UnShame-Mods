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
Mods that add nothing to the tables don't affect this, whatever their order. Mods that add to them, such as weapon
and career mods, add to some of the same tables, so the game's part can be longer for one player than another.

## How this mod handles them

Level mods leave the lookups to this mod. It adds each custom level's names after the game's entries and keeps them
at the host's indices:

- The levels themselves, in `level_keys` and `mission_ids`.
- What the game takes from a level: its terror events' flow events (`terror_flow_events`), its `locations` and its
  `music_won_state` (`music_group_states`), the missions in its `missions` field (`mission_names`), and its
  achievements' statistics (`statistics`), which `rpc_increment_stat` sends.
- The lines in its dialogue files (`dialogues`), in a block for each level. The lobby data lists the blocks, not the
  lines.
- The area damage templates, explosion templates, buffs and group buffs in its `game_tables` (`area_damage_templates`,
  `explosion_templates`, `buff_templates`, `group_buff_templates`).
- Anything else a level lists in its `network_names` field, by lookup: sounds, effects,
  pickups and so on. Only the loadout lookups are refused (`traits`, `properties`, `weapon_skins`,
  `cosmetics`, `hero_names`, `equipment_slots`).

Only the lookups a custom level has names for are changed, so other mods' entries elsewhere stay where they are. The
host lists its names in the lobby data, one list per lookup, and a client copies them slot by slot when it joins, with
a placeholder for each name it doesn't have and its own extra names after the host's.

Other mods can add to the same lookups, so the host also lists each lookup's length before the custom names. A client
puts the host's names after the host's length, not its own. It fills slots for entries only the host has with
placeholders, and moves its own entries that the host doesn't have after the host's names.

The number of levels is also mixed into the lobby hash (`LobbyAux.create_network_hash`, `network/lobby_aux.lua`), so a
mod that adds a level hides its players from everyone without it. This mod gives the hash the count from before its own
levels. A mod that adds a level without this mod still counts.

## Their size limits

Each table's limit is the largest index the network message that carries it can hold. The messages and their types
are in the game's network config. The Modding Tools' Content has it as a text file, `content\global.network_config`,
with three parts: `messages` (the RPCs, each with the types of its parameters), `objects` (the game objects, each with
its fields and their types) and `types` (275 of them, each with its smallest and largest value, or its largest size
for an array).

| Lookup | Type, and the message it was read from | Limit | In use |
|---|---|---|---|
| `interactions` | `interaction_lookup` | 64 | about 58 `InteractionDefinitions` in the source |
| `mutator_templates` | `mutator_lookup` | 128 | not counted |
| `terror_flow_events` | `terror_flow_event` (`rpc_terror_event_trigger_flow`) | 512 | about 370 `flow_event_name`s in the source, some of them not sent |
| `level_keys` | `weight_array`, its largest size (`network_lookup/network_constants.lua` checks it) | 1024 | 583 with the Red Moon Inn |
| `level_keys` in messages | `lookup` (`rpc_level_loaded`) | 4096 | `weight_array` is reached first |
| `mission_names` | `lookup` (`rpc_start_mission`) | 4096 | not counted |
| `locations` | `location` (`rpc_set_current_location`) | 4096 | not counted |
| `objective_lists` and objective names | `objective_name_lookup` | 256 | about 57 `ObjectiveLists` in the source |
| `sound_events` | `sound_event` | 512 | not counted |
| music states, with each level's `music_won_state` | `music_group_states` | 128 | not counted |
| `statistics_path_names` | `statistics_path_lookup` | 1024 | not counted |
| `statistics` | `lookup` (`rpc_increment_stat`) | 4096 | about 60 in the source |
| `area_damage_templates` | `lookup` (the `area_damage_template` field of three game objects) | 4096 | not counted |
| `dialogues` | `dialogue_lookup` (`rpc_play_dialogue_event`) | 16384 | about 14,000 in the source's lookup files; the five Vermintide 1 levels add 204 |

`interactions` is the only one known to be close to full. `terror_flow_events` has room for about 140 more, shared by
every mod that adds terror events. `dialogues` has room for about 2,300 more lines by the source's count, and the game
may have more lines than its source. A client's lookup holds the host's names, including a placeholder for each one it
doesn't have, and then its own, so it can be longer than either player's would be alone.

What is read from the config and what isn't:

- Each limit is the type's `max`. Every lookup type has `min = 1`, as the tables' indices start at 1.
- The "in use" counts with "about" are counted in the source, not in the game, and the game adds some entries in loops
  and DLC files that a text search misses.

The exact counts come from the game's console:

```lua
for _, n in ipairs({"interactions","mutator_templates","terror_flow_events","level_keys","mission_ids","mission_names","locations","objective_lists","sound_events","statistics_path_names","statistics","area_damage_templates","dialogues"}) do print(n, #NetworkLookup[n]) end
```

## Reading the config again

For a lookup that isn't in the table, find a message or a game object field that carries it in
`content\global.network_config`, then look its type up under `types`. A message's parameters are in the order the
game's Lua passes them. Some lookup types are small: `small_lookup` holds 16 and `medium_lookup` 32.

The limits here were first read from the game's compiled config, in the bundle `9e13b2414b41b842`, where the type
names are hashed. They match the text file.

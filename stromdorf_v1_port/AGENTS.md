# Stromdorf (Vermintide 1)

Vermintide 1's two Stromdorf levels, converted from its compiled files.

| Level | Vermintide 1's name | Its environment | Folder |
| --- | --- | --- | --- |
| The Courier | `dlc_stromdorf_hills` | `environment/stromdorf_hills_01` | `the_courier` |
| Reaching Out | `dlc_stromdorf_town` | `environment/stromdorf_town_01` | `reaching_out` |

Both are in `resource_packages/levels/dlc_stromdorf`.

## Tools

- `tools/convert_levels.py` converts both levels again. It replaces `world.level`, so never run it on a level that was
  edited in the editor.
- `tools/set_light_and_fog.py` sets the environments' light and fog.
- `tools/port_sounds_and_lines.py` writes the dialogue files, the lines' texts and the sound banks. After it makes the
  banks, `vmb update soundbank stromdorf_v1_port` puts them in the mod.

## Still to do in the editor

- The nav mesh, with raster precision 0.15, and each level's own tome.
- Saving each level. The flow the game runs is only written then.
- Patrol routes, if the levels should have patrols (see "Game logic").

## Light and fog

- Each setting has its own exposure, ambient light and fog, worked out from Vermintide 1's values. The fog ends at 415 m
  in the hills, 14 and 7 m in the mire and 26 m in the town.
- The `darkness` setting has no ambient light, as in Vermintide 1. Players need the torch there.
- The values weren't tuned by eye.

## Sounds

- Vermintide 2 lists the events of `level_stormdorf_hills_v1` and `level_stormdorf_town_v1` but doesn't ship the banks.
  `tools/sound_replacements.json` has the stand-ins, most of the rain from the Screaming Bell bank (`level_bell`).
- The heroes' lines, the conversations, the music and a few effects are Vermintide 1's, in the mod's banks. The boss has
  Vermintide 2's lines where it has them.
- The inn's music has two versions that play together, as in Vermintide 1. One is heard alone up to 10 m and fades out by
  30 m. The other fades in from 10 to 20 m. Vermintide 1 plays the second one once. Here both loop.
- Vermintide 1's boss and effect files are ADPCM. `tools/port_sounds_and_lines.py` decodes them for Wwise.
- Four of Kerillian's `horrible_swamp` lines have no audio in Vermintide 1's bundles and are left out.

## Dialogue

- 70 of the lines' rules ask how often the player has finished the level (`completed_times`). Vermintide 2 doesn't tell
  the dialogue that, so the mod's script does, only in these two levels.

## Game logic

- The missions, terror events, locations and pickups are Vermintide 1's, from its `dlc_settings.lua` and
  `level_settings_dlc_stromdorf.lua`.
- The boss is Vermintide 2's `skaven_storm_vermin_champion`. He calls allies from the spawners named `default`, and the
  game crashes when a level has none. So the 22 spawners Vermintide 1 named `chieftain_spawners` are named `default`.
- `stromdorf_pacing_off` also loads the boss's package, so he is there when his fight starts.
- Bosses spawn at the boss gizmos, one a game at most, as in Vermintide 1. Vermintide 1's storm vermin patrols came from
  the same gizmos. Vermintide 2's walk routes, which the levels don't have, so `event_patrol` is 0.
- `music_won_state = "won_boat"` (The Courier) is left out. Vermintide 2's music has no such state.

## Units whose names aren't known

- `unit_42486349` is a tower with no collision, as in Vermintide 1. Its broken pieces are hidden in the unit, in the
  visibility group `shards`. In Vermintide 1 the unit's flow hides them when it spawns. The event `break_tower` shows
  them and plays the fall, but nothing in these two levels sends it, so the fall isn't ported.
- `unit_cb474ee7` is a decal of faint moving streaks on the roofs and other surfaces of Reaching Out. The mesh and the
  shader are those of Vermintide 2's `decal_ember_04_afterglow`. The textures and values are Vermintide 1's. Vermintide
  2's shader has no `angle_threshold`, which was 0.8.

## Left out of the levels

- The object set `render_static_shadows` (The Courier).
- One story in each level that the flow never plays.
- 11 particle effects in The Courier and 83 in Reaching Out. `missing.txt` has their places and the smaller things.

## Pictures

- The map pictures are cut from the newest version of Vermintide 1's atlas, which is BC7. Blender turned it into a PNG
  for `port_level_images.py --atlas`. The uvs are the source code's.
- The loading screens are Vermintide 1's own, saved as PNGs.

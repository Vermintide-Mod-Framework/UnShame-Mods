# Vermintide 1 Mini-Missions: plan

Vermintide 1's short levels as missions of Vermintide 2: Well Watch first (`levels/courtyard_level`), then Waterfront
(`docks_short_level`), Wheat and Chaff (`farm`), Black Powder (`bridge`) and Man the Ramparts (`city_wall_01`).
The levels are converted with the Red Moon Inn's tools (`red_moon_inn/tools`); their flow is rebuilt by hand from what
`compiled_flow.py` prints.

## Well Watch

- [x] The level, converted from Vermintide 1: `levels/mini-missions-v1-port/well_watch/world`, made with `vmb add-level`.
  2909 of 2920 units, 16 particle effects, 34 volumes.
- [x] Its environment, `environment/courtyard_02`, converted to `levels/mini-missions-v1-port/well_watch/environment/well_watch`,
  with Vermintide 1's light probes and sky. The sky is decoded from RGBM to 16 bit floats.
- [ ] Check the level in the editor: reload it, look at the sky and the light, and save it.
- [x] The terrain: Vermintide 1's ground is a terrain unit (`2a8e5fd329b60bd9`, at -8.00 0.75 -11.00), 128 by 128 samples
  over 75 m. `port_terrain.py` made it a Vermintide 2 terrain unit,
  `levels/mini-missions-v1-port/well_watch/terrain/well_watch_terrain`, which the level has in its place, with Vermintide 2's
  three-layer terrain material (`shaders/honduras_terrain_3_blend`).
- [x] The terrain was turned north to south: Vermintide 2's raw images have their rows the other way along y than compiled
  samples. Fixed; it may be what looked like missing holes and the spike by the stairs (where Vermintide 1 has stairs down).
- [ ] Holes: to check again in the editor after the fix. The compiled terrain has none to carry over: no cell has PhysX's
  hole material, its samples' material bytes are 0 to 3, and the flags after the samples are the same in dwarf_fest's.
- [x] The grass and other scatter: all 20 pools, 2374 instances, in groups of the units they were painted on (2149 on the
  terrain). 15 pools are Vermintide 2's brushes; the other 5 are ported (`levels/mini-missions-v1-port/well_watch/scatter`),
  with Vermintide 2's grass parent `shaders/env_veg_foliage_grass` for their parent, which Vermintide 2 doesn't have.
- [ ] Check the scatter in the editor.
- [ ] Check the terrain in the editor: that it meets the units standing on it, and its layers. Its blend map is made from
  the cells' physics materials, a layer a cell, so the layers' edges are softer than painted. Which of the three blend masks
  is the red and which the green layer's is not known; the cobblestone one is the blue layer's.
- [x] The light: the camera, fog and ambient light of Vermintide 2's remake of Garden of Morr
  (`environment/holly_cemetery_01`, `--remake`), Vermintide 1's sun and sky, Vermintide 1's fog colour made as bright as
  the remake's. The fog is the remake's two height fogs, which end 44 m up, so the sky shows through. Uniform fog
  (volumetric_extinction) covered the building and the sky, so it is 0.
- [x] The fog's thickness, set by eye in the shading environment (not by the converter): the lower height fog's falloff is
  262 instead of the remake's 523.899, which makes the fog at the ground about 1.6 times the remake's. The editor shows a
  change to it only after the mod is built.
- [ ] Check the fog's thickness again in the editor.
- [x] Navigation: the nav mesh, ledges and spawn zones, generated in the editor by the user. Without `world_spawn_zones.lua`
  the game stops loading the level with a Lua error ("Cant get .../world_spawn_zones", in `enemy_package_loader.lua`).
  Raster precision is 0.15: at 0.1 the spawn zones had 67,907 spawn positions, over the 65,536 constants LuaJIT allows
  in a file, and at 0.15 they have 10,177 (Vermintide 1's had 8,083). Some seedpoints were moved onto the nav mesh, and
  some beams widened, so that rats have nav on them.
- [x] `world_nav_tag_volumes`, `world_smartobjects` and `world_spawn_zones` are in the package's `lua`, as the Red Moon
  Inn's package has them.
- [ ] The nav mesh still reaches past the play area to the south and south-east (backdrop houses, quays), where Vermintide
  1's didn't.
- [ ] What Vermintide 2 doesn't have:
  - [x] the well (`e1cc65027d8e3293` at 11.25 24.42), which the mission defends: ported by `port_unit.py` as
    `levels/mini-missions-v1-port/well_watch/units/well`, its two meshes on their nodes, 7 of its 9 materials Vermintide 2's,
    the roof's shingle material ported, and the water Vermintide 2's `units/materials/d/drachenfels_water_01` (Vermintide 1's
    is made with its own water shader). Players collide with the convex hull of its main mesh. It has no flow yet: Vermintide
    1's well takes damage and is destroyed (its `damage taken` and `destroyed` events), which is for the mission's flow.
  - [x] the second well (`6eaf53736184d337` at -19.00 -7.23), which the flow defends as it does the first: ported as
    `levels/mini-missions-v1-port/well_watch/units/well_02`, with two materials ported, one with a texture that is only in
    other levels' bundles
  - [ ] check the wells in the editor: their places, the water's height, their materials
  - [x] three units Vermintide 2 has only with its red placeholder material (`default_red`), the only ones in the level:
    `tunnels_rock_floor_01_1`, `tunnels_rock_shape_04_1` and `tunnels_segment_small_curve45_01_1`. Their placements use
    materials in `levels/mini-missions-v1-port/well_watch/materials` instead. The shape rock's is Vermintide 1's, ported
    (`port_unit.py --materials-only`). The other two were made by hand, because their Vermintide 1 parents aren't in
    Vermintide 2: the floor rock's has the shape rock's parent with the floor rock's own Vermintide 1 textures (its two
    masks, one ported, in the slots of the shape rock's two; a normal map there made it black), and the
    tunnel piece's is Vermintide 2's blend of its tunnel wall into mud on top
    (`blend_top_tunnels_mud_wall_02_to_tunnels_mud_floor_01_world_scale`), with Vermintide 1's `tunnels_mud_wall_01` and
    `tunnels_mud_floor_01` textures.
  - [ ] check those three in the editor
  - a unit of unknown name:
    `99b819ab7654c2eb` at 27.04 -5.06
  - `units/architecture/backdrops/backdrop_house_13` at 77.37 9.37
  - the potion rack trophies (`trophy_potion_rack_t1` to `t3`), which aren't needed
- [ ] The event and mission logic, ported from Vermintide 1 (the user asked for all of it), in this order:
  - [x] The terror events: `courtyard_rolling_event`, `courtyard_specials_off` and `event_courtyard_extra_spice` from
    Vermintide 1's `terror_event_blueprints.lua`, the random chunks `courtyard_events` and `courtyard_special_fun`, and the
    hordes `event_courtyard_extra_spice` and `event_courtyard_extra_big_spice` from its `conflict_settings.lua`. Vermintide 2
    has every step they use, and `count_breed` as `TerrorEventUtils.count_breed`. Its hordes are one composition for each
    difficulty, whose weights `conflict_settings.lua` sets up at load, so the mod does that for its own. They are Lua files
    in the mod's levels folder, which editor test runs load too: `levels/mini-missions-v1-port/hordes.lua` and
    `missions.lua`, and `well_watch/terror_events.lua`. The mod adds their names to the game's network lists.
  - [x] Grimalackt's Onslaught changes, on every difficulty (the user's choice): in `courtyard_rolling_event`, two rat ogre
    spawns inserted at 140 (unless entry 142 is one already); the hordes `event_courtyard_extra_spice` ("plain", weight 25:
    slave 5-10, clan rat 12-18, storm vermin commander 1-2; "somevermin", weight 2: clan rat 10-14, storm vermin commander
    3-4) and `event_courtyard_extra_big_spice` ("plain", weight 10: clan rat 22-24, storm vermin commander 1-2;
    "lotsofvermin", weight 3: storm vermin commander 6-7). From trueg/vermintide-mod-pack, `mods/commands/onslaught.lua`,
    lines 1248-1338.
  - [x] The terror events for editor test runs too: without them a test run stops at the first random main path event
    (`TerrorEventBlueprints[level_key]` is nil in `terror_event_mixer.lua`), because `vmb add-level` registers the level
    with `no_terror_events = true`. Test runs don't load mods, so these are changes to the Modding Tools Content, outside
    the repo (made by hand; a Steam update of the Content would undo them):
    - `scripts/settings/dlcs/mod_tools/level_settings_mod_tools.lua`: Well Watch's `no_terror_events = false`
    - `scripts/settings/terror_events/terror_events_well_watch.lua`: loads the mod's missions and returns its terror events
    - `scripts/settings/dlc_settings.lua`: the `mod_tools` DLC's `horde_composition_file` is the mod's `hordes.lua`
    - `resource_packages/dlcs/mod_tools.package`: those three Lua files, and the mod's `well_watch/terror_events.lua`, which
      the game needs at boot, before the level's own package is loaded
  - [x] The missions: `courtyard_defend` ("Stand Your Ground"), `courtyard_defend_well_a` ("Defend The Tenement Well"),
    `courtyard_defend_well_b` ("Defend The Burgher Mansion's Well"), all from Vermintide 1's `missions.lua` and its English
    `localization/game`; `escape_wagon` is Vermintide 2's. `well_watch_keep_wells_alive` is a hidden goal mission for
    Vermintide 1's challenge, kept so the flow's mission unit works.
  - [x] The wells: Vermintide 2 still has Vermintide 1's poisoned-well mechanics (`gameplay_skaven_overheat` has
    `target_type = "poison_well"`, the same aggro and health). The wells have Vermintide 1's unit data (the same
    extensions, `level_object` hit and death reactions, `poison_well`, no damage from players), except
    `gwnavgenexcluded`, so that their roofs keep nav. The level sets their health, aggro and slots, as in Vermintide 1.
    Their flow (`well.flow`, `well_02.flow` and the editor's `.flow_editor`) is Vermintide 1's, read from its compiled
    unit: `lua_on_damage_taken` and `lua_on_death` send `damage taken` and `destroyed` to the level, `enable` and
    `disable` show and hide the health bar. Left out: Vermintide 1 synced the health bar to clients who join later. The
    data and flow are written by hand: porting the wells again with `port_unit.py` would lose them.
  - [x] The level flow, written into `world.level` by `port_flow.py` (red_moon_inn/tools) as the editor's flow graph, with
    the trigger by the coach: 182 nodes, 216 connections. The editor writes the flow the game runs when the level is saved,
    so the level has to be opened and saved in the editor before the flow runs. Left out: the golden dice and the challenge
    counter (`flow_callback_increment_goal_mission_data_counter`), which Vermintide 2 doesn't have, Vermintide 1's
    `render_static_shadows`, and the two sound sources the gate's breaking turns on, which became `wwise_source` units with
    no flow. Not known: which of a compare node's five outs is which; Well Watch's one compare node fails the level when
    the count of destroyed wells is 2, the most it reaches, which equal and greater-or-equal both do.
  - [ ] Check the flow in the editor: open the level, look at the flow graph, and save it.
  - [x] The intro camera flyover: the story the flow plays at the start (Vermintide 1's story 1), which moves and turns
    `cutscene_camera_1` over 16 seconds. Its format was found by compiling stories of known keys with the Vermintide 2 SDK.
    Left out: Vermintide 1's other story, `open_gate`, which nothing in the flow plays, and whose curves point at a unit
    that can't be right (a coop spawn point).
  - [x] The flow graph laid out to be read: a row for each event that starts something, in a group titled after it.
  - [ ] Check the flyover in a test run.
  - [x] The sounds (the user chose Vermintide 2's over rebuilding Vermintide 1's banks, which Vermintide 2's Wwise can't
    load). Vermintide 2's Wwise metadata still lists Vermintide 1's Well Watch bank (`level_well_watch_v1`), but neither
    the Content nor the game's bundles have it. Replaced in the level's emitters and flow:
    - the outdoor sound environment (`ambience_courtyard_outside_after_rain`): `ambience_night_city` (`level_sound_share`)
    - the houses' (`ambience_interior_courtyard`): `ambience_riekland_river_house` (`level_dlc_reikwald_river`)
    - the atmosphere emitter: `Play_ambience_magnus_exterior_blend`, the distant battle emitter:
      `Play_ambience_magnus_distant_explosions`, the allies and enemies awakening:
      `Play_ambience_magnus_random_distant_invasion_part_1` (the Horn of Magnus remake's, `level_magnus_tower`)
    - the poisoned wells: `Play_emitter_cemetary_poison` (`level_cemetary`), the gate's explosion:
      `Play_bell_pvp_gate_explosion` (`level_shared_pvp`)
    - the 10 interior and exterior crossfade emitters: cleared, as they only blend Vermintide 1's two ambiences
    The banks, with the shared ones the level's other sounds are in (trees, insects, torches, birds, dogs, music), are the
    `wwise_dep` of the mod's package, and of the Content's `resource_packages/levels/mini-missions-v1-port/well_watch.package`
    for test runs. Left as they are: `courtyard_time_running_out_while_getting_ready_for_skaven_attack` (in
    `level_merchant_v1`, which Vermintide 2 doesn't ship either) and the Wwise state group `level_mix_courtyard`, which
    Vermintide 2 doesn't have.
  - [ ] The flow's dialogue lines are Vermintide 1's Well Watch lines, which Vermintide 2 doesn't have: they play nothing.
- [x] Well Watch's pickups and surface material from Vermintide 1's settings, in `well_watch/level_settings.lua`: healing 10 on
  Recruit, 8 on Veteran and 6 from Champion up, and 4 ammo, 4 potions and 6 grenades on each, as Vermintide 1 had them
  (without its lorebook pages). Editor test runs add them to the Content's `LevelSettings.well_watch`, after it in
  `level_settings_mod_tools.lua`, with the file in the Content's `mod_tools.package`. Without them no pickups spawn.
- [x] Rats attacking the wells: Vermintide 2's AI line of sight (`AILineOfSightExtension.has_line_of_sight`) is false for
  anything without a breed, so rats took the wells' slots but never attacked (their attack needs `has_line_of_sight`).
  The mod hooks it: a `poison_well` target is seen when a ray from the rat hits nothing else, as for characters. Editor
  test runs don't load mods, so there the rats still don't attack. Not yet checked in a game with the mod.
- [x] Well Watch's three locations (`location_courtyard_leftwell`, `_rightwell`, `_courtyard`), which the flow registers:
  in `well_watch/level_settings.lua`, from which the game makes its network list of locations in test runs, and the mod
  adds them to it. Their names, "Tenement's Well", "Burgher's Mansion Well" and "The Courtyard", are the mod's texts.
- [x] Left out of the flow, as they stop the game or log an error and do nothing: the two `level_mix_courtyard` Wwise
  state nodes (Vermintide 2 has no such state group) and turning on the object set `flow_leave`, which is empty in both
  games (Vermintide 2's editor leaves empty sets out of the level). A save from an editor that had the level open from
  before puts them back, so they were taken out again after the save on 2026-12-01.
- [ ] Vermintide 1's other settings for Well Watch, not yet used: its conflict settings (`event_level_with_roaming`,
  which Vermintide 2 doesn't have), its loading screen and map position.
- [ ] To decide: how the mission is started and listed in the game. The mod's `LevelSettings.well_watch` will take
  `well_watch/level_settings.lua` too.

## Status

Next: check the terrain, holes, scatter, wells and fog in the editor.

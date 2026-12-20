# Vermintide 1 Mini-Missions: plan

Vermintide 1's short levels as missions of Vermintide 2: Well Watch first (`levels/courtyard_level`), then Waterfront
(`docks_short_level`), Wheat and Chaff (`farm`), Black Powder (`bridge`) and Man the Ramparts (`city_wall_01`).
The levels are converted with the Red Moon Inn's tools (`red_moon_inn/tools`), their flow by `port_flow.py`.

The mod was `mini-missions-v1-port` until 2026-12-02, when the user asked for underscores: the folder, the mod's name,
its scripts, package and every resource path (`levels/mini_missions_v1_port/...`) were renamed, and Well Watch's nav data
had the name replaced in place (the same length). In the Modding Tools Content, the levels' junction, the
`resource_packages/levels/mini_missions_v1_port` packages, `mod_tools.package`, `level_settings_mod_tools.lua`,
`dlc_settings.lua` and the `terror_events_*.lua` files were renamed with it. The level keys (Workshop id and level name)
didn't change.
- [x] For the user: compile the project again in ToolCenter, and open each level once in the editor under its new path.

## Converting a level

The steps Claude follows to convert one level without the user, worked out on Well Watch. The user is needed only at the
end, for the steps only the editor or the game can do, so those wait until the level is otherwise done. Each level gets a
section below, made from these steps when its conversion starts, with every step ticked or noted as it is done.

| Level | Vermintide 1 package | Vermintide 1 level | Vermintide 1 environment | Level name here |
| --- | --- | --- | --- | --- |
| Well Watch | `resource_packages/levels/courtyard_level` | `levels/courtyard_level/world` | `environment/courtyard_02` | `well_watch` |
| Waterfront | `resource_packages/levels/docks_short_level` | `levels/docks_short_level/world` | `environment/docks_short_01` | `waterfront` |
| Wheat and Chaff | `resource_packages/levels/farm` | `levels/farm/world` | `environment/farm_01` | `wheat_and_chaff` |
| Black Powder | `resource_packages/levels/bridge` | `levels/bridge/world` | `environment/bridge` | `black_powder` |
| Man the Ramparts | `resource_packages/levels/city_wall` | `levels/city_wall_01/world` | `environment/city_walls_01` | `man_the_ramparts` |

Rules for every step:
- Commit and push after each step, on the branch the mod is on. Never force push.
- Once the user has opened and saved a level in the editor, never convert it again: change its `world.level` in place.
  Before changing it, check that the editor's last save didn't bring back what was taken out (a save from an editor that
  had the level open from before does that).
- Don't build while the user is in the editor.
- Write what each step found or left out into the level's section. Where a choice was made for the user, say so there,
  so they can change it.

### Before the first level

- [x] Tool work: none. The flow the game runs is written by the editor when the user saves the level after generating its
  nav mesh (step 11), so `port_flow.py` writing it too would save the user nothing. The sounds (step 7) and the
  materials of red units (step 5) stay hand work for each level.
- [x] Vermintide 1's Lua source, for the settings each level has there: `Aussiemon/Vermintide-1-Source-Code`, cloned
  (Well Watch's were read from it file by file).
- [x] Vermintide 2 made the 4 m beams `generic_wood_beam_4m_01/02/03` again as uneven logs, so they don't match
  Vermintide 1's. Since 2026-12-14 every level uses Vermintide 1's own beams, ported into the mod as
  `levels/mini_missions_v1_port/units/generic_wood_beam_4m_01/02/03` (the user asked; before, they were the wizard
  tower's square beams, a Vermintide 2 stand-in). `port_unit.py` with `--solid` and `--vt1-materials`, from
  `resource_packages/levels/courtyard_level`: Vermintide 2's `generic_wood_beams_01` material looks different, so
  Vermintide 1's is ported with its diffuse, normal and mask textures, shared by the three beams as `m_549b228b`. Its
  detail normal map is Vermintide 2's, as Vermintide 1's isn't DXT1 or DXT5, and its detail tiling is left out:
  Vermintide 2's parent has no variable of that name. The five levels' wizard beams were swapped in place. A
  conversion places them with `--replace units/architecture/generic/generic_wood_beam_4m_0N=levels/mini_missions_v1_port/units/generic_wood_beam_4m_0N`
  for each of the three. Without it, a conversion keeps Vermintide 2's logs. For the user in the editor:
  reload each level, generate its nav mesh, bake Umbra and save.

### Steps for one level

1. **Set up.** `vmb add-level mini_missions_v1_port <level name>`. Add the level to `LEVELS` in
   `scripts/mods/mini_missions_v1_port/mini_missions_v1_port.lua` and its folder's Lua files to the mod's package.
2. **Environment.** `convert_environment.py` with the level's package and environment, into
   `levels/mini_missions_v1_port/<level>/environment/<level>`. Start the fog from Well Watch's (the remake's two height fogs,
   the lower one's falloff 262, `volumetric_extinction` 0), with Vermintide 1's fog colour.
3. **Terrain.** Find the level's terrain unit in `convert_level.py`'s report (Vermintide 1's terrains are units of their
   own). If there is one, `port_terrain.py` makes it a Vermintide 2 terrain, which step 4 places with `--substitute`.
4. **Level.** `convert_level.py` with the package, level, level resource, shading environment and substitutes, and
   `--nav-tag-volumes` with the level's `world_nav_tag_volumes.lua` decompiled from Vermintide 1's bundles, for the
   volumes' types. Read the report: every unit left out goes into the level's section, with what the mission needs
   from it.
5. **Missing units and red units.**
   - Units the mission needs (objectives, things the flow uses, anything players stand on): `port_unit.py`, with
     `--solid` for what players collide with, and a substitute so step 4 places them. Then convert again (the level
     hasn't been opened yet).
   - Units Vermintide 2 has only with `default_red` (not the invisible ledge boxes): `port_unit.py --materials-only`,
     then `set_materials.py` for the placements' `materials` and `MaterialSlots`. A material Vermintide 1 made on a
     shader of its own (no parent) gets a Vermintide 2 material in `MATERIAL_SUBSTITUTES`. A material whose parent
     Vermintide 2 doesn't have is made on the nearest Vermintide 2 parent: put
     each texture in a slot of the same kind (colour, normal, mask, height), found from a Vermintide 2 material on that
     parent, and check each mask's channels against that parent's graph. A texture of the wrong kind in a slot makes the
     surface black.
   - Decoration Vermintide 2 doesn't have is listed, not ported. Scatter that is ported (Well Watch's grass) gets
     `--no-collision`: a unit with collision makes a hole in the nav mesh at each instance.
6. **Flow, triggers and stories.** `compiled_flow.py` to read the flow, then `port_flow.py`. Everything it leaves out goes
   into the level's section. For each object the flow uses (wells, gates, barrels, carried items), check that its unit has
   Vermintide 1's unit data, extensions and unit flow (`port_unit.py` doesn't port these; the wells' and Waterfront's weak
   points' were written by hand from Vermintide 1's compiled unit). A flow node of a kind `port_flow.py` doesn't know is
   added to it, from Vermintide 1's compiled words and a Vermintide 2 level that has the node. A flow subroutine is added
   to `SUBROUTINES` when Vermintide 2 has its parts as script nodes; otherwise it is left out and listed.
7. **Sounds.** Vermintide 1's banks don't load in Vermintide 2. `port_sounds.py list` shows each event the level's
   emitters, flow and sound environments play, with its bank and positioning; `search` finds stand-ins in banks the game
   ships; `apply` replaces them from a map (kept with the level's notes) and prints the banks. Pick a stand-in of the same
   positioning (an emitter needs 3D) and kind (one shot or looping). Add the banks to `wwise_dep` of the mod's package
   and of the Content's level package. Dialogue lines are left as they are and listed.
8. **Game logic**, from Vermintide 1's source:
   - the terror events and random chunks the flow starts (`terror_event_blueprints.lua`), into
     `<level>/terror_events.lua`
   - their hordes (`conflict_settings.lua`), into `levels/mini_missions_v1_port/hordes.lua`, with Grimalackt's Onslaught
     values on every difficulty where `onslaught.lua` has them
   - the missions (`missions.lua`) into `missions.lua`, with their texts from Vermintide 1's `localization/game`
   - pickups, surface material and locations (`level_settings.lua`) into `<level>/level_settings.lua`, with the
     locations' texts
   - any mechanic Vermintide 2 lacks: flag it in the level's section before writing a hook for it
9. **Test-run setup in the Content** (outside the repo, listed in the level's section): `no_terror_events = false` and the
   merge of `<level>/level_settings.lua` in `level_settings_mod_tools.lua`,
   `scripts/settings/terror_events/terror_events_<level>.lua`, and the Lua files in `mod_tools.package`. The merge loads
   the file with `require`, not the game's `local_require`: the editor loads the level settings too when it generates
   the nav mesh, and its Lua doesn't have `local_require` (2026-12-01: "attempt to call global 'local_require'").
10. **Check without the game.** `vmb generate mini_missions_v1_port` (the files the mod uses from the Content),
    then build the mod with vmb and read the whole output: every compile error and warning about the level is fixed
    before going on. Then check the Lua files load: every breed, horde, mission, flow event and location name they use
    exists in Vermintide 2's source or the mod.
11. **Hand over to the user**, listing what only they can do:
    - in the editor: open the level, generate the nav mesh (raster precision 0.15; seedpoints on surfaces that don't
      connect), add ledges where rats should climb, save, and check what the level's section lists for the editor
    - in the game: a test run, and the log or screenshots of what is wrong
    After their save: check the save kept the flow, and take out again anything it brought back. Then read the test
    run's newest log and fix what it shows, level by level.

## Well Watch

- [x] The level, converted from Vermintide 1: `levels/mini_missions_v1_port/well_watch/world`, made with `vmb add-level`.
  2909 of 2920 units, 16 particle effects, 34 volumes.
- [x] Its environment, `environment/courtyard_02`, converted to `levels/mini_missions_v1_port/well_watch/environment/well_watch`,
  with Vermintide 1's light probes and sky. The sky is decoded from RGBM to 16 bit floats.
- [x] Check the level in the editor: reload it, look at the sky and the light, and save it. Checked by the user
  (2026-12-02), as were the other checks in this section; the open gaps below are accepted as they are.
- [x] The terrain: Vermintide 1's ground is a terrain unit (`2a8e5fd329b60bd9`, at -8.00 0.75 -11.00), 128 by 128 samples
  over 75 m. `port_terrain.py` made it a Vermintide 2 terrain unit,
  `levels/mini_missions_v1_port/well_watch/terrain/well_watch_terrain`, which the level has in its place, with Vermintide 2's
  three-layer terrain material (`shaders/honduras_terrain_3_blend`).
- [x] The terrain was turned north to south: Vermintide 2's raw images have their rows the other way along y than compiled
  samples. Fixed; it may be what looked like missing holes and the spike by the stairs (where Vermintide 1 has stairs down).
- [x] Holes: to check again in the editor after the fix. The compiled terrain has none to carry over: no cell has PhysX's
  hole material, its samples' material bytes are 0 to 3, and the flags after the samples are the same in dwarf_fest's.
- [x] The grass and other scatter: all 20 pools, 2374 instances, in groups of the units they were painted on (2149 on the
  terrain). 15 pools are Vermintide 2's brushes; the other 5 are ported (`levels/mini_missions_v1_port/well_watch/scatter`),
  with Vermintide 2's grass parent `shaders/env_veg_foliage_grass` for their parent, which Vermintide 2 doesn't have.
- [x] The 5 ported scatter units have no collision, as Vermintide 2's brushes have none (2026-12-01). `port_unit.py`
  had given them a mesh actor for shots and queries, and the nav mesh generator made a hole at each instance.
  `port_unit.py --no-collision` ports a unit without one.
- [x] Well Watch's nav mesh generated again by the user, after the scatter's collision was taken off (2026-12-01).
- [x] Check in the editor that the nav mesh has no holes at the scatter.
- [x] Check the scatter in the editor.
- [x] Check the terrain in the editor: that it meets the units standing on it, and its layers. Its blend map is made from
  the cells' physics materials, a layer a cell, so the layers' edges are softer than painted. Which of the three blend masks
  is the red and which the green layer's is not known; the cobblestone one is the blue layer's.
- [x] The light: the camera, fog and ambient light of Vermintide 2's remake of Garden of Morr
  (`environment/holly_cemetery_01`, `--remake`), Vermintide 1's sun and sky, Vermintide 1's fog colour made as bright as
  the remake's. The fog is the remake's two height fogs, which end 44 m up, so the sky shows through. Uniform fog
  (volumetric_extinction) covered the building and the sky, so it is 0.
- [x] The fog's thickness, set by eye in the shading environment (not by the converter): the lower height fog's falloff is
  262 instead of the remake's 523.899, which makes the fog at the ground about 1.6 times the remake's. The editor shows a
  change to it only after the mod is built.
- [x] Check the fog's thickness again in the editor.
- [x] Navigation: the nav mesh, ledges and spawn zones, generated in the editor by the user. Without `world_spawn_zones.lua`
  the game stops loading the level with a Lua error ("Cant get .../world_spawn_zones", in `enemy_package_loader.lua`).
  Raster precision is 0.15: at 0.1 the spawn zones had 67,907 spawn positions, over the 65,536 constants LuaJIT allows
  in a file, and at 0.15 they have 10,177 (Vermintide 1's had 8,083). Some seedpoints were moved onto the nav mesh, and
  some beams widened, so that rats have nav on them.
- [x] `world_nav_tag_volumes`, `world_smartobjects` and `world_spawn_zones` are in the package's `lua`, as the Red Moon
  Inn's package has them.
- [x] The nav mesh still reaches past the play area to the south and south-east (backdrop houses, quays), where Vermintide
  1's didn't. Accepted by the user (2026-12-02).
- [x] What Vermintide 2 doesn't have (the two units left out are accepted by the user, 2026-12-02):
  - [x] the well (`e1cc65027d8e3293` at 11.25 24.42), which the mission defends: ported by `port_unit.py` as
    `levels/mini_missions_v1_port/well_watch/units/well`, its two meshes on their nodes, 7 of its 9 materials Vermintide 2's,
    the roof's shingle material ported, and the water Vermintide 2's `units/materials/d/drachenfels_water_01` (Vermintide 1's
    is made with its own water shader). Players collide with the convex hull of its main mesh. It has no flow yet: Vermintide
    1's well takes damage and is destroyed (its `damage taken` and `destroyed` events), which is for the mission's flow.
  - [x] the second well (`6eaf53736184d337` at -19.00 -7.23), which the flow defends as it does the first: ported as
    `levels/mini_missions_v1_port/well_watch/units/well_02`, with two materials ported, one with a texture that is only in
    other levels' bundles
  - [x] check the wells in the editor: their places, the water's height, their materials
  - [x] three units Vermintide 2 has only with its red placeholder material (`default_red`), the only ones in the level:
    `tunnels_rock_floor_01_1`, `tunnels_rock_shape_04_1` and `tunnels_segment_small_curve45_01_1`. Their placements use
    materials in `levels/mini_missions_v1_port/well_watch/materials` instead. The shape rock's is Vermintide 1's, ported
    (`port_unit.py --materials-only`). The other two were made by hand, because their Vermintide 1 parents aren't in
    Vermintide 2. The floor rock's is the rocks' next to it (`forest_rock_boulder_01_moss`, parent
    `env_topdown_moss_unique`) with the floor rock's own normal map from Vermintide 1, ported, in its unique normal slot
    (`texture_map_2ec31fb6`, the slot Vermintide 1's material had it in). The shape rock's parent didn't fit it: that
    parent draws its top layer wherever the surface faces up, so the floor rock showed only mud wall. The
    tunnel piece's is Vermintide 2's blend of its tunnel wall into mud on top
    (`blend_top_tunnels_mud_wall_02_to_tunnels_mud_floor_01_world_scale`), with Vermintide 1's `tunnels_mud_wall_01` and
    `tunnels_mud_floor_01` textures.
  - [x] check those three in the editor
  - a unit of unknown name:
    `99b819ab7654c2eb` at 27.04 -5.06
  - `units/architecture/backdrops/backdrop_house_13` at 77.37 9.37
  - the potion rack trophies (`trophy_potion_rack_t1` to `t3`), which aren't needed
- [x] The event and mission logic, ported from Vermintide 1 (the user asked for all of it), in this order:
  - [x] The terror events: `courtyard_rolling_event`, `courtyard_specials_off` and `event_courtyard_extra_spice` from
    Vermintide 1's `terror_event_blueprints.lua`, the random chunks `courtyard_events` and `courtyard_special_fun`, and the
    hordes `event_courtyard_extra_spice` and `event_courtyard_extra_big_spice` from its `conflict_settings.lua`. Vermintide 2
    has every step they use, and `count_breed` as `TerrorEventUtils.count_breed`. The terror events name Vermintide 2's
    hordes directly (2026-12-03), so the mod adds none. Each level's `missions.lua` and `terror_events.lua` are Lua files
    in the mod's levels folder, which editor test runs load too. The level definitions name them, and the Custom Missions mod adds the
    missions and terror events to the game, and their names to the network lists in the host's order. In editor test
    runs the Content's `terror_events_<level>.lua` adds the level's missions.
  - [x] Grimalackt's Onslaught: two rat ogre spawns next to the event's own in `courtyard_rolling_event`, on every difficulty, so
    the event has three (from trueg/vermintide-mod-pack, `mods/commands/onslaught.lua`, lines 1248-1338). Onslaught's
    bigger `event_courtyard_extra_spice` and `_big_spice` were dropped (2026-12-02, the user's choice).
  - [x] The two courtyard hordes are Vermintide 2's (the user asked to align them with Vermintide 2, 2026-12-02):
    `event_courtyard_extra_spice` became `event_extra_spice_small` and `event_courtyard_extra_big_spice`
    `event_extra_spice_large`, which the terror events now name directly (2026-12-03). They have Vermintide 1's two variants with the same weights (25 and 2, 10 and 3), sized
    for each difficulty; the large one also has Vermintide 1's variant names (`plain`, `lotsofvermin`). Black Powder
    uses them too. The big one was `event_extra_spice_medium` (about Vermintide 1's size on Legend) until the user found
    the waves between the objectives too thin (2026-12-02): large is 22-24 clan rats and 3 stormvermin patrol leaders on
    Legend.
  - [x] Chaos waves, elite squads and shorter waits, as Vermintide 2's Back to Ubersreik does with Vermintide 1's levels
    (the user asked, 2026-12-01, for Well Watch first). `terror_events.lua` has `courtyard_rolling_event` written out
    with all of these. Until 2026-12-02 it remade Vermintide 1's event in code; the user asked for it written out
    instead.
    - After every third wave from `courtyard_vermin`, a Chaos wave: `event_medium_chaos` after a big spice wave,
      `event_small_chaos` otherwise (10 in all). The event waits for it until fewer than 3 marauders and 3 fanatics are
      left, or 20 seconds, as Horn of Magnus's door event does. It comes from `courtyard_a_ambush` and
      `courtyard_b_ambush` (7 spawners, all hidden), not `courtyard_vermin`, whose windows, gratings and manholes play
      animations marauders and fanatics don't have (they only have `spawn_idle`). Event hordes use any spawner their
      ids name (`spawner_system.lua`; pacing hordes send only clan rats and slaves to animated spawners), so Magnus gives
      its Chaos waves hidden spawners of their own. The elite squads (plague monks, shielded stormvermin, Chaos warriors)
      have every spawn animation.
    - With each `event_large` (8), an elite squad: `plague_monks_small`, `storm_vermin_shields_small` and
      `chaos_warriors_small` in turn (the user's three). It comes from one of the ambush spawners, as the Chaos waves do
      (2026-12-02): from the `event_large`'s own spawners (`courtyard_a`, `_b`, `_c`: ledges, a roof window, wall climbs
      and high invisible spawners) the user saw a Chaos warrior standing on a roof. Tested from between the wells
      (2026-12-02), the old spawners left 7 of 12 Chaos warriors stuck: in the roof window, 20 m under the level from the
      ledge climbs, and on the roofs above the wall climbs. Clan rats and slave rats get out of all of them. The well_watch
      suite checks that a Chaos warrior from each ambush spawner, and a clan rat and a slave rat from each rat wave
      spawner, reach the player.
  - [x] Hidden spawners on the navmesh (2026-12-02). 8 of Vermintide 1's hidden spawners (`spawner_invis_directional`
    3, 11, 13, 14, 16, 19, 20 and 21) were 0.5 to 2.9 m off Vermintide 2's navmesh. An enemy that appears there with no
    navmesh within 20 m below is killed at once, and one with navmesh below falls to it. Specials that find no hidden
    place on the navmesh fall back to a hidden spawner, whatever its id: globadiers died on spawn at two of them, and the
    rats of the waves at two others. Chaos warriors stood where they appeared. Each is moved to the nearest navmesh, which
    the well_watch suite's "hidden spawners" scenario logs, and that scenario checks them all.
    - More clan rats in the well attacks (the user asked, 2026-12-02): the `courtyard_vermin` wave that comes with each
      `event_large` (mostly slaves) is a big spice wave instead of a spice one, which on Legend is 22-24 clan rats and 3
      stormvermin patrol leaders instead of 9-11 clan rats. Only Well Watch's event changes, not the horde. A Chaos wave
      that follows one of these is a medium one, so there are 6 medium and 4 small.
    - Specials from the specials director, on its own timing (the user asked, 2026-12-02, instead of scripted ones,
      which were tried first). The director only spawns specials while the pacing's specials population is 1, and
      Vermintide 1's event turned the pacing off (`control_pacing`, which sets it to 0). The event leaves that step out.
      Turning the pacing on would also start the pacing's hordes, which come every 0 seconds with
      `PacingSettings.disabled`, so Well Watch has its own director, in its `conflict_settings.lua`: Vermintide 1's
      `event_level_with_roaming` with the default horde settings marked `disabled`, which stops pacing hordes but not
      event hordes (they only take its compositions). Vermintide 2's own `HordeSettings.disabled` crashed the first event
      horde (2026-12-02, `horde_spawner.lua`, "attempt to index a nil value"): it is a deep copy made when the game loads,
      before the mod adds its hordes, so it has no `event_courtyard_extra_spice`. The mod used a copy pointing at the
      game's live composition lists until the terror events named only the game's hordes (2026-12-03); since then
      Well Watch's director uses `HordeSettings.disabled`. To check in the game: Well Watch's first event horde spawns. Vermintide 1's `courtyard_specials_off` still pauses specials for the
      event's first 40 seconds.
    - Waits after waves: 40 seconds become 20, and 80 and 90 become 30 (the remakes wait 10 to 30). The Rat Ogres' 120
      is kept. More rats may be alive when the next wave comes (the user asked, 2026-12-02): 14 clan rats instead of 8,
      10 slaves instead of 4, and 2 more stormvermin patrol leaders (3, 4 and 5 instead of 1, 2 and 3), changed in the
      event's conditions.
    - The waits count only the event's enemies (`count_event_breed`, as Vermintide 2's events do), since 2026-12-02. In a
      Champion game the enemy recycler spawned 15 clan rats and 2 marauders outside the courtyard, 40-55 m from the
      players, which stood there for the rest of the game, and every rat wait ran its full length (70 to 90 seconds
      after the combined waves). The recycler's spawns don't count towards the event; the event's own spawns do.
      Why those roamers stand still is not known; the user accepted it as it is (2026-12-02).
    - Fuller stretches between the well objectives (the user asked, 2026-12-02, for both of these). A Champion game
      had, between the objectives, only spice waves of 6-7 clan rats about every 25 seconds, and twice in each stretch
      about 50 seconds with nothing spawning. The well_watch suite's wave scenarios showed the waves' enemies reach the
      player within 18 seconds, so the gaps were the event's own.
      - The fixed delays before each well objective (8 seconds, twice) become 3, and the 15 after each
        `courtyard_crescendo_pause` becomes 5.
      - Each spice wave from `courtyard_vermin` came twice in the same step, from 2 more spawners picked at random.
        Dropped (the user asked, 2026-12-02): the gaps were the roamers holding the waits (see the waits below), and
        with the halves combined a Legend game had 58-68 clan rats at once in the first half and was lost at the
        second well objective.
      - Each half of a stretch comes as one wave (the user asked, 2026-12-02). The halves run from an objective's end,
        the event's start or the Rat Ogres to a `courtyard_crescendo_pause`, and from there to the next objective or the
        Rat Ogres. All of a half's rat waves and Chaos waves spawn at once. Then one wait holds
        until all of their waits' conditions are met, for at most their lengths added together. The waits that come
        right after an objective's end, and the waves inside the objectives, stay as they are. Treating the Rat Ogres
        as the end of a half is a choice made for the user.
    - A boss halfway through (the user asked, 2026-12-02): when the second well objective ends, one of Vermintide 2's
      four main bosses (Rat Ogre, Stormfiend, Bile Troll, Chaos Spawn) at random, out of sight; the waves go on. The
      breed list is a choice made for the user.
    - All of these are Vermintide 2's hordes, which have a size for each difficulty. Choices made for the user: every
      third wave, the small squads, the specials' kinds and number, and the new waits.
  - [x] For the user in the game: how the event plays with these (2026-12-02).
  - [x] `generic_specials_fun_a` and `_b` send 2-3 globadiers or 1-2 ratling gunners from hidden places (the user
    asked, 2026-12-17). They were Vermintide 1's `spawn` steps with the amount as `{ 2, 3 }`, which Vermintide 2's
    `spawn` ignores: each spawned one, at the event's origin. They are `spawn_special` steps now, with the amount as
    `amount`, which spawns them where the specials director would.
  - [x] For the user in the game: the specials bursts in Well Watch (fine, the user, 2026-12-18).
  - [x] The terror events for editor test runs too: without them a test run stops at the first random main path event
    (`TerrorEventBlueprints[level_key]` is nil in `terror_event_mixer.lua`), because `vmb add-level` registers the level
    with `no_terror_events = true`. Test runs don't load mods, so these are changes to the Modding Tools Content, outside
    the repo (made by hand; a Steam update of the Content would undo them):
    - `scripts/settings/dlcs/mod_tools/level_settings_mod_tools.lua`: Well Watch's `no_terror_events = false`
    - `scripts/settings/terror_events/terror_events_well_watch.lua`: adds the level's missions (`well_watch/missions.lua`)
      to `Missions` and returns its terror events as `{ terror_events, weighted_random_terror_events }`, which the game
      unpacks. Since the levels' `terror_events.lua` return their two tables by name (2026-12-04), the five levels'
      files in the Content turn them back into that list; until then test runs got no terror events (found 2026-12-04)
    - `resource_packages/dlcs/mod_tools.package`: those three Lua files, and the mod's `well_watch/terror_events.lua`, which
      the game needs at boot, before the level's own package is loaded
  - [x] The missions: `courtyard_defend` ("Stand Your Ground"), `courtyard_defend_well_a` ("Defend The Tenement Well"),
    `courtyard_defend_well_b` ("Defend The Burgher Mansion's Well"), all from Vermintide 1's `missions.lua` and its English
    `localization/game`; `escape_wagon` is Vermintide 2's. Vermintide 1's hidden `well_watch_keep_wells_alive` mission,
    which counted its challenge, is taken out with its mission unit and flow node (the user asked, 2026-12-04): the
    achievements look at the wells instead.
  - [x] The wells: Vermintide 2 still has Vermintide 1's poisoned-well mechanics (`gameplay_skaven_overheat` has
    `target_type = "poison_well"`, the same aggro and health). The wells have Vermintide 1's unit data (the same
    extensions, `level_object` hit and death reactions, `poison_well`, no damage from players), except
    `gwnavgenexcluded`, so that their roofs keep nav. The level sets their health, aggro and slots, as in Vermintide 1.
    Their flow (`well.flow`, `well_02.flow` and the editor's `.flow_editor`) is Vermintide 1's, read from its compiled
    unit: `lua_on_damage_taken` and `lua_on_death` send `damage taken` and `destroyed` to the level, `enable` and
    `disable` show and hide the health bar. The data and flow are written by hand: porting the wells again with
    `port_unit.py` would lose them.
  - [x] The health bar for players who join later, which Vermintide 1 synced (2026-12-03): the wells' flow keeps whether
    the bar is shown in a networked boolean (`subflow/networked_boolean`, state `health_bar`), as Vermintide 2's
    `courtyard_gate` keeps whether it is open. The host sets it on `enable`, `disable` and death, and a player who joins
    later shows or hides the bar from it. To check in the game, with a player who joins during a well's objective.
  - [x] The level flow, written into `world.level` by `port_flow.py` (red_moon_inn/tools) as the editor's flow graph, with
    the trigger by the coach: 182 nodes, 216 connections. The editor writes the flow the game runs when the level is saved,
    so the level has to be opened and saved in the editor before the flow runs. Left out: the golden dice and the challenge
    counter (`flow_callback_increment_goal_mission_data_counter`), which Vermintide 2 doesn't have, Vermintide 1's
    `render_static_shadows`, and the two sound sources the gate's breaking turns on, which became `wwise_source` units with
    no flow. Not known: which of a compare node's five outs is which; Well Watch's one compare node fails the level when
    the count of destroyed wells is 2, the most it reaches, which equal and greater-or-equal both do.
  - [x] Check the flow in the editor: open the level, look at the flow graph, and save it.
  - [x] The intro camera flyover: the story the flow plays at the start (Vermintide 1's story 1), which moves and turns
    `cutscene_camera_1` over 16 seconds. Its format was found by compiling stories of known keys with the Vermintide 2 SDK.
    Left out: Vermintide 1's other story, `open_gate`, which nothing in the flow plays, and whose curves point at a unit
    that can't be right (a coop spawn point).
  - [x] The flow graph laid out to be read: a row for each event that starts something, in a group titled after it.
  - [x] Check the flyover in a test run.
  - [x] The sounds (the user chose Vermintide 2's over rebuilding Vermintide 1's banks, which Vermintide 2's Wwise can't
    load). Vermintide 2's Wwise metadata still lists Vermintide 1's Well Watch bank (`level_well_watch_v1`), but neither
    the Content nor the game's bundles have it. Replaced in the level's emitters and flow:
    - the outdoor sound environment (`ambience_courtyard_outside_after_rain`): `ambience_night_city` (`level_sound_share`)
    - the houses' (`ambience_interior_courtyard`): `amb_ussingen_house` (`level_ussingen`, a town's houses at night). It
      was `ambience_riekland_river_house` (`level_dlc_reikwald_river`), which has a river in it (the user asked,
      2026-12-16).
    - the atmosphere emitter: `Play_ambience_magnus_exterior_blend`, the distant battle emitter:
      `Play_ambience_magnus_distant_explosions`, the allies and enemies awakening:
      `Play_ambience_magnus_random_distant_invasion_part_1` (the Horn of Magnus remake's, `level_magnus_tower`)
    - the poisoned wells: `Play_emitter_cemetary_poison` (`level_cemetary`), the gate's explosion:
      `Play_bell_pvp_gate_explosion` (`level_shared_pvp`)
    - the 10 interior and exterior crossfade emitters: cleared, as they only blend Vermintide 1's two ambiences
    The banks, with the shared ones the level's other sounds are in (trees, insects, torches, birds, dogs, music), are the
    `wwise_dep` of the mod's package, and of the Content's `resource_packages/levels/mini_missions_v1_port/well_watch.package`
    for test runs. Left as they are: `courtyard_time_running_out_while_getting_ready_for_skaven_attack` (in
    `level_merchant_v1`, which Vermintide 2 doesn't ship either) and the Wwise state group `level_mix_courtyard`, which
    Vermintide 2 doesn't have.
  - [x] The flow's dialogue lines are Vermintide 1's Well Watch lines, which Vermintide 2 doesn't have. They played
    nothing until they were ported (see "The levels' voice lines and missing sound").
  - [x] The sound `courtyard_time_running_out_while_getting_ready_for_skaven_attack`, which played nothing. Ported from
    Vermintide 1 into the level's bank (see "The levels' voice lines and missing sound").
- [x] Well Watch's pickups and surface material from Vermintide 1's settings, in `well_watch/level_settings.lua`: healing 10 on
  Recruit, 8 on Veteran and 6 from Champion up, and 4 ammo, 4 potions and 6 grenades on each, as Vermintide 1 had them
  (without its lorebook pages). Editor test runs add them to the Content's `LevelSettings.well_watch`, after it in
  `level_settings_mod_tools.lua`, with the file in the Content's `mod_tools.package`. Without them no pickups spawn.
- [x] A destroyed well's poison cloud: the game crashed when a well was destroyed (2026-12-01, "no area_damage_template
  called area_dot_damage_courtyard_well_hack"). The level flow starts the cloud of Vermintide 2's
  `units/gameplay/poison_wind/poison_wind`, whose data names that template, which Vermintide 2 no longer has. The mod
  adds Vermintide 1's (its poison cloud, without an end) to `AreaDamageTemplates`, and Well Watch lists it in
  `network_names`, so the Custom Missions mod adds it to the network list of templates. Since 2026-12-17 the template is
  in Well Watch's `game_tables.lua`, and Custom Missions adds it and its network name from there. Editor test
  runs add it from there too (vmb's `vmb_level_data.lua`).
  Not yet seen in the game.
- [x] The cloud with other players (2026-12-03): the host turns a cloud on for the clients with `rpc_enable_area_damage`,
  whose handler calls the cloud's `enable`, which `AreaDamageExtension` doesn't have, so every client would crash when a
  well is destroyed. The mod gives it one that calls `enable_area_damage`. The game also doesn't tell a player who joins
  later which clouds are on (`AreaDamageExtension.hot_join_sync` is empty), so the host sends them the well clouds that
  are. To check in the game: a client sees the cloud, and so does a player who joins during its 60 seconds.
- [x] The cloud's effect: the game then crashed at the cloud's start (2026-12-01, "Particle effect ... not loaded"). The
  units' data names `fx/wpnfx_poison_wind_globe_impact_bigger`, which a level package has to list, as Vermintide 2's
  Fort's does; the mod's package lists it. Its screen effect is in `breeds_common_resources`, which the game always
  loads.
- [x] Rats attacking the wells: Vermintide 2's AI line of sight (`AILineOfSightExtension.has_line_of_sight`) is false for
  anything without a breed, so rats took the wells' slots but never attacked (their attack needs `has_line_of_sight`).
  The mod hooks it: a `poison_well` target is seen when a ray from the rat hits nothing else, as for characters. Editor
  test runs don't load mods, so there the rats still don't attack.
- [x] Rats attacking a well only once (2026-12-02): a slave rat's attack on a well is the state machine's `poison_well`
  state, whose timeline has `anim_cb_attack_finished` and `anim_cb_damage` but no `anim_cb_attack_cooldown`. On Champion
  and higher (`BreedTweaks.attack_finished_duration`), `BTAttackAction` ends only after both, so each rat poured once and
  stayed in its attack. Vermintide 1's attack ended on `attack_finished` alone. The mod sets `anim_cb_attack_cooldown`
  when a rat finishes an attack on a well. Checked with the `well_watch` suite (Legend): 4 and 12 slave rats, each rat
  with a slot hits a well about every 1.6 s. Clan rats leave wells alone (`perception_exceptions`), in Vermintide 1 too.
- [x] Well Watch's test: `scripts/mods/mini_missions_v1_port/tests/well_watch.lua`, a suite of the Developer Tools mod's
  test runner (`dev_tools`), which the mod adds when that mod is loaded. Run it with `/test well_watch`, or
  `dev_tools/tools/run_tests.ps1 -Suite well_watch`.
- [x] Well Watch's three locations (`location_courtyard_leftwell`, `_rightwell`, `_courtyard`), which the flow registers:
  in `well_watch/level_settings.lua`, from which the game makes its network list of locations in test runs, and the
  Custom Missions mod adds them to it in the game. Their names, "Tenement's Well", "Burgher's Mansion Well" and "The Courtyard", are the mod's texts.
- [x] Left out of the flow, as they stop the game or log an error and do nothing: the two `level_mix_courtyard` Wwise
  state nodes (Vermintide 2 has no such state group) and turning on the object set `flow_leave`, which is empty in both
  games (Vermintide 2's editor leaves empty sets out of the level). A save from an editor that had the level open from
  before puts them back, so they were taken out again after the save on 2026-12-01.
- [x] Vermintide 1's conflict settings (`event_level_with_roaming`), its loading screen and map position are used (see
  "In the game").
- [x] How the mission is started and listed in the game: through the Custom Missions mod (see "In the game").

## Waterfront

Vermintide 1's `levels/docks_short_level/world`, converted without the user (2026-12-01). Not yet opened in the editor:
until it is, it may be converted again (convert_level.py with the substitutes below, set_materials.py, port_flow.py,
port_sounds.py apply).

- [x] Set up with `vmb add-level`; in `LEVELS`, the mod's package (level, `terror_events`, `level_settings`) and the
  Content's packages.
- [x] Environment: `environment/docks_short_01`, with the remake `environment/holly_cemetery_01` as Well Watch's, and Well
  Watch's lower fog falloff (262) in all seven settings. Choice made for the user: no remake of the docks exists, so the
  same base as Well Watch.
- [x] The fog was too thick to see across the harbour, as Vermintide 1 does: both height fogs' densities are about a ninth
  of Well Watch's (0.024 and 0.1), which makes the fog at the water about 0.006 per metre, a little over a third of the
  far shore's light getting through at 200 m. A height fog's thickness is its density × (its top − the height) / its
  falloff. Set from the user's screenshot of Vermintide 1; to check in the editor.
  The user asked for a bit more fog (2026-12-13): both densities are half again as much, 0.036 and 0.15, in every
  setting that has the height fogs.
- [x] The fog closer, as Vermintide 1's (2026-12-13, from the user's screenshots of both). Vermintide 1's `default` fog
  is linear and full by 146.34 m (`fog_depth_range` 0 146.34, read from its bundle). The densities are now 0.083 and
  0.345, so the fog at the water (-4.76) is 3 / 146.34 = 0.0205 per metre, 95% thick at 146 m, the rule
  `convert_environment.py` uses for the inn. It still thins with height. Every setting has the same fog. Vermintide 1's
  other settings have their own ranges: `shipyard_burning_1` 97.56, `shipyard_burning_4` 15, `deathzone_warehouse` 111,
  `bombdust` 4 to 219.51, and two unnamed ones 60 and 35.
- [x] The ambient light was much dimmer than Vermintide 1's, with harder shadows and darker dark spots, and a different
  colour (2026-12-13, from the user's screenshots). Every setting had the cemetery remake's ambient tint (1.66 1.47 1.85,
  purple-blue), made for Vermintide 1's cemetery, whose ambient tint is 0.5. Vermintide 1's docks have 2.0 in `default`
  and 1.0 in every other setting but the death zone (read from its bundle), all neutral white. The remake's tint is
  about 3.32 times the cemetery's (its average, 1.66, / 0.5), so `default` is now 6.64 and the others 3.32, neutral.
  The death zone keeps 0. The local lights (the tunnel lantern lights the arch less than in Vermintide 1) are not checked: not an issue, the
  user said (2026-12-13), nor the other settings' fog colours.
- [x] The user asked for a bit less fog after the ambient change (2026-12-13): both densities are two thirds of what
  they were, 0.055 and 0.23, about 0.0137 per metre at the water.
- [x] The level was too bright overall with the ambient tint at 6.64 (2026-12-13). The ratio left out the ambient
  cubemaps (`global_diffuse_map`), which the tint multiplies. Their average brightness, RGBM decoded as
  `(6 * rgb * a)^2`: Vermintide 1's cemetery 0.00467, its docks (Waterfront's) 0.00323, the remake's baked one (16 bit
  floats) 0.00313. The ambient on screen is cubemap × tint × exposure; Waterfront's is to the remake's as Vermintide 1's
  docks' (0.00323 × 2.0 × 0.2015) is to its cemetery's (0.00467 × 0.5 × 0.352), so `default` is
  0.00313 × 1.66 × 0.045 × 1.584 / (0.00323 × 0.0258) = 4.44, and the other settings half that, 2.22.
- [x] Still a bit too bright (2026-12-13): every exposure but the death zone's is four fifths of what it was. `default`
  and `shipyard_burning_1` to `_3` 0.0206, `shipyard_burning_4` and `deathzone_warehouse` 0.0483, `bombdust` 0.0186.
  The user asked for a bit darker again: another four fifths, 0.0165, 0.0386 and 0.0149.
- [x] The blue tint was still there (2026-12-13): `default`'s fog colour is plain grey, 0.09. The other settings keep
  theirs. Grey was a bit too grey: it is now halfway back to the old blue, 0.078 0.094 0.098.
- [x] The level was much brighter than Vermintide 1's loading screen (2026-12-12). Every setting had the remake's
  exposure, 0.045, made for Vermintide 1's cemetery. Vermintide 1 aims each docks setting's exposure lower than the
  cemetery's (0.352), and its settings differ from each other. Each setting's exposure is now 0.045 × its Vermintide 1
  exposure / 0.352: `default` and `shipyard_burning_1` to `_3` 0.0258, `shipyard_burning_4` and `deathzone_warehouse`
  0.0604, `bombdust` 0.0232. `death_zone`, the fade to black, keeps 0.001. Vermintide 1's own exposures don't work in
  Vermintide 2 (found on the inn), so only the ratio is carried over. To check in the game against the loading screen.
- [x] The sky and the haze stayed pale (2026-12-12). Vermintide 1's `fog_color` is the colour the fog shows (a dark navy
  in the docks); Vermintide 2's is the fog's albedo, lit by the sun and ambient light. The converter made it as bright
  as the remake's, and Waterfront's moonlight is about twice the remake's (0.0687 against 0.0300), so its fog came out
  pale over the distance and the lower sky. Vermintide 1 fogs its sky about as much as the cemetery, so the sky fog is
  left as it is. As a start for the user to adjust in the editor, every setting's fog albedo but the death zone's is
  scaled by 0.0300 / 0.0687: `default` is 0.066 0.097 0.106. There is no Vermintide 1 value to carry over here.
- [x] Terrains: two, `5201a6e809d9e22e` (128 m, 256 samples, at 52.18 -17.03) and `59e02a0e17a42887` (64 m, at -18.78
  -13.38), ported as `waterfront/terrain/waterfront_terrain` and `waterfront_terrain_02`. Most of the level's scatter
  (brick, pebble and hay brushes) stands on them.
- [x] The level: 6433 of 6437 units, 63 of 67 particle effects, 88 volumes, 19 object sets. Left out: the particle effects
  `fx/slow_local_fog_small_02` (x3) and `e936f0f546e41d3b`, four kinds of scatter units of unknown names (82 instances),
  and 16 volumes whose names aren't known.
- [x] Units Vermintide 2 doesn't have, ported (`waterfront/units`): `town_walkway_ext_02` (solid), the harbour water
  (`45fa9a6bf22a9575`, ported as `harbour_water`: seven flat planes at -4.76, with Vermintide 1's material on
  Vermintide 2's `shaders/water/basic_water_no_op`), two
  backdrop buildings (`unit_4208bc71`), quay wall pieces (`unit_4f7b2374`, solid), six flat pieces in a row at -5.00 by
  -12 to -47 (`unit_bef48e88`), and a large building block at -41.21 12.49 (`unit_f645a76a`). Their names in Vermintide 1
  aren't known. The building block collides by its meshes' own triangles (`port_unit.py --mesh-solid`), as a convex
  hull would close it off.
- [x] The pillar weak points (`f9502290384edf96`, x4), which the mission "Break The Support Pillars" counts: Vermintide 1's
  weak point mesh (the Screaming Bell's) with 10 health, its health, death and hit reaction extensions (not
  GenericUnitDamageExtension, which Vermintide 2 doesn't have), and a flow of their own written by hand
  (`weak_point.flow`): `broken` when destroyed, the health bar on `enable`, off on `disable` and death. Left out:
  Vermintide 1's hit sound and its `hot_joined`, which told players joining later that a pillar was broken. Choice made
  for the user: Vermintide 1's material is made with a shader of its own, so they are rotten wooden beams.
- [x] Red units: the mossy scaffold logs (x9) get Vermintide 1's material, which Vermintide 2 has
  (`blend_top_generic_wood_beams_rotten_01_to_forest_moss_02`); the tunnel end (x1) gets Well Watch's hand-made tunnel
  material, as Vermintide 1 gives both the same one (`waterfront/materials/m_b2b75e0c`).
- [x] Flow: 688 nodes, 14 triggers, 6 stories. `port_flow.py` learnt Vermintide 1's sequence, link unit and move unit
  nodes, the barrel spawner group subroutine (as Vermintide 2's Limited Item Spawner Group nodes, group
  `docks_warehouse_explosives`, pool 5), and a compare node's other outs. The 16 sound emitters the flow turns on play
  their event from a Wwise Trigger Event when turned on, instead of from the start. Left out: two subroutines
  (`9494c38dad0de345`) that make particle effects blink while players stand in two triggers and set two networked
  booleans nothing reads; turning off the emitters; the empty object set `warehouse_tunnel_lights`; the Wwise state
  group `level_mix_docks`; `render_static_shadows`.
- [x] Sounds: the events of `level_waterfront_v1`, which Vermintide 2 doesn't ship, have stand-ins (choices made for the
  user): rumble and shake → `Play_enemy_rumble_2D_exterior_debris`, the tunnel warehouse →
  `Play_ambience_cemetery_skaven_tunnel_creaking`, the boat's bell → `Play_emitter_forest_ambush_boat_response_bell`
  (Engines of War's remake), the pillars' warp explosions → `Play_emitter_dwarf_pipe_explosion`, the house and warehouse
  collapses → `Play_emitter_scaffold_collapse`, the pillars' rumble → `Play_ambience_magnus_invasion_low_hit_rumble_single`
  and its loop → `Play_amb_dwarf_ext_ravine_rumble`, the night ambience → `ambience_morris_snare_outside_docks`, the
  warehouses' → `amb_ussingen_house` (until 2026-12-16 `ambience_riekland_river_house`, which has a river in it). The
  rest are Vermintide 2's own (fires, water, birds, dogs, the barrel explosion, the ship's sail).
- [x] Terror events: Vermintide 1's eleven `docks_*` events, six of them Onslaught's (more hordes, four rat ogres at the
  end). Their hordes are Vermintide 2's (the user asked, 2026-12-03): Onslaught's warehouse horde is
  `event_extra_spice_medium` and the short levels' extra horde `event_extra_spice_small`, sized for each difficulty.
- [x] Missions "Raid the Warehouses", "Raid The Next Warehouse", "Break The Support Pillars" (4), "Bomb The Skaven Tunnel"
  (5), "Leave The Warehouse", "Return To The Ship", and Vermintide 2's
  `forest_ambush_wait_for_boat`. Six locations with their names. Pickups: healing 11, 7, 6, 6; 4 ammo, 3 potions and 4
  grenades; surface `stone_wet`.
- [x] Content setup for test runs: `terror_events_waterfront.lua`, `LevelSettings.waterfront` with `no_terror_events =
  false` and the level settings merged, the Lua files in `mod_tools.package`, the banks in `waterfront.package`.
- [x] The mod builds with Waterfront. vmb's `resolve-sources` read no level over 8 MB (Waterfront's is 14.7 MB): fixed
  in vmb.
- [x] Node poses: the converter left out the poses Vermintide 1 gives units' nodes, so the four bot jump assists landed
  in the air and the ledge boxes sat in their default places. The converter keeps them now. The user set the jump
  assists' landing points in the editor (within 0.22 m of Vermintide 1's), and `set_node_poses.py` gave the 134 ledges
  theirs in place (2026-12-07).
- [x] Shadow meshes: `port_unit.py` drew the meshes Vermintide 1 gives only `default_shadow`, untextured, over the
  building block (`unit_f645a76a`), and gave them collision. It hides them and makes them cast the shadow now, as
  Vermintide 2's units do, and `fix_shadow_meshes.py` fixed the units ported before: this one, Black Powder's three and
  Wheat and Chaff's four (2026-12-07).
- [x] The ship by the docks (`unit_4208bc71`) still drew its two shadow meshes. Vermintide 1 gives them
  `shaders/shadow`, the shadow material Vermintide 2's own ferry uses, and the tools only knew `default_shadow`. They
  know both now, and `fix_shadow_meshes.py` fixed the ship and Man the Ramparts' four units (2026-12-10).
- [x] The level didn't compile: a flow node made Vermintide 1's effect `e936f0f546e41d3b` (left out, as Vermintide 2
  doesn't have it) 0.5 s into the warehouse cave-in, at -41.09 15.83 2.45, with the ravine rumble sound. The node is
  taken out, and `port_flow.py` leaves out such nodes now (2026-12-07). The cave-in has its sound but no effect.
- [x] The wooden scaffold frames (x4) are Vermintide 1's, ported as `waterfront/units/tunnels_wood_scaffold_frame_01`
  (`--mesh-solid`). Vermintide 2's unit of that name is another model, 2 m taller, whose collision is one convex hull
  around the whole frame, so the nav mesh lay on top of it. Vermintide 1's collides by its beams (2026-12-07).
- [x] The 22 networked booleans have Vermintide 1's "wait for manual create" (17 true, created by `level_loaded`; 5
  false), which the flow port had left out: Vermintide 1 keeps the input's name as a hash the strings didn't have.
  Without it, each one created its state on spawn, before the game has the object sets. The flow's object set calls
  then failed, and the sets that start on (`shipyard_exit`, `warehouse_exit`, `intro_ropeprotect`) started off
  (2026-12-07).
- [x] For the user in the editor: open `levels/mini_missions_v1_port/waterfront/world`, generate the nav mesh and ledges,
  and save (which writes the flow the game runs); then add `world_nav_tag_volumes`, `world_smartobjects` and
  `world_spawn_zones` to the mod's package. Look at: the ported units (above), the weak points on the pillars, the
  terrains' layers, the harbour water's height, and the fog.
- [x] For the user in the game: a test run of the whole mission.

Found in the user's test run (2026-12-07, the run from 01:48, before the networked booleans got "wait for manual
create"). Positions are the player's, from the screenshots:
- [x] The event texts are missing (not missing, the user said on 2026-12-13): the objectives show their keys, as `<DOCKS_DESTROY_PILLARS_MISSION_TEXT>`,
  `<DOCKS_NEXT_WAREHOUSE_MISSION_TEXT>` and `<DOCKS_BOMB_EVENT_MISSION_TEXT>`.
- [x] Six of the nine "Trigger Dialogue Event" nodes had no source unit, and the game said "Calling
  flow_callback_trigger_dialogue_event without passing unit" (four times in the run): `docks_intro`, `this_way`,
  `docks_first_warehouse_door`, `docks_first_warehouse_inside`, `docks_second_warehouse_door`,
  `docks_second_warehouse_inside`. In Vermintide 1 each one's source is the touching unit of a trigger (node type 35,
  at the start of the trigger's memory). `port_flow.py` reads it now, and `--fill-values` adds the connections a level
  is missing; the six are connected in place (2026-12-07). Waterfront's flow ids are those of the mod's old name, so
  it is filled with `--level-resource levels/mini-missions-v1-port/waterfront/world`.
- [x] For the user in the game: the six voice lines play. They don't (2026-12-13). Porting the sounds is a separate
  effort, once all levels are done, as the user decided.
- [x] The game crashed when the flow blended to the environment setting `shipyard_burning_1` ("Failed looking up
  shading environment setting"): the setting was named by its hash, as Vermintide 1's strings don't have the names its
  flow blends to. `convert_environment.py --vt1-level` now names settings from the level's flow, and the settings were
  renamed in place: Waterfront's `shipyard_burning_1` to `_4` and `deathzone_warehouse`, Black Powder's `underwater`
  (2026-12-07).
- [x] The door to the outside in the left event was open from the start. Fixed by the networked boolean fix (the user's
  next run).
- [x] "Break The Support Pillars": the weak points reach zero health but the pillars aren't destroyed or counted. Each
  weak point's `broken` sends its pillar one `break`. Vermintide 2's `prop_destructible_pillar_01` and `_02` count their
  `break` events: the first plays the crack and the second destroys the pillar and sends `destroyed`, which the
  level's flow counts. So the pillars only crack. Vermintide 1's weak point sends `broken` twice: once when a hit takes
  it to half its health or below, and again when it dies. `weak_point.flow` now does the same (the half-health check
  is built as Vermintide 2's destructible doors build theirs). To test in the game.
  A weak point killed in one hit still sent only one `broken` (2026-12-12): the game runs a hit reaction, which sends
  `lua_on_damage_taken`, only while the unit is alive (`GenericHitReactionExtension`), so the killing blow never
  reached the half-health check. Its death now also goes through the half-health check's Once node, so a weak point
  that never got to half health sends both `broken` events when it dies.
  Vermintide 1 gives the weak point 10 health on every difficulty, and so does the mod. At the user's request
  (2026-12-12) a hit takes at most 5 off (`damage_cap_per_hit` in `weak_point.unit`), so a support always takes at
  least two hits, and the half-health `broken` comes from a hit, as Vermintide 1 meant it to. Not Vermintide 1's.
- [x] Most ledge hanging spots were offset (one at 82.45 -11.98 3.13). The poses were in the right space. But
  Vermintide 1's ledge unit has its boxes about 1 m further forward than Vermintide 2's when the level doesn't pose
  them, and only 25 of the 141 ledges posed all three boxes. The others' unposed boxes sat in Vermintide 2's places.
  `convert_level.py` gives each unposed box Vermintide 1's place now (`VT1_DEFAULT_POSES`), and `set_node_poses.py`
  filled in the 116 ledges (2026-12-12). Black Powder's 119 and Man the Ramparts' 170 ledges had no poses at all, so
  they got Vermintide 1's poses and the same defaults. For the user in the editor: reload the three levels, generate
  the nav mesh and ledges, and save.
- [x] Looking from 92.28 31.85 1.88: the shipwreck z-fights with itself, and the environment is very wrong. Not an
  issue anymore (the user, 2026-12-13).
- [x] From the same spot, the harbour water's tiling was very wrong: small ripples repeating every half metre. Its
  material was ported with its textures only, so it had the values of Vermintide 2's parent material: ripples 40 by 30
  to a texture coordinate (18.4 m on this mesh), 5.46 m waves. `port_unit.py` now ports a material's variables. The
  harbour's are 4 by 2 for the first ripples, 1 by 0.5 for the second, 1 by 1 for the far ones, and 10 m waves 0.1
  high. Vermintide 1's `wave_params` is written as Vermintide 2's `wave_settings` (2026-12-08). Black Powder's river
  (`unit_492f025b`) has the same parent, but its Vermintide 1 values are the parent's own, so it needs no change.
- [x] The harbour water had thin bright seams (seen 2026-12-12). It is seven meshes, and where they meet, their corners
  missed each other by 0.1 to 0.8 mm: Vermintide 1 keeps each mesh's vertices relative to its own node, far from the
  origin. `weld_unit_meshes.py` moved the 94 corners onto each other. It also splits an edge where another mesh's corner
  sits partway along it, but the water had none once the corners met.
- [x] The seams were still there (2026-12-12), along the borders between the big open-water meshes, though in the
  `.bsi` the meshes meet without gaps, overlaps or holes. The compiled unit shows why: the compiler stores positions as
  half floats, relative to each mesh's node. The borders were 100 to 220 m from their meshes' nodes, where a half float
  has 6 to 12 cm steps, so each side was rounded differently and the borders came apart by a few centimetres.
  `merge_unit_meshes.py` merged the seven into one mesh, `g_harbour_water`, in the unit's own space, with one LOD
  group and one physics actor. The compiler merges vertices that are the same, so both sides of an old border are the
  same vertices: the compiled mesh (2721 vertices) has no two vertices within 30 cm of each other. For the user: bake Umbra again, and
  check the seams in the game. A gap of about 0.2 by 0.5 m is left at 90.2 10.0, between the shipyard's two water
  pieces, if it shows.
- [x] For the user in the game: the harbour water looks as Vermintide 1's.
- [x] The user's patrol route `roaming_1` is a boss route now, as the user asked (2026-12-12): its 16 waypoints are
  `boss_waypoint` units with `patrol_id = "boss_1"` and `map_section = 1`, as stock levels have them.
- [x] Boss events are hand placed (`boss_spawning_method = "hand_placed"` in `level.lua`), as the user asked: only
  hand-placed events give a patrol its route, and automatic placement crashed when it picked a patrol ("Missing spline:
  nil"). Hand placed takes its map sections from the level's boss gizmos, and Waterfront had none, so
  `boss_spawner_gizmo_1` is at the route's start (87 18 7.29, 104.8 m along the main path). Patrols walk `boss_1`. The
  user asked for patrols only, so `boss_events.max_events_of_this_kind.event_boss` is 0: a boss pick places nothing.
  The default director picks a boss, a patrol or nothing for each map section, so a run gets a patrol about a third of
  the time. The user added two more gizmos, at 28 14 0.54 and -13 22 3.1. All three are in map section 1, and a
  section gets one event, so they don't add patrols. For the user in the editor: generate the paths, which sets the two
  new gizmos' `travel_dist`.
- [x] Since the forced patrol below, the level has no boss events at all, as the user asked (2026-12-12):
  `boss_spawning_method = "bypassed"`, the game's setting for that, replaces the hand-placed setting. The boss gizmos do
  nothing now, and the user can delete them. Loot rats (rare events) are still placed.
- [x] A patrol always comes once the first area is done, as the user asked (2026-12-12): the terror event
  `waterfront_boss_route_patrol` (not Vermintide 1's) sends a patrol along `boss_1`, with the formations of the game's
  own patrol event. A Once node in the flow starts it from both sequences that start `docks_shipyard_stop_event` and
  `docks_warehouse_stop_event`, so it comes with whichever is first. For the user in the editor: reload the level and
  save it, which writes the flow the game runs.
- [x] A support broken before the shipyard started wasn't counted by its mission. The user added a second drop-in
  trigger, `trigger_vt1_014`, over the spot players can jump to, and the 1 s delay before the support mission starts is
  taken out, as the user asked (2026-12-12): the relay after the drop-in starts the mission straight away.
- [x] The user wired `trigger_vt1_014` into the flow and saved (2026-12-12). Its Touched goes into the same Once node.
  The drop-in's dialogue line still takes its speaker from `trigger_vt1_1`, so it doesn't play when the new trigger
  fires first. Not an issue, the user said (2026-12-13).
- [x] Movement abilities: the user found that players using them to get where they aren't supposed to be no longer
  break any of the events (2026-12-13).
- [x] A second patrol route, as the user asked (2026-12-12): the user's route `roaming_1` (15 waypoints, from -11 22
  to 85.5 17.7) is an event route like the first, `event_waypoint` units with `patrol_id = "event_2"`. The terror event
  `waterfront_boss_route_patrol` sends a patrol along each route. The flow starts it at level start (the relay after
  `level_start_local_player_spawned`), when the first area is done (the Once node), and when the second is (a counter
  both areas' end sequences add to, at 2). The routes aren't one-way, so a patrol walks back and forth until killed,
  and the game doesn't despawn terror event patrols for being far from players: surviving patrols add up, to three on
  each route by the end. For the user in the editor: reload the level, generate the paths (which writes `event_2`),
  and save.
- [x] Two more patrol routes, for the patrols after the second area, as the user asked (2026-12-12): the user's
  `roaming_1` (5 waypoints, 10.8 -49.9 to 20.6 8.1) and `roaming_2` (7 waypoints, 16.8 8.5 to 2.2 -51.1) are event
  routes `event_3` and `event_4`. The terror event `waterfront_second_area_patrol` sends a patrol along each, and the
  counter at 2 starts it instead of `waterfront_boss_route_patrol`. For the user in the editor: reload the level,
  generate the paths (which writes `event_3` and `event_4`), and save.
- [x] Heroes left in a caved-in area die, as the user asked (2026-12-12). 4 s after each cave-in the flow registers
  `generic_insta_kill` volumes over it (`docks_shipyard_insta_kill`, `docks_warehouse_insta_kill`, `_2`, `_3`), but
  the game's kill volumes never kill bots (a bot only asks to die when it is a local player, and `die` with
  `volume_insta_kill` moves a bot to the other players), and a downed player already inside isn't seen walking in.
  When one of these volumes is registered in Waterfront, the host now kills every hero inside it with `die("forced")`
  (`mini_missions_v1_port.lua`). Custom code. To check in the game.
- [x] Beastmen may appear, as the user asked (2026-12-12): `allowed_locked_director_functions.beastmen` in
  `level.lua`. Waterfront uses random conflict directors, and the game's set has beastmen ones (`beastmen`,
  `skaven_beastmen`, `chaos_beastmen`), which the `beastmen` lock otherwise keeps out unless the host owns Winds of
  Magic and has finished its first level.
- [x] The patrols are northlanders or beastmen, of those the level loaded for its own enemies, as the user asked
  (2026-12-12): the patrol terror event is a `run_func` step that, for each route, keeps `chaos_warrior_default` and
  `beastmen_standard` if every breed of theirs is loaded (`is_breed_processed`), picks one at random and spawns it with
  the game's own `spawn_patrol`. Nothing is loaded for the patrols. With neither loaded (the random directors can be
  skaven only), the patrols are storm vermin, as the user chose. Custom code: the game's `spawn_patrol` step only takes
  a fixed list of formations. To check in the game.
  The storm vermin formations were wrongly taken out of the choice: the user meant to allow beastmen as well as the
  game's own patrols (2026-12-12). The patrols now pick from `storm_vermin_shields_infront`, `storm_vermin_two_column`,
  `chaos_warrior_default` and `beastmen_standard`, of those loaded. A run with only the default director had six chaos
  patrols, as beastmen weren't loaded and the storm vermin weren't a choice.
- [x] The patrols and the end monsters go by the factions of the conflict directors the game picked, as the user asked
  (2026-12-12): the starting director's (`initial_conflict_settings`, the default one) and those of
  `random_director_list()`. Going by what is loaded didn't work: the game always loads every monster (the `bosses`
  category isn't loaded on demand, and the Steak DLC adds the minotaur to it) and the beastmen standard bearer, so a run
  with only the default director (skaven and chaos) sent minotaurs, which the game's own boss events only send with a
  beastmen director. Skaven: storm vermin patrols, rat ogre and stormfiend. Chaos: `chaos_warrior_default`, troll and
  chaos spawn. Beastmen: `beastmen_standard` and minotaur. Patrols still need their breeds loaded.
- [x] The ferry's end event sends a random monster of the loaded factions in place of each of Onslaught's four rat
  ogres, as the user asked (2026-12-12): each spawn is a `run_func` step that picks among the rat ogre, stormfiend,
  troll, chaos spawn and minotaur those that are loaded, and spawns it with the game's own `spawn`. With none loaded,
  it's a rat ogre, loaded then. The waits count any of these monsters. The steps work out the list each time: a list
  kept in the file would carry one run's monsters into the next run's loading, as the game loads the breeds a level's
  terror events name. To check in the game.
- [x] The patrol crashed the game when it spawned (2026-12-12): "attempt to call method 'unbox'" in
  `PatrolAnalysis.run`. The game makes event and roaming routes ready when the level starts, but not boss routes. For
  a boss route, `spawn_spline_group` builds the route from the raw waypoints, which it then reads as boxed. The route is
  an event route now, as the game's own terror events use (`terror_events_dlc_termite_3.lua`): its 16 waypoints are
  `event_waypoint` units with `patrol_id = "event_1"`, and the terror event names `event_1` with `spline_type = "event"`.
  For the user in the editor: generate the paths again, which writes the route into `event_waypoints`.
- [x] Two meshes overlap in the same place, at -49.87 21.68 14.68 (scaffold planks). Not an issue anymore (the user,
  2026-12-13).
- [x] A stones mesh is misplaced on the quay wall: a slab sticks out over the water, seen from 90.33 -14.51 2.48.
- [x] Players can get stuck where planks are missing, at -38.17 26.53 15.14.
- [x] Culling in the parts of the level that are later blocked off (not an issue anymore, the user, 2026-12-13): the interior or the exterior is culled depending on
  where the player is, and from some spots inside, the rest of the interior is culled.
  Checked in `world.umbrascene`, the scene the editor exported for the bake of 2026-12-07 (12,899 objects, 2,063 of
  them occluders): the units of the sets the flow turns on during the events are in it as occluders, as if they were
  there from the start. The editor's bake (`core/plugins/umbra_culling.lua`) gets the visible object sets and doesn't
  use them: it exports every unit of the world.
  - `shipyard_blockade`: five `generic_rubble_pile_large_01` (their `occ_mesh`, boxes of about 3 by 3 by 2 m) and two
    `merchant_house_medium_roof_segment_8x4_02` (8 by 6 by 3.5 m), around 71 -18 12 and 88 14 9.
  - `warehouse_blockade`: nine `generic_rubble_pile_large_01`, scaled up to boxes of about 5 by 5 by 5 m, around
    -33 7 12 and -25 18 9.
  - `warehouse_cave_in`: `tunnels_segment_end_01` (11 by 14 by 10 m) at -40 17 -2.
  The other units of those sets, and of the exit, ramp and no-entry sets, are not occluders.
  Vermintide 1's rubble pile and roof segment have no `occ_mesh`: four meshes each (three LODs and the shadow mesh).
  Vermintide 2 added the box to both. The tunnel end is one visible mesh in both games. Whether Vermintide 1's visible
  meshes occluded isn't known: its compiled units' renderable flags show no bit for it.
  The user asked to match Vermintide 1 only (2026-12-08): the 14 rubble piles and 2 roof segments of the two blockade
  sets don't occlude. The tunnel end is left as it is. They were the mod's copies of the two units first. Since
  2026-12-10 they are Vermintide 2's units with the script data `umbra_no_occ`, which the engine reads and stock levels
  set on single units, and the copies are deleted.
- [x] For the user in the editor: reload the level, bake Umbra again and save.
- [x] For the user in the game: nothing is culled around the two blockades before they fall.

Found in the user's test run (2026-12-07, the run from 23:46):
- [x] The ferry came with no boss, and boarding it didn't end the level. The ferry's trip is the story `ferry`, and
  its timed events drive the ending. `halfway` (60 s) starts `docks_end_ogre_event`. `beforearriving` (113.6 s)
  starts the boarding mission and turns on the ferry's ledges and collision. `arrived` (120 s) sends the boat
  `enable_level_end`. `port_flow.py` wrote no story events, so none of this happened. It converts them now, and
  `--story-events` added them in place, with their connections and the stories' Played and Stopped connections
  (2026-12-08). Two names aren't in Vermintide 1's strings and were found by guessing: `beforearriving` and
  `bell_sound`.
- [x] For the user in the editor: reload the level and save it, which writes the flow the game runs. Saved by the
  user (2026-12-09). The ferry's story node in the game flow has all six events and its Played and Stopped connections.
- [x] The next run crashed as the level started (2026-12-10): "bad argument #1 to 'length'" in
  `NetworkedFlowStateManager.flow_cb_has_played_networked_story`. Each Networked Story node is now told its story has
  played, and it reads the story's id from its StoryId input. That input had no connection: the port didn't know a
  story node's story id output (word 8 of a Vermintide 1 story node) or Vermintide 1's instance id type (10). It knows
  both now, and `--story-events` linked the five story nodes' StoryId to their Networked Story nodes, as stock levels do.
- [x] For the user in the editor: reload the level and save it, which writes the flow the game runs.
- [x] In the user's run of 2026-12-12 the story events fired, but boarding the ferry didn't end the level. Vermintide
  1's ferry unit turned on an end level area in its own flow when it got `enable_level_end`. Vermintide 2's copy of the
  unit has the event with nothing connected to it. The level flow now has an "End of Level Area" node: the ferry story's
  `arrived` enables it and the relay that sends `disable_level_end` disables it, on the ferry's unit. Its values are
  Vermintide 1's ferry's: the node `c_ferry_lady_boat`, `left_back_down_extents` 4 9.5 -0.5 and
  `right_forward_up_extents` 5 -5 3, a box 9 by 4.5 by 2.5 m. The node's Debug event draws the box.
- [x] For the user in the editor: reload the level and save it, which writes the flow the game runs.
- [x] For the user in the game: the boss comes halfway through the ferry's trip, and boarding the ferry ends the level.
- [x] No beastmen, and the ferry's monsters don't go by faction, as the user asked (2026-12-14).
  - `level.lua` no longer has `allowed_locked_director_functions.beastmen`. Beastmen directors can still be picked
    when the host has unlocked them, as in the game's own levels.
  - The patrols pick from the storm vermin and Chaos warrior formations whose breeds are loaded. The beastmen
    formation is out. Their faction check is out too. The level always starts with the default director, which is
    skaven and chaos, so with beastmen gone the check always passed.
  - Each of the ferry's four monsters is a plain `spawn` step that picks one of the rat ogre, stormfiend, troll and
    chaos spawn at random. The minotaur is out. The game always loads these four, so the list can be in the file.
- [x] The patrols don't go by what is loaded either, as the user asked (2026-12-14). Each is a plain `spawn_patrol`
  step on its event route, with the two storm vermin formations and the Chaos warrior one, as the game's own terror
  events have them (`terror_events_dlc_termite_3.lua`). The patrols' own code is gone from the file. Any run can get
  any of the three formations, and the game loads their breeds for every run, as it does for all breeds a level's
  terror events list.
- [x] For the user in the game: the ferry's monsters and the patrols after these changes.
- [x] The ferry is twice as slow, and the end hordes don't stop, as the user asked (2026-12-16).
  - The ferry story node's Speed is 0.5. Its events come at twice their times: the monsters at 120 s, boarding at
    227 s, the level end at 240 s.
  - `docks_end_event` counts how often it has ended, and Vermintide 1 starts it again when the count isn't 3. At 3 the
    hordes stopped until the monsters were done. The compare node's Equal now starts it too, so from the ending
    trigger on, each horde that ends starts the next one, through the whole ferry trip.
- [x] For the user in the editor: reload the level and save it, which writes the flow the game runs.
- [x] For the user in the game: the slower ferry, and hordes the whole way.
- [x] The ferry is less slow, and the monsters come sooner, as the user asked (2026-12-17). The ferry story node's
  Speed is 0.75. Its `halfway` event, which starts the monsters, is at 30 s of the story instead of 60 s, a quarter of
  the way. At this speed the monsters come at 40 s, boarding at 151.5 s and the level end at 160 s. Both the editor's
  data and the game's are changed in `world.level`.
- [x] For the user in the editor: reload the level before saving it again, or the save writes back the old values.
- [x] For the user in the game: the ferry at 0.75, and the monsters a quarter of the way.
- [x] The waves reworked with Well Watch's recipe, as the user asked (2026-12-17). All in `terror_events.lua`.
  - The shipyard's and the warehouse's waves are three waves each time the flow starts them. Each wave is an
    `event_large` with an elite squad: plague monks, shielded stormvermin and Chaos warriors in turn. Each has a medium
    spice wave after it. The third also has a Chaos wave.
  - The Chaos waves have berzerkers instead of fanatics: `event_small_chaos` (marauders, some with shields) and
    `chaos_berzerkers_small`, as Vermintide 2's Whaling and Bogenhafen events do.
  - The shipyard's spice loop sends a stormvermin spice wave, then a Chaos raider one
    (`event_chaos_extra_spice_medium`).
  - The warehouse's escape horde has a spice wave and a Chaos wave after it.
  - The waits count only the event's enemies. As in Well Watch, a wait ends when fewer than 14 clan rats, 10 slaves,
    4 stormvermin patrol leaders, 3 marauders, 2 berzerkers and 2 raiders are left, or after 20 s (15 s for the
    escape).
  - The shipyard's spice waves came from the warehouse's spawners (`docks_warehouse_event`, Onslaught's). They come
    from the shipyard's now.
  - The shipyard has one spawner, an invisible one whose only animation is `spawn_idle`, which marauders have too, so
    everything comes from it. The warehouse's
    spawners are ledge climbs, a wall climb and pipe runs, which marauders and Chaos warriors can't do or got stuck in
    (Well Watch). Its elite squads and Chaos waves name no spawners. The game then sends clan rats and slaves from any
    spawner and the rest from hidden spawners 10 to 35 m from the players (`spawner_system.lua`). To check in the game:
    that they reach the players.
- [x] Specials during the events, as the user asked (2026-12-17). `control_pacing` off sets the specials population
  to 0, and the specials director spawns nothing at 0. The events use `control_hordes` instead, which only turns off
  the pacing's hordes. The pacing turns its hordes back on when it changes state, and its hordes come 50 s or more
  after they are turned on, so each wave turns them off again. The shipyard's and the warehouse's stop events turn them
  back on. The pacing's own states still decide when specials come.
- [x] The ferry's waves, three each time: `event_medium` with `event_extra_spice_small`, then `event_medium_shield`
  with `storm_vermin_shields_small`, then `event_small` with a Chaos wave. They name no spawners, as before.
- [x] The ferry's monsters come two at a time, still four (the user asked, 2026-12-17). The second two come when the
  first two are dead, or after 45 s (choice made for the user). The event no longer sends `docks_end_event_done` at its
  end: since the hordes don't stop (2026-12-16), that started a second horde loop next to the first.
- [x] For the user in the game: the new waves in the shipyard, the warehouse and on the ferry, and specials during them.
- [x] Specials before each two of the ferry's monsters, as Well Watch's `generic_specials_fun_a` and `_b` (the user
  asked, 2026-12-17): two globadiers or two ratling gunners, at random, then the monsters 5 s later. A `spawn_special`
  step, which spawns them where the specials director would. Well Watch's are 2-3 globadiers or 1-2 ratling gunners,
  but `spawn_special` picks the breed and the amount apart, and choosing between two events (`inject_event`) goes by
  the event's seed, which the level's flow leaves at 0, so it would pick the same one every time. Pairs are what
  Vermintide 2's Reikwald River and Whaling send.
- [x] For the user in the game: the specials before the ferry's monsters.
- [x] The specials come in the time before the monsters instead, as Well Watch's two bursts, both of them (the user
  asked, 2026-12-17): 2-3 globadiers 4 s into the ferry's trip, 1-2 ratling gunners at 20 s, and the monsters at 40 s,
  two at a time, with no specials before the second two. The ferry story's `halfway` event, which starts the monster
  event, is at 3 s of the story (4 s at 0.75 speed) instead of 30 s, and the event's delays bring the monsters at 40 s
  as before. Both the editor's data and the game's are changed in `world.level`.
- [x] For the user in the editor: reload Waterfront before saving it again.
- [x] The monsters come halfway again, at 80 s of the 160 s trip (the user asked, 2026-12-17). The monster event still
  starts at 4 s with the globadiers. The ratling gunners come at 40 s, and the monsters at 80 s. Only the event's
  delays changed, in `terror_events.lua`.
- [x] Bots had trouble following the user from the yard after the shipyard back down to the common area (2026-12-17).
  The drop is most likely the fenced 2 m edge at about (52.0, -21.1, 1.0) to (50.0, -21.1, -1.0): the main path's
  break marker at (53.7, -18.5, 0.6) is right above it, and the enemies' nav data has it as a ledge with a fence. Bots
  don't use the enemies' ledges. They only cross a drop through a bot transition, which the game makes when a player
  falls or jumps from within 2 m of the nav mesh, lands on it and drops no more than about 10.6 m, or from a
  hand-placed `bot_jump_assist` (`jump = true`, so bots jump at its start). The nav layers the flow turns on and off
  don't cover the yard or this drop. For the user in the editor: a `bot_jump_assist` with its start on the walkway in
  front of the fence, its `destination` on the common area, and its waypoint within 0.5 m of the start.
- [x] A Chaos warrior for each support broken in the shipyard and each barrel placed in the warehouse, as the user asked
  (2026-12-17). The terror event `waterfront_objective_chaos_warrior` (not Vermintide 1's) is a `spawn_special` step,
  which spawns it where the specials director would. Two Force Terror Event nodes start it, from the `Changed` of the
  supports' counter and of the barrels' counter (the ones the missions count). Added to both the editor's flow and the
  game's in `world.level`. The hot join counters don't start it, so a player joining doesn't bring more.
- [x] For the user in the editor: reload Waterfront before saving it again.
- [x] For the user in the game: a Chaos warrior after each support and each barrel.
- [x] The user saw these Chaos warriors stand without going for the players, some of them on roofs (2026-12-18).
  `spawn_special` puts its enemy on any hidden navmesh point 10 to 30 m away, roofs included
  (`SpecialsPacing.get_special_spawn_pos`), and spawns it as a lone enemy. A Chaos warrior that isn't in a horde only
  takes a target within 12 m (`detection_radius`, with `ignore_targets_outside_detection_radius`) or one that hits it
  (`pick_rat_ogre_target_with_weights`). Specials go for the players from anywhere, as their own perception sees all of
  them. The event is now an `event_horde` of the level's horde `waterfront_chaos_warrior` (one Chaos warrior on every
  difficulty, in the level's `conflict_settings.lua`), with no spawners named and no horde music. The game then sends
  it from a hidden spawner 10 to 35 m from the players as a horde enemy, which targets any player, as the warehouse's
  elite squads come. The waterfront suite checked that a Chaos warrior from each hidden spawner lives.
- [x] For the user in the game: the Chaos warrior after each support and each barrel comes for the players.
- [x] A test suite for the spawners, `waterfront` (`tests/waterfront.lua`, run with `/test waterfront`), as the user asked
  (2026-12-17): the hidden spawners have the navmesh where they put enemies, a clan rat from every spawner and a Chaos
  warrior from every hidden spawner and the shipyard's live for 15 s. Its enemies are kept from the game's despawn of
  enemies far from every player. The game's own kills (off the navmesh, kill volumes) are the enemy hurting itself, which
  `last_damage_data` leaves out, so the test reads `recent_damages`.
- [x] The run of 2026-12-17: all 31 hidden spawners are on the navmesh, and all 32 Chaos warriors lived. 7 of 91 clan
  rats died:
  - Three animated spawners with no id put their rat off the navmesh, and the game kills it (`forced`): at (-0.26,
    -39.95, -1.43) and (-1.46, -11.22, -1.43) it dropped about 3 m and landed with no navmesh, and at (47.30, -15.79,
    -1.25) it had no navmesh within 20 m below. These are spawners the pacing hordes use. For the user in the editor:
    move them onto the navmesh, or delete them.
  - Four walked into the harbour and died on its floor, at z -7 to -8: the navmesh goes down onto the harbour floor,
    inside the kill volume `volume_world_insta_kill_01` (z -8.5 to -5.6). Enemies that take a path along it die. They
    came from (62.87, 4.67, 21.50), (-24.76, 32.74, 1.84), (43.75, -13.30, 8.81) and (43.89, -8.99, 8.81), going for
    the player at the level start. For the user in the editor: keep the navmesh off the harbour floor and generate it
    again. The editor's generation (`sdk/core/gwnav/lua/gwnavgen.lua`) passes each volume of type
    `volume_types/gwnavexclusivetagvolume` to Gameware as an exclusive tag volume, which is meant to leave no navmesh
    inside it; no level of the five uses one yet. The harbour floor is the terrain (`waterfront_terrain`), so it can't be
    left out unit by unit. A volume over the harbour from about z -12 to -5 keeps clear of the lowest ground players use
    (pickup spawners down to -4.5, a hogtie respawn at -3.8) and covers everything inside the kill volume (-8.5 to -5.6).
    To check after generating: the navmesh view shows none on the floor, and `/test waterfront` has no rats dying there.
  - [x] The volume, as the user asked (2026-12-17): `volume_nav_harbour_floor_exclusive`, of type
    `volume_types/gwnavexclusivetagvolume`, over the whole of `waterfront_terrain_vt1_3508` (129 m square, at the
    terrain's node and turned as it is) from z -8.25 to -5. The terrain's lowest point is -7.75, its node's height: its
    heightmap's lowest samples are 0, 40096 of its 65536 cells are below -5, and they are where the test's rats died.
    Added to both the editor's volumes and the game's in `world.level`.
  - [x] For the user in the editor: reload Waterfront, generate the navmesh and save, then check the navmesh view.
  - The same floor killed one of the ferry's monsters in the user's run of 2026-12-17: the `spawn` step has no position,
    so the game puts the monster on the navmesh 8 to 30 m from the first player, which over the water can be the floor.

- [x] Bigger waves between the areas, as the user asked (2026-12-17): `docks_extra_spice_event` sends
  `event_extra_spice_medium` instead of `_small`. On Legend that is 10-12 clan rats and 2 stormvermin patrol leaders, or
  7-8 and 4-5, instead of 9-11 clan rats, or 6-7 and 2. Medium rather than large is a choice made for the user.
- [x] Large instead, as the user asked (2026-12-17): `event_extra_spice_large`, on Legend 22-24 clan rats and 3
  stormvermin patrol leaders, or 8-9 and 6-7. The wait after each still holds until fewer than 20 clan rats and 4 patrol
  leaders are alive in the level, or 20 s.
- [x] For the user in the game: the waves between the areas.
- [x] A bigger third ferry wave, medium instead of small, as the user asked (2026-12-17). On Legend: `event_medium`
  (38-40 slaves) instead of `event_small`, `event_chaos_extra_spice_medium` (10-12 marauders and 2 raiders, or 7-8 and
  4-5) instead of `event_small_chaos`, as `event_medium_chaos` would bring fanatics, and `chaos_berzerkers_medium`
  (5-6) instead of `_small` (4-5). Its wait also holds while 2 or more raiders are left. The first two waves are as they
  were.
- [x] Undone, as the user asked (2026-12-18): the third ferry wave is `event_small`, `event_small_chaos` and
  `chaos_berzerkers_small` again.
- [x] Three monsters on the ferry, one at a time as before, as the user asked (2026-12-18): each of the rat ogre,
  stormfiend, troll and chaos spawn at random, the first at 120 s, each next one 5 s after the last and once fewer than
  two are alive, or after 25 s, Onslaught's waits.
- [x] For the user in the game: the ferry waves.
- [x] The ferry at 0.5 speed again, as the user asked (2026-12-17), after a run at 0.75 felt too fast (it arrived 157.8 s
  after `halfway`, as 0.75 gives). The trip is 240 s: the monster event starts at 6 s with the globadiers, the ratling
  gunners come at 60 s and the monsters at 120 s, halfway (`ratling_gunners_delay` 54, `monsters_delay` 60). Boarding
  opens at 227 s. The speed is changed in both the editor's data and the game's in `world.level`.
- [x] The waves between the areas went on through the whole ferry trip in that run (every 10 to 30 s, large ones since
  the change above), on top of the ferry's: the dock where the players wait is inside `volume_trigger_extra_spice_event_02`,
  which stops them only when every player is out of it.
- [x] Medium Chaos parts in the shipyard's and the warehouse's third wave, as the user asked (2026-12-17), nearer
  Well Watch's medium Chaos waves: `event_chaos_extra_spice_medium` instead of `event_small_chaos`, and
  `chaos_berzerkers_medium` instead of `_small`, as on the ferry. Every Chaos wait also holds while 2 or more raiders are
  left. The warehouse's escape keeps the small ones.
- [x] For the user in the game: the Chaos waves in the shipyard and the warehouse.
- [x] The ferry's hordes didn't start until a player dropped back into the common area, so the players could wait for
  the ferry in the second area's exit and skip them (the user, 2026-12-18). As in Vermintide 1, the ferry starts 10 s
  after the second of the shipyard and the warehouse collapses (`docks_shipyard_collapse`, `docks_warehouse_collapse`).
  But the hordes waited for both areas' exit triggers: entering an area arms one, at (47.0, -20.9) for the shipyard and
  (2.8, -31.6) for the warehouse, and the hordes came once a player had walked through both. Now the hordes start with
  the ferry, from the same delay node that starts the ferry's story. The exit triggers still start the waves between the
  areas and the volume that stops them. Changed in both the editor's flow and the game's in `world.level`.
- [x] 20 s to regroup before the ferry's first horde, as the user asked (2026-12-18). `docks_end_event` now waits
  `regroup_delay` (10 s, as the ferry starts 10 s after the collapse) and starts `docks_end_waves`, the waves it had.
  The waves start themselves again when they end, so only the first start waits. They no longer send
  `docks_end_event_done`, so the flow's counter that restarted them only counts the first start now.
  - [x] That crashed the level's loading with a stack overflow (the user's run of 2026-12-18): the waves started
    themselves with a `start_event` step. When a level loads, the game looks through each of its terror events for the
    breeds to load, following `start_event` steps (`ConflictUtils.add_breeds_from_event`). It only skips a step that
    starts the event it began from, here `docks_end_event`, so `docks_end_waves` starting itself had no end. The waves
    now start again from a `run_func` step that calls `ConflictDirector.start_terror_event`, as the flow's Force Terror
    Event node does. The search doesn't follow it, and looks through `docks_end_waves` on its own anyway.
  - [x] The wait is in the flow instead, with no code of the mod's own (the user asked, 2026-12-18). The first start
    and every restart go through the same Force Terror Event node, so the event itself couldn't wait only the first
    time. The delay node that starts the ferry (7 s, `4d1c7486`) now goes to the hordes' counter through a new 10 s
    Delay node (`166038fc`), so only the first start waits. `docks_end_event` is the waves again, as before, and ends
    with `docks_end_event_done`, which the flow turns into the next start. `docks_end_waves`, `regroup_delay` and the
    `run_func` step are gone. Changed in both the editor's flow and the game's in `world.level`.
- [x] For the user in the editor: reload Waterfront before saving it again.
- [x] For the user in the game: the ferry's hordes start 20 s after the second area collapses, wherever the players
  wait, and keep coming with no gap.
- [x] The bots' carry mode, which the warehouse turns on, is turned off by `docks_warehouse_stop_end_event` too
  (2026-12-19). Only the end of `docks_warehouse_end_event` turned it off, so when the warehouse collapsed before that,
  the bots kept it through the ferry: following the player furthest from the others and keeping their healing items.
  Vermintide 1 has the same gap.

## Wheat and Chaff

Vermintide 1's `levels/farm/world`, converted without the user (2026-12-01). Not yet opened in the editor.

- [x] Set up with `vmb add-level`; in `LEVELS`, the mod's package and the Content's packages.
- [x] Environment: `environment/farm_01`, with the remake `environment/holly_cemetery_01` and Well Watch's lower fog
  falloff, as Waterfront (choice made for the user). The fog as Waterfront's thinned one, with its top as far above the
  level's ground: 119.5 m instead of 44.4 (the farm is at 73 to 87 m, above the remake's fog entirely).
- [x] Terrain: `6cc7d7a44328c9cb`, 600 m with 1024 samples, ported as `wheat_and_chaff/terrain/wheat_and_chaff_terrain`
  (one of its textures has no slot in Vermintide 2's terrain material and is left out). `port_terrain.py` now finds a
  texture in other bundles when the level's doesn't have it.
- [x] The level: 3792 of 3820 units, all 15 particle effects, 65 volumes.
- [x] Units Vermintide 2 doesn't have, ported (`wheat_and_chaff/units`, named by their hashes): fence and wall pieces
  (`unit_8a52940e` x25, `unit_cb905301` x28, `unit_a9c34168` x11, `unit_99b819ab` x15, `unit_764579f7`), all solid;
  flat pieces (`unit_11234263` x17, `unit_78c4ebf2`, `unit_58cb00dc` x3); a tunnel piece (`unit_91477c1c`); backdrop
  trees and forest clumps (`unit_728206bf` x13, `unit_9c0e726d` x34, `unit_a20fec58` x3, `unit_2e02b8e0` x4,
  `unit_d053c891`). `port_unit.py` learnt a substitute parent whose slots have other names, for their foliage.
- [x] The escape coach (`prop_armoured_coach_01`) is the mod's copy, `units/prop_armoured_coach_01_enterable` (shared with
  Well Watch, see "The escape coach" below): Vermintide 2's coach (its mesh, flow, door and sockets) whose body collides
  as its visible coach (its simplest LOD) instead of its own collision. That one leaves about 1.9 m inside, with a raised
  floor and a lowered roof, and players couldn't get in. Placed by `convert_level.py --replace`, new for this. To check
  in the game: that players fit inside and the level ends there.
- [x] Units placed as Vermintide 2's nearest (choices made for the user): `forest_tree_fir_02` and `_03` as
  `forest_tree_fir_01`, `veg_tree_ash_03` as `veg_tree_ash_01`, `forest_rock_wall_corner_02` as its moss version,
  `tunnels_segment_wall_convex_02` as `_01`. The tunnel curve, red in Vermintide 2, has Vermintide 2's tunnel mud blend.
- [ ] Left out: units whose materials are Vermintide 1's own compiled shaders, with no names to find them by (small
  props of 1 to 4 m: `111a5adf` x8, `cfe1dfc1` x9, `abab54d5` x2, `fcc468ba`, `71af51a0` x3), three units
  `port_unit.py` can't read (`625fde822ac67b98` 70 m below the play area, `96a060a8bab7dc11` far out,
  `f3dc9d6154f89200` x3), and the scatter of ten unknown kinds (about 620 instances) and `forest_veg_fern_03`.
- [x] Flow: 312 nodes, 16 triggers, 1 story. Vermintide 1's node table names 94 of its nodes twice; `port_flow.py` now
  takes the second number as the first node, where before it left them out with their connections. It learnt the random
  number node (a delay's random time). Left out: the Wwise state groups `level_mix_farm` and `windy`,
  `render_static_shadows`.
- [x] Sounds: the events of `level_wheat_chaff_v1` have stand-ins (choices made for the user): the forest ambience →
  `ambience_morris_snare_outside_farm`, frogs and insects → `Play_emitter_farm_frog`, the lake →
  `Play_ambience_river_lake_calm_water`, the wind → `Play_crossfade_magnus_calm_day_and_wind` and
  `Play_amb_helmgart_wind` (both played unpositioned, so 2D), the houses → `amb_farmlands_room` (Against the Grain's
  farmhouse; until 2026-12-16 `ambience_riekland_river_house`, which has a river in it), the mine →
  `ambience_forrest_cave`.
- [x] Terror events: Vermintide 1's farm events and its three random chunks, the six "larger" events and the ogre event
  Onslaught's. Their hordes are Vermintide 2's (the user asked, 2026-12-03): Onslaught's farm hordes are
  `event_extra_spice_medium` and `event_extra_spice_large`, and Vermintide 1's short-level stormvermin horde is
  `storm_vermin_small` (3 to 4 on Champion, as Vermintide 1 had). Onslaught's hordes named `large` are Vermintide 2's
  `event_large`. As in
  Vermintide 1: the third "larger" events use spawner id `farm_vermin_larger_third`, which no spawner has (the level's
  are `farm_larger_third`), so they spawn nothing; and the flow starts `farm_event_brutal` and `farm_event_shit`, which
  don't exist, from nodes nothing reaches.
- [x] Missions: "Grain Sacks Collected" (6), the hidden `farm_dont_drop_sacks`, and Vermintide 2's `escape_wagon`. Three
  locations with their names. Pickups: healing 12, 9, 7, 7; 5 ammo, 4 potions, 6 grenades; surface `stone`.
- [x] Content setup for test runs, as Waterfront's. The mod builds with it.
- [x] The crow story's event `crow` was left out by the flow port, so the crows never flew away. Added in place with
  `port_flow.py --story-events` (2026-12-08).
- [ ] For the user in the editor: open `levels/mini_missions_v1_port/wheat_and_chaff/world`, generate the nav mesh and
  ledges, save, then add the three nav Lua files to the mod's package. Look at: the fences, the terrain, the backdrop
  foliage, the substituted trees and rocks.
- [ ] For the user in the game: a test run of the whole mission.

## Black Powder

Vermintide 1's `levels/bridge/world`, converted without the user (2026-12-01). Not yet opened in the editor.

- [x] Set up with `vmb add-level`; in `LEVELS`, the mod's package and the Content's packages.
- [x] Environment: `environment/bridge`, as Waterfront's (choice made for the user). The fog as Waterfront's thinned one,
  with its top as far above the level's ground: 87.5 m.
- [x] Terrain: `cf7c60b70b8a30ed`, 80 m with 256 samples, ported as `black_powder/terrain/black_powder_terrain`.
- [x] The level: 5011 of 5186 Vermintide 1 units before the ported ones, 31 of 33 particle effects (two
  `fx/slow_local_fog_small_02` left out), 36 volumes, one object set. Its one box light is left out
  (`compiled_level.py` doesn't know where Vermintide 1 keeps the box), so its unit keeps its own light.
- [x] Units Vermintide 2 doesn't have, ported (`black_powder/units`): the bridge, four units at 193.84 -96.70
  (`unit_77f46205`, `unit_ab12d737`, `unit_b0b52a4b`, `unit_15a731c2`, 312 m long), and the walkable buildings, roofs and
  floors (`unit_4fb4eb42` x45, `town_roof_walkable_05` x16, `unit_544a7516` x8, `unit_69cd4f66` x3) collide by their
  meshes' triangles (`--mesh-solid`, new in `port_unit.py`); railings and planks (`unit_b67ba3a1` x77, `unit_a80adaf2`
  x14, `unit_69c01c9a` x3) by their convex hulls; the backdrop outside the play area (`unit_32765571`, `unit_9f2af424`,
  `unit_8f7458f3` x2) doesn't collide; the river (`unit_492f025b`, 475 by 383 m at 0) is Vermintide 2's water.
  `port_unit.py` maps three more Vermintide 1 parents: the standard one and the water have Vermintide 2's slots, and the
  bridge's rock blend is matched to Well Watch's shape rock's parent by the textures both have; one texture of that
  blend, whose kind isn't known, is left out, which can make the bridge's top layer look wrong.
- [x] Red units: the mossy scaffold logs (x116), as Waterfront's.
- [x] Flow: 282 nodes, 16 triggers, 4 stories. Black Powder's four barrel groups (`crescendo1` to `4`, pool 2) also use
  the group subroutine's "Disable Pool", which becomes Deactivate, and its "Pool Empty", which is left out: its counter of
  empty pools, and the random pick of the next pool that follows it (a node Vermintide 2's numbers don't have, made a
  Randomize), are never reached. Whether the barrels still come back as in Vermintide 1 is to check in a test run.
  Left out: the Wwise state group `level_mix_bridge`, `render_static_shadows`.
- [x] Sounds: the events of `level_black_powder_v1` have stand-ins (choices made for the user): the blast wind's creak →
  `Play_ambience_magnus_invasion_low_hit_rumble_single`, the open area → `ambience_level_town_outside`, the interior →
  `amb_farmlands_room`, the street houses' creak → `Play_ambience_house_wood_creak`, the fast river →
  `Play_ambience_forest_ambush_small_river`, the heavy wind → `Play_emitter_morris_wind_heavy` and the light winds →
  `Play_emitter_morris_wind_calm`, the water splashes → the docks' splashes, the two music cues →
  `play_calm_city_docks`. The two town dawn emitters (a 2D event on an emitter) and the interior-exterior crossfade
  emitter are cleared. The interior, the creak and the winds were changed on 2026-12-16 (the user asked): they were
  `ambience_riekland_river_house` and `Play_ambience_reikwald_river_wind`, which have a river in them, and
  `Play_ambience_tree_construction_creak`.
- [x] Terror events: Vermintide 1's `bridge_event_horde_a` with Onslaught's extra Rat Ogre (two in a row at entry 26),
  `generic_specials_fun_a` and `_b` and the chunk `generic_special_fun`. Its hordes are Well Watch's and Vermintide 2's.
- [x] `generic_specials_fun_a` and `_b` are `spawn_special` steps, as Well Watch's (the user asked, 2026-12-17): 2-3
  globadiers or 1-2 ratling gunners from hidden places. Vermintide 1's `spawn` with `{ 2, 3 }` spawned one each, at
  the event's origin.
- [x] Missions: "Black Powder Kegs Collected" (8), the hidden `black_powder_dont_kill_rat_ogre`, and Vermintide 2's
  `bridge_reach_bridge` and `bridge_escape`. Two locations with their names. Pickups: Vermintide 1's for normal
  (healing 12, 4 ammo, 5 potions, 4 grenades) and for the harder difficulties (healing 7, 3 ammo, 4 potions, 2
  grenades); surface `stone`.
- [x] Content setup for test runs, as Waterfront's. The mod builds with it.
- [ ] For the user in the editor: open `levels/mini_missions_v1_port/black_powder/world`, generate the nav mesh and
  ledges, save, then add the three nav Lua files to the mod's package. Look at: the bridge and its material, the
  walkable buildings and roofs, the river's height.
- [ ] For the user in the game: a test run, above all the barrels coming back.

## Man the Ramparts

Back in this mod as its fifth level (the user asked, 2026-12-12), set up like the other four: its folder
`levels/mini_missions_v1_port/man_the_ramparts` with `level.lua` and `conflict_settings.lua`, listed in `config.json`, its
pictures in its folder and its texts in the mod's localization. The lobby browser's picture is cut from its loading screen
with `red_moon_inn/tools/port_level_images.py --source ... --small-only`. Between 2026-12-02 and 2026-12-12 it was a mod
of its own, `man_the_ramparts_v1_port`; mentions of that path below are from then.

Vermintide 1's `levels/city_wall_01/world`, converted without the user (2026-12-01). Not yet opened in the editor.

- [x] Set up with `vmb add-level`; in the mod's script, the mod's package and the Content's packages.
- [x] Environment: `environment/city_walls_01`, as Waterfront's (choice made for the user). No terrain. The fog as
  Waterfront's thinned one, with its top as far above the level's highest parts: 64.2 m. The level spans -35 to 32 m, so
  its lowest streets have about twice the thickness of the ramparts' tops.
- [x] The level: 8588 of 8618 units, all 41 particle effects, 77 volumes, 3 object sets.
- [x] Units Vermintide 2 doesn't have, ported (`man_the_ramparts/units`): six large merged pieces of the city in the play
  area (`unit_304ea682`, `unit_e7e33e2c`, `unit_fbbb48eb`, `unit_61162855`, `unit_de017030`, `unit_86997603`) and
  `city_wall_ground_interior_c_04`, colliding by their meshes; `city_wall_backdrop_addon_02` (x2) and `unit_fdc416a1` (x2)
  without collision. `port_unit.py` now finds a material in other bundles.
- [x] The Screaming Bell on its four chains (`bfb0c5516351a72a`), which the mission is about: placed as Vermintide 2's
  `units/props/screaming_bell/prop_cauldron_of_a_thousand_poxes`, which has the same flow events (each chain's break,
  state and hot join, force destroy). Choice made for the user: it looks like a cauldron, not a bell; Vermintide 1's
  unit is skinned, which `port_unit.py` can't read.
- [ ] Left out: the breaking tower (`4248634958b5f07c`, skinned too; its only Vermintide 2 match is an elven ruin tower,
  and nothing reads its `destroyed`), and four kinds of huge planes (`7a770f7e` x14, `9ba58fa3` x5, `ed31b313` x2,
  `ef4e6b65` x4) whose materials aren't in any of Vermintide 1's bundles, which the stories animate; the stories'
  curves on them (28) are left out too. The scatter of one unknown kind (687 instances) and the ivy brushes on it.
- [x] Flow: 503 nodes, 17 triggers, 9 stories. Left out: the Wwise state group `wall_no_music`, three debug prints
  (Vermintide 2 has no such script node), the empty object sets `navmeshgen`, `light` and `light_end`,
  `render_static_shadows`.
- [x] Sounds: the events of `level_city_wall_v1` have stand-ins (choices made for the user), most from Vermintide 2's
  Screaming Bell bank (`level_bell`): the rain (streets, interior, roofs), thunder, the bell's idle, scream, bounce,
  fall and impacts; the quakes → `Play_ambience_cemetery_bell_rumble_quake`, the lightning →
  `Play_emitter_grey_seer_lightning_bolt`, the war horn → `Play_emitter_magnus_enemy_war_horn`, the skaven army →
  `Play_ambience_magnus_distant_explosions`, falling stone → `Play_magnus_tower_stones_floor_collapse`, falling wood
  and the door → `Play_emitter_scaffold_collapse`, the bell's wood creak → `Play_ambience_tree_construction_creak`,
  the music cue → `play_calm_city_docks`; the interior-exterior crossfade emitters are cleared. `vmb generate` puts the
  banks of the events the level plays in `levels.package`.
- [x] Terror events: Vermintide 1's `city_wall_running_event` and `walls_attachment_guards`, Onslaught's `city_wall_a`
  to `_d`, `city_wall_end` and `walls_gate_guards_a` (and `_b`, the same, as Onslaught has it), and Vermintide 1's six
  chunks. As in Vermintide 1, the gate guards use raw spawners `gateguard_b_5` and `_6`, which the level doesn't have, so
  those two spawn nothing.
- [x] Missions: "Destroy The Chain Supports" (4), the hidden `city_wall_timed`, and Vermintide 2's
  `mission_city_walls_up`, `_find_bell`, `_destroy_bell` and `_escape`. Four locations with their names. Pickups:
  healing 15, then 10; 8 ammo, 12 potions, 9 grenades; surface `stone`.
- [x] Conflict settings: Vermintide 1's `city_wall` (its own pacing, bosses at its hand-placed boss gizmos), as the
  conflict director `vt1_city_wall`. Its boss is a rat ogre, at most one, as in Vermintide 1. Vermintide 1's other
  choice there, a storm vermin patrol, is left out: Vermintide 2's patrols need patrol routes, which the level doesn't
  have.
- [x] Content setup for test runs, as Waterfront's. The mod builds with it.
- [x] The environment settings the flow blends to were named by their hash, so the game would crash blending to one:
  renamed `lightning_01` to `_03`, `lightning_distant_01`, `lighting_distant_start_area_01` and `warp_lightning`
  (2026-12-07).
- [x] The five networked booleans have Vermintide 1's "wait for manual create" (four true, one false), which the flow
  port had left out. Without it, a networked boolean creates its state when it spawns, before the game has the object
  sets, and the flow's object set calls fail (2026-12-07).
- [x] The flow port left out the stories' timed events (`impact`, `end`, `flash`, `flash_02`, `strike`, and one
  whose name isn't known, `event_09901fa0`), so nothing the flow hangs on them happened. Added in place with
  `port_flow.py --story-events`, with their connections and the stories' Played and Stopped connections (2026-12-08).
  Reload the level in the editor and save it, which writes the flow the game runs.
- [x] The Played connection to the Networked Story node would crash the level: the node reads the story's id from its
  StoryId input, which had no connection. `--story-events` linked the story node's StoryId to it, as stock levels do
  (2026-12-10). This comes in with the same reload and save.
- [x] Four ported units drew their shadow meshes, untextured, and had collision on them: `unit_304ea682`,
  `unit_86997603`, `unit_de017030` and `unit_e7e33e2c`. Vermintide 1 gives those meshes `shaders/shadow`, which the
  tools didn't know as a shadow material. They're hidden and cast the shadow now (2026-12-10).
- [ ] For the user in the editor: open `levels/mini_missions_v1_port/man_the_ramparts/world`, generate the nav mesh
  and ledges, and save. The mod's package already has the level's Lua files, the nav ones included. Look at: the bell
  (cauldron) and its chains, the merged city pieces, and what the missing planes leave empty.
- [ ] For the user in the game: a test run, above all the chains and the bell's fall.

## The escape coach

Well Watch and Wheat and Chaff end in Vermintide 1's armoured coach: the level flow opens the way, and the coach's own
flow ends the level. Its door is used to open and close it, and once it is closed, the game ends the level when every
human player who isn't downed stands in its end area (`GameModeBase.update_end_level_areas`). Vermintide 2's coach has
the same flow and the same collision as Vermintide 1's, and no Vermintide 2 level uses it.

- [x] Closing the door didn't end the level (2026-12-01). Vermintide 1's coach has its `c_trigger_volume` node at 1.68 m
  and Vermintide 2's at 2.58 m, with the same end area around it (2 m to each side, 1.25 m forward and back, 0.5 m
  down, 2 m up). The floor inside is at 1.57 m, so in Vermintide 2 the area starts 0.5 m above the players' feet. The
  mod's copy, `units/prop_armoured_coach_01_enterable`, has Vermintide 1's area: 1.4 m down and 1.1 m up from the node,
  from 1.18 m to 3.68 m. Both levels use the copy (Well Watch's coach is changed in place).
- [x] The door's collision blocked the way in: players got in only by jumping in from higher up (2026-12-02). Its actor
  is a box shape on node `c_door`, and a box is the bounds of its geometry in the node's axes. Vermintide 1's `c_door`
  node is turned with the board, so its box is the board (0.18 m thick). Vermintide 2's node isn't turned, so the same
  slanted board's bounds make a solid block under the open door, from the ground up to the floor (1.57 m) and 1.65 m
  out. The mod's copy collides with the board's own shape instead (`convex`), which is the slanted board.
  An invisible ramp under the door was tried first (`coach_door_ramp`) and taken out: it didn't help.
- [ ] For the user in the game: that closing the door with everyone inside ends both levels. Well Watch's checked by the
  user (2026-12-02); Wheat and Chaff's still to check.
- [x] The door's ropes didn't move with the door (the user saw it, 2026-12-04): closed, they still hung from the winch
  to where the open door's end was. The ropes `g_rope_01` and `_02` are skinned meshes (with bone weights), each to a
  bone under the door node (`Bone003`, `Bone004`, under `rp_door`) and one at the winch (`Bone001`, `Bone005`). The
  flow plays the coach's simple animation (frames 0 to 100), which turns `rp_door`, and in the game the bones move
  with it (`Bone003` and `Bone004` 3.22 m, from the ground up to the closed door). The ropes were drawn as modeled
  because their material, `units/materials/r/rope_scrolling`, has an instanced shader (`shaders/basic_no_detail_scroll`
  with the `INSTANCED` option), and an instanced mesh is drawn without its skin. The game's skinned version of that
  shader (`basic_no_detail_scroll_skinned_snow`) leaves out `INSTANCED` and `DEFERRED_DECALS_GROUP_1`.
  The copy's ropes use `levels/mini_missions_v1_port/units/materials/rope_scrolling_skinned` instead (`m_rope_scroll`
  in its unit), whose parent `basic_no_detail_scroll_skinned`, beside it, is the game's shader without those two
  options.
  `tools/make_coach_rope_material.py` makes both from the Content. The copy's geometry, skin and animation are
  Vermintide 2's coach (its `mesh` is the original's), which no Vermintide 2 level uses.
  Checked in the game (Well Watch, 2026-12-04): the ropes go up with the door and down with it. Found on the way, and
  not part of the fix: the coach has no animation blender (`Unit.set_bones_lod` on it stops the game with "Unit has no
  animation blender", an engine assertion that `pcall` doesn't catch), and the ropes bend without one. A state machine,
  tried first, changed nothing and was taken out.
- [x] A test of the end coach (the user asked, 2026-12-04), in the `well_watch` suite. First run: the countdown passed
  (3.00 s and 3.01 s), and the missions weren't ended, which led to starting them the level's way. Not run again yet:
  - "closing the coach with the player inside completes the level after the countdown":
    the player is put in the coach's end area (around its `c_trigger_volume` node), and the door is closed the way the
    door interaction does it, with the coach's `lua_interaction_stopped_door_SUCCESS` flow event. That makes the coach's
    flow turn its end area on. The level has to complete once, 3 seconds later (`EndZoneSettings.end_zone_timer`, the
    countdown Custom Missions runs), give or take half a second. The coach's "Level Finished" flow then has to have
    ended `escape_wagon`.
  - "leaving the coach before the countdown ends starts it over": the player leaves the closed coach after 2 seconds,
    stays out 2 seconds, and goes back in; the level completes 3 seconds after going back in, not before.
  - The level isn't won: for the scenario, the game mode manager's `complete_level` is replaced on the object itself
    (this mod already hooks it, and VMF lets a mod hook a function once). The stand-in does what the game's does
    except winning: it sends the end areas their `lua_level_completed_triggered` event, once. Then the coach's end area
    is turned off, so the countdown stops, and the stand-in is taken away. Well Watch's achievements aren't counted,
    since their hook is on the class.
  - The mission is started the level's way (the first run started it from Lua, and the coach's flow didn't end it):
    through its mission unit, whose flow passes "End Mission" on only once the mission system has told the unit it
    started (`lua_mission_started`, sent to the unit a mission is started with). `escape_wagon` starts on the level
    event `open_gate`, which the test sends, as the gate does at the end of the event. The first scenario waits until it
    runs. The second doesn't need it: a mission unit ignores "End Mission" for a mission that isn't running.
  - Afterwards the door is opened again with the same event, and the end area is turned off.

## Volume types

The converted levels had every volume as `default`, so none did what its type does (2026-12-01: players could walk where
Well Watch's `volume_20` should stop them). `volume_types.py` (red_moon_inn/tools) set Vermintide 1's types in the five
`world.level` files in place, and `convert_level.py` sets them when a level is converted.

- [x] Mover blockers (invisible walls), from the collision each compiled level has for them: Well Watch 16, Black Powder
  25, Wheat and Chaff 17, Waterfront 20, Man the Ramparts 22. One in each of Well Watch, Black Powder and Wheat and Chaff
  (the volumes named `mover_blocker` in two of them) is `mover_blocker_inverted`, which keeps players inside it.
- [x] Nav tag volumes and damage volumes, from each level's `world_nav_tag_volumes.lua` in Vermintide 1's bundles: the
  `NO_SPAWN` volumes (where enemies don't spawn), the nav layers the flow turns on and off (Waterfront's 20 to 28, layer
  20 in Well Watch and Man the Ramparts), and the kill and death volumes as `damage_volume`. The shipped files match the
  released source code's but for Waterfront's, which hasn't `volume_warehouse_tunnel_insta_kill_ai`.
- [x] Left as `default`, as in Vermintide 2's own levels: the locations, `start_area` and the sound volumes, which the
  flow and the game's scripts use by name.
- [ ] For the user in the editor, for each level: generate the nav mesh again, which bakes the nav tags and writes the
  level's `world_nav_tag_volumes.lua` (empty until now), and save. Well Watch's done (2026-12-02), Waterfront's
  (2026-12-19).
- [ ] For the user in the game: the invisible walls (Well Watch's `volume_20`), and no enemies spawning in the
  `NO_SPAWN` volumes. Well Watch's checked by the user (2026-12-02), Waterfront's (2026-12-19).

## In the game

The Custom Missions mod (`custom_content`, merged into this branch) adds the levels to the game and its map. The user
asked for each level's name, description, icon, loading screen and other meta to be converted (2026-12-01).

- [x] Painting scraps on all five levels, as the user asked (2026-12-13), now that modded play has its own save and
  backend. Vermintide 1's only secrets on these maps were lorebook pages (2 a run, from 10 to 34 spawners a level),
  which Vermintide 2 doesn't have. Every lorebook page spawner can now spawn a painting scraps pickup
  (`painting_scrap = true`, in the editor's and the game's script data), and each level's settings spawn 3 a run on
  every difficulty, as Vermintide 2's maps do. `convert_level.py` does the same for a level converted again. A scrap
  always counts toward the "collect painting scraps" quests. The per-map and overall counts, which unlock the
  paintings, only count on the game's own maps (`UnlockableLevels`).
  Since 2026-12-13 they count here too, as the user asked: the Custom Missions mod puts a custom level in
  `UnlockableLevels` while a scrap pickup is recorded, so the scraps count toward the painting achievements. Each
  level's settings have `loot_objectives = {}`, so the mission panel shows its scrap counter (how many were found).
- [ ] For the user in the editor: reload each level and save.
- [ ] For the user in the game: 3 painting scraps spawn on each level, picking one up counts on the mission panel's
  counter and toward the painting achievements in the quest book, and their rewards can be claimed.
  Both done for Well Watch and Waterfront (2026-12-19).

- [x] Each level is added with `mod.levels:add`, which the Custom Missions mod provides, with its settings file,
  missions and terror events. The game knows them as `<Workshop id>_<level>`, the `key` of the level it returns. Without the
  Custom Missions mod loaded before it, the mod logs an error and adds nothing.
- [x] The levels are set up with `vmb add level` (2026-12-06, the user asked): `config.json` lists them, each level's
  definition is its `level.lua`, and vmb writes `levels.lua`, which adds them. Their names are vmb's text ids
  (`level_<level>`), and their pictures and loading screens are in each level's folder, where vmb puts them. The
  Vermintide 1 loading screens are DDS files with their own texture settings, as they were. Waterfront's has been a
  screenshot since 2026-12-13, so two are left.
- [x] Names: Vermintide 1's ("Well Watch", "Waterfront", "Wheat and Chaff", "Black Powder", "Man the Ramparts").
  Descriptions: Lohner's briefings for each level (`nik_map_brief_*` in Vermintide 1's localization).
- [x] Map group and order: no group is given, so the map shows them under the mod's name. Their order is Vermintide 1's
  `map_sorting` (Black Powder, Man the Ramparts, Wheat and Chaff, Well Watch, Waterfront).
- [x] Map pictures: cut from Vermintide 1's console atlas of level pictures (560 by 310, the largest it has) by
  `port_level_images.py` (red_moon_inn/tools), made 180 by 180 and given the test level's octagon. The uvs are from the
  game's compiled `gui_level_images_console_atlas`: the released source code's are for another layout and cut out
  other levels' pictures.
- [x] The Workshop picture, `item_preview.png` (the user asked, 2026-12-18): 512 by 512, the five map pictures at 200
  by 200 on a dark background (0e0e0e), four in the corners 12 px from the edges and one in the middle, which meets
  the others along the diagonals. They go in Vermintide 1's map order: Black Powder and Man the Ramparts at the top,
  Wheat and Chaff in the middle, Well Watch and Waterfront at the bottom. Made with ffmpeg from the levels'
  `level_image.png`. It replaces vmb's placeholder. Uploaded with the description on 2026-12-19.
  - [x] Without Man the Ramparts for now (the user asked, 2026-12-19): four pictures at 244 by 244 in a two by two
    grid, 8 px from the edges and from each other, in the description's order: Well Watch and Waterfront at the top,
    Wheat and Chaff and Black Powder at the bottom. Not on the Workshop until it is uploaded.
  - [x] The two that aren't available yet are a bit faded (the user asked, 2026-12-19): drawn at 60% over the
    background, with three quarters of their colour. That was barely noticeable (the user), so they keep 40% of their
    brightness and half their colour.
  - [x] A see-through PNG with no space between the pictures or to the edges (the user asked, 2026-12-19): no
    background, each picture 256 by 256. A map picture's octagon is the middle 168 by 168 of its 180 by 180, so each is
    cropped to that first. The faded two are mixed with the old background's dark inside their octagons, which stay
    solid.
  - [x] `tools/make_item_preview.py` makes it (the user asked why the script wasn't in the repo, 2026-12-19; the
    earlier versions were made with one-off ffmpeg commands). The missions, which of them are available, and the fade
    are at its top.
  - [x] Vermintide's red mark in the middle (the user's see-through icon, 2026-12-19): `tools/item_preview_icon.png`,
    256 by 256, drawn at 200 by 200 over the centre, so its arms reach a little over the pictures.
  - [x] Centred better (the user asked, 2026-12-19). The mark's solid part (alpha 128 and up) is 8 px right and 6 px
    low of its image's middle, as faint specks around it reach further out. The script finds the solid part's box and
    puts that box's middle on the picture's. `ICON_SIZE` is now the solid part's longer side, 180, the size it had.
  - [x] The mark is a bit faded (the user asked, 2026-12-19): drawn 65% solid (`ICON_OPACITY`), so the pictures show
    through it, and it is partly see-through in the middle gap.
  - [x] Squares cut from Vermintide 1's loading screens instead of the octagon map pictures, so there are no black
    parts (the user asked, 2026-12-19, for all four from Vermintide 1's). Each loading screen is 1920 by 1080 with the
    same stone frame; the picture inside is about 290 to 1640 across and 150 to 910 down (found from where the four
    differ). Each square is 740 by 740 from 160 down, placed across to show what the level's map picture shows: Well
    Watch from 630, Waterfront from 560, Wheat and Chaff from 720, Black Powder from 610. Wheat and Chaff's and Black
    Powder's loading screens are the levels' own `loading_screen.dds`. Well Watch's and Waterfront's were replaced by
    the user's screenshots, so Vermintide 1's are back from the repo's history as
    `tools/vt1_loading_screen_well_watch.dds` and `_waterfront.dds`. The picture has no see-through parts now.
  - [x] A black border between the pictures, to try (the user asked, 2026-12-19): a 6 px bar along each line where
    two pictures meet (`BORDER`), none at the edges. The mark is drawn over it. Thicker since (the user asked): 12 px.
- [x] Lobby browser pictures (2026-12-03): the list of games showed a "?" for the levels. Cut from the same pictures by
  `port_level_images.py --small-only`, 97 by 58 with a black edge, as Vermintide 2's small level pictures are, and
  declared as `small_level_image` and `small_level_image_material`. Well Watch's is cut from the user's screenshot of
  the courtyard instead, the loading screen's (`--source tools/loading_screen_well_watch_source.webp`). To check in
  the game: the lobby browser's list shows them.
- [x] Loading screens: Vermintide 1's own 1920 by 1080 pictures, as they are, frame included. The game loads a loading
  screen package by name (`resource_packages/loading_screens/<loading_ui_package_name>`). Whether it finds one in a
  mod's bundle is unknown, so, as the Red Moon Inn does, the levels keep the default package and draw their own
  material, which the mod's package has. Each level names it in its `loading_screen` field, and Custom Missions hooks
  `LoadingView.texture_resource_loaded` for it.
  - Well Watch's is the user's screenshot of the courtyard (2026-12-02), `tools/loading_screen_well_watch_source.webp`,
    with the game's dark bands at the top and the bottom: `tools/make_loading_screen.py <Content folder> well_watch`
    writes the PNG, as the Red Moon Inn's tool does for the inn.
  - Waterfront's is the user's screenshot of the port's crane and harbour (2026-12-13),
    `tools/loading_screen_waterfront_source.webp`, made the same way (`make_loading_screen.py <Content folder>
    waterfront`), with Well Watch's texture settings. Vermintide 1's `loading_screen.dds` is deleted. Its lobby
    browser picture (`small_level_image.png`) is cut from the same screenshot, as Well Watch's is.
- [x] The levels end as Vermintide 1's do (the user asked, 2026-12-02): when every player who isn't disabled is in an end
  area (Well Watch's closed coach), the level is completed, which sends `lua_level_completed_triggered` to the area's
  unit, and the game is won 0.4 seconds later (Vermintide 1's `game_mode_adventure.lua`). Vermintide 2 is won on the same
  frame and never sends the event, so the coach's "Level Finished" flow, which ends Well Watch's `escape_wagon` mission,
  didn't run. Since 2026-12-03 the Custom Missions mod does this for every
  custom level, the Vermintide 2 way (the user asked): once the coach's door closes and turns its end area on, everyone
  inside completes the level after the portal end zones' 3-second countdown, and the event is sent.
- [x] Left out: `music_won_state = "won_boat"` (Waterfront and Black Powder in Vermintide 1). Vermintide 2's music has no
  such state.
- [x] The texts over the levels' objectives (`tutorial_text_id` on their units): the wells showed no text (2026-12-01).
  Seven of the nine ids are Vermintide 1's only, so the mod's localization has Vermintide 1's English texts for them:
  `courtyard_defend_well`, `mission_goal_bridge_escape`, `tutorial_coach_sacks`, `generic_escape_ferry`,
  `mission_city_walls_destroy_chain`, `mission_city_walls_destroy_support` and `tutorial_escape_tower`. Vermintide 2
  has `tutorial_socket_barrel` and `tutorial_escape_wagon`.
- [x] The `escape_wagon` mission's text: Well Watch showed `<GENERIC_ESCAPE_WAGON>` when the mission started
  (2026-12-06). Vermintide 2 has the mission, with the text id `generic_escape_wagon`, but no text for it. The mod's
  localization has Vermintide 1's English text, "Reach the Wagon" (from its `localization/game`). Wheat and Chaff starts
  the same mission. No other game mission the four levels start is missing its text.
- [x] Pickup spawners: each keeps Vermintide 1's data, a true or false for each pickup it may spawn. Vermintide 1's
  spawner unit has the same defaults as Vermintide 2's for every pickup both have, so the data means the same. Vermintide
  2's concentration potion (`cooldown_reduction_potion`, on by default) is turned off on the spawners that allow neither
  of Vermintide 1's potions, 178 in the five levels (2026-12-01). Lorebook pages spawn nowhere, as Vermintide 2 has none.
- [x] Conflict settings, as Vermintide 1's: the game crashed in Well Watch (2026-12-01, "Missing spline: nil") when
  Vermintide 2's default conflict director placed a boss patrol, as the level has no patrol routes. Vermintide 1 ran
  Well Watch, Waterfront, Wheat and Chaff and Black Powder with `event_level_with_roaming` (no pacing, no bosses), and
  Man the Ramparts with `city_wall` (its own pacing, bosses at its hand-placed boss gizmos). The mod adds them to
  `ConflictDirectors` as `vt1_event_level_with_roaming` and `vt1_city_wall`, with their breeds worked out as the game
  does for its own, and declares them with the levels. Their specials, roaming, packs and hordes are Vermintide 2's
  defaults, as Vermintide 1's were its defaults. Since 2026-12-14, each of the two levels has its
  director in its `conflict_settings.lua`, under the name above, and picks it in its `level_settings.lua`. The user asked to drop
  `vt1_event_level_with_roaming` for now, so Waterfront, Wheat and Chaff and Black Powder use the game's default
  director. To check in the game: whether it places a boss patrol in them, which crashed Well Watch. Choices made for
  the user:
  - Man the Ramparts' boss is a rat ogre, at most one, as in Vermintide 1. Vermintide 1's other choice there, a storm
    vermin patrol, is left out: Vermintide 2's patrols need patrol routes, which the level doesn't have. Its loot rats
    (rare events) are kept, as Vermintide 1 had them.
  - Kept out of `level_settings.lua`, as editor test runs read it and the Content doesn't have the mod's directors. Test
    runs still use the default director, so they can place patrols and crash the same way.
- [x] Well Watch's achievements (the user asked, 2026-12-03), through Custom Missions' `achievements`: Vermintide 1's
  "Not On Your Watch (Nightmare)" and "Not On Your Watch (Cataclysm)", "Complete Well Watch without either of the wells
  being poisoned" (Vermintide 1's Steam achievements, whose names and description are only on Steam). Vermintide 1
  counted one when the game was won on its difficulty (`harder`, `hardest`) or higher and the hidden
  `well_watch_keep_wells_alive` mission's counter was 0 (`achievement_templates.lua`). Vermintide 2's missions have no
  such counter (the flow node that added to it is left out, and the mission is taken out), so the mod counts in Lua, from the game's own state rather
  than a variable of its own (the user asked): when the level is completed, the host looks at the level's wells (the
  units with `target_type = "poison_well"`). A destroyed well stays in the level with its health dead; its death is
  what makes the flow poison it. If neither is dead, it counts each achievement whose difficulty the game is on or
  above. A well's poison cloud is no record: the flow turns it off 60 seconds after the well is destroyed. `harder` and
  `hardest` are Champion and Legend here, so the names say those.
  - [x] For the user in the game, alone: a win on Champion with no well poisoned completes the Champion one, a win on
    Legend completes both, and a win on Veteran or with a well poisoned completes neither.
  - [x] With a client: the same win completes it in the client's book too, and both still have it after restarting
    the game.
- [x] Waterfront's achievements (the user asked, 2026-12-13), through Custom Missions' `achievements`: Vermintide 1's
  "Coordinated Assault (Nightmare)" and "(Cataclysm)", "Escape the second warehouse within 45 seconds of escaping the
  first on Waterfront and then complete the mission." (Vermintide 1's Steam page), named for Champion and Legend.
  The description left out "on Waterfront" for a while, as the user asked, while the mission panel listed the level's
  achievements. It is back since they are in Okri's Challenges, where a group's part lists several levels' achievements
  together (2026-12-13). "and then complete the mission" is left out since 2026-12-18 (the user asked), as Vermintide
  2's own challenges count only on a win without saying so.
  Vermintide 1 counted one when the game was won on its difficulty (`harder`, `hardest`) or higher and the hidden
  `waterfront_speed_run` mission had ended within 45 seconds of starting (`achievement_templates.lua`; 60 on consoles).
  Since 2026-12-20 it's timed as the game's own timed challenges are (the user asked). The level's flow starts the
  terror event `waterfront_coordinated_assault_start` when the first of the shipyard and the warehouse collapses (a
  counter at 1), and `waterfront_coordinated_assault_end` when the second does (at 2). They run the game's
  `set_time_challenge` and `has_completed_time_challenge` steps for each difficulty's achievement. Its time limit and
  difficulty are in `achievements.lua` (`time_limit`, `difficulty`). Before, the flow started and ended the hidden
  `waterfront_speed_run` mission, and the mod noted the game time in `MissionSystem.start_mission` and `end_mission`.
  When the second warehouse is escaped in time, the host counts the achievements the difficulty counts right then, as
  the game's own timed challenges count theirs. They are marked `display_completion_ui`, so the game tells each player
  who hasn't completed them to finish the level to complete them ("'%s' objectives achieved. Finish the level to
  complete the challenge.", `finish_level_to_complete_challenge`), as the Screaming Bell's timed challenge does, and a
  loss puts the counts back (Custom Missions keeps counts as the game does; the user asked, 2026-12-13). Before, the
  mod counted them on the win and sent the message itself.
  - [x] For the user in the game: escaping both within 45 seconds on Champion posts the message and counts the
    Champion one on the win, slower does neither, and losing after the message counts nothing.
  - [x] With a client: each player gets the message in their own chat, and the win completes it for both, counted
    once each. A player who already has it gets no message. A loss completes it for nobody. If the client leaves
    before the end, only the host has it. A client who joins after the second escape: note whether the win completes
    it for them, as the host sends the count once, to the players in the game then.
- [x] A Cataclysm one of each of Well Watch's and Waterfront's achievements (the user asked, 2026-12-18). Vermintide 1's
  Cataclysm is Legend here, so these are for Vermintide 2's own Cataclysm (`cataclysm`, rank 6). Its higher steps
  (`cataclysm_2`, `_3`) count it too, as each achievement counts on its difficulty or higher.
- [x] "Past the Patrols", a Waterfront achievement for Champion, Legend and Cataclysm (the user asked, 2026-12-18, not
  Vermintide 1's), renamed "None the Wiser" (the user chose it): "Complete Waterfront without a patrol noticing you."
  The game's patrols are groups with the `spline_patrol` template (`ai_group_templates_patrol.lua`). Each update, a
  patrol checks its members' targets and their last attackers, and has targets once one of them sees a player or is
  hit by one. It then goes into combat.
  The host notes any patrol that has targets, after the template's update, and counts the achievements on the win if
  none has. Roaming packs that walk a route use the same template, with the group type `roaming_patrol`; they don't
  count, as they aren't the patrols the achievement is about. The note is cleared when a level starts.
  - [x] For the user in the game: a win with no patrol noticing completes it, and one where a patrol sees a player, or
    a player hits one, doesn't.
- [x] Each achievement is one, with a part for each difficulty, instead of one for each difficulty (the user asked,
  2026-12-18, for a shorter list in Okri's Challenges): Not On Your Watch, Coordinated Assault and None the Wiser, each
  with the parts Champion, Legend and Cataclysm. The game itself keeps a separate achievement for each difficulty
  (`bell_destroy_bell_flee_timed` and `_cata`, `achievements_outline.lua`); that was pointed out, and the user chose
  parts. The parts are in `scripts/mods/mini_missions_v1_port/difficulty_parts.lua`: each part's id is the difficulty's
  key in `DifficultySettings` (`harder`, `hardest`, `cataclysm`), and its name is the game's text for it. A win counts
  the part of its difficulty and every one below it.
  - An achievement with parts is complete only once every part is, so each completes only with a Cataclysm win.
    Coordinated Assault's "Finish the level" message comes only when the count completes it, so also only on Cataclysm.
  - The achievements have new ids, so their statistics are new, and counts from the old ones are left behind. Nothing
    moves them over.
- [x] Not On Your Watch and None the Wiser have `display_completion_ui` too (the user asked, 2026-12-18), as the game's
  own level challenges do, even those it counts when the level is won (`bogenhafen_slum_no_ratling_damage`, through
  `evaluate_end_of_level_achievements`). The game then posts "'%s' objectives achieved. Finish the level to complete
  the challenge." to each player when the win's count completes it. With parts, that was only the win that ticked the
  last part, so Champion and Legend wins posted nothing.
- [x] Split back into one achievement for each difficulty, as the game's own (the user asked, 2026-12-18, once parts
  meant no message on Champion and Legend). `scripts/mods/mini_missions_v1_port/difficulty_achievements.lua` lists the
  difficulties (Champion `harder`, Legend `hardest`, Cataclysm `cataclysm`) and makes a level's achievements from them:
  each gets the difficulty after its id and its name's text id, and `display_completion_ui`. A win counts the
  achievement of its difficulty and every one below it. `difficulty_parts.lua` is gone. The ids are the ones from
  before the parts (`not_on_your_watch_champion` and so on, `coordinated_assault_champion` and so on), so counts from
  then are back; None the Wiser's are new (`none_the_wiser_champion` and so on).
  - [x] For the user in the game: a Champion win completes the Champion one and posts its message, a Cataclysm win all
    three.
- [x] None the Wiser didn't count in the user's run of 2026-12-18 (Cataclysm, won with no message). Not the ferry's
  ending: Custom Missions turns every end area of a custom level into a countdown that calls
  `GameModeManager.complete_level` (`ending.lua`), the ferry's as the coach's, so the hook there runs. A change that
  counted wins in `GameModeAdventure.ended` instead, on the idea that the ferry skipped `complete_level`, was reverted.
  Most likely a patrol got a target: in that run `/spawns` was turned off and on, and patrols held while spawns were off
  spawned when they came back; a bot that hits a patrol counts too. The mod now logs the first patrol that goes for
  someone in a level, its group type, size and place, and each target with whether it hit the patrol
  ("A patrol (...) went for: ...", in the console log).
  - [x] For the user in the game: a Waterfront win with no patrol noticing, then the log line if it doesn't count.
    Counted, with the messages (2026-12-18).
  - [x] It had counted: the user found all three complete (2026-12-18), most likely from the first Cataclysm win that
    evening, when `/spawns` had removed the first patrol. What failed was the "objectives achieved" message, which no
    win-time count has ever posted, while Coordinated Assault's mid-level count does. Read so far: the achievement
    manager builds its list of incomplete challenges with `display_completion_ui` when the level starts, checks one of
    them each frame (about 300 have the flag), keeps updating through the end screen, and the chat channel stays until
    the level is left. Not known: whether the manager reaches the template in the 9 s or so between the win and
    leaving the level.
  - [x] A temporary log for it, in `mini_missions_v1_port.lua` ("Win count: ..."): for each achievement the win counts,
    whether it is complete right after, its place on the manager's list and the list's length, when the manager checks
    it, and whether the level was left first. The user's run with it (2026-12-18, after resetting the three): all three
    complete right after the win, at 25, 35 and 51 of 258 on the list with the manager at 157, and their messages posted
    2 s later. Which of the earlier runs counted them without a message isn't known. The log was taken out (the user
    asked); the patrol log stays.
- [x] Well Watch's achievements are in `achievements.lua` (2026-12-20), so Toolcenter has them too. The mod's Lua still
  counts Not On Your Watch. Counting it in the level's flow was tried and undone (the user asked): the game's Get
  Difficulty node has no outputs for `cataclysm_2` and `cataclysm_3`, so wins there would count nothing, and None the
  Wiser needs the Lua anyway.
- [x] Not On Your Watch counts when the last defense ends, not on the win (the user asked, 2026-12-20). The terror
  event's last step sends `courtyard_end`, and the level's flow then ends the `courtyard_defend` mission. The host
  checks the wells in `MissionSystem.end_mission` for that mission (clients run it too, from the host's RPC, so only
  the host counts). Its achievements are `display_completion_ui`, so the game posts "Finish the level to complete the
  challenge" then, and a loss puts the counts back, as with Coordinated Assault.
  - [x] For the user in the game: the message comes when the last defense ends with both wells standing, and not with
    a well poisoned. The win completes it. Verified by the user (2026-12-20).
- [x] `/waterfront_objective shipyard | warehouse`, for testing Coordinated Assault alone (the user asked, 2026-12-13),
  added only when the Developer Tools mod is loaded (`dev_commands.lua`). The host does what players would, through the
  game's own systems, so the level's flow counts it as in play: `shipyard` hits each living weak point for 5 until it
  dies (`DamageUtils.add_damage_network`, as the weak point takes at most 5 a hit), so each sends both of its broken
  events; `warehouse` puts the barrels the warehouse's barrel spawners put out into the open barrel sockets
  (`objective_entered_zone_server`, as the socket does when a barrel enters it). An area collapses once every living
  player is outside it after its objective (`docks_shipyard_player_check`), so standing in one area and completing the
  other by command collapses it at once, and starts the 45 seconds.
  `warehouse` first put no barrels in (2026-12-13): a socket's `num_open_sockets` starts at 0 and only goes down
  (`ObjectiveSocketUnitExtension`), so the open sockets are `num_sockets` minus `num_closed_sockets`.
  An area collapses when the last living player walks out of its player check volume (`all_alive_players_outside`
  only checks on an exit), so an area completed from outside never collapsed. The command now also fires the area's
  collapse event (`docks_shipyard_collapse`, `docks_warehouse_collapse`), as the user said (2026-12-13).
  - [x] For the user in the game: both areas complete and collapse as in play.
- [ ] For the user in the game: the map (group, order, pictures, descriptions), a loading screen, the terror events in
  a game started from the map, and no bosses or patrols in the four event levels. Well Watch's checked by the user
  (2026-12-02), Waterfront's (2026-12-19).

## Briefings

Lohner's briefings on Vermintide 1's loading screens, ported as the user asked (2026-12-16). The game plays one of a
level's `loading_screen_wwise_events` at random and shows the text with the same id as its subtitles.

- Vermintide 1's lines are in its `wwise/English(US)/npc_innkeeper` bank. Each event plays one streamed sound, and each
  stream is in a bundle's `.stream` file. The levels use the lines Vermintide 1's shipped `level_settings.lua` lists:
  Well Watch lists `nik_loading_screen_courtyard_01` twice, so it has that one line. That's 11 lines in all.
- Vermintide 1's streams are Wwise Vorbis files with the same header as Vermintide 2's own streams, so they go in as
  they are. `tools/make_briefing_bank.py` builds a bank in Wwise 2018.1 from silent stand-ins of the same length, then
  puts Vermintide 1's files in the bank in place of the stand-ins.
- The lines play on the game's `npc_vo` bus. The game's own Vermintide 1 loading-screen lines (`npc_innkeeper_v1_vo`)
  play on a bus under `npc_vo` whose name isn't known.
- The bank is listed under `wwise_dep` in the mod's own package, which loads when the game starts. The loading screen
  plays its line before the level's package is loaded.
- The subtitles are Vermintide 1's English texts, in the mod's localization file.

- [x] The Wwise project, `tools/briefings`, copied from the inn's music project. `tools/make_briefing_bank.py` writes its
  sounds, events, bank and bus each run.
- [x] The bank, added with `vmb add soundbank` and listed in the mod's package.
- [x] The lines are in the bank instead of streamed (1.8 MB). Streamed, the user saw the subtitles but heard nothing
  (2026-12-16). Wwise finds a stream by its id only, and the game's streams are all at `wwise/<id>` or
  `wwise/<language>/<id>`, while vmb puts a mod's at `wwise/<mod>/<id>`. No other mod's bank streams. The script puts
  Vermintide 1's files in the bank's DATA and DIDX chunks and each sound's size in HIRC.
- [x] Each level's `loading_screen_wwise_events` and the texts.
- [x] For the user in the game: each level's loading screen plays a briefing with its subtitles. The voice plays (the
  user, 2026-12-16).

## The levels' voice lines and missing sound

The heroes' lines in the levels and the one sound that still plays nothing, ported from Vermintide 1 as the user asked
(2026-12-16). Every other sound has a Vermintide 2 stand-in (each level's Sounds step).

- The lines are Vermintide 1's dialogue rules for the levels, `dialogues/generated/<hero>_<level>.lua` (courtyard,
  docks, farm, bridge, city_wall) for Sienna, Bardin, Saltzpyre and Kerillian: 678 lines. Vermintide 1 has none for
  Kruber in these levels. The rules have Vermintide 2's format. Vermintide 2's dialogue also takes each line's length
  (`sound_events_duration`), which comes from its file's sample count.
- The levels' flows already send the events the rules wait for (the Trigger Dialogue Event nodes).
- The audio is in Vermintide 1's `wwise/English(US)/player_wizard_vo`, `player_dwarf_vo`, `player_witch_hunter_vo` and
  `player_wood_elf_vo` banks, mostly as streams. The texts are in Vermintide 1's `localization/game`.
- The lines play like Vermintide 2's own hero lines (`player_honduras_vo`): on the `vo_player` bus, positioned at the
  speaker, fading to silence at 40 m (Vermintide 2's attenuation for them). Vermintide 2's lines also have RTPCs and
  states from their actor-mixer, which these don't.
- Well Watch's `courtyard_time_running_out_while_getting_ready_for_skaven_attack` is a 52 s music segment in Vermintide
  1's `level_merchant_music` bank. Its file (`978966885`) is played once, 2D, on the `music` bus.
- A bank for each level, `mini_missions_v1_port_<level>_sounds`, with the audio kept in the bank as the briefings' is
  (21 MB in all). Wwise without a license takes at most 200 files a project, and each level has fewer than 200 lines.
  All five are in `include_with_levels`, so each level loads all five. The user chose to keep them that way, not split
  into a package for each level (2026-12-18).

- [x] `tools/vt1_audio.py` reads an event's audio from Vermintide 1's banks and bundles, and `tools/wwise_bank.py`
  makes a bank from it. The briefings script uses both and makes the same bank, byte for byte.
- [x] The banks: `tools/port_level_lines.py`, from the `tools/level_sounds` project. The attenuation it writes is the
  same as Vermintide 2's, byte for byte, in the bank.
- [x] The dialogue files, `<level>/dialogue_<hero>.lua`, written by the script from Vermintide 1's source with each
  line's length. The shipped files have the same strings as the source. Each level's `dialogue.lua` lists them, and
  its `level.lua` loads it.
- [x] The texts, `mini_missions_v1_port_level_lines.lua`, written by the script. The localization file adds them.
- [ ] For the user in the game: the heroes' lines in each level, with subtitles, and the music in Well Watch. Well
  Watch's and Waterfront's checked (2026-12-19).

## Closer stand-ins

The user heard a river where there is none (2026-12-16), and chose closer Vermintide 2 stand-ins over rebuilding
Vermintide 1's level banks. Vermintide 1's banks are an older Wwise version than Vermintide 2's, so rebuilding them means
reading each container, loop, fade and switch from the old format.

- [x] The houses' sound environment in Well Watch, Waterfront, Wheat and Chaff and Black Powder was
  `ambience_riekland_river_house`, which has a river in it. It is `amb_ussingen_house` in the two night towns and
  `amb_farmlands_room` in the farm and in Black Powder's dawn town.
- [x] Black Powder's winds were `Play_ambience_reikwald_river_wind`. They are `Play_emitter_morris_wind_heavy` and
  `Play_emitter_morris_wind_calm`, as Vermintide 1 has a heavy wind and two light ones. Its street houses' creak is
  `Play_ambience_house_wood_creak`.
- [x] `vmb generate` added `morris_common` to `levels.package`.
- [ ] For the user in the editor: reload the four levels and save them, so the flow the game runs gets the new sound
  environments. In Wheat and Chaff and Black Powder, that flow has no sound environments at all yet. Then hear them in
  the game. Done for Well Watch and Waterfront (2026-12-19).

## Download size

The build was about 430 MB (2026-12-19): the levels bundle 315 MB, its stream 104 MB, the mod's own bundle 10 MB.
Six of the compiled textures were 33.5 MB each, about 200 MB in all: the levels' skies, 4096 by 1024 in
`R16G16B16A16F` (uncompressed 16-bit floats), as `convert_environment.py` writes them. Five were the same sky.

- [x] One shared copy (the user asked, 2026-12-19). The sky `skydome_map_3493e283`, the specular map
  `global_specular_map_153eee00` and the diffuse map `global_diffuse_map_8863cee9` were the same file, byte for byte,
  in all five levels' `environment/textures`. Each is now once, in `levels/mini_missions_v1_port/environment/textures`
  (the Content links the whole `levels/mini_missions_v1_port` folder, so the editor finds it), and the five
  `.shading_environment` files point there. The 30 per-level files are gone. `convert_environment.py` still writes a
  level's own copies, so a level converted again needs the same change.
  The estimate was 142 MB less, from the compiled sizes. The rebuild was 22 MB less (levels bundle 315 to 293 MB,
  about 407 MB in all): the bundle is compressed, and a sky takes about 5 to 6 MB of it. So the skies aren't what
  makes the mod big; the game assets the levels use are. More than half of the bundled units are only for Wheat and
  Chaff, Black Powder and Man the Ramparts. The user chose to keep those three in the build (2026-12-19).
- [ ] For the user in the editor: reload each level's environment before saving it, or the save writes back the old
  paths. Then the sky and the lighting look the same in the game. Done for Well Watch and Waterfront (2026-12-19).
- [ ] To try: Vermintide 2's own HDR skies are `BC6H_UF16` (`skydome_military` is 5.6 MB with mips), about an eighth
  of `R16G16B16A16F`. Their sources are already BC6H, and there's no BC6H encoder on this machine. The SDK's texture
  compiler has NVIDIA's `nvtt.dll`, so it may compress a float source itself with `format = "BC6H_UF16"` and
  `apply_processing = true`. A build would tell. BC6H is lossy, so the skies need a look for banding. With the
  bundle's own compression it would save only a few MB a sky, not seven eighths of 33.5 MB.

## Release

- [ ] Right before release, publish the mod again as a new Workshop item, so Steam shows it as new (the user asked,
  2026-12-20). The item it has now is 3848609062. What names that id and needs the new one:
  - `mini_missions_v1_port/itemV2.cfg`: `published_id`.
  - Custom Missions' Workshop description, `custom_content/itemV2.cfg`: the Mission Mods link
    `https://steamcommunity.com/sharedfiles/filedetails/?id=3848609062`. Then a full upload of Custom Missions.
  - On Steam: the new item needs Custom Missions Support in its Required Items.
  - The game knows the levels by `<Workshop id>_<level>` keys, like `3848609062_waterfront`, so those change with it.
    Nothing in the repo names them.

## Status

All four levels are converted up to the user's steps (2026-12-01): for each, the nav mesh in the editor, then a test
run. Well Watch is checked by the user in the editor and the game (2026-12-02); only its missing Vermintide 1 sound is
left, which the user will take on separately. The levels are declared through the Custom Missions mod, with Vermintide
1's names, descriptions, pictures and loading screens. The five levels' volumes have Vermintide 1's types; each level's nav mesh needs generating again for
the nav tags. Wheat and Chaff, Black Powder and Man the Ramparts, which the user hasn't started on, are hidden from the
map (`hidden = true` in their `level.lua`) until they are (the user asked, 2026-12-13).

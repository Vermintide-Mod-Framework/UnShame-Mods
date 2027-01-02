# Working on the Vermintide 1 Mini-Missions

The mod makes Vermintide 1's short levels missions of Vermintide 2: Well Watch, Waterfront, Wheat and Chaff, Black
Powder and Man the Ramparts. The levels are converted with the Red Moon Inn's tools (`red_moon_inn/tools`), and their
flow with `port_flow.py`. What is still to do is in `PLAN.md`.

`CHANGELOG.md` lists what players notice on the released levels, Well Watch and Waterfront. Every change to one of them
adds a line there. An upload gives the lines above it their date.

| Level | Vermintide 1 package | Vermintide 1 level | Vermintide 1 environment | Level name here |
| --- | --- | --- | --- | --- |
| Well Watch | `resource_packages/levels/courtyard_level` | `levels/courtyard_level/world` | `environment/courtyard_02` | `well_watch` |
| Waterfront | `resource_packages/levels/docks_short_level` | `levels/docks_short_level/world` | `environment/docks_short_01` | `waterfront` |
| Wheat and Chaff | `resource_packages/levels/farm` | `levels/farm/world` | `environment/farm_01` | `wheat_and_chaff` |
| Black Powder | `resource_packages/levels/bridge` | `levels/bridge/world` | `environment/bridge` | `black_powder` |
| Man the Ramparts | `resource_packages/levels/city_wall` | `levels/city_wall_01/world` | `environment/city_walls_01` | `man_the_ramparts` |

## Converting a level

These steps convert one level without the user. The user is needed only at the end, for the steps only the editor or
the game can do, so those wait until the level is otherwise done.

Rules for every step:
- Commit and push after each step, on the branch the mod is on. Never force push.
- Once the user has opened and saved a level in the editor, never convert it again. Change its `world.level` in place.
  Before changing it, check that the editor's last save didn't bring back what was taken out. A save from an editor
  that had the level open from before does that.
- Don't build while the user is in the editor.
- Write what each step found or left out into the level's section below.

The tools:
- `port_flow.py` doesn't write the flow the game runs. The editor writes it when the user saves the level after
  generating its nav mesh (step 11), so the tool writing it too would save the user nothing.
- The sounds (step 7) and the materials of red units (step 5) are hand work for each level.
- Vermintide 1's Lua source, for the settings each level has there, is `Aussiemon/Vermintide-1-Source-Code`.

Steps for one level:

1. **Set up.** `vmb add-level mini_missions_v1_port <level name>`. Add the level to `LEVELS` in
   `scripts/mods/mini_missions_v1_port/mini_missions_v1_port.lua` and its folder's Lua files to the mod's package.
2. **Environment.** `convert_environment.py` with the level's package and environment, into
   `levels/mini_missions_v1_port/<level>/environment/<level>`. Start the fog from Well Watch's, with Vermintide 1's fog
   colour. Well Watch's fog is the remake's two height fogs, the lower one's falloff 262, and `volumetric_extinction` 0.
3. **Terrain.** Find the level's terrain unit in `convert_level.py`'s report. Vermintide 1's terrains are units of their
   own. If there is one, `port_terrain.py` makes it a Vermintide 2 terrain, which step 4 places with `--substitute`.
4. **Level.** `convert_level.py` with the package, level, level resource, shading environment and substitutes. Add
   `--nav-tag-volumes` with the level's `world_nav_tag_volumes.lua` decompiled from Vermintide 1's bundles, for the
   volumes' types. Read the report. Every unit left out goes into the level's section, with what the mission needs from
   it. Add the `--replace` options for the wood beams (see "Every level" below).
5. **Missing units and red units.**
   - Units the mission needs are ported with `port_unit.py`. These are objectives, things the flow uses, and anything
     players stand on. Use `--solid` for what players collide with, and a substitute so step 4 places them. Then convert
     again, since the level hasn't been opened yet.
   - Some units Vermintide 2 has only with `default_red`. For those (not the invisible ledge boxes), run
     `port_unit.py --materials-only`, then `set_materials.py` for the placements' `materials` and `MaterialSlots`.
   - A material Vermintide 1 made on a shader of its own (no parent) gets a Vermintide 2 material in
     `MATERIAL_SUBSTITUTES`.
   - A material whose parent Vermintide 2 doesn't have is made on the nearest Vermintide 2 parent. Put each texture in a
     slot of the same kind (colour, normal, mask, height). Find the slots from a Vermintide 2 material on that parent,
     and check each mask's channels against that parent's graph. A texture of the wrong kind in a slot makes the surface
     black.
   - Decoration Vermintide 2 doesn't have is listed, not ported. Scatter that is ported gets `--no-collision`. A unit
     with collision makes a hole in the nav mesh at each instance.
6. **Flow, triggers and stories.** `compiled_flow.py` to read the flow, then `port_flow.py`. Everything it leaves out
   goes into the level's section.
   - For each object the flow uses (wells, gates, barrels, carried items), check that its unit has Vermintide 1's unit
     data, extensions and unit flow. `port_unit.py` doesn't port these. The wells' and Waterfront's weak points' were
     written by hand from Vermintide 1's compiled unit.
   - A flow node of a kind `port_flow.py` doesn't know is added to it, from Vermintide 1's compiled words and a
     Vermintide 2 level that has the node.
   - A flow subroutine is added to `SUBROUTINES` when Vermintide 2 has its parts as script nodes. Otherwise it is left
     out and listed.
7. **Sounds.** Vermintide 1's banks don't load in Vermintide 2.
   - `port_sounds.py list` shows each event the level's emitters, flow and sound environments play, with its bank and
     positioning.
   - `search` finds stand-ins in banks the game ships.
   - `apply` replaces them from a map, kept with the level's notes, and prints the banks.
   - Pick a stand-in of the same positioning and kind. An emitter needs 3D. The kind is one shot or looping.
   - Add the banks to `wwise_dep` of the mod's package and of the Content's level package.
   - Dialogue lines are left as they are and listed.
8. **Game logic**, from Vermintide 1's source:
   - The terror events and random chunks the flow starts (`terror_event_blueprints.lua`) go into
     `<level>/terror_events.lua`.
   - Their hordes come from `conflict_settings.lua`. Grimalackt's Onslaught values are used on every difficulty where
     `onslaught.lua` has them. The terror events name Vermintide 2's hordes in place of Vermintide 1's.
   - The missions (`missions.lua`) go into `missions.lua`, with their texts from Vermintide 1's `localization/game`.
   - Pickups, surface material and locations (`level_settings.lua`) go into `<level>/level_settings.lua`, with the
     locations' texts.
   - A mechanic Vermintide 2 lacks is flagged in the level's section before a hook is written for it.
9. **Test-run setup in the Content.** This is outside the repo and listed in the level's section.
   - In `level_settings_mod_tools.lua`, the level gets `no_terror_events = false` and the merge of
     `<level>/level_settings.lua`.
   - The level gets `scripts/settings/terror_events/terror_events_<level>.lua`.
   - The Lua files go in `mod_tools.package`.
   - The merge loads the file with `require`, not the game's `local_require`. The editor loads the level settings too
     when it generates the nav mesh, and its Lua doesn't have `local_require` ("attempt to call global
     'local_require'", 2026-12-01).
10. **Check without the game.** `vmb generate mini_missions_v1_port` lists the files the mod uses from the Content.
    Then build the mod with vmb and read the whole output. Fix every compile error and warning about the level before
    going on. Then check the Lua files load. Every breed, horde, mission, flow event and location name they use must
    exist in Vermintide 2's source or the mod.
11. **Hand over to the user**, listing what only they can do.
    - In the editor: open the level and generate the nav mesh, with raster precision 0.15 and seedpoints on surfaces
      that don't connect. Add ledges where rats should climb, save, and check what the level's section lists for the
      editor.
    - In the game: a test run, and the log or screenshots of what is wrong.
    - After their save, check the save kept the flow, and take out again anything it brought back. Then read the test
      run's newest log and fix what it shows, level by level.

## Every level

### Units and the converter

- Vermintide 2 made the 4 m beams `generic_wood_beam_4m_01/02/03` again as uneven logs, so they don't match
  Vermintide 1's. Every level uses Vermintide 1's own beams, ported into the mod as
  `levels/mini_missions_v1_port/units/generic_wood_beam_4m_01/02/03`. They were ported with `port_unit.py --solid
  --vt1-materials` from `resource_packages/levels/courtyard_level`.
- Vermintide 2's `generic_wood_beams_01` material looks different, so the beams use Vermintide 1's. It is ported with
  its diffuse, normal and mask textures, and the three beams share it as `m_549b228b`. Its detail normal map is
  Vermintide 2's, as Vermintide 1's isn't DXT1 or DXT5. Its detail tiling is left out, since Vermintide 2's parent has
  no variable of that name.
- A conversion places the beams with `--replace
  units/architecture/generic/generic_wood_beam_4m_0N=levels/mini_missions_v1_port/units/generic_wood_beam_4m_0N` for
  each of the three. Without it, a conversion keeps Vermintide 2's logs.
- The converter keeps the poses Vermintide 1 gives units' nodes. Without them, bot jump assists land in the air and
  ledge boxes sit in their default places. `set_node_poses.py` sets them in a level in place.
- Vermintide 1's ledge unit has its boxes about 1 m further forward than Vermintide 2's when the level doesn't pose
  them. `convert_level.py` gives each unposed box Vermintide 1's place (`VT1_DEFAULT_POSES`).
- Vermintide 1 gives some meshes only a shadow material, `default_shadow` or `shaders/shadow`. Vermintide 2's own ferry
  uses `shaders/shadow` too. `port_unit.py` hides these meshes and makes them cast the shadow, as Vermintide 2's units
  do, and gives them no collision. `fix_shadow_meshes.py` fixes units ported before the tools knew this.
- `port_unit.py` ports a material's variables, not only its textures. Without them, a material gets the values of
  Vermintide 2's parent.
- `port_unit.py --mesh-solid` makes a unit collide by its meshes' own triangles, where a convex hull would close it
  off.
- `port_unit.py --vt1-collision` gives a unit the hulls, capsules, boxes and blocking meshes it has in Vermintide 1, as for a tree.
  It leaves out the shapes of the template `character_trigger`, which only notice who walks through leaves. Wheat and
  Chaff's `town_veg_tree_medium_02` had one that blocked, 6.7 m wide, until 2026-12-29.
- `port_unit.py` finds a material or texture in other bundles when the level's doesn't have it. `port_terrain.py` does
  the same for textures.
- `port_unit.py --animation` ports a unit's simple animation, which its flow plays. `--visibility-group` ports a group
  of meshes its flow shows or hides. The flow itself is written by hand.
- `port_unit.py` can't read skinned units.
- Vermintide 2's raw terrain images have their rows the other way along y than Vermintide 1's compiled samples.
  `port_terrain.py` turns the terrain north to south for that.
- A terrain's blend map says which ground texture shows where. The end of Vermintide 1's compiled terrain unit names it,
  and `port_terrain.py` takes it from there (2026-12-29).
  - Before that, the blend map was made from the cells' ground types, read in the wrong order. The red layer was left
    out, so the base showed there. Red and blue were also swapped: Vermintide 2's raw blend maps are blue, green, red
    and alpha, though their `.texture` says `R8G8B8A8`.
  - All the mini missions' terrains have Vermintide 1's maps since then. Stromdorf's still have the old kind and stay as
    they are: the user doesn't want Stromdorf changed (2026-12-29).
  - The layers' ground types are Vermintide 1's too. The cobblestones of the blue layer are `water`, and Waterfront's
    base is `stone_wet`.
  - The editor changes a blend map a little when it saves the level, in the 4 by 4 blocks where layers mix. It isn't
    hand painting.
- The mini missions' terrains use Vermintide 2's `shaders/honduras_terrain_3_blend_simple` (2026-12-29). It blends the
  layers with Vermintide 1's formula: a layer shows first where the base is low, as moss does between cobblestones.
  - They used `shaders/honduras_terrain_3_blend` before. It only adds to a layer by the layer's own height, which it
    reads from the red channel of a texture. The textures it was given were Vermintide 1's metalness and ambient
    occlusion, with nothing in red. So a layer only showed where it was painted at almost full strength.
  - Vermintide 1 has two terrain shaders. In Well Watch's, Waterfront's and Black Powder's, the blue layer is water:
    the ground under it, smooth, darker and partly metallic. Vermintide 2's shader can't make one layer metallic, so
    the blue layer has a darkened copy of the cobblestones, `water_df`.
  - To check a terrain's blend, draw the layers with the shader's formula. The strongest layer in the blend map doesn't
    say what shows.
- `port_flow.py` leaves out a node that makes a particle effect the level doesn't have. A level with such a node
  doesn't compile.

### Flow

- Vermintide 1's strings don't have the names of the environment settings its flow blends to, so the converter named
  them by their hash. The game then crashes when the flow blends to one ("Failed looking up shading environment
  setting"). `convert_environment.py --vt1-level` names the settings from the level's flow.
- Networked booleans keep Vermintide 1's "wait for manual create". Vermintide 1 keeps the input's name as a hash the
  strings don't have. Without it, a networked boolean creates its state when it spawns, before the game has the object
  sets. The flow's object set calls then fail.
- `port_flow.py` converts the stories' timed events. `port_flow.py --story-events` adds them to a level in place, with
  their connections and the stories' Played and Stopped connections.
- A Networked Story node reads the story's id from its StoryId input. Without a connection there, the level crashes
  when it starts ("bad argument #1 to 'length'" in `NetworkedFlowStateManager.flow_cb_has_played_networked_story`). A
  story node's story id output is word 8 of a Vermintide 1 story node, and Vermintide 1's instance id type is 10.
  `--story-events` links each story node's StoryId to its Networked Story node, as stock levels do.
- In Vermintide 1, the source of a Trigger Dialogue Event node is the touching unit of a trigger. That is node type 35,
  at the start of the trigger's memory. `port_flow.py` reads it. Without it, the game logs "Calling
  flow_callback_trigger_dialogue_event without passing unit". `port_flow.py --fill-values` adds the connections a level
  is missing.
- A level unit can have outputs of its own, such as the boat's and the coach's `number_of_sockets_occupied`.
  `port_flow.py` doesn't connect them. Its report lists each one, and each subroutine out event it leaves out. In Black
  Powder and Wheat and Chaff, the count comes from the game's Occupied Sockets Query node, connected by hand. Without
  it the count was always 0, so neither level could end (2026-12-30).
- `render_static_shadows` and the levels' Wwise state groups are left out of every level's flow. Vermintide 2 has
  neither.

### Volumes

- `convert_level.py` gives each volume Vermintide 1's type. A volume left as `default` does nothing its type does.
  `volume_types.py` (`red_moon_inn/tools`) sets the types in a `world.level` in place.
- Mover blockers (invisible walls) come from the collision each compiled level has for them. Well Watch has 16, Black
  Powder 25, Wheat and Chaff 17, Waterfront 20 and Man the Ramparts 22.
- One in each of Well Watch, Black Powder and Wheat and Chaff is `mover_blocker_inverted`, which keeps players inside
  it. In two of them it is the volume named `mover_blocker`.
  - They don't stop enemies that walk or climb, and the generated nav mesh goes through them. An enemy that is staggered
    or falls does collide with them (`filter_ai_mover`).
- Nav tag volumes and damage volumes come from each level's `world_nav_tag_volumes.lua` in Vermintide 1's bundles. They
  are the `NO_SPAWN` volumes, where enemies don't spawn, and the nav layers the flow turns on and off. Those are
  Waterfront's 20 to 28, and layer 20 in Well Watch and Man the Ramparts. The kill and death volumes become
  `damage_volume`.
- The shipped `world_nav_tag_volumes.lua` files match the released source code's, but for Waterfront's. It doesn't have
  `volume_warehouse_tunnel_insta_kill_ai`.
- The locations, `start_area` and the sound volumes stay `default`, as in Vermintide 2's own levels. The flow and the
  game's scripts use them by name.
- Generating the nav mesh bakes the nav tags and writes the level's `world_nav_tag_volumes.lua`.

### Pickups and secrets

- Each pickup spawner keeps Vermintide 1's data, a true or false for each pickup it may spawn. Vermintide 1's spawner
  unit has the same defaults as Vermintide 2's for every pickup both have, so the data means the same.
- Vermintide 2's concentration potion (`cooldown_reduction_potion`, on by default) is turned off on the spawners that
  allow neither of Vermintide 1's potions. That is 178 spawners in the five levels.
- Vermintide 1's only secrets on these maps were lorebook pages, 2 a run, from 10 to 34 spawners a level. Vermintide 2
  has no lorebook pages, so they spawn nowhere.
- Every lorebook page spawner can spawn a painting scraps pickup instead (`painting_scrap = true`, in the editor's and
  the game's script data). Each level's settings spawn 3 a run on every difficulty, as Vermintide 2's maps do.
  `convert_level.py` does the same for a level converted again.
- A scrap always counts toward the "collect painting scraps" quests. The per-map and overall counts, which unlock the
  paintings, only count on the game's own maps (`UnlockableLevels`). Custom Missions puts a custom level in
  `UnlockableLevels` while a scrap pickup is recorded, so the scraps count toward the painting achievements too.
- Each level's settings have `loot_objectives = {}`, so the mission panel shows its scrap counter.

### Conflict directors

- Vermintide 2's default conflict director placed a boss patrol in Well Watch, and the game crashed ("Missing spline:
  nil", 2026-12-01). The level has no patrol routes.
- Vermintide 1 ran Well Watch, Waterfront, Wheat and Chaff and Black Powder with `event_level_with_roaming` (no pacing,
  no bosses). It ran Man the Ramparts with `city_wall`, which has its own pacing and bosses at its hand-placed boss
  gizmos.
- Well Watch and Man the Ramparts have their director in their `conflict_settings.lua`, as
  `vt1_event_level_with_roaming` and `vt1_city_wall`. Each picks it in its `level_settings.lua`. Their breeds are
  worked out as the game does for its own directors. Their specials, roaming, packs and hordes are Vermintide 2's
  defaults, as Vermintide 1's were its defaults.
- Waterfront, Wheat and Chaff and Black Powder use the game's default director. Their `boss_spawning_method` is
  `"bypassed"`, so the game places no random bosses or patrols. The user chose it for Wheat and Chaff (2026-12-29), which
  has no patrol routes, and for Black Powder (2026-12-30). Loot rats are still placed.

### Content setup for test runs

Test runs don't load mods, so each level needs changes to the Modding Tools Content, outside the repo. They are made by
hand, and a Steam update of the Content undoes them.
- Without terror events, a test run stops at the first random main path event (`TerrorEventBlueprints[level_key]` is
  nil in `terror_event_mixer.lua`). `vmb add-level` registers a level with `no_terror_events = true`.
- `scripts/settings/dlcs/mod_tools/level_settings_mod_tools.lua` sets the level's `no_terror_events = false`. It merges
  the level's `level_settings.lua` into `LevelSettings.<level>`, after the level's entry. Without it, no pickups spawn.
- `scripts/settings/terror_events/terror_events_<level>.lua` adds the level's missions to `Missions`. It returns its
  terror events as `{ terror_events, weighted_random_terror_events }`, which the game unpacks. The levels'
  `terror_events.lua` return their two tables by name, so these files turn them into that list.
- `resource_packages/dlcs/mod_tools.package` lists those Lua files and the level's `terror_events.lua`, which the game
  needs at boot, before the level's own package is loaded.
- The level's banks go in the Content's `resource_packages/levels/mini_missions_v1_port/<level>.package`.

### Download size

- The sky `skydome_map_3493e283`, the specular map `global_specular_map_153eee00` and the diffuse map
  `global_diffuse_map_8863cee9` were the same file in all five levels. Each is once, in
  `levels/mini_missions_v1_port/environment/textures`, and the five `.shading_environment` files point there. The
  Content links the whole `levels/mini_missions_v1_port` folder, so the editor finds it.
- `convert_environment.py` still writes a level's own copies, so a level converted again needs the same change.
- The skies are 4096 by 1024 in `R16G16B16A16F`, uncompressed 16-bit floats, as `convert_environment.py` writes them.
  Each is 33.5 MB compiled, but the bundle is compressed, and a sky takes about 5 to 6 MB of it.
- The game assets the levels use are what make the mod big. The build was about 407 MB in all (2026-12-19). More than
  half of the bundled units are only for Wheat and Chaff, Black Powder and Man the Ramparts. Those three are kept in the
  build.

## Well Watch

### Level and units

- The level is `levels/mini_missions_v1_port/well_watch/world`, made with `vmb add-level`. It has 2909 of Vermintide
  1's 2920 units, 16 particle effects and 34 volumes.
- The terrain is Vermintide 1's terrain unit `2a8e5fd329b60bd9`, at -8.00 0.75 -11.00. It is 128 by 128 samples over
  75 m. `port_terrain.py` made it `levels/mini_missions_v1_port/well_watch/terrain/well_watch_terrain`, with Vermintide
  2's three-layer terrain material (`shaders/honduras_terrain_3_blend`).
- The compiled terrain has no holes to carry over. No cell has PhysX's hole material, its samples' material bytes are 0
  to 3, and the flags after the samples are the same as in dwarf_fest's.
- The scatter is all 20 pools, 2374 instances, in groups of the units they were painted on. 2149 are on the terrain.
  15 pools are Vermintide 2's brushes. The other 5 are ported (`levels/mini_missions_v1_port/well_watch/scatter`), with
  Vermintide 2's grass parent `shaders/env_veg_foliage_grass` in place of their own parent, which Vermintide 2 doesn't
  have.
- The 5 ported scatter units have no collision, as Vermintide 2's brushes have none. With a mesh actor, the nav mesh
  generator made a hole at each instance.
- The first well (`e1cc65027d8e3293` at 11.25 24.42) is ported as `levels/mini_missions_v1_port/well_watch/units/well`.
  Its two meshes are on their nodes. 7 of its 9 materials are Vermintide 2's, and the roof's shingle material is
  ported. Its water is Vermintide 2's `units/materials/d/drachenfels_water_01`, since Vermintide 1's is made with its
  own water shader. Players collide with the convex hull of its main mesh.
- The second well (`6eaf53736184d337` at -19.00 -7.23) is ported as
  `levels/mini_missions_v1_port/well_watch/units/well_02`. Two of its materials are ported, one with a texture that is
  only in other levels' bundles.
- Three units Vermintide 2 has only with `default_red`: `tunnels_rock_floor_01_1`, `tunnels_rock_shape_04_1` and
  `tunnels_segment_small_curve45_01_1`. Their placements use materials in
  `levels/mini_missions_v1_port/well_watch/materials`.
  - The shape rock's is Vermintide 1's, ported with `port_unit.py --materials-only`.
  - The other two were made by hand, because their Vermintide 1 parents aren't in Vermintide 2.
  - The floor rock's is the material of the rocks next to it (`forest_rock_boulder_01_moss`, parent
    `env_topdown_moss_unique`). It has the floor rock's own normal map from Vermintide 1 in its unique normal slot
    (`texture_map_2ec31fb6`), the slot Vermintide 1's material had it in. The shape rock's parent doesn't fit the floor
    rock. That parent draws its top layer wherever the surface faces up, so the floor rock showed only mud wall.
  - The tunnel piece's is Vermintide 2's blend of its tunnel wall into mud on top
    (`blend_top_tunnels_mud_wall_02_to_tunnels_mud_floor_01_world_scale`), with Vermintide 1's `tunnels_mud_wall_01` and
    `tunnels_mud_floor_01` textures.
- Left out: a unit of unknown name, `99b819ab7654c2eb` at 27.04 -5.06, and
  `units/architecture/backdrops/backdrop_house_13` at 77.37 9.37. The potion rack trophies (`trophy_potion_rack_t1` to
  `t3`) aren't needed.

### Light and fog

- The environment `environment/courtyard_02` is converted to
  `levels/mini_missions_v1_port/well_watch/environment/well_watch`, with Vermintide 1's light probes and sky. The sky is
  decoded from RGBM to 16 bit floats.
- The camera, fog and ambient light are those of Vermintide 2's remake of Garden of Morr
  (`environment/holly_cemetery_01`, `--remake`). The sun and sky are Vermintide 1's. Vermintide 1's fog colour is made
  as bright as the remake's.
- The fog is the remake's two height fogs, which end 44 m up, so the sky shows through. Uniform fog
  (`volumetric_extinction`) covered the building and the sky, so it is 0.
- The lower height fog's falloff is 262 instead of the remake's 523.899. That makes the fog at the ground about 1.6
  times the remake's. It is set by eye in the shading environment, not by the converter. The editor shows a change to it
  only after the mod is built.

### Navigation

- Raster precision is 0.15. At 0.1 the spawn zones had 67,907 spawn positions, over the 65,536 constants LuaJIT allows
  in a file. At 0.15 they have 10,177. Vermintide 1's had 8,083.
- After generating a nav mesh, save and reload the level before generating the spawn zones. The Path Generator loads the
  compiled mesh as well as the new file, and the mesh is compiled when the level is saved. Otherwise the spawn zones
  cover the old mesh too.
- Without `world_spawn_zones.lua` the game stops loading the level with a Lua error ("Cant get .../world_spawn_zones",
  in `enemy_package_loader.lua`).
- Some seedpoints were moved onto the nav mesh, and some beams widened, so that rats have nav on them.
- `world_nav_tag_volumes`, `world_smartobjects` and `world_spawn_zones` are in the package's `lua`, as the Red Moon
  Inn's package has them.
- The nav mesh reaches past the play area to the south and south-east (backdrop houses, quays), where Vermintide 1's
  didn't. It's left as it is.
- 8 of Vermintide 1's hidden spawners (`spawner_invis_directional` 3, 11, 13, 14, 16, 19, 20 and 21) were 0.5 to 2.9 m
  off Vermintide 2's navmesh. Each is moved to the nearest navmesh.
  - An enemy that appears with no navmesh within 20 m below is killed at once. One with navmesh below falls to it.
  - Specials that find no hidden place on the navmesh fall back to a hidden spawner, whatever its id. Globadiers died on
    spawn at two of the old places, and the waves' rats at two others. Chaos warriors stood where they appeared.
  - The `well_watch` suite's "hidden spawners" scenario logs and checks them all.

### Terror events

The terror events are in `well_watch/terror_events.lua`. They start from Vermintide 1's and Onslaught's, and the
changes from those are below.

- The events are Vermintide 1's `courtyard_rolling_event`, `courtyard_specials_off` and `event_courtyard_extra_spice`
  from `terror_event_blueprints.lua`, and the random chunks `courtyard_events` and `courtyard_special_fun`. Vermintide 2
  has every step they use, and `count_breed` as `TerrorEventUtils.count_breed`.
- `courtyard_rolling_event` is written out in the file, with all the changes below.
- The terror events name Vermintide 2's hordes directly, so the mod adds none.
- Vermintide 1's `event_courtyard_extra_spice` horde is `event_extra_spice_small`, and `event_courtyard_extra_big_spice`
  is `event_extra_spice_large`. They have Vermintide 1's two variants with the same weights (25 and 2, 10 and 3), sized
  for each difficulty. The large one also has Vermintide 1's variant names (`plain`, `lotsofvermin`). On Legend, large
  is 22-24 clan rats and 3 stormvermin patrol leaders. Black Powder uses them too.
- Onslaught adds two rat ogre spawns next to the event's own in `courtyard_rolling_event`, on every difficulty, so the
  event has three. That is from trueg/vermintide-mod-pack, `mods/commands/onslaught.lua`, lines 1248-1338.
  Onslaught's bigger `event_courtyard_extra_spice` and `_big_spice` are not used.
- The event adds Chaos waves, elite squads and shorter waits, as Vermintide 2's Back to Ubersreik does with Vermintide
  1's levels. All of these are Vermintide 2's hordes, which have a size for each difficulty.
- After every third wave from `courtyard_vermin` comes a Chaos wave. It is `event_medium_chaos` after a big spice wave
  and `event_small_chaos` otherwise. There are 6 medium and 4 small.
  - The event waits for it until fewer than 3 marauders and 3 fanatics are left, or 20 seconds, as Horn of Magnus's
    door event does.
  - It comes from `courtyard_a_ambush` and `courtyard_b_ambush`, 7 spawners, all hidden. It doesn't come from
    `courtyard_vermin`, whose windows, gratings and manholes play animations marauders and fanatics don't have. They
    only have `spawn_idle`.
  - Event hordes use any spawner their ids name (`spawner_system.lua`). Pacing hordes send only clan rats and slaves to
    animated spawners. So Magnus gives its Chaos waves hidden spawners of their own.
- With each `event_large` (8) comes an elite squad: `plague_monks_small`, `storm_vermin_shields_small` and
  `chaos_warriors_small` in turn. The elite squads have every spawn animation.
  - The squads come from the ambush spawners, as the Chaos waves do. The `event_large`'s own spawners (`courtyard_a`,
    `_b`, `_c`) are ledges, a roof window, wall climbs and high invisible spawners. From those, 7 of 12 Chaos warriors
    got stuck: in the roof window, 20 m under the level from the ledge climbs, and on the roofs above the wall climbs.
    Clan rats and slave rats get out of all of them.
  - The `well_watch` suite checks that a Chaos warrior from each ambush spawner, and a clan rat and a slave rat from
    each rat wave spawner, reach the player.
- The `courtyard_vermin` wave that comes with each `event_large` is a big spice wave instead of a spice one. On Legend
  that is 22-24 clan rats and 3 stormvermin patrol leaders instead of 9-11 clan rats. Only Well Watch's event changes
  this, not the horde.
- Specials come from the specials director, on its own timing.
  - The director only spawns specials while the pacing's specials population is 1. Vermintide 1's event turned the
    pacing off (`control_pacing`, which sets it to 0). The event leaves that step out.
  - Turning the pacing on would also start the pacing's hordes, which come every 0 seconds with
    `PacingSettings.disabled`. So Well Watch has its own director, in its `conflict_settings.lua`. It is Vermintide 1's
    `event_level_with_roaming` with `HordeSettings.disabled`, which stops pacing hordes but not event hordes. Event
    hordes only take its compositions.
  - `HordeSettings.disabled` is a deep copy the game makes when it loads, before mods add hordes. A horde the mod added
    would crash the first event horde (`horde_spawner.lua`, "attempt to index a nil value"). The terror events only name
    the game's hordes, so this doesn't happen.
  - Vermintide 1's `courtyard_specials_off` still pauses specials for the event's first 40 seconds.
- Waits after waves are shorter. 40 seconds become 20, and 80 and 90 become 30. The remakes wait 10 to 30. The Rat
  Ogres' 120 is kept.
- More rats can be alive when the next wave comes. The event's conditions allow 14 clan rats instead of 8, 10 slaves
  instead of 4, and 2 more stormvermin patrol leaders (3, 4 and 5 instead of 1, 2 and 3).
- The waits count only the event's enemies (`count_event_breed`, as Vermintide 2's events do). The enemy recycler's
  spawns don't count. In a Champion game the recycler spawned 15 clan rats and 2 marauders outside the courtyard, 40-55
  m from the players, which stood there for the rest of the game. Every rat wait ran its full length. Why those roamers
  stand still is not known. It's left as it is.
- The stretches between the well objectives are fuller.
  - The fixed delays before each well objective are 3 seconds instead of 8. The 15 seconds after each
    `courtyard_crescendo_pause` are 5.
  - Each spice wave from `courtyard_vermin` came twice in the same step in Vermintide 1, from 2 more spawners picked at
    random. The second one is dropped. With it, a Legend game had 58-68 clan rats at once in the first half and was lost
    at the second well objective.
  - Each half of a stretch comes as one wave. The halves run from an objective's end, the event's start or the Rat
    Ogres to a `courtyard_crescendo_pause`, and from there to the next objective or the Rat Ogres. The Rat Ogres count
    as the end of a half.
  - All of a half's rat waves and Chaos waves spawn at once. Then one wait holds until all of their waits' conditions
    are met, for at most their lengths added together.
  - The waits right after an objective's end, and the waves inside the objectives, stay as they are.
- When the second well objective ends, a boss comes, out of sight, and the waves go on. It is one of Vermintide 2's four
  main bosses at random: Rat Ogre, Stormfiend, Bile Troll or Chaos Spawn.
- `generic_specials_fun_a` and `_b` send 2-3 globadiers or 1-2 ratling gunners from hidden places. They are
  `spawn_special` steps with the amount as `amount`, which spawn them where the specials director would. Vermintide 1's
  were `spawn` steps with the amount as `{ 2, 3 }`. Vermintide 2's `spawn` ignores that, so each spawned one, at the
  event's origin.

### Missions and the wells

- The missions are `courtyard_defend` ("Stand Your Ground"), `courtyard_defend_well_a` ("Defend The Tenement Well") and
  `courtyard_defend_well_b` ("Defend The Burgher Mansion's Well"). They come from Vermintide 1's `missions.lua` and its
  English `localization/game`. `escape_wagon` is Vermintide 2's.
- Vermintide 1's hidden `well_watch_keep_wells_alive` mission counted its challenge. It is taken out with its mission
  unit and flow node. The achievements look at the wells instead.
- Vermintide 2 still has Vermintide 1's poisoned-well mechanics. `gameplay_skaven_overheat` has `target_type =
  "poison_well"`, with the same aggro and health.
- The wells have Vermintide 1's unit data: the same extensions, `level_object` hit and death reactions, `poison_well`,
  and no damage from players. They don't have `gwnavgenexcluded`, so that their roofs keep nav. The level sets their
  health, aggro and slots, as in Vermintide 1.
- The wells' flow (`well.flow`, `well_02.flow` and the editor's `.flow_editor`) is Vermintide 1's, read from its
  compiled unit. `lua_on_damage_taken` and `lua_on_death` send `damage taken` and `destroyed` to the level. `enable` and
  `disable` show and hide the health bar.
- The wells' data and flow are written by hand. Porting the wells again with `port_unit.py` would lose them.
- The wells' flow keeps whether the health bar is shown in a networked boolean (`subflow/networked_boolean`, state
  `health_bar`), as Vermintide 2's `courtyard_gate` keeps whether it is open. The host sets it on `enable`, `disable`
  and death. A player who joins later shows or hides the bar from it, as Vermintide 1 synced it.
- Vermintide 2's AI line of sight (`AILineOfSightExtension.has_line_of_sight`) is false for anything without a breed.
  Rats took the wells' slots but never attacked, since their attack needs `has_line_of_sight`. The mod hooks it. A
  `poison_well` target is seen when a ray from the rat hits nothing else, as for characters. Editor test runs don't
  load mods, so there the rats still don't attack.
- A slave rat's attack on a well is the state machine's `poison_well` state. Its timeline has `anim_cb_attack_finished`
  and `anim_cb_damage` but no `anim_cb_attack_cooldown`. On Champion and higher
  (`BreedTweaks.attack_finished_duration`), `BTAttackAction` ends only after both, so each rat poured once and stayed in
  its attack. Vermintide 1's attack ended
  on `attack_finished` alone. The mod sets `anim_cb_attack_cooldown` when a rat finishes an attack on a well.
- Checked with the `well_watch` suite on Legend (2026-12-02): with 4 and 12 slave rats, each rat with a slot hits a well
  about every 1.6 s. Clan rats leave wells alone (`perception_exceptions`), in Vermintide 1 too.
- A destroyed well's poison cloud is Vermintide 2's `units/gameplay/poison_wind/poison_wind`, which the level flow
  starts. Its data names `area_dot_damage_courtyard_well_hack`, which Vermintide 2 no longer has, and the game crashed
  without it. Vermintide 1's template, its poison cloud without an end, is in Well Watch's `game_tables.lua`. Custom
  Missions adds it and its network name from there. Editor test runs add it from there too (vmb's
  `vmb_level_data.lua`).
- The host turns a cloud on for the clients with `rpc_enable_area_damage`. Its handler calls the cloud's `enable`, which
  `AreaDamageExtension` doesn't have, so every client would crash when a well is destroyed. The mod gives it one that
  calls `enable_area_damage`.
- The game doesn't tell a player who joins later which clouds are on (`AreaDamageExtension.hot_join_sync` is empty). The
  host sends them the well clouds that are on.
- The cloud's units' data names the effect `fx/wpnfx_poison_wind_globe_impact_bigger`. A level package has to list it,
  as Vermintide 2's Fort's does, and the mod's package lists it. Without it the game crashed at the cloud's start
  ("Particle effect ... not loaded"). Its screen effect is in `breeds_common_resources`, which the game always loads.
- The three locations are `location_courtyard_leftwell`, `_rightwell` and `_courtyard`, which the flow registers. They
  are in `well_watch/level_settings.lua`. The game makes its network list of locations from it in test runs, and Custom
  Missions adds them to it in the game. Their names, "Tenement's Well", "Burgher's Mansion Well" and "The Courtyard",
  are the mod's texts.
- The pickups and surface material are Vermintide 1's, in `well_watch/level_settings.lua`. Healing is 10 on Recruit, 8
  on Veteran and 6 from Champion up. There are 4 ammo, 4 potions and 6 grenades on each. Vermintide 1's lorebook pages
  are left out.

### Flow

- `port_flow.py` wrote the level flow into `world.level` as the editor's flow graph, with the trigger by the coach. It
  has 182 nodes and 216 connections. The graph is laid out to be read: a row for each event that starts something, in a
  group titled after it.
- Left out: the golden dice and the challenge counter (`flow_callback_increment_goal_mission_data_counter`), which
  Vermintide 2 doesn't have. The two sound sources the gate's breaking turns on became `wwise_source` units with no
  flow.
- The two `level_mix_courtyard` Wwise state nodes and turning on the object set `flow_leave` are left out. They stop the
  game or log an error and do nothing. Vermintide 2 has no such state group, and `flow_leave` is empty in both games.
  Vermintide 2's editor leaves empty sets out of the level. A save from an editor that had the level open from before
  puts them back.
- Which of a compare node's five outs is which was not known when Well Watch was ported. Well Watch's one compare node
  fails the level when the count of destroyed wells is 2, the most it reaches, which equal and greater-or-equal both do.
- The intro camera flyover is the story the flow plays at the start, Vermintide 1's story 1. It moves and turns
  `cutscene_camera_1` over 16 seconds. Its format was found by compiling stories of known keys with the Vermintide 2
  SDK.
- Vermintide 1's other story, `open_gate`, is left out. Nothing in the flow plays it, and its curves point at a unit
  that can't be right (a coop spawn point).

### Sounds

- Vermintide 2's Wwise metadata still lists Vermintide 1's Well Watch bank (`level_well_watch_v1`), but neither the
  Content nor the game's bundles have it. The level's emitters and flow use Vermintide 2's sounds instead.
- The outdoor sound environment (`ambience_courtyard_outside_after_rain`) is `ambience_night_city`
  (`level_sound_share`).
- The houses' (`ambience_interior_courtyard`) is `amb_ussingen_house` (`level_ussingen`, a town's houses at night).
- The atmosphere emitter is `Play_ambience_magnus_exterior_blend`. The distant battle emitter is
  `Play_ambience_magnus_distant_explosions`. The allies and enemies awakening is
  `Play_ambience_magnus_random_distant_invasion_part_1`. All three are the Horn of Magnus remake's
  (`level_magnus_tower`).
- The poisoned wells are `Play_emitter_cemetary_poison` (`level_cemetary`). The gate's explosion is
  `Play_bell_pvp_gate_explosion` (`level_shared_pvp`).
- The 10 interior and exterior crossfade emitters are cleared, as they only blend Vermintide 1's two ambiences.
- The banks, with the shared ones the level's other sounds are in (trees, insects, torches, birds, dogs, music), are the
  `wwise_dep` of the mod's package. For test runs, they are also in the Content's
  `resource_packages/levels/mini_missions_v1_port/well_watch.package`.
- The Wwise state group `level_mix_courtyard` is left out, since Vermintide 2 doesn't have it.
- The flow's dialogue lines and `courtyard_time_running_out_while_getting_ready_for_skaven_attack` are ported from
  Vermintide 1 (see "The levels' voice lines and missing sound").

### Test suite

- `scripts/mods/mini_missions_v1_port/tests/well_watch.lua` is a suite of the Developer Tools mod's test runner
  (`dev_tools`). The mod adds it when that mod is loaded. Run it with `/test well_watch`, or
  `dev_tools/tools/run_tests.ps1 -Suite well_watch`.
- It has the end coach's scenarios (see "The escape coach").
- Not On Your Watch has two scenarios, which start and end `courtyard_defend` from Lua. The first one runs before any
  rat attacks a well, and has to count it. The last one destroys a well, and must not. A second destroyed well would
  lose the level.

## Waterfront

### Level and units

- The level is Vermintide 1's `levels/docks_short_level/world`. It has 6433 of 6437 units, 63 of 67 particle effects,
  88 volumes and 19 object sets.
- Left out: the particle effects `fx/slow_local_fog_small_02` (x3) and `e936f0f546e41d3b`, four kinds of scatter units
  of unknown names (82 instances), and 16 volumes whose names aren't known.
- A flow node made the effect `e936f0f546e41d3b` 0.5 s into the warehouse cave-in, at -41.09 15.83 2.45, with the
  ravine rumble sound. The node is taken out. The cave-in has its sound but no effect.
- There are two terrains, `5201a6e809d9e22e` (128 m, 256 samples, at 52.18 -17.03) and `59e02a0e17a42887` (64 m, at
  -18.78 -13.38). They are ported as `waterfront/terrain/waterfront_terrain` and `waterfront_terrain_02`. Most of the
  level's scatter (brick, pebble and hay brushes) stands on them.
- Units Vermintide 2 doesn't have are ported in `waterfront/units`. Their names in Vermintide 1 aren't known.
  - `town_walkway_ext_02`, solid.
  - The harbour water (`45fa9a6bf22a9575`), ported as `harbour_water`. It is flat at -4.76, with Vermintide 1's material
    on Vermintide 2's `shaders/water/basic_water_no_op`.
  - The ship by the docks, two backdrop pieces (`unit_4208bc71`).
  - Quay wall pieces (`unit_4f7b2374`), solid.
  - Six flat pieces in a row at -5.00 by -12 to -47 (`unit_bef48e88`).
  - A large building block at -41.21 12.49 (`unit_f645a76a`). It collides by its meshes' own triangles, as a convex hull
    would close it off.
  - The wooden scaffold frames (x4), Vermintide 1's, as `waterfront/units/tunnels_wood_scaffold_frame_01`
    (`--mesh-solid`). Vermintide 2's unit of that name is another model, 2 m taller. Its collision is one convex hull
    around the whole frame, so the nav mesh lay on top of it. Vermintide 1's collides by its beams.
- The harbour water's material values are Vermintide 1's. The first ripples are 4 by 2, the second 1 by 0.5 and the far
  ones 1 by 1. The waves are 10 m long and 0.1 high. Vermintide 1's `wave_params` is written as Vermintide 2's
  `wave_settings`. Vermintide 2's parent's own values give small ripples repeating every half metre.
- The harbour water is one mesh, `g_harbour_water`, in the unit's own space, with one LOD group and one physics actor.
  `merge_unit_meshes.py` merged Vermintide 1's seven meshes into it.
  - Vermintide 1 keeps each mesh's vertices relative to its own node, far from the origin. The compiler stores
    positions as half floats, relative to each mesh's node. The borders were 100 to 220 m from their meshes' nodes,
    where a half float has 6 to 12 cm steps. So each side was rounded differently, and the borders showed bright seams.
  - The compiler merges vertices that are the same, so both sides of an old border are the same vertices. The compiled
    mesh has 2721 vertices, and no two are within 30 cm of each other.
  - `weld_unit_meshes.py` moves meshes' corners onto each other and splits an edge where another mesh's corner sits
    partway along it. It wasn't enough for the water.
  - A gap of about 0.2 by 0.5 m is left at 90.2 10.0, between the shipyard's two water pieces.
- The pillar weak points (`f9502290384edf96`, x4) are what the mission "Break The Support Pillars" counts.
  - They have Vermintide 1's weak point mesh, the Screaming Bell's, with 10 health on every difficulty, as in Vermintide
    1. They have its health, death and hit reaction extensions. They don't have `GenericUnitDamageExtension`, which
    Vermintide 2 doesn't have.
  - Their material is rotten wooden beams, since Vermintide 1's is made with a shader of its own.
  - Their flow is written by hand (`weak_point.flow`). It sends `broken` and shows the health bar on `enable`. It hides
    the bar on `disable` and death.
  - Vermintide 1's hit sound and its `hot_joined`, which told players joining later that a pillar was broken, are left
    out.
  - Vermintide 2's `prop_destructible_pillar_01` and `_02` count their `break` events. The first plays the crack, and
    the second destroys the pillar and sends `destroyed`, which the level's flow counts.
  - Vermintide 1's weak point sends `broken` twice: once when a hit takes it to half its health or below, and again
    when it dies. `weak_point.flow` does the same. Its half-health check is built as Vermintide 2's destructible doors
    build theirs.
  - The game runs a hit reaction, which sends `lua_on_damage_taken`, only while the unit is alive
    (`GenericHitReactionExtension`). So a killing blow never reaches the half-health check. A weak point's death also
    goes through the check's Once node, so one that never got to half health sends both `broken` events when it dies.
  - A hit takes at most 5 off (`damage_cap_per_hit` in `weak_point.unit`). So a support always takes at least two hits,
    and the half-health `broken` comes from a hit, as Vermintide 1 meant it to. This cap is not Vermintide 1's.
- Red units: the mossy scaffold logs (x9) get Vermintide 1's material, which Vermintide 2 has
  (`blend_top_generic_wood_beams_rotten_01_to_forest_moss_02`). The tunnel end (x1) gets Well Watch's hand-made tunnel
  material (`waterfront/materials/m_b2b75e0c`), as Vermintide 1 gives both the same one.
- Most ledges had only some boxes posed: 25 of 141 posed all three. `set_node_poses.py` filled in the other 116 with
  Vermintide 1's default places.
- The four bot jump assists' landing points are set in the editor, within 0.22 m of Vermintide 1's.

### Light and fog

- The environment is `environment/docks_short_01`, with the remake `environment/holly_cemetery_01` as for Well Watch.
  No remake of the docks exists. Every one of the seven settings has Well Watch's lower fog falloff (262).
- A height fog's thickness is its density × (its top − the height) / its falloff.
- Vermintide 1's `default` fog is linear and full by 146.34 m (`fog_depth_range` 0 146.34, read from its bundle). Height
  fog densities of 0.083 and 0.345 would make the fog at the water (-4.76) 3 / 146.34 = 0.0205 per metre. That is 95%
  thick at 146 m, the rule `convert_environment.py` uses for the inn.
- The densities are two thirds of that, 0.055 and 0.23, about 0.0137 per metre at the water. The fog still thins with
  height. Every setting has the same fog.
- Vermintide 1's other settings have their own ranges: `shipyard_burning_1` 97.56, `shipyard_burning_4` 15,
  `deathzone_warehouse` 111, `bombdust` 4 to 219.51, and two unnamed ones 60 and 35. They aren't carried over.
- Vermintide 1's docks have an ambient tint of 2.0 in `default` and 1.0 in every other setting but the death zone, all
  neutral white (read from its bundle). The remake's tint (1.66 1.47 1.85, purple-blue) was made for Vermintide 1's
  cemetery, whose tint is 0.5.
- The ambient on screen is cubemap × tint × exposure. The cubemaps' (`global_diffuse_map`) average brightness, RGBM
  decoded as `(6 * rgb * a)^2`, is 0.00467 for Vermintide 1's cemetery, 0.00323 for its docks, and 0.00313 for the
  remake's baked one (16 bit floats).
- Waterfront's ambient is to the remake's as Vermintide 1's docks' (0.00323 × 2.0 × 0.2015) is to its cemetery's
  (0.00467 × 0.5 × 0.352). So `default`'s tint is 0.00313 × 1.66 × 0.045 × 1.584 / (0.00323 × 0.0258) = 4.44, neutral.
  The other settings have half that, 2.22. The death zone keeps 0.
- Vermintide 1 aims each docks setting's exposure lower than the cemetery's (0.352), and its settings differ from each
  other. Vermintide 1's own exposures don't work in Vermintide 2 (found on the inn), so only the ratio is carried over.
  Each setting's exposure starts from 0.045 × its Vermintide 1 exposure / 0.352, and is 0.64 of that.
  - `default` and `shipyard_burning_1` to `_3` are 0.0165.
  - `shipyard_burning_4` and `deathzone_warehouse` are 0.0386.
  - `bombdust` is 0.0149.
  - `death_zone`, the fade to black, keeps 0.001.
- Vermintide 1's `fog_color` is the colour the fog shows, a dark navy in the docks. Vermintide 2's is the fog's albedo,
  lit by the sun and ambient light. Waterfront's moonlight is about twice the remake's (0.0687 against 0.0300), so the
  fog came out pale over the distance and the lower sky.
  - `default`'s fog colour is 0.078 0.094 0.098, halfway between plain grey (0.09) and the scaled blue below.
  - Every other setting's fog albedo but the death zone's is the converter's, scaled by 0.0300 / 0.0687. There is no
    Vermintide 1 value to carry over here.
  - Vermintide 1 fogs its sky about as much as the cemetery, so the sky fog is left as it is.
- The local lights are left as they are. The tunnel lantern lights the arch less than in Vermintide 1. The other
  settings' fog colours are left as they are too.

### Flow

- The flow has 688 nodes, 14 triggers and 6 stories.
- `port_flow.py` learnt Vermintide 1's sequence, link unit and move unit nodes, and a compare node's other outs, for
  Waterfront.
- The barrel spawner group subroutine becomes Vermintide 2's Limited Item Spawner Group nodes, group
  `docks_warehouse_explosives`, pool 5.
- The 16 sound emitters the flow turns on play their event from a Wwise Trigger Event when turned on, instead of from
  the start.
- Left out: two subroutines (`9494c38dad0de345`) that make particle effects blink while players stand in two triggers,
  and set two networked booleans nothing reads. Turning off the emitters, the empty object set
  `warehouse_tunnel_lights` and the Wwise state group `level_mix_docks` are left out too.
- The 22 networked booleans have Vermintide 1's "wait for manual create". 17 are true and are created by
  `level_loaded`, and 5 are false. Without it, the sets that start on (`shipyard_exit`, `warehouse_exit`,
  `intro_ropeprotect`) started off.
- Six of the nine Trigger Dialogue Event nodes take their source unit from a trigger: `docks_intro`, `this_way`,
  `docks_first_warehouse_door`, `docks_first_warehouse_inside`, `docks_second_warehouse_door` and
  `docks_second_warehouse_inside`.
- Waterfront's flow ids are made from the mod's old name, `mini-missions-v1-port`. `port_flow.py --fill-values` on it
  takes `--level-resource levels/mini-missions-v1-port/waterfront/world`.
- The environment settings the flow blends to are named `shipyard_burning_1` to `_4` and `deathzone_warehouse`.
- A second drop-in trigger, `trigger_vt1_014`, covers the spot players can jump to before the shipyard starts. Its
  Touched goes into the same Once node. The relay after the drop-in starts the support mission straight away, with no
  1 s delay. Without these, a support broken before the shipyard started wasn't counted.
- The drop-in's dialogue line still takes its speaker from `trigger_vt1_1`, so it doesn't play when the new trigger
  fires first. It's left as it is.
- Players using movement abilities to get where they aren't supposed to be don't break any of the events (checked in
  the game, 2026-12-13).
- The bots' carry mode, which the warehouse turns on, is turned off by `docks_warehouse_stop_end_event` too. Before,
  only the end of `docks_warehouse_end_event` turned it off. When the warehouse collapsed before that, the bots kept it
  through the ferry, following the player furthest from the others and keeping their healing items. Vermintide 1 has
  the same gap.

### The ending

- The ferry's trip is the story `ferry`. Its timed events drive the ending.
  - `halfway` starts `docks_end_ogre_event`, the monsters.
  - `beforearriving` starts the boarding mission and turns on the ferry's ledges and collision.
  - `arrived` sends the boat `enable_level_end`.
  - Two names aren't in Vermintide 1's strings and were found by guessing: `beforearriving` and `bell_sound`.
- The ferry story node's Speed is 0.5, so the trip is 240 s. `halfway` is at 3 s of the story, so the monster event
  starts at 6 s. Boarding opens at 227 s. Both the editor's data and the game's are in `world.level`.
- Vermintide 1's ferry unit turned on an end level area in its own flow when it got `enable_level_end`. Vermintide 2's
  copy of the unit has the event with nothing connected to it. The level flow has an "End of Level Area" node on the
  ferry's unit instead. The ferry story's `arrived` enables it, and the relay that sends `disable_level_end` disables
  it.
- The node's values are Vermintide 1's ferry's: the node `c_ferry_lady_boat`, `left_back_down_extents` 4 9.5 -0.5 and
  `right_forward_up_extents` 5 -5 3. That is a box 9 by 4.5 by 2.5 m. The node's Debug event draws the box.
- As in Vermintide 1, the ferry starts 10 s after the second of the shipyard and the warehouse collapses
  (`docks_shipyard_collapse`, `docks_warehouse_collapse`).
- The ferry's hordes start with the ferry, from the delay node that starts the ferry's story (7 s, `4d1c7486`). In
  Vermintide 1 they waited for both areas' exit triggers, at (47.0, -20.9) for the shipyard and (2.8, -31.6) for the
  warehouse. Players could then wait for the ferry in the second area's exit and skip them. The exit triggers still
  start the waves between the areas and the volume that stops them.
- That delay node goes to the hordes' counter through a 10 s Delay node (`166038fc`), so the first horde comes 20 s
  after the collapse. The first start and every restart go through the same Force Terror Event node, so the wait is in
  the flow, not in the event.
- `docks_end_event` is the ferry's waves. It ends with `docks_end_event_done`, which the flow turns into the next start.
  It counts how often it has ended, and Vermintide 1 starts it again when the count isn't 3. At 3 the hordes stopped
  until the monsters were done. The compare node's Equal starts it too, so the hordes keep coming through the whole
  ferry trip.
- The monster event doesn't send `docks_end_event_done`. Since the hordes don't stop, that would start a second horde
  loop next to the first.
- The waves between the areas go on through the ferry trip, every 10 to 30 s, on top of the ferry's. The dock where the
  players wait is inside `volume_trigger_extra_spice_event_02`, which stops them only when every player is out of it.

### Terror events

The terror events are in `waterfront/terror_events.lua`. They start from Vermintide 1's eleven `docks_*` events, six of
them Onslaught's, and the changes from those are below. The level has no random event chunks.

- The hordes are Vermintide 2's. Onslaught's warehouse horde is `event_extra_spice_medium`.
- The shipyard's and the warehouse's waves are three waves each time the flow starts them, made as Well Watch's.
  - Each wave is an `event_large` with an elite squad: plague monks, shielded stormvermin and Chaos warriors in turn.
    Each has a medium spice wave after it.
  - The third also has a Chaos wave, `event_chaos_extra_spice_medium` and `chaos_berzerkers_medium`.
  - The Chaos waves have berzerkers instead of fanatics, as Vermintide 2's Whaling and Bogenhafen events do.
  - The shipyard's spice loop sends a stormvermin spice wave, then a Chaos raider one
    (`event_chaos_extra_spice_medium`).
  - The warehouse's escape horde has a spice wave and a small Chaos wave after it, `event_small_chaos` (marauders, some
    with shields) and `chaos_berzerkers_small`.
- The waits count only the event's enemies, as in Well Watch. A wait ends when fewer than 14 clan rats, 10 slaves, 4
  stormvermin patrol leaders, 3 marauders, 2 berzerkers and 2 raiders are left, or after 20 s. The escape's wait is
  15 s.
- The shipyard's spice waves come from the shipyard's spawners. Onslaught had them come from the warehouse's
  (`docks_warehouse_event`).
- The shipyard has one spawner, an invisible one whose only animation is `spawn_idle`. Marauders have it too, so
  everything comes from it.
- The warehouse's spawners are ledge climbs, a wall climb and pipe runs. Marauders and Chaos warriors can't use them or
  got stuck in them in Well Watch. So the warehouse's elite squads and Chaos waves name no spawners. The game then sends
  clan rats and slaves from any spawner, and the rest from hidden spawners 10 to 35 m from the players
  (`spawner_system.lua`).
- The events turn off the pacing's hordes with `control_hordes`, which leaves the specials on. `control_pacing` off sets
  the specials population to 0, and the specials director spawns nothing at 0. The pacing turns its hordes back on when
  it changes state, and its hordes come 50 s or more after they are turned on. So each wave turns them off again. The
  shipyard's and the warehouse's stop events turn them back on. The pacing's own states decide when specials come.
- `docks_extra_spice_event`, the waves between the areas, sends `event_extra_spice_large`. On Legend that is 22-24 clan
  rats and 3 stormvermin patrol leaders, or 8-9 and 6-7. The wait after each holds until fewer than 20 clan rats and 4
  patrol leaders are alive in the level, or 20 s.
- The ferry's waves are three each time. First `event_medium` with `event_extra_spice_small`. Then
  `event_medium_shield` with `storm_vermin_shields_small`. Then `event_small` with a Chaos wave, `event_small_chaos`
  and `chaos_berzerkers_small`. They name no spawners.
- The ferry's monster event sends specials first, as Well Watch's two bursts. 2-3 globadiers come at 6 s of the trip,
  and 1-2 ratling gunners at 60 s (`ratling_gunners_delay` 54). Both are `spawn_special` steps, which spawn them where
  the specials director would.
- Choosing between two events with `inject_event` goes by the event's seed, which the level's flow leaves at 0. It would
  pick the same one every time.
- The monsters come at 120 s, halfway (`monsters_delay` 60). There are three, one at a time. Each is a rat ogre,
  stormfiend, troll or chaos spawn at random, from a plain `spawn` step. Each next one comes 5 s after the last, once
  fewer than two are alive, or after 25 s. These are Onslaught's waits. The game always loads these four monsters, so
  the list can be in the file.
- A `spawn` step has no position, so the game puts the monster on the navmesh 8 to 30 m from the first player. Over the
  water that can be the harbour floor, which killed a monster before the floor had no navmesh.
- A Chaos warrior comes for each support broken in the shipyard and each barrel placed in the warehouse. The terror
  event `waterfront_objective_chaos_warrior` is not Vermintide 1's.
  - Two Force Terror Event nodes start it, from the `Changed` of the supports' counter and of the barrels' counter.
    These are the counters the missions count. The hot join counters don't start it, so a player joining doesn't bring
    more.
  - It is an `event_horde` of the level's horde `waterfront_chaos_warrior`, one Chaos warrior on every difficulty, in
    the level's `conflict_settings.lua`. It names no spawners and plays no horde music. The game sends it from a hidden
    spawner 10 to 35 m from the players as a horde enemy, which targets any player.
  - It isn't a `spawn_special` step. `spawn_special` puts its enemy on any hidden navmesh point 10 to 30 m away, roofs
    included (`SpecialsPacing.get_special_spawn_pos`), as a lone enemy. A lone Chaos warrior only takes a target within
    12 m (`detection_radius`, with `ignore_targets_outside_detection_radius`) or one that hits it
    (`pick_rat_ogre_target_with_weights`). Such Chaos warriors stood without going for the players. Specials go for the
    players from anywhere, as their own perception sees all of them.

### Bosses and patrols

- Waterfront has no boss events. Its `boss_spawning_method` is `"bypassed"`, the game's setting for that. The boss
  gizmos do nothing. Loot rats (rare events) are still placed.
- Patrols come from the level's terror events instead, along event routes.
  - `event_1` has 16 waypoints, starting at 87 18 7.29. `event_2` has 15, from -11 22 to 85.5 17.7.
  - `event_3` has 5, from 10.8 -49.9 to 20.6 8.1. `event_4` has 7, from 16.8 8.5 to 2.2 -51.1.
  - The waypoints are `event_waypoint` units with their `patrol_id`. Generating the paths in the editor writes them into
    `event_waypoints`.
- The routes are event routes, not boss routes. The game makes event and roaming routes ready when the level starts,
  but not boss routes. For a boss route, `spawn_spline_group` builds the route from the raw waypoints, which it then
  reads as boxed. That crashed the game ("attempt to call method 'unbox'" in `PatrolAnalysis.run`). The game's own
  terror events use event routes too (`terror_events_dlc_termite_3.lua`), with `spline_type = "event"`.
- `waterfront_boss_route_patrol` sends a patrol along `event_1` and `event_2`. The flow starts it at level start (the
  relay after `level_start_local_player_spawned`). It starts it again when the first area is done, through a Once node
  from both sequences that start `docks_shipyard_stop_event` and `docks_warehouse_stop_event`.
- `waterfront_second_area_patrol` sends a patrol along `event_3` and `event_4`. A counter that both areas' end sequences
  add to starts it at 2.
- Each patrol is a plain `spawn_patrol` step with one of `storm_vermin_shields_infront`, `storm_vermin_two_column` and
  `chaos_warrior_default` at random. These are the formations of the game's own patrol event
  (`terror_events_dlc_termite_3.lua`). The game loads their breeds for every run, as it does for all breeds a level's
  terror events list.
- The routes aren't one-way, so a patrol walks back and forth until killed. The game doesn't despawn terror event
  patrols for being far from players, so surviving patrols add up.
- `level.lua` has no `allowed_locked_director_functions.beastmen`. Beastmen directors can still be picked when the host
  has unlocked them, as in the game's own levels.
- Automatic boss placement crashes when it picks a patrol ("Missing spline: nil"). Only hand-placed events give a patrol
  its route.

### Navigation and spawners

- The fenced 2 m drop from the yard after the shipyard to the common area, at about (52.0, -21.1, 1.0) to (50.0, -21.1,
  -1.0), has a `bot_jump_assist`. The enemies' nav data has it as a ledge with a fence. Bots don't use the enemies'
  ledges.
- Bots only cross a drop through a bot transition. The game makes one when a player falls or jumps from within 2 m of
  the nav mesh, lands on it and drops no more than about 10.6 m. A hand-placed `bot_jump_assist` makes one too, with
  `jump = true`, so bots jump at its start. The nav layers the flow turns on and off don't cover the yard or this drop.
- The navmesh went down onto the harbour floor, inside the kill volume `volume_world_insta_kill_01` (z -8.5 to -5.6).
  Enemies that took a path along it died.
- The editor's generation (`sdk/core/gwnav/lua/gwnavgen.lua`) passes each volume of type
  `volume_types/gwnavexclusivetagvolume` to Gameware as an exclusive tag volume, which leaves no navmesh inside it. The
  harbour floor is the terrain, so it can't be left out unit by unit.
- `volume_nav_harbour_floor_exclusive` is such a volume. It covers the whole of `waterfront_terrain_vt1_3508`, 129 m
  square at the terrain's node and turned as it is, from z -8.25 to -5. It is in both the editor's volumes and the
  game's in `world.level`.
- The terrain's lowest point is -7.75, its node's height. Its heightmap's lowest samples are 0, and 40096 of its 65536
  cells are below -5. The lowest ground players use is above -5: pickup spawners go down to -4.5, and a hogtie respawn
  is at -3.8.
- When one of the `generic_insta_kill` volumes is registered in Waterfront, the host kills every hero inside it with
  `die("forced")` (`mini_missions_v1_port.lua`). This is custom code. The flow registers the volumes 4 s after each
  cave-in (`docks_shipyard_insta_kill`, `docks_warehouse_insta_kill`, `_2`, `_3`). The game's kill volumes never kill
  bots. A bot only asks to die when it is a local player, and `die` with `volume_insta_kill` moves a bot to the other
  players. A downed player already inside isn't seen walking in either.
- The editor's Umbra bake (`core/plugins/umbra_culling.lua`) gets the visible object sets and doesn't use them. It
  exports every unit of the world. So the units of the sets the flow turns on during the events are occluders from the
  start.
  - `shipyard_blockade` has five `generic_rubble_pile_large_01` and two `merchant_house_medium_roof_segment_8x4_02`,
    around 71 -18 12 and 88 14 9.
  - `warehouse_blockade` has nine `generic_rubble_pile_large_01`, scaled up, around -33 7 12 and -25 18 9.
  - `warehouse_cave_in` has `tunnels_segment_end_01` (11 by 14 by 10 m) at -40 17 -2.
  - The other units of those sets, and of the exit, ramp and no-entry sets, are not occluders.
- Vermintide 1's rubble pile and roof segment have no `occ_mesh`. Vermintide 2 added a box to both. The 14 rubble piles
  and 2 roof segments of the two blockade sets don't occlude, to match Vermintide 1. They are Vermintide 2's units with
  the script data `umbra_no_occ`, which the engine reads and stock levels set on single units.
- The tunnel end is one visible mesh in both games, and it is left as it is. Whether Vermintide 1's visible meshes
  occluded isn't known, since its compiled units' renderable flags show no bit for it.

### Missions, sounds and the rest

- The missions are "Raid the Warehouses", "Raid The Next Warehouse", "Break The Support Pillars" (4), "Bomb The Skaven
  Tunnel" (5), "Leave The Warehouse", "Return To The Ship", and Vermintide 2's `forest_ambush_wait_for_boat`.
- There are six locations with their names.
- Pickups: healing 11, 7, 6 and 6, 4 ammo, 3 potions and 4 grenades. The surface is `stone_wet`.
- The events of `level_waterfront_v1`, which Vermintide 2 doesn't ship, have stand-ins.
  - Rumble and shake are `Play_enemy_rumble_2D_exterior_debris`.
  - The tunnel warehouse is `Play_ambience_cemetery_skaven_tunnel_creaking`.
  - The boat's bell is `Play_emitter_forest_ambush_boat_response_bell` (Engines of War's remake).
  - The pillars' warp explosions are `Play_emitter_dwarf_pipe_explosion`.
  - The house and warehouse collapses are `Play_emitter_scaffold_collapse`.
  - The pillars' rumble is `Play_ambience_magnus_invasion_low_hit_rumble_single`, and its loop is
    `Play_amb_dwarf_ext_ravine_rumble`.
  - The night ambience is `ambience_morris_snare_outside_docks`.
  - The warehouses' sound environment is `amb_ussingen_house`.
  - The rest are Vermintide 2's own: fires, water, birds, dogs, the barrel explosion and the ship's sail.
- vmb's `resolve-sources` once read no level over 8 MB. Waterfront's is 14.7 MB. It was fixed in vmb.
- `/waterfront_objective shipyard | warehouse` completes an area, for testing Coordinated Assault alone. It is added
  only when the Developer Tools mod is loaded (`dev_commands.lua`). The host does what players would, through the
  game's own systems, so the level's flow counts it as in play.
  - `shipyard` hits each living weak point for 5 until it dies (`DamageUtils.add_damage_network`), so each sends both of
    its `broken` events.
  - `warehouse` puts the barrels the warehouse's barrel spawners put out into the open barrel sockets
    (`objective_entered_zone_server`, as the socket does when a barrel enters it). A socket's `num_open_sockets` starts
    at 0 and only goes down (`ObjectiveSocketUnitExtension`). So the open sockets are `num_sockets` minus
    `num_closed_sockets`.
  - An area collapses when the last living player walks out of its player check volume
    (`docks_shipyard_player_check`). `all_alive_players_outside` only checks on an exit, so an area completed from
    outside never collapsed. The command also fires the area's collapse event (`docks_shipyard_collapse`,
    `docks_warehouse_collapse`), which starts the 45 seconds.

### Test suite

- `tests/waterfront.lua` is the `waterfront` suite, run with `/test waterfront`. It checks that the hidden spawners
  have the navmesh where they put enemies. It checks that a clan rat from every spawner, and a Chaos warrior from every
  hidden spawner and the shipyard's, live for 15 s. The checks are in `tests/spawners.lua`, which Wheat and Chaff's
  suite uses too.
- Its enemies are kept from the game's despawn of enemies far from every player.
- The game's own kills (off the navmesh, kill volumes) are the enemy hurting itself, which `last_damage_data` leaves
  out. So the test reads `recent_damages`.
- Coordinated Assault is checked with the level's two terror events and a stand-in for the statistic. The test moves the
  deadlines closer instead of waiting: 40 s has to count, and 45 s must not.
- None the Wiser is checked with a patrol of one rat, which goes through the game's own update of a patrol up to where
  it notes its targets. Its broken path stops the update there. The test first waits until enemies can target the
  player, which the game doesn't allow for 5 seconds after a player spawns.
- The ending is checked from the two collapses, which have to start both terror events of Coordinated Assault and send
  the boat. The test plays the boat's trip ten times as fast, and keeps its monsters and waves from starting. Then the
  player is put in the boat's end area, and the level has to complete 3 seconds later.
- The run of 2026-12-17 found all 31 hidden spawners on the navmesh, and all 32 Chaos warriors lived. 7 of 91 clan rats
  died. Three came from animated spawners with no id off the navmesh, which the pacing hordes use. Four walked into the
  harbour, which the exclusive volume above is for.

## Wheat and Chaff

- The level is Vermintide 1's `levels/farm/world`. It has 3816 of 3820 units, all 15 particle effects and 65
  volumes. The other four are a water plane and three copies of units in the same place.
- The environment is `environment/farm_01`. It is the only one of the five levels in daylight, so it can't have the
  night cemetery's camera (`environment/holly_cemetery_01`). Its eye adaptation stops at a brightness of 0.003, and the
  whole screen was white.
  - The bloom's threshold and the emissive values are Against the Grain's (`environment/honduras_farm_lands_02`), whose
    sun is nearly the same. The eye adaptation's range is Against the Grain's (0.003 to 0.02) times 1.4, as the farm's
    sun is that much brighter.
  - The exposure, light and fog are matched to screenshots of the level in Vermintide 1. Their colours were measured
    before the tone mapping, against the same view in the editor.
  - The exposure is 0.034. In that view the eye adaptation is at its brightest limit, so the picture is 1.22 times the
    light.
  - Vermintide 1's fog is a blue grey, whatever the light, and glows with the sun's colour toward it (`fog_sun_blend`).
    Vermintide 2's fog is lit. The ambient light gives it the blue grey and the sun, through `volumetric_phase`, the
    glow. Its albedo, phase and the two volumetric multipliers are fitted to Vermintide 1's formula at every angle to the
    sun, in each setting (2026-12-29). With an even mix of the two lights the whole level was brown. With too little of
    the sun the side toward it was dim and blue, so the fit counts that side more, and takes the trees to shade a fifth of
    the sun in the fog.
  - The ambient map is warm, and Vermintide 1's shade is neutral, so the ambient tint is a little blue.
  - The two height fogs are together about 0.011 per metre at 80 m, where players are, and end at 140 m.
  - Vermintide 2 shades its fog with the sun's shadows up to `volumetric_distance`, and not farther off. It was 512 m, so
    the fog in front of the far redwoods was dark and they stood out against the sky. It is 64 m now (2026-12-30).
  - Fog as thick as Vermintide 1's at every distance, unshaded past 24 m, was tried too. The user didn't like it: the
    forest lost its blue haze and its sunbeams.
  - `ambient_tint_top_enabled` is on, which the user found better in the editor (2026-12-29). Surfaces facing up get
    Vermintide 1's ambient tint, and surfaces facing down a quarter of it. The fog gets the average of the two, so its
    colour is worked out from that.
  - The sun is 1.56 times Vermintide 1's. With less, sunlit ground was less than half as bright as in Vermintide 1.
  - The sky has Vermintide 1's tints and its fade into the fog, `skydome_fog_height_falloff` 0.254 and -1.71. That fade
    gives the blue between the clouds. The conversion had taken Vermintide 2's from `holly_forest_ambush_01`, and the sky
    was grey (2026-12-29).
  - Vermintide 1's sky shader draws a second layer of clouds, `skydome_cloud_map`, and the sun's glow on them.
    Vermintide 2's has neither. They are baked into `skydome_map_with_clouds`, made from `skydome_map_3493e283` and
    Vermintide 1's `skydome_cloud_texture_01` with its shader's formula. The clouds of that layer don't drift. The
    settings `default`, `86b8fbd5` and `f64cf6da` use it.
  - Both shaders show the sky map squared, times the tint and the cube of the intensity.
  - A sky 1.8 times as bright blew out the side toward the sun (2026-12-29). The bloom adds up five blurred layers of all
    that is brighter than its threshold, so a sky above it spreads over the trees. `bloom_tint` is a warm third, and the
    lens dirt is lower than Against the Grain's.
  - The light shafts are multiplied by the fog's albedo and the sun, so their strength is lowered to match.
- The terrain is `6cc7d7a44328c9cb`, 600 m with 1024 samples, ported as
  `wheat_and_chaff/terrain/wheat_and_chaff_terrain`. Its base is rock, the red layer is forest ground with roots and
  stones, the green is moss and the blue is a dirt path. The base's blend mask is left out.
- The nav mesh is kept to the play area by 12 volumes of `volume_types/gwnavexclusivetagvolume` around it,
  `volume_nav_edge_exclusive_01` to `_12` (2026-12-29). They follow the outline of Vermintide 1's mesh. Without them the
  mesh covered the whole 600 m terrain and the spawn zones had 245,548 positions, too many for LuaJIT to compile.
  With them there are 42,550 at raster precision 0.1. Vermintide 1's had 35,377.
- In Vermintide 1's flow, a node can have several numbers. `port_flow.py` keeps the first, but Vermintide 1's tables can
  name another. Three triggers lost their boxes this way, and two events their names, which became `00000000`
  (2026-12-29). The events were a Level Loaded, which registers the sack spawners, volumes and sounds, and
  `level_start_local_player_spawned`, which starts the intro. `port_flow.py` now looks at all of a node's numbers, and
  the level is fixed. Black Powder's flow still has one such event, whose hash is `c65b061c`. Its name isn't known.
- Units Vermintide 2 doesn't have are ported in `wheat_and_chaff/units`, named by their hashes.
  - Fence and wall pieces, all solid: `unit_8a52940e` x25, `unit_cb905301` x28, `unit_a9c34168` x11, `unit_99b819ab`
    x15 and `unit_764579f7`.
  - Flat pieces: `unit_11234263` x17, `unit_78c4ebf2` and `unit_58cb00dc` x3.
  - A tunnel piece: `unit_91477c1c`.
  - Those four had only the mesh that shots hit, which doesn't block players. They have Vermintide 1's own collision
    since 2026-12-29 (`port_unit.py --vt1-collision`). The tool now reads boxes, and meshes of Vermintide 1's `default` template, which block players too.
  - Backdrop trees and forest clumps: `unit_728206bf` x13, `unit_9c0e726d` x34, `unit_a20fec58` x3, `unit_2e02b8e0` x4
    and `unit_d053c891`. `port_unit.py` learnt a substitute parent whose slots have other names, for their foliage.
  - The elm `unit_2e02b8e0` has Vermintide 1's whole mesh. Vermintide 1 has no lower LODs of it.
- More of them were ported and added to `world.level` in place on 2026-12-29, after the user had saved the level.
  - Ferns: `unit_111a5adf` x8, `unit_cfe1dfc1` x9 and `unit_71af51a0` x3. With `unit_4a1afe44`, `unit_d3ca442f` and
    `forest_veg_fern_03`, they are also scattered. They have no collision.
  - Tree ferns of 4 m: `unit_abab54d5` x2 and `unit_fcc468ba`.
  - Giant redwoods of 82 to 92 m: `unit_96a060a8` and `unit_f3dc9d61` x3.
  - `tunnels_segment_wall_convex_02`, which was placed as Vermintide 2's nearest before.
  - The trees and the tunnel wall have Vermintide 1's own hulls (`port_unit.py --vt1-collision`), so a tree's trunk
    blocks and its leaves don't.
- The trees, stumps, fallen trunks and logs that Vermintide 2 has are Vermintide 2's (237 placements), as the user chose
  after comparing both (2026-12-30). Their ports are deleted.
  - `forest_tree_fir_02` x3 and `forest_tree_fir_03` are Vermintide 2's `forest_tree_fir_01`, and `veg_tree_ash_03` x2 is
    its `veg_tree_ash_01`. It doesn't have those three.
  - `town_veg_tree_large_01_7` stays Vermintide 1's, as the user asked. So do the trees Vermintide 2 has no version of.
- The rest of the foliage is Vermintide 1's, meshes and textures (`port_unit.py --vt1-materials`, 2026-12-29). Vermintide
  2 has most of it under the same names, but remodelled the trees and bushes and gave them autumn textures: its elm and
  birch leaves are orange and yellow, and its bark, moss, ferns, ivy, hay and grass have other colours.
  - The units were swapped in place in `world.level`. Each has its Vermintide 1 name in `wheat_and_chaff/units`, with
    Vermintide 1's collision. The 20 scattered ones (7821 pieces) have none.
  - Leaves use Vermintide 2's `shaders/env_veg_foliage_sway`. Its `env_veg_foliage_flowers_bd` has the same slots as
    Vermintide 1's, but doesn't cut out the leaves and triples their colour, which made the elm orange.
  - Leaves whose material has a shader of Vermintide 1's own get a parent in `MATERIAL_PARENTS`.
  - A leaf's density is how much of the sun behind it is stopped. The far ferns were on
    `shaders/basic_veg_backdrop`, whose density is 0, so they were pale toward the sun. They are on
    `shaders/env_veg_foliage_still` with Vermintide 1's density in the alpha of a flat normal map.
    The backdrop redwoods' density is raised to about Vermintide 1's 0.51 (2026-12-29).
    A fixed 0.51 on `shaders/env_veg_foliage_still` looked worse to the user (2026-12-30).
  - `port_unit.py` shares a mesh's LODs evenly over the screen's height, so a tree first switched at 0.8 to 0.5 of it and
    visibly popped. The two tree ferns keep their full model until a tenth of the height (2026-12-30). That was set in
    their `.unit` files, so porting them again undoes it.
  - `port_unit.py` can put a mesh's lower LODs in a group of their own, which draws them over the full model. The tree fern
    `unit_fcc468ba` is fixed. The fence and wall pieces, `forest_veg_fern_03`, `unit_4a1afe44`, `unit_71af51a0`,
    `forest_veg_root_ground_03` and Black Powder's `town_roof_walkable_05` still have it.
  - Mushrooms, dead twigs and tree fungus look the same in both games and are Vermintide 2's. So are the two spawners in
    a fallen tree and a stump.
- The five grass brushes in the scatter are Well Watch's (`well_watch/scatter`), since they are the same units.
- The water (`625fde822ac67b98`, one mesh about 250 by 110 m) is ported as `wheat_and_chaff/units/farm_water`
  (2026-12-29).
  - The unit is placed at height 0, but its mesh's node is 72 m up, so the water is at 73.7 and drops to 70.7 in
    places. It was left out at first, since only the unit's own position was checked.
  - It shows in the play area around x -80 to -20, y 20 to 40, and on the east side from about x 20. The three lake
    sounds are at both.
  - It has Vermintide 1's material values on Vermintide 2's `shaders/water/basic_water_no_op`. The material
    (`830545ec9b5c31c7`) isn't in the level's own bundle, only in `3dfbe2a6fdf43383`.
  - Its collision is Vermintide 1's: the mesh, with the `water` template and material. Like Vermintide 2's own water
    planes, it casts no shadow and has `gwnavgenexcluded`, so the navigation mesh ignores it.
- The escape coach (`prop_armoured_coach_01`) is the mod's copy, placed by `convert_level.py --replace` (see "The escape
  coach").
- `forest_rock_wall_corner_02` is placed as Vermintide 2's moss version, which has the same shape. The tunnel curve, red
  in Vermintide 2, has Vermintide 2's tunnel mud blend.
- The flow has 312 nodes, 16 triggers and 1 story. Vermintide 1's node table names 94 of its nodes twice. `port_flow.py`
  takes the second number as the first node. It learnt the random number node (a delay's random time). The Wwise state
  groups `level_mix_farm` and `windy` are left out.
- The crow story's event `crow` is added with `port_flow.py --story-events`, so the crows fly away.
- The events of `level_wheat_chaff_v1` have stand-ins.
  - The forest ambience is `ambience_morris_snare_outside_farm`.
  - Frogs and insects are `Play_emitter_farm_frog`.
  - The lake is `Play_ambience_river_lake_calm_water`.
  - The wind is `Play_crossfade_magnus_calm_day_and_wind` and `Play_amb_helmgart_wind`, both played unpositioned, so 2D.
  - The houses are `amb_farmlands_room`, Against the Grain's farmhouse.
  - The mine is `ambience_forrest_cave`.
- The terror events are Vermintide 1's farm events and its three random chunks. The six "larger" events and the ogre
  event are Onslaught's.
  - Onslaught's farm hordes are `event_extra_spice_medium` and `event_extra_spice_large`. Onslaught's hordes named
    `large` are Vermintide 2's `event_large`.
  - Vermintide 1's short-level stormvermin horde is `storm_vermin_small`, 3 to 4 on Champion, as Vermintide 1 had.
  - Vermintide 1's "larger" events use spawner id `farm_vermin_larger_third`, which no spawner has, so those hordes
    never came. The level's three spawners are `farm_larger_third`. The events use that id here, since the user wanted
    the hordes (2026-12-29).
  - The events turn off the pacing's hordes with `control_hordes` before each wave, as Waterfront's do. They had
    Vermintide 1's `control_pacing`, which in Vermintide 2 also stops the specials. The first event stopped them for the
    rest of the level. Vermintide 1's kept them coming.
  - Specials also come during the rat ogre event, as the user chose (2026-12-30). Vermintide 1 paused them for it.
  - As in Vermintide 1, the flow starts `farm_event_brutal` and `farm_event_shit`, which don't exist, from nodes nothing
    reaches.
- The missions are "Grain Sacks Collected" (6), the hidden `farm_dont_drop_sacks`, and Vermintide 2's `escape_wagon`.
- Using any career skill drops the sack the player carries, as the user asked (2026-12-30). It isn't Vermintide 1's. It
  only applies in this level, and the drop counts against Special Delivery.
  - The game drops what's in `slot_level_event` for the reason `career_ability`, but only from the skills that bring out
    a weapon. The Ranger Veteran, Waystalker, Bounty Hunter, Pyromancer, Grail Knight and Warrior Priest drop it already.
  - The other 11 careers' skills are classes (`career_ability_*.lua`). They drop it in `_play_vo`, which each calls once
    the skill is used. Dropping it earlier wields the previous weapon, which cancels the aiming and clears the landing
    spot the Slayer's and Battle Wizard's leaps read. The start of the cooldown doesn't fit either, as some talents start
    it later or without a skill.
  - The Outcast Engineer's, Necromancer's and Sister of the Thorn's skills ask `can_wield`, which a sack's
    `block_wielding` makes false. So they can't use them with a sack, and the user wants that kept (2026-12-30).
- Taking a sack from its spawner brings `chaos_berzerkers_small` or `plague_monks_small`, at random with even odds, as
  the user asked (2027-01-02). It isn't Vermintide 1's. Each pickup picks anew. Picking up a dropped sack brings nothing.
  - The mod starts the terror events `pickup_berzerkers` and `pickup_plague_monks` itself, so the level's flow has
    nothing for it.
  - They name no spawners. The game sends these enemies from hidden spawners 10 to 35 m from the players, or else from
    one within 40 m.
- There are three locations with their names.
- Pickups: healing 12, 9, 7 and 7, 5 ammo, 4 potions and 6 grenades. The surface is `stone`.
- The Content is set up for test runs as for Waterfront.
- `tests/wheat_and_chaff.lua` is the `wheat_and_chaff` suite, run with `/test wheat_and_chaff`. It has Waterfront's
  spawner checks. It also checks stormvermin from the hidden spawners and the ones the terror events name.
- The suite's sack checks are in `tests/sacks.lua`, and the ones for career skills in `tests/carried_items.lua`.
  They respawn the player as each career, pick up a sack the game's
  way and press the skill's key. Careers the player doesn't own are skipped. Special Delivery is checked with six throws
  and a seventh, with stand-ins for the last delivery, the win and the achievement's count, so nothing is won or saved.
  Drops by clients and the throws into the coach aren't covered.
- `tests/carried_items.lua` also takes a sack at each spawner. The dropped sack has to bring no second ambush, and then
  every enemy of the first one has to come within 3 m of the player.
  - The drop comes before the enemies do. A hit on a player who carries a barrel lights it, and it explodes 4 s later.
- Every other check of the suite passed on 2026-12-30, after the user moved `spawner_invis_directional_vt1_3403`, `_3389` and
  `spawner_invis_wall_climb_20_vt1_3418`.

## Black Powder

- The level is Vermintide 1's `levels/bridge/world`. It has 5011 of 5186 Vermintide 1 units before the ported ones, 31
  of 33 particle effects, 36 volumes and one object set. The two `fx/slow_local_fog_small_02` effects are left out.
- The scatter is all of Vermintide 1's 2054 pieces. 59 of them are four grasses Vermintide 2 doesn't have, which are Well
  Watch's ports (`well_watch/scatter`). They were added in place in `world.level` (2026-12-30).
- Its one box light is left out, since `compiled_level.py` doesn't know where Vermintide 1 keeps the box. Its unit keeps
  its own light.
- The environment is `environment/bridge`, set up as Waterfront's.
  - The fog is a third thicker than Vermintide 1's, so the backdrop city along the river fades out closer, as the user
    asked (2026-12-30). The first height fog does it all and ends at 150 m. With Waterfront's first fog, the ends of
    the city showed. A density of 0.01419 and a top of 196 m match Vermintide 1's.
  - The sky is done as Wheat and Chaff's (2026-12-29). It has Vermintide 1's fade into the fog, which is 0.298 and
    -1.46 there. The height fog covers the sky too, so it is 0.3 and -4.2 here, for about the same sum. Its
    second cloud layer is baked into the level's own `skydome_map_with_clouds`. The clouds of that layer don't drift.
  - The fog's albedo, phase and volumetric multipliers are fitted to Vermintide 1's fog colour at every angle to the
    moon. The remake's gave the moon's green too much of the fog, so the lower sky was green instead of grey.
  - Fog and sky are 2.08 times Vermintide 1's, since the ambient light is brighter here too. That is 0.73 of the fog's
    average before. The sky was as dark as Vermintide 1's, against a fog three times as bright.
  - The fog's albedo is as bright as before, so lamps light the fog as they did.
  - Vermintide 1 adapts its exposure to the view, for an average brightness of 0.25, down to a view as dark as 0.01.
    The cemetery's camera hardly adapts and was made for a far darker level, so the view toward the moon was white
    (2026-12-30). The exposure is 0.062 and the range 0.007 to 0.1. They were picked so that two of the user's
    screenshots, away from the moon and toward it, get about as dark as in Vermintide 1. The narrower range before,
    0.0208 to 0.06 with 0.125, left the fog toward the moon 2.7 times too bright. The bloom and the lens dirt are Wheat
    and Chaff's, with a neutral tint.
  - In the same screenshots everything in Vermintide 1 is greener than its settings give, the fog, the sky and the stone
    alike. So the fog's albedo is 0.945 1.085 0.945 times the fitted one, the sky's tint 0.92 1.11 0.93 times
    Vermintide 1's and the ambient tint 0.95 1.05 0.97 times the one before (2026-12-30).
  - `color_grading_coaching_inn` is Vermintide 1's map for the level. Vermintide 2 always applies it, whatever
    `color_grading_enabled` says. It adds contrast and washes out bright colours.
  - The moon is `black_powder/units/bright_green_moon`, a copy of Vermintide 2's `green_moon_primary` that is 22 times as
    bright (2026-12-30). The fog is drawn over the moon, and the game's own hardly showed through it. The brightness is
    the 11 in `bright_green_moon_shader.material`, which is 0.5 in the game's `shaders/sun_primary`.
  - The moon's `scale` is 0.6 instead of the game's 0.4. With 0.4 it was two thirds of its size in Vermintide 1's
    screenshots.
  - The light shafts are multiplied by `fog_color`, which is about 17 times Vermintide 1's here. The game adds them after
    the exposure, so a lower exposure doesn't dim them. At Vermintide 1's strength they were most of the light in the sky
    and on the river toward the moon. Lowered by the ratio of the two fog colours, to 0.1416, they were too weak. The sky in
    Vermintide 1's screenshot gets brighter toward the moon as if they were 4 to 5 times that. The strength in
    `light_shafts_settings` is 0.55 (2026-12-30). When `fog_color` changes, it has to change the other way.
  - Without that light the fog was too dark, 0.6 of Vermintide 1's toward the moon and 0.7 away from it, while nearby
    things matched. So the fog gets 1.49 times the fitted ambient light and 2.8 times the fitted moonlight.
  - The ambient light on surfaces is as strong as Vermintide 1's, an `ambient_tint` of 0.574 in green (2026-12-30). It was
    2.6 times that, with the same moonlight, so the shade was too bright. The fog uses the tint too, so
    `volumetric_ambient_multiplier` is 2.6 times higher to keep the fog as it was.
  - Vermintide 1's `underwater`, for a volume in the river, fades to black with an exposure of 0.001. It is as bright as
    `default` here.
  - The flow only blends to `underwater`. `d707d37a` isn't used, and has the fade and the fog but not the second clouds.
- The terrain is `cf7c60b70b8a30ed`, 80 m with 256 samples, ported as `black_powder/terrain/black_powder_terrain`.
- Units Vermintide 2 doesn't have are ported in `black_powder/units`.
  - The bridge, four units at 193.84 -96.70 (`unit_77f46205`, `unit_ab12d737`, `unit_b0b52a4b`, `unit_15a731c2`), is
    312 m long. It collides by its meshes' triangles.
  - The walkable buildings, roofs and floors collide by their meshes' triangles: `unit_4fb4eb42` x45,
    `town_roof_walkable_05` x16 and `unit_544a7516` x8.
  - The stairs, `unit_69cd4f66` x3, collide by Vermintide 1's invisible ramp (`port_unit.py --vt1-collision`,
    2026-12-30). Their steps have open gaps of about 15 cm, and with the steps solid instead, they got no nav mesh.
  - `ferry_boat_collision` is the hull and deck collision of Vermintide 2's boat, `prop_ferry_lady_boat`, as a unit that
    draws nothing (2026-12-30). The boat's own is off in its unit file, and its flow turns it on only in the game, not in
    the editor. So the generator can't see the deck, which had nav mesh in Vermintide 1. It is Vermintide 1's 32 hulls.
    It has to be moved with the boat.
  - `generic_scaffold_construction_01_beam_collision` x9 is a copy of Vermintide 2's `generic_scaffold_construction_01`,
    as the user asked (2027-01-02). Players collide with its beams. The game's has one box over the whole frame for them,
    which blocks the gaps too.
  - Railings and planks collide by their convex hulls: `unit_b67ba3a1` x77, `unit_a80adaf2` x14 and `unit_69c01c9a` x3.
  - The backdrop outside the play area doesn't collide: `unit_32765571`, `unit_9f2af424` and `unit_8f7458f3` x2.
  - The river (`unit_492f025b`, 475 by 383 m at 0) is Vermintide 2's water. It has the harbour water's parent, but its
    Vermintide 1 values are the parent's own.
  - The river's 11 meshes showed seams, as the harbour water's did. They are welded and merged into one
    (`weld_unit_meshes.py`, `merge_unit_meshes.py`), and corners up to 1 mm apart are the same now (2026-12-30).
- `port_unit.py` maps three more Vermintide 1 parents. The standard one and the water have Vermintide 2's slots. The
  bridge's rock blend is matched to Well Watch's shape rock's parent by the textures both have. One texture of that
  blend, whose kind isn't known, is left out, which can make the bridge's top layer look wrong.
- Red units: the mossy scaffold logs (x116), as Waterfront's.
- The flow has 282 nodes, 16 triggers and 4 stories. The Wwise state group `level_mix_bridge` is left out.
- One trigger had lost its box, as three did in Wheat and Chaff. It is the one around 167 -8 47, `trigger_vt1_15`. It
  gives the port's three spawners the event's id while players are there. It has its box back (2026-12-30).
- Two dialogue nodes had no speaker, which crashed the level at the boat (2026-12-30): `bridge_reaching_the_bridge`
  (`trigger_vt1_11`) and `bridge_intro` (`trigger_vt1_2`). The player who touches the trigger speaks now.
- Olesya stands on the boat as a unit of the level, `chr_npc_ferry_lady_1` (2026-12-30). Nothing in the flow of
  Vermintide 2's boat runs the step that spawns her, so the boat's two lines had no speaker.
  - The flow links her to the boat's `a_ferry_pos_01`, on the captain's deck, when the level loads, so she moves with it
    (2027-01-02). The link decides where she stands in the game, not her position in the level. To move her, change the
    node.
  - The level's flow has her say `nfl_objective_getaway_bridge_orders` and `nfl_objective_getaway_bridge_done` and wave,
    in place of the boat's `trigger_dialog` and `trigger_dialog_02`. A hero has the ending line half the time, as in
    Vermintide 1.
- The event without a name (`c65b061c`) is only a second way to the ending. Placing the 8 barrels doesn't need it.
- The four barrel groups (`crescendo1` to `4`, pool 2) also use the group subroutine's "Disable Pool", which becomes
  Deactivate. The random pick of the next group is a node Vermintide 2's numbers don't have, made a Randomize.
- The subroutine's "Pool Empty" starts the next group in Vermintide 1. Vermintide 2 has no such event, so only the first
  2 barrels came. The next group now starts when the boat has 2, 4 and 6 barrels (2026-12-30).
- "Half the barrels" has a dialogue node, but nothing triggers it in Vermintide 1 either.
- `plank_walkway_platform_1` is an invisible box on the sloping plank walkway by `generic_wood_beam_4m_01_56`, for its
  nav mesh. It's 5 beams wide, the narrowest that gets nav mesh. Players can stand on it, as the user asked
  (2026-12-30).
- The environment setting the flow blends to is named `underwater`.
- The events of `level_black_powder_v1` have stand-ins.
  - The blast wind's creak is `Play_ambience_magnus_invasion_low_hit_rumble_single`.
  - The open area is `ambience_level_town_outside`.
  - The interior is `amb_farmlands_room`.
  - The street houses' creak is `Play_ambience_house_wood_creak`.
  - The fast river is `Play_ambience_forest_ambush_small_river`.
  - Vermintide 1 has a heavy wind and two light ones. The heavy wind is `Play_emitter_morris_wind_heavy`, and the light
    winds are `Play_emitter_morris_wind_calm`.
  - The water splashes are the docks' splashes.
  - The two music cues are `play_calm_city_docks`.
  - The two town dawn emitters (a 2D event on an emitter) and the interior-exterior crossfade emitter are cleared.
- The terror events keep Vermintide 1's `generic_specials_fun_a` and `_b`, the chunk `generic_special_fun`, and the name
  `bridge_event_horde_a`, which the flow starts. Onslaught's extra Rat Ogre comes with the event's own.
- The main event's waves aren't Vermintide 1's. The user wanted it on par with Well Watch and Waterfront, and agreed on
  the sequence (2027-01-02). Vermintide 1's was 84 small waves, mostly of 9 to 11 clan rats on Legend.
  - Rat waves and Chaos waves take turns, 41 to 50 enemies each on Legend. Some bring Chaos warriors, berzerkers or
    plague monks. There is no squad of shielded stormvermin, since the new barrels bring those.
  - The second wave is half a marauders wave in the first run, as the user asked (2027-01-02). The players are still
    fighting the level's other enemies then.
  - The third and the eleventh wave are shielded clan rats without a squad, as the user wanted them instead of some of
    the larger enemies (2027-01-02). They were slaves with Chaos warriors and slaves with berzerkers.
  - The next wave comes once most of the last one is dead, or after 30 s.
  - The two Rat Ogres come once, after the third wave. Then the waves repeat through `bridge_event_repeat`, which starts
    itself again with a `run_func` step.
  - The flow starts `bridge_event_stop` with the eighth barrel.
  - Rats come from the spawners the flow gives `bridge_event_a`. Everything else has no spawner id, so the game sends it
    from hidden spawners 10 to 35 m from the players. With none there, the wave wouldn't come. Each barrel spawner has
    at least 6, and the boat has 3.
  - A specials burst comes at the first and the last break of each run.
  - The horn sounds before the first wave after each break. It's `enemy_horde_chaos_stinger` when that is a Chaos wave.
- Specials come during the whole event, as in Wheat and Chaff and as the user asked (2026-12-30). The event turns off
  only the pacing's hordes, with `control_hordes` before each wave. It had Vermintide 1's `control_pacing`, which in
  Vermintide 2 also stops the specials.
- Black Powder and Waterfront don't have the default pacing's `delay_specials_threat_value` (2027-01-02). With it, no
  special comes while the threat of the enemies in the fight is over 40 to 60 below Cataclysm, and a dead special's
  cooldown doesn't start either. A wave is over that for most of its time: 40 clan rats are 60. The user noticed it with
  Black Powder's bigger waves, and wanted the same for Waterfront.
  - The mod lifts it when the level starts.
  - Players in one game need the same version of a level, so a change to a level doesn't have to work with its older
    versions (the user, 2027-01-02). The game tells the players' games which of a level's units it means by their number
    in the level, and editing the level changes those.
  - The pacing still stops specials for its break of 50 to 70 s after the players had a hard time.
- The mod doesn't make career skills drop the barrel, as the user asked (2027-01-02). Only Wheat and Chaff's sacks have
  that. The game itself still drops it for the skills that bring out a weapon.
- When a player is made to drop a keg (`explosive_barrel_objective`), the game spawns an ordinary `explosive_barrel`, also
  when they're downed. The boat takes both, and both count as the spawner's barrel.
- Taking a barrel from its spawner brings berzerkers or plague monks, as with Wheat and Chaff's sacks (2027-01-02).
- `generic_specials_fun_a` and `_b` are `spawn_special` steps, as Well Watch's.
- Each time new barrels spawn, `storm_vermin_shields_small` comes, as the user asked (2027-01-02):
  `new_barrels_stormvermin`. The first barrels of the level bring none.
  - This goes by barrels spawning, not by barrels being placed. New barrels spawn when the next group starts, and also
    when all the barrels of a group are gone but not all were placed, such as after they explode. So there's no fixed
    number of packs.
  - The mod starts it from `LimitedItemTrackSystem.spawn_batch`, as the flow has no event for replaced barrels.
- Placed barrels bring more enemies, as the user asked (2027-01-02). The flow starts an event for each step:
  - The second barrel brings two disablers: `two_barrels_placed`.
  - The fourth brings a Chaos Spawn and two disablers: `four_barrels_placed`.
  - The sixth brings a Minotaur and three disablers: `six_barrels_placed`.
  - The eighth brings nothing.
  - The user chose the monsters and their order for the difficulty curve, after the event's own Rat Ogres (2027-01-02).
  - Each disabler is a Packmaster, a Gutter Runner or a Leech (`chaos_corruptor_sorcerer`), at random.
  - The event's own wait for its two Rat Ogres doesn't count these, as the user asked (2027-01-02). It counts its own
    with `spawn_counter_category`.
  - Killing either monster fails High As A Kite, as killing a Rat Ogre does.
- `tests/black_powder.lua` is the `black_powder` suite, run with `/test black_powder`. It checks High As A Kite with a
  spawned Rat Ogre. `tests/wins.lua` has the stand-ins for a win and a mission's end, which it shares with
  `tests/sacks.lua`.
  - It has Wheat and Chaff's spawner checks. Stormvermin are checked from the hidden spawners and from those the flow can
    give `bridge_event_a`.
  - It has the same checks of ambushes, with barrels.
  - The ending is checked by moving eight barrels from the level's spawners into the boat's trigger, `c_socket_01`. The
    level then has to start `bridge_escape` and turn on the boat's end area. The flow also has to start each of
    the placed barrels' events once.
  - With the player by the boat, the stormvermin and the Minotaur have to come up to the player, and three disablers
    have to spawn. This and the count haven't run in the game yet.
  - Vermintide 1's flow turns the end area on with the boat's `enable_level_end` event, which does nothing in Vermintide
    2's boat. So the level's flow has an "End of Level Area" node on the boat, with the values of Waterfront's.
  - Every other check passed on 2026-12-30, after the user moved `spawner_invis_directional_12` and `_16` onto the nav mesh.
- The missions are "Black Powder Kegs Collected" (8), the hidden `black_powder_dont_kill_rat_ogre`, and Vermintide 2's
  `bridge_reach_bridge` and `bridge_escape`.
- There are two locations with their names.
- The pickups are Vermintide 1's. For normal: healing 12, 4 ammo, 5 potions and 4 grenades. For the harder
  difficulties: healing 7, 3 ammo, 4 potions and 2 grenades. The surface is `stone`.
- The Content is set up for test runs as for Waterfront.

## Man the Ramparts

- The level is Vermintide 1's `levels/city_wall_01/world`. It has 8589 of 8618 units, all 41 particle effects, 77
  volumes and 3 object sets.
- Its folder `levels/mini_missions_v1_port/man_the_ramparts` has `level.lua` and `conflict_settings.lua`. It is listed
  in `config.json`, its pictures are in its folder, and its texts are in the mod's localization.
- The lobby browser's picture is cut from its loading screen with `red_moon_inn/tools/port_level_images.py --source ...
  --small-only`.
- The environment is `environment/city_walls_01`, set up as Waterfront's. It has no terrain. The fog is Waterfront's
  first one, with its top as far above the level's highest parts: 64.2 m. The level spans -35 to 32 m, so its lowest
  streets have about twice the thickness of the ramparts' tops.
- Units Vermintide 2 doesn't have are ported in `man_the_ramparts/units`.
  - Six large merged pieces of the city in the play area collide by their meshes: `unit_304ea682`, `unit_e7e33e2c`,
    `unit_fbbb48eb`, `unit_61162855`, `unit_de017030` and `unit_86997603`. So does
    `city_wall_ground_interior_c_04`.
  - `city_wall_backdrop_addon_02` (x2) and `unit_fdc416a1` (x2) have no collision.
  - `unit_304ea682`, `unit_86997603`, `unit_de017030` and `unit_e7e33e2c` have shadow meshes with `shaders/shadow`,
    which are hidden and cast the shadow.
- The Screaming Bell on its four chains (`bfb0c5516351a72a`) is what the mission is about. It is placed as Vermintide
  2's `units/props/screaming_bell/prop_cauldron_of_a_thousand_poxes`, which has the same flow events: each chain's
  break, state and hot join, and force destroy. It looks like a cauldron, not a bell. Vermintide 1's unit is skinned,
  which `port_unit.py` can't read.
- The tower that breaks is `units/unit_42486349`. Story 4's `impact` sends it `break_tower`, 3.5 seconds after players
  touch a trigger.
  - It is ported with `port_unit.py --no-collision --animation --visibility-group shards`. Vermintide 1's has no
    collision either.
  - Its flow is written by hand from Vermintide 1's. It shows the broken pieces, `shards`, plays the fall and creates
    `fx/prop_magnus_gate_explosion_debris`. A networked boolean, `open_gate`, does this for clients. Who joins later
    sees the fall's end.
  - Its `umbra_dynamic` data and which meshes cast shadows are set by hand too. Porting it again with `port_unit.py`
    would lose them.
- The tower was added to `world.level` in place, with what the converter gives for it. Converting the level again would
  lose the stand-in sounds, the painting scraps' spawners and other changes made after the conversion.
- The flow has 504 nodes, 17 triggers and 9 stories. Left out: the Wwise state group `wall_no_music`, three debug prints
  (Vermintide 2 has no such script node), and the empty object sets `navmeshgen`, `light` and `light_end`.
- The environment settings the flow blends to are named `lightning_01` to `_03`, `lightning_distant_01`,
  `lighting_distant_start_area_01` and `warp_lightning`.
- The five networked booleans have Vermintide 1's "wait for manual create", four true and one false.
- The stories' timed events are `impact`, `end`, `flash`, `flash_02`, `strike`, and one whose name isn't known,
  `event_09901fa0`. They are added with `port_flow.py --story-events`, with the StoryId link to the Networked Story
  node.
- The events of `level_city_wall_v1` have stand-ins, most from Vermintide 2's Screaming Bell bank (`level_bell`).
  - From `level_bell`: the rain (streets, interior, roofs), thunder, and the bell's idle, scream, bounce, fall and
    impacts.
  - The quakes are `Play_ambience_cemetery_bell_rumble_quake`.
  - The lightning is `Play_emitter_grey_seer_lightning_bolt`.
  - The war horn is `Play_emitter_magnus_enemy_war_horn`.
  - The skaven army is `Play_ambience_magnus_distant_explosions`.
  - Falling stone is `Play_magnus_tower_stones_floor_collapse`.
  - Falling wood and the door are `Play_emitter_scaffold_collapse`.
  - The bell's wood creak is `Play_ambience_tree_construction_creak`.
  - The music cue is `play_calm_city_docks`.
  - The interior-exterior crossfade emitters are cleared.
  - `vmb generate` puts the banks of the events the level plays in `levels.package`.
- The terror events are Vermintide 1's `city_wall_running_event` and `walls_attachment_guards`, Onslaught's
  `city_wall_a` to `_d`, `city_wall_end` and `walls_gate_guards_a`, and Vermintide 1's six chunks.
  `walls_gate_guards_b` is the same as `_a`, as Onslaught has it. As in Vermintide 1, the gate guards use raw spawners
  `gateguard_b_5` and `_6`, which the level doesn't have, so those two spawn nothing.
- The missions are "Destroy The Chain Supports" (4), the hidden `city_wall_timed`, and Vermintide 2's
  `mission_city_walls_up`, `_find_bell`, `_destroy_bell` and `_escape`.
- There are four locations with their names.
- Pickups: healing 15, then 10, 8 ammo, 12 potions and 9 grenades. The surface is `stone`.
- The conflict director is Vermintide 1's `city_wall`, as `vt1_city_wall`. Its boss is a rat ogre, at most one, as in
  Vermintide 1. Vermintide 1's other choice there, a storm vermin patrol, is left out. Vermintide 2's patrols need
  patrol routes, which the level doesn't have. Its loot rats (rare events) are kept, as Vermintide 1 had them.
- The mod's package already has the level's Lua files, the nav ones included.
- The Content is set up for test runs as for Waterfront.

## The escape coach

- Well Watch and Wheat and Chaff end in Vermintide 1's armoured coach. The level flow opens the way, and the coach's own
  flow ends the level.
- Its door is used to open and close it. Once it is closed, the game ends the level when every human player who isn't
  downed stands in its end area (`GameModeBase.update_end_level_areas`).
- Vermintide 2's coach has the same flow and the same collision as Vermintide 1's. No Vermintide 2 level uses it.
- Both levels use the mod's copy, `units/prop_armoured_coach_01_enterable`. Its mesh, flow, door and sockets are
  Vermintide 2's coach.
- The copy's body collides as its visible coach (its simplest LOD). Vermintide 2's own collision leaves about 1.9 m
  inside, with a raised floor and a lowered roof, and players couldn't get in.
- Vermintide 1's coach has its `c_trigger_volume` node at 1.68 m, and Vermintide 2's at 2.58 m. Both have the same end
  area around it: 2 m to each side, 1.25 m forward and back, 0.5 m down and 2 m up. The floor inside is at 1.57 m, so
  in Vermintide 2 the area starts 0.5 m above the players' feet, and closing the door didn't end the level. The copy
  has Vermintide 1's area, 1.4 m down and 1.1 m up from the node, so from 1.18 m to 3.68 m.
- The door's actor is a box shape on node `c_door`, and a box is the bounds of its geometry in the node's axes.
  Vermintide 1's `c_door` node is turned with the board, so its box is the board (0.18 m thick). Vermintide 2's node
  isn't turned, so the same slanted board's bounds make a solid block under the open door. It goes from the ground up to
  the floor (1.57 m) and 1.65 m out. The copy's door collides with the board's own shape (`convex`), which is the
  slanted board.
- An invisible ramp under the door (`coach_door_ramp`) didn't help and is not used.
- The door's ropes `g_rope_01` and `_02` are skinned meshes. Each is skinned to a bone under the door node (`Bone003`,
  `Bone004`, under `rp_door`) and one at the winch (`Bone001`, `Bone005`). The flow plays the coach's simple animation
  (frames 0 to 100), which turns `rp_door`, and the bones move with it.
- The ropes' material in Vermintide 2, `units/materials/r/rope_scrolling`, has an instanced shader
  (`shaders/basic_no_detail_scroll` with the `INSTANCED` option). An instanced mesh is drawn without its skin, so the
  ropes didn't move with the door. The game's skinned version of that shader
  (`basic_no_detail_scroll_skinned_snow`) leaves out `INSTANCED` and `DEFERRED_DECALS_GROUP_1`.
- The copy's ropes use `levels/mini_missions_v1_port/units/materials/rope_scrolling_skinned` (`m_rope_scroll` in its
  unit). Its parent `basic_no_detail_scroll_skinned`, beside it, is the game's shader without those two options.
  `tools/make_coach_rope_material.py` makes both from the Content. Checked in the game (Well Watch, 2026-12-04): the
  ropes go up with the door and down with it.
- The coach has no animation blender. `Unit.set_bones_lod` on it stops the game with "Unit has no animation blender",
  an engine assertion that `pcall` doesn't catch. The ropes bend without one. A state machine changed nothing and is not
  used.
- `tests/endings.lua` has the checks of the endings, for the coach and for the boat of Waterfront and Black Powder.
- Wheat and Chaff's suite checks the coach too. The coach's flow only turns its end area on once six sacks went through
  its trigger, `c_sack_socket`. So the test takes sacks from the level's spawners and moves each into the trigger. The
  sixth starts `escape_wagon`.
- The `well_watch` suite has two scenarios for the coach.
  - "closing the coach with the player inside completes the level after the countdown": the player is put in the
    coach's end area, around its `c_trigger_volume` node. The door is closed the way the door interaction does it, with
    the coach's `lua_interaction_stopped_door_SUCCESS` flow event. That makes the coach's flow turn its end area on. The
    level has to complete once, 3 seconds later (`EndZoneSettings.end_zone_timer`, the countdown Custom Missions runs),
    give or take half a second. The coach's "Level Finished" flow then has to have ended `escape_wagon`.
  - "leaving the coach before the countdown ends starts it over": the player leaves the closed coach after 2 seconds,
    stays out 2 seconds, and goes back in. The level completes 3 seconds after going back in, not before.
  - The level isn't won. For the scenario, the game mode manager's `complete_level` is replaced on the object itself.
    This mod already hooks it, and VMF lets a mod hook a function once. The stand-in does what the game's does except
    winning: it sends the end areas their `lua_level_completed_triggered` event, once. Then the coach's end area is
    turned off, so the countdown stops, and the stand-in is taken away. Well Watch's achievements aren't counted, since
    their hook is on the class.
  - The mission is started the level's way, through its mission unit. The unit's flow passes "End Mission" on only once
    the mission system has told the unit it started (`lua_mission_started`, sent to the unit a mission is started with).
    A mission started from Lua isn't ended by the coach's flow. `escape_wagon` starts on the level event `open_gate`,
    which the test sends, as the gate does at the end of the event. The first scenario waits until it runs. The second
    doesn't need it, since a mission unit ignores "End Mission" for a mission that isn't running.
  - Afterwards the door is opened again with the same event, and the end area is turned off.

## In the game

- The Custom Missions mod (`custom_content`) adds the levels to the game and its map. Each level is added with
  `mod.levels:add`, with its settings file, missions and terror events. The game knows a level as `<Workshop
  id>_<level>`, the `key` of the level it returns. Without Custom Missions loaded before it, the mod logs an error and
  adds nothing.
- The levels are set up with `vmb add level`. `config.json` lists them, each level's definition is its `level.lua`, and
  vmb writes `levels.lua`, which adds them. Their names are vmb's text ids (`level_<level>`). Their pictures and loading
  screens are in each level's folder, where vmb puts them.
- Each level's `missions.lua` and `terror_events.lua` are Lua files in the mod's levels folder, which editor test runs
  load too. Custom Missions adds the missions and terror events to the game, and their names to the network lists in
  the host's order.
- Man the Ramparts is hidden from the map (`hidden = true` in its `level.lua`) until work on it starts. Wheat and Chaff
  is on the map since 2026-12-29, and Black Powder since 2026-12-30.
- The names are Vermintide 1's: "Well Watch", "Waterfront", "Wheat and Chaff", "Black Powder" and "Man the Ramparts".
  The descriptions are Lohner's briefings for each level (`nik_map_brief_*` in Vermintide 1's localization).
- No map group is given, so the map shows the levels under the mod's name. Their order is Vermintide 1's `map_sorting`:
  Black Powder, Man the Ramparts, Wheat and Chaff, Well Watch, Waterfront.
- The map pictures are cut from Vermintide 1's console atlas of level pictures (560 by 310, the largest it has) by
  `port_level_images.py` (`red_moon_inn/tools`). They are made 180 by 180 and given the test level's octagon. The uvs
  are from the game's compiled `gui_level_images_console_atlas`. The released source code's are for another layout and
  cut out other levels' pictures.
- The lobby browser pictures are cut from the same pictures by `port_level_images.py --small-only`. They are 97 by 58
  with a black edge, as Vermintide 2's small level pictures are, and declared as `small_level_image` and
  `small_level_image_material`. Without them the list of games showed a "?".
- Man the Ramparts' loading screen is Vermintide 1's own 1920 by 1080 picture, as it is, frame included. It is a DDS
  file with its own texture settings. The others' are the user's screenshots.
  - The game loads a loading screen package by name (`resource_packages/loading_screens/<loading_ui_package_name>`).
    Whether it finds one in a mod's bundle is unknown. So, as the Red Moon Inn does, the levels keep the default package
    and draw their own material, which the mod's package has.
  - Each level names it in its `loading_screen` field, and Custom Missions hooks `LoadingView.texture_resource_loaded`
    for it.
  - Well Watch's is the user's screenshot of the courtyard, `tools/loading_screen_well_watch_source.webp`, with the
    game's dark bands at the top and the bottom. `tools/make_loading_screen.py <Content folder> well_watch` writes the
    PNG, as the Red Moon Inn's tool does for the inn. Its lobby browser picture is cut from the same screenshot
    (`--source tools/loading_screen_well_watch_source.webp`). It was replaced with a newer screenshot once the ground
    had its original textures (2026-12-30).
  - Waterfront's is the user's screenshot of the port's crane and harbour,
    `tools/loading_screen_waterfront_source.webp`, made the same way (`make_loading_screen.py <Content folder>
    waterfront`), with Well Watch's texture settings. Its lobby browser picture (`small_level_image.png`) is cut from
    the same screenshot.
  - Wheat and Chaff's is the user's screenshot of the view in Vermintide 1's picture,
    `tools/loading_screen_wheat_and_chaff_source.webp`, made as Waterfront's (2026-12-30). So is its lobby browser
    picture.
  - Black Powder's is made the same way from `tools/loading_screen_black_powder_source.webp` (2026-12-30), and so is its
    lobby browser picture.
- `music_won_state = "won_boat"` (Waterfront and Black Powder in Vermintide 1) is left out. Vermintide 2's music has no
  such state.
- In Vermintide 1, when every player who isn't disabled is in an end area, the level is completed. That sends
  `lua_level_completed_triggered` to the area's unit, and the game is won 0.4 seconds later (`game_mode_adventure.lua`).
  Vermintide 2 is won on the same frame and never sends the event, so the coach's "Level Finished" flow, which ends
  `escape_wagon`, didn't run.
- Custom Missions ends every custom level the Vermintide 2 way. Once the coach's door closes and turns its end area on,
  everyone inside completes the level after the portal end zones' 3-second countdown, and the event is sent. Custom
  Missions turns every end area of a custom level into such a countdown, which calls `GameModeManager.complete_level`
  (`ending.lua`). The ferry's works the same way.
- The texts over the levels' objectives come from `tutorial_text_id` on their units. Seven of the nine ids are
  Vermintide 1's only, so the mod's localization has Vermintide 1's English texts for them: `courtyard_defend_well`,
  `mission_goal_bridge_escape`, `tutorial_coach_sacks`, `generic_escape_ferry`, `mission_city_walls_destroy_chain`,
  `mission_city_walls_destroy_support` and `tutorial_escape_tower`. Vermintide 2 has `tutorial_socket_barrel` and
  `tutorial_escape_wagon`.
- Vermintide 2's own grain sack names two texts it doesn't have: `tutorial_pickup_sack` over a sack, and `grain_sack`,
  its name. The mod's localization has Vermintide 1's English texts for them (2026-12-29).
- Vermintide 2 has the `escape_wagon` mission, with the text id `generic_escape_wagon`, but no text for it. The mod's
  localization has Vermintide 1's English text, "Reach the Wagon" (from its `localization/game`). Well Watch and Wheat
  and Chaff start that mission. Black Powder's `bridge_reach_bridge` had the same problem, and its text is "Reach The
  Bridge Underbelly" (2026-12-30). No other game mission the levels start is missing its text.

### The Workshop picture

- `tools/make_item_preview.py` makes `item_preview.png`, 512 by 512. The missions, which of them are available, and the
  fade are at its top.
- Each picture is a square cut from Vermintide 1's loading screen, so there are no black parts. Each loading screen is
  1920 by 1080 with the same stone frame. The picture inside is about 290 to 1640 across and 150 to 910 down, found
  from where the four differ.
- Each square is 740 by 740 from 160 down. Across, it starts where it shows what the level's map picture shows: Well
  Watch from 630, Waterfront from 560, Wheat and Chaff from 720 and Black Powder from 610.
- The four levels' own loading screens are the user's screenshots, so Vermintide 1's are kept as
  `tools/vt1_loading_screen_<level>.dds`.
- Man the Ramparts is not in the picture for now. The four pictures are in a two by two grid in the description's
  order. Well Watch and Waterfront are at the top, Wheat and Chaff and Black Powder at the bottom.
- The two that aren't available yet keep 40% of their brightness and half their colour.
- A 12 px black bar (`BORDER`) runs along each line where two pictures meet, none at the edges.
- Vermintide's red mark, `tools/item_preview_icon.png`, is drawn over the centre and over the border. Its solid part
  (alpha 128 and up) is 8 px right and 6 px low of its image's middle, as faint specks around it reach further out. The
  script finds the solid part's box and puts that box's middle on the picture's. `ICON_SIZE` is the solid part's longer
  side, 180. The mark is drawn 65% solid (`ICON_OPACITY`), so the pictures show through it.

## Achievements

- The achievements go through Custom Missions' `achievements`. Each level's are in its `achievements.lua`, so Toolcenter
  has them too.
- Each achievement has one for each difficulty, as the game's own do
  (`bell_destroy_bell_flee_timed` and `_cata`, `achievements_outline.lua`).
  `scripts/mods/mini_missions_v1_port/difficulty_achievements.lua` lists the difficulties: Champion `harder`, Legend
  `hardest` and Cataclysm `cataclysm`. Each gets the difficulty after its id and its name's text id, and
  `display_completion_ui`.
- A win counts the achievement of its difficulty and every one below it. Cataclysm's higher steps (`cataclysm_2`, `_3`)
  count it too.
- Vermintide 1's Cataclysm is Legend here, so the Cataclysm ones are for Vermintide 2's own Cataclysm (`cataclysm`, rank
  6). Vermintide 1's `harder` and `hardest` are Champion and Legend here, so the names say those.
- One achievement with a part for each difficulty is not used. An achievement with parts is complete only once every
  part is, and the game posts its message only when the count completes it. Champion and Legend wins would post nothing.
- The ids are `not_on_your_watch_champion`, `coordinated_assault_champion`, `none_the_wiser_champion` and so on.
- The achievements have `display_completion_ui`, as the game's own level challenges do, even those it counts when the
  level is won (`bogenhafen_slum_no_ratling_damage`, through `evaluate_end_of_level_achievements`). The game then posts
  "'%s' objectives achieved. Finish the level to complete the challenge." (`finish_level_to_complete_challenge`) to each
  player who hasn't completed it. A loss puts the counts back. Custom Missions keeps counts as the game does.
- The achievement manager builds its list of incomplete challenges with `display_completion_ui` when the level starts.
  It checks one of them each frame, and about 300 have the flag. It keeps updating through the end screen, and the chat
  channel stays until the level is left. In a run on 2026-12-18, the three None the Wiser ones were complete right after
  the win, at 25, 35 and 51 of 258 on the list with the manager at 157. Their messages posted 2 s later.

### Not On Your Watch

- These are Vermintide 1's "Not On Your Watch (Nightmare)" and "Not On Your Watch (Cataclysm)": "Complete Well Watch
  without either of the wells being poisoned". They were Vermintide 1's Steam achievements, whose names and description
  are only on Steam.
- Vermintide 1 counted one when the game was won on its difficulty or higher and the hidden
  `well_watch_keep_wells_alive` mission's counter was 0 (`achievement_templates.lua`). Vermintide 2's missions have no
  such counter. The flow node that added to it is left out, and the mission is taken out.
- The mod counts it in Lua, from the game's own state rather than a variable of its own. It counts when the last
  defense ends, not on the win. The terror event's last step sends `courtyard_end`, and the level's flow then ends the
  `courtyard_defend` mission. The host checks the wells in `MissionSystem.end_mission` for that mission. Clients run it
  too, from the host's RPC, so only the host counts.
- The host looks at the level's wells, the units with `target_type = "poison_well"`. A destroyed well stays in the level
  with its health dead. Its death is what makes the flow poison it. If neither is dead, it counts each achievement whose
  difficulty the game is on or above.
- A well's poison cloud is no record. The flow turns it off 60 seconds after the well is destroyed.
- The achievement is not counted in the level's flow. The game's Get Difficulty node has no outputs for `cataclysm_2`
  and `cataclysm_3`, so wins there would count nothing. None the Wiser needs the Lua anyway.

### Coordinated Assault

- These are Vermintide 1's "Coordinated Assault (Nightmare)" and "(Cataclysm)", named for Champion, Legend and
  Cataclysm here. The description is "Escape the second warehouse within 45 seconds of escaping the first on
  Waterfront." from Vermintide 1's Steam page.
- "on Waterfront" is in, since Okri's Challenges lists several levels' achievements together in a group's part.
- Vermintide 1's "and then complete the mission" is left out, as Vermintide 2's own challenges count only on a win
  without saying so.
- Vermintide 1 counted one when the game was won on its difficulty or higher and the hidden `waterfront_speed_run`
  mission had ended within 45 seconds of starting (`achievement_templates.lua`). It was 60 on consoles.
- It is timed as the game's own timed challenges are. The level's flow starts the terror event
  `waterfront_coordinated_assault_start` when the first of the shipyard and the warehouse collapses (a counter at 1). It
  starts `waterfront_coordinated_assault_end` when the second does (at 2). They run the game's `set_time_challenge` and
  `has_completed_time_challenge` steps for each difficulty's achievement. The time limit and difficulty are in
  `achievements.lua` (`time_limit`, `difficulty`).
- When the second warehouse is escaped in time, the host counts the achievements the difficulty counts right then, as
  the game's own timed challenges count theirs. The host sends the count once, to the players in the game then.

### None the Wiser

- "Complete Waterfront without a patrol noticing you." It is not Vermintide 1's.
- The game's patrols are groups with the `spline_patrol` template (`ai_group_templates_patrol.lua`). Each update, a
  patrol checks its members' targets and their last attackers. It has targets once one of them sees a player or is hit
  by one. It then goes into combat. A bot that hits a patrol counts too.
- The host notes any patrol that has targets, after the template's update, and counts the achievements on the win if
  none has. The note is cleared when a level starts.
- Roaming packs that walk a route use the same template, with the group type `roaming_patrol`. They don't count, as
  they aren't the patrols the achievement is about.
- The mod logs the first patrol that goes for someone in a level, with its group type, size and place, and each target
  with whether it hit the patrol ("A patrol (...) went for: ...", in the console log).
- With `/spawns` turned off and on, patrols held while spawns were off spawn when they come back.

### Special Delivery

- These are Vermintide 1's "Special Delivery (Nightmare)" and "(Cataclysm)", named for Champion, Legend and Cataclysm
  here.
- The description is "Deliver all sacks to the wagon without dropping them once on Wheat and Chaff" from Vermintide 1's
  Steam page, without its "and then complete the Mission".
- Vermintide 1 counted one when the game was won on its difficulty or higher and the hidden `farm_dont_drop_sacks`
  mission's counter was at most 6 (`achievement_templates.lua`). The counter went up each time the host spawned a sack
  that left a player's hands (`rpc_spawn_pickup_projectile_limited`). The six throws into the coach count, so 6 means no
  drop.
- Vermintide 2 spawns the sacks with the same RPC, but its missions have no such counter. The host counts in Lua. The
  count is cleared when a level starts.
- The host checks the count when `farm_gathering_event` ends, which is at the sixth delivery, as the user asked
  (2026-12-30). The message to finish the level then comes while there's still a level to finish. A sack dropped after
  that doesn't matter. None the Wiser and High As A Kite can fail until the end, so they stay on the win.

### High As A Kite

- These are Vermintide 1's "High As A Kite (Nightmare)" and "(Cataclysm)", named for Champion, Legend and Cataclysm here
  (2026-12-30). Its description is "Complete Black Powder without killing the Rat Ogre." (from its Steam achievements).
  Here any monster counts, as the user chose (2027-01-02), since placed barrels bring a Chaos Spawn and a Minotaur. So
  it says "a monster".
- Vermintide 1 counted one when the game was won on its difficulty or higher and the hidden
  `black_powder_dont_kill_rat_ogre` mission's counter was 0. Any Rat Ogre's death raised the counter, whatever killed it
  (`death_reactions.lua`).
- The mod notes a monster's death in `GameModeManager.ai_killed`, which the game calls for every enemy that dies, and
  the host checks it on the win. Monsters are the breeds with `boss`. The note is cleared when a level starts.

## Briefings

- Lohner's briefings on Vermintide 1's loading screens are ported. The game plays one of a level's
  `loading_screen_wwise_events` at random and shows the text with the same id as its subtitles.
- Vermintide 1's lines are in its `wwise/English(US)/npc_innkeeper` bank. Each event plays one streamed sound, and each
  stream is in a bundle's `.stream` file.
- The levels use the lines Vermintide 1's shipped `level_settings.lua` lists. Well Watch lists
  `nik_loading_screen_courtyard_01` twice, so it has that one line. That's 11 lines in all.
- Vermintide 1's streams are Wwise Vorbis files with the same header as Vermintide 2's own streams, so they go in as
  they are.
- The Wwise project is `tools/briefings`, copied from the inn's music project. `tools/make_briefing_bank.py` writes its
  sounds, events, bank and bus each run. It builds a bank in Wwise 2018.1 from silent stand-ins of the same length, then
  puts Vermintide 1's files in the bank in place of the stand-ins.
- The lines are in the bank (1.8 MB), not streamed. Wwise finds a stream by its id only. The game's streams are all at
  `wwise/<id>` or `wwise/<language>/<id>`, while vmb puts a mod's at `wwise/<mod>/<id>`. Streamed, the subtitles showed
  but nothing played. No other mod's bank streams.
- The script puts Vermintide 1's files in the bank's DATA and DIDX chunks and each sound's size in HIRC.
- The lines play on the game's `npc_vo` bus. The game's own Vermintide 1 loading-screen lines (`npc_innkeeper_v1_vo`)
  play on a bus under `npc_vo` whose name isn't known.
- The bank is added with `vmb add soundbank` and listed under `wwise_dep` in the mod's own package, which loads when the
  game starts. The loading screen plays its line before the level's package is loaded.
- The subtitles are Vermintide 1's English texts, in the mod's localization file.

## The levels' voice lines and missing sound

- The heroes' lines in the levels are ported from Vermintide 1. They are Vermintide 1's dialogue rules for the levels,
  `dialogues/generated/<hero>_<level>.lua` (courtyard, docks, farm, bridge, city_wall), for Sienna, Bardin, Saltzpyre
  and Kerillian. That is 678 lines. Vermintide 1 has none for Kruber in these levels.
- Black Powder also has Olesya's two lines, 7 recordings. Their rules are in Vermintide 1's `npcs.lua`, with every level's,
  so the script picks them out. The audio is in its `wwise/English(US)/npc_ferry_lady` bank. They play like the heroes'
  lines. Most of that bank's attenuations are 40 m too.
- The rules have Vermintide 2's format. Vermintide 2's dialogue also takes each line's length (`sound_events_duration`),
  which comes from its file's sample count.
- The levels' flows already send the events the rules wait for, from the Trigger Dialogue Event nodes.
- The audio is in Vermintide 1's `wwise/English(US)/player_wizard_vo`, `player_dwarf_vo`, `player_witch_hunter_vo` and
  `player_wood_elf_vo` banks, mostly as streams. The texts are in Vermintide 1's `localization/game`.
- The lines play like Vermintide 2's own hero lines (`player_honduras_vo`). They are on the `vo_player` bus, positioned
  at the speaker, fading to silence at 40 m, which is Vermintide 2's attenuation for them. Vermintide 2's lines also
  have RTPCs and states from their actor-mixer, which these don't.
- Well Watch's `courtyard_time_running_out_while_getting_ready_for_skaven_attack` is a 52 s music segment in Vermintide
  1's `level_merchant_music` bank. Its file (`978966885`) is played once, 2D, on the `music` bus.
- Each level has a bank, `mini_missions_v1_port_<level>_sounds`, with the audio kept in the bank as the briefings' is.
  The five are 21 MB in all. Wwise without a license takes at most 200 files a project, and each level has fewer than
  200 lines.
- All five banks are in `include_with_levels`, so each level loads all five. They are not split into a package for each
  level.
- `tools/vt1_audio.py` reads an event's audio from Vermintide 1's banks and bundles, and `tools/wwise_bank.py` makes a
  bank from it. The briefings script uses both and makes the same bank, byte for byte.
- `tools/wwise_adpcm.py` decodes the ADPCM files some of Vermintide 1's banks have.
- `tools/port_level_lines.py` makes the banks, from the `tools/level_sounds` project. The attenuation it writes is the
  same as Vermintide 2's, byte for byte, in the bank.
- The script writes the dialogue files, `<level>/dialogue_<hero>.lua`, from Vermintide 1's source with each line's
  length. The shipped files have the same strings as the source. Each level's `dialogue.lua` lists them, and its
  `level.lua` loads it.
- The script writes the texts, `mini_missions_v1_port_level_lines.lua`. The localization file adds them.

- Vermintide 2's grain sack plays `Play_object_bag_hit_ground` when it lands, but none of the game's banks has it. Wheat
  and Chaff's bank has Vermintide 1's, from its `general_props` bank: one of four recordings, with random volume, pitch
  and low-pass. It keeps Vermintide 1's volume, -8 dB, since the barrel and the statue have the same volume in both
  games. It falls silent at 25 m, as Vermintide 2's barrel does, where Vermintide 1's does at 20 m. It plays on `sfx`,
  as the name of the bus the barrel is on, two below `sfx`, isn't known.

## Sound stand-ins

- The levels' other sounds use Vermintide 2 stand-ins, not rebuilt Vermintide 1 banks. Vermintide 2's Wwise can't load
  Vermintide 1's banks. They are an older Wwise version, so rebuilding them means reading each container, loop, fade and
  switch from the old format.
- A stand-in must not have a river in it where the level has none. `ambience_riekland_river_house` and
  `Play_ambience_reikwald_river_wind` have one.
- The houses' sound environment is `amb_ussingen_house` in the two night towns, Well Watch and Waterfront. It is
  `amb_farmlands_room` in the farm and in Black Powder's dawn town.
- A sound environment names its ambient sound without `Play_`. vmb didn't find the banks of such sounds until 2026-12-29,
  so `levels.package` had none for the houses in four of the levels, or for the outdoors of Waterfront, Wheat and Chaff
  and Black Powder.
- `vmb generate` added `morris_common` to `levels.package`.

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
  - a unit of unknown name:
    `99b819ab7654c2eb` at 27.04 -5.06
  - `units/architecture/backdrops/backdrop_house_13` at 77.37 9.37
  - the potion rack trophies (`trophy_potion_rack_t1` to `t3`), which aren't needed
- [ ] Not converted: the trigger, the 2 stories.
- [ ] The flow, rebuilt in the editor from Vermintide 1's: its events, objectives, the wells' damage and destruction, the
  dialogue, sounds, damage and location volumes, and the terror events it starts.
- [ ] The terror events (`courtyard_*` in Vermintide 1's `terror_event_blueprints`) and their hordes.
- [ ] Grimalackt's Onslaught changes, which the user wants in: in `courtyard_rolling_event`, two rat ogre spawns inserted at
  140 (unless entry 142 is one already); the hordes `event_courtyard_extra_spice` ("plain", weight 25: slave 5-10, clan rat
  12-18, storm vermin commander 1-2; "somevermin", weight 2: clan rat 10-14, storm vermin commander 3-4) and
  `event_courtyard_extra_big_spice` ("plain", weight 10: clan rat 22-24, storm vermin commander 1-2; "lotsofvermin", weight 3:
  storm vermin commander 6-7). From trueg/vermintide-mod-pack, `mods/commands/onslaught.lua`, lines 1248-1338.
- [ ] To decide: how the mission is started and listed in the game.

## Status

Next: check the terrain, holes, scatter, wells and fog in the editor.

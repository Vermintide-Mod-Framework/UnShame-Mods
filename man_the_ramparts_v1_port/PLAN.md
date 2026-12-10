# Vermintide 1 Man the Ramparts: plan

Vermintide 1's Man the Ramparts, one of the Vermintide 1 Mini-Missions mod's levels, in a mod of its own for now (the
user asked, 2026-12-02). How the levels are converted, and what all of them share (volume types, the map, the conflict
settings), is in `mini_missions_v1_port/PLAN.md`.

## The move out of Mini-Missions

- [x] Made with `vmb create` (Workshop item 3849824897, private).
- [x] The level is `levels/man_the_ramparts_v1_port/man_the_ramparts`, its resource paths rewritten from
  `levels/mini_missions_v1_port/man_the_ramparts`. Its map picture and loading screen moved with it.
- [x] The mod sets the level up as Mini-Missions does: its conflict director `vt1_city_wall`, its missions, terror
  events, flow events and locations, its texts and its loading screen. Custom Missions ends it after the end area's
  countdown. Its hordes are Vermintide 2's (2026-12-03): the short levels' extra horde is `event_extra_spice_small` and
  the stormvermin horde `storm_vermin_small`.
- [x] It is in its own group on the map, named after this mod.
- [x] The Content: the junction `levels/man_the_ramparts_v1_port` (`vmb add-level`), and the level's package,
  `LevelSettings.man_the_ramparts`, `terror_events_man_the_ramparts.lua` and the `mod_tools` package pointed at the new
  paths.
- [ ] For the user: subscribe to the Workshop item and add the mod to the launcher's list, below Custom Missions.
- [ ] For the user: compile the project in ToolCenter, and open the level once in the editor under its new path.

## Man the Ramparts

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
  the music cue → `play_calm_city_docks`; the interior-exterior crossfade emitters are cleared. The mod's package has
  the level's banks, as the Content's level package lists them.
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
- [ ] For the user in the editor: open `levels/man_the_ramparts_v1_port/man_the_ramparts/world`, generate the nav mesh
  and ledges, save, then add the three nav Lua files to the mod's package. Look at: the bell (cauldron) and its chains,
  the merged city pieces, and what the missing planes leave empty.
- [ ] For the user in the game: a test run, above all the chains and the bell's fall.

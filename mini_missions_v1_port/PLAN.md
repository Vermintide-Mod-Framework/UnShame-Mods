# Vermintide 1 Mini-Missions: plan

This file lists what is left to do. How the mod and its levels work, and why, is in `AGENTS.md`.

## Status

- Well Watch and Waterfront are checked by the user in the editor and the game.
- Wheat and Chaff, Black Powder and Man the Ramparts are converted up to the user's steps. For each, those are the nav
  mesh in the editor, then a test run. They are hidden from the map (`hidden = true` in their `level.lua`) until work
  on them starts.

## Every level

Each of these is done for Well Watch and Waterfront (2026-12-19).

- [ ] For the user in the editor, for each level: generate the nav mesh again, which bakes the nav tags and writes the
  level's `world_nav_tag_volumes.lua`, and save.
- [ ] For the user in the game: the invisible walls, and no enemies spawning in the `NO_SPAWN` volumes.
- [ ] For the user in the editor: reload each level and save, for the painting scraps.
- [ ] For the user in the game: 3 painting scraps spawn on each level. Picking one up counts on the mission panel's
  counter and toward the painting achievements in the quest book, and their rewards can be claimed.
- [ ] For the user in the editor: reload Wheat and Chaff and Black Powder and save them, so the flow the game runs gets
  the new sound environments. In those two, that flow has no sound environments at all yet. Then hear them in the game.
- [ ] For the user in the editor: reload each level's environment before saving it, or the save writes back the old
  texture paths. Then the sky and the lighting look the same in the game.
- [ ] For the user in the game: the map (group, order, pictures, descriptions), a loading screen, the terror events in
  a game started from the map, and no bosses or patrols in the four event levels. Wheat and Chaff and Black Powder use
  the game's default director, which placed a boss patrol in Well Watch and crashed it.
- [ ] For the user in the game: the lobby browser's list shows the levels' pictures.
- [ ] For the user in the game: the heroes' lines in each level, with subtitles.

## Well Watch

- [ ] For the user in the game, with a client: a player who joins during a well's objective sees the well's health bar.
- [ ] For the user in the game, with a client: the client sees a destroyed well's poison cloud, and so does a player
  who joins during its 60 seconds.
- [ ] Run the `well_watch` suite's two coach scenarios again. They haven't run since the suite started the mission
  through its mission unit instead of from Lua.

## Waterfront

- [ ] For the user in the editor: three animated spawners with no id put their rat off the navmesh, and the game kills
  it (`forced`). At (-0.26, -39.95, -1.43) and (-1.46, -11.22, -1.43) the rat dropped about 3 m and landed with no
  navmesh. At (47.30, -15.79, -1.25) it had no navmesh within 20 m below. These are spawners the pacing hordes use.
  Move them onto the navmesh, or delete them.
- [ ] Run `/test waterfront` again: no rats die on the harbour floor, now that `volume_nav_harbour_floor_exclusive`
  keeps the navmesh off it.
- [ ] For the user in the game: heroes left in a caved-in area die, bots and downed players included.

## Wheat and Chaff

- [ ] Left out: units whose materials are Vermintide 1's own compiled shaders, with no names to find them by. They are
  small props of 1 to 4 m: `111a5adf` x8, `cfe1dfc1` x9, `abab54d5` x2, `fcc468ba` and `71af51a0` x3. Also left out are
  three units `port_unit.py` can't read (`625fde822ac67b98` 70 m below the play area, `96a060a8bab7dc11` far out,
  `f3dc9d6154f89200` x3), the scatter of ten unknown kinds (about 620 instances) and `forest_veg_fern_03`.
- [ ] For the user in the editor: open `levels/mini_missions_v1_port/wheat_and_chaff/world`, generate the nav mesh and
  ledges, save, then add the three nav Lua files to the mod's package. Look at the fences, the terrain, the backdrop
  foliage, and the substituted trees and rocks.
- [ ] For the user in the game: a test run of the whole mission. Players fit inside the escape coach, and closing its
  door with everyone inside ends the level.

## Black Powder

- [ ] For the user in the editor: open `levels/mini_missions_v1_port/black_powder/world`, generate the nav mesh and
  ledges, save, then add the three nav Lua files to the mod's package. Look at the bridge and its material, the
  walkable buildings and roofs, and the river's height.
- [ ] For the user in the game: a test run, above all whether the barrels still come back as in Vermintide 1.

## Man the Ramparts

- [ ] Left out: the breaking tower (`4248634958b5f07c`). It is skinned, which `port_unit.py` can't read. Its only
  Vermintide 2 match is an elven ruin tower. Nothing reads its `destroyed`.
- [ ] Left out: four kinds of huge planes (`7a770f7e` x14, `9ba58fa3` x5, `ed31b313` x2, `ef4e6b65` x4), whose
  materials aren't in any of Vermintide 1's bundles. The stories animate them, and the stories' 28 curves on them are
  left out too. The scatter of one unknown kind (687 instances) and the ivy brushes on it are left out.
- [ ] For the user in the editor: open `levels/mini_missions_v1_port/man_the_ramparts/world`, generate the nav mesh
  and ledges, and save. That save also writes the stories' timed events into the flow the game runs. Look at the bell
  (cauldron) and its chains, the merged city pieces, and what the missing planes leave empty.
- [ ] For the user in the game: a test run, above all the chains and the bell's fall.

## Download size

- [ ] To try: Vermintide 2's own HDR skies are `BC6H_UF16` (`skydome_military` is 5.6 MB with mips), about an eighth
  of `R16G16B16A16F`. Their sources are already BC6H, and there's no BC6H encoder on this machine. The SDK's texture
  compiler has NVIDIA's `nvtt.dll`, so it may compress a float source itself with `format = "BC6H_UF16"` and
  `apply_processing = true`. A build would tell. BC6H is lossy, so the skies need a look for banding. With the
  bundle's own compression it would save only a few MB a sky, not seven eighths of 33.5 MB.

## Release

- [ ] Right before release, publish the mod again as a new Workshop item, so Steam shows it as new. The item it has now
  is 3848609062. These name that id and need the new one:
  - `mini_missions_v1_port/itemV2.cfg`: `published_id`.
  - Custom Missions' Workshop description, `custom_content/itemV2.cfg`: the Mission Mods link
    `https://steamcommunity.com/sharedfiles/filedetails/?id=3848609062`. Then a full upload of Custom Missions.
  - On Steam: the new item needs Custom Missions Support in its Required Items.
  - The game knows the levels by `<Workshop id>_<level>` keys, like `3848609062_waterfront`, so those change with it.
    Nothing in the repo names them.

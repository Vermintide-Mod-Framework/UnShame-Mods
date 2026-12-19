# Red Moon Inn: plan

The inn replaces the keep. What the keep has comes from the Modding Tools Content's source of the keep,
`levels/inn/world.level`: its units, their script data, and the flow they need.

## 1. The inn in place of the keep

- [x] The inn is a hub level of its own, `red_moon_inn`: a copy of the keep's settings (`inn_level`) with the inn's level, and
  the keep's packages without its occlusion data. The game checks for the keep by its settings' `hub_level`, so those checks
  keep working.
- [x] The inn is added through Custom Missions, made with `vmb add level` (2026-12-06, the user asked): a hidden level, so
  it isn't on the map. `level_settings.lua` has the keep's settings written out, which editor test runs read too, and
  `level.lua` names the level, its pictures and the keep's packages. It used to copy `LevelSettings.inn_level`, which
  crashed ToolCenter test runs (2026-12-06): the game loads the DLCs' level settings before it defines its own levels.
  The keep's packages, without its tome, are in `level_settings.lua` too, and test runs add them to the inn's package
  in the Content. Its key comes from Custom Missions, which also adds it to the network
  lookups, shows its loading screen and picture, and looks up its texts. The mod now needs Custom Missions Support.
  The sign and the loading screen are in vmb's places in the level's folder. The lobby browser's small picture is cut
  from the loading screen with `port_level_images.py --source`. The music bank is made with `vmb add soundbank` from
  Wwise's `red_moon_inn_music.bnk`, so its event's duration type is vmb's `"Unknown"` instead of `"Infinite"`.
- [x] For the user in the game: the inn still loads in place of the keep, with its name, sign and loading screen.
- [x] While the mod is on and its Replace The Keep option is set (the default), the host loads the inn wherever it would load
  the keep, or one of the keeps it loads during events (`inn_level_celebrate`, `inn_level_halloween`, `inn_level_skulls`,
  `inn_level_sonnstill`), including when coming back from the Chaos Wastes and Versus hubs.
- [x] Turning the mod or the option on or off in the keep or the inn loads the other one. Only the host can.
- [x] Clients load the level the host tells them to, whatever their option. Everyone needs the mod, whose level Custom
  Missions adds to the game's lookups. The lobby browser leaves out lobbies whose level it doesn't know.
- [x] With the mod off, a player stays out of the inn: the lobby browser hides lobbies in it, and a client that gets there
  (a friend join, an invite, the host loading it, or turning the mod off there) leaves.
- [x] The level's name and loading screen: `level_red_moon_inn` in the mod's texts, and the loading view shows the mod's
  picture of the inn. The level's image, which the lobby browser shows, is the inn's sign, in the
  shape of the keep's (`level_icon_inn_level`).
- [x] Occlusion culling: the inn has its own Umbra tome (2026-12-02), computed by the user from one view volume around the
  inn (`umbra_view_volume_1x1`), and listed under `tome` in the mod's package. Without it, the inn was culled with another
  level's tome after coming back from that level: random parts hidden at random angles. The Vermintide 1 Mini-Missions mod
  had just added Well Watch's tome, which loads with that mod and stays loaded, as the keep's would (the inn leaves out the
  keep's tome packages for that reason). The hero rooms are spawned at runtime and have no tomes; the view volume covers
  them, and the door blockers and fog voids that stand in for a room aren't occluders.
- [x] For the user in the game: that nothing in the inn is culled wrongly after coming back from Well Watch.

## 2. Hero rooms

Custom code. Vermintide 2 still has Vermintide 1's `RoomHandler`, `RoomManagerServer` and `RoomManagerClient`, unused.

- [x] The four room anchors: the mod's `room_anchor` unit, an editor gizmo with a room id, at Vermintide 1's places.
- [x] Which hero is in which room: a player's room is the anchor with the number of their slot in the party, and its level is
  their hero's. The game syncs the slots and the heroes, so every machine spawns the same rooms, with no messages of the
  mod's own.
- [x] A room changes when its player changes hero, and goes when they leave. Players in a room that goes, or in its doorway,
  are moved out in front of its door first, and its candle flames and other effects are turned off.
- [x] A room's door opens when the room comes and closes when it goes, to Vermintide 1's open angles, with its sound.
  While the room is gone, a blocker stops players in the doorway and black fog hides it.
- [x] Players spawn in their room, at the spawn point in its level, which Vermintide 1 has there. A player without a room, such
  as a fifth one, spawns at the inn's spawn points.
- [x] Each room's shell: Vermintide 1's unit `cdbe953451525322` isn't in Vermintide 2, so each hero's room level has one built
  in the editor, as Vermintide 1 has it in each.

## 3. Keep interactables

The keep's text-only interactables and paintings move the camera to the `menu_interaction_camera` with the same
`camera_interaction_name`. They work without one, and the camera then stays where it is.

1. - [x] The map: `inn_map_01` (`map_access`).
2. - [x] Inventory: the armory box opens equipment (`prop_inventory_chest`).
3. - [x] Ammo: the inn's one `pickup_spawner` gives ammo only.
4. - [x] The forge: `forge_anvil_01_tier_03`, which has the forge's interaction (`forge_access`).
5. - [x] The Emporium of Wonders: `interactable_store_trigger` (`store_access`).
   - [x] Okri's challenges: `achievment_interactable` (`achievement_access`).
   - [x] Rewards: the keep's loot chest, as the mod's own copy `gameplay_loot_chest_keep_01_rewards`, with the rewards base's
     `loot_access`.
   - [x] The handbook: `interactive_tutorial` (`handbook_access`).
   - [x] Hero selection: `gameplay_prestige_skull_01` (`characters_access`).
6. - [x] The Bridge of Shadows: `end_zone_01_inn` and `end_zone_02_inn`, with the portal's marker (`objective_unit_waystone`),
     outside the front door, without the pylon.
7. - [x] Lohner: `chr_inkeeper`, his dialogue trigger (`interactable_dialogue_trigger`) and the store. The level's flow
     hides his hammer and makes the trigger have him talk, as in the keep.
   - [x] Vermintide 1's animations: the inn's Lohner is the same unit as the keep's, and his default state cycles Vermintide 1's
     idles behind the bar (`idle` to `idle_6`, with `talk_1` to `talk_3`). His unit also has the keep's poses, which flow can
     switch to with an animation event: `idle_shop`, `idle_sitting`, `idle_table_map` and `construction_idle`.
   - [x] The lines he says now and then: the keep's three random timers for his idle lines, started when the inn loads.
   - [x] His greetings (`nik_greeting`, `nik_greeting_level`), from the keep's flow, when a player first comes into the bar room.
     The dialogue system is told the weather is rainy, evening or night at random, which his greetings depend on.
8. - [x] Olesya's tally (`keep_vom_leaderboard`), the weave select book (`keep_vom_level_select`), the athanor
     (`keep_vom_magic_forge`), and the weave portal (`end_zone_03_inn`, with `objective_unit_waystone_weave`).
9. - [x] The lodestone (`lodestone_difficulty_interactable`, `difficulty_selection_access`) sets the difficulty of Back to
     Ubersreik's hidden level, and the rune device beside it (`luckstone_rune_device_01`, `luckstone_access`) starts it. The
     keep's flow for both is in the level: the lodestone's five `networked_boolean_lodestone_difficulty` units give every
     player its difficulty, and the rune device reads the three rune achievements.
10. - [x] Talents: the keep's table in the courtyard (`talents_interactable`, `talents_access`, which opens the talents in the
      hero menu) in place of the inn's table on the far side.
11. - [x] Cosmetics: `interactive_cosmetic` (`cosmetics_access`).
12. - [x] The event stand (`keep_event_interaction`), in the object set `flow_event_interaction`. The game hides every
      `flow_` set when a level starts, and the inn's flow never turned this one on, so the stand never showed
      (2026-12-13). In the game it is now the Tome of Triumph, which stays when no live event is active and then
      points players to the Weekly Challenges and the week's Weekly Event (the user, from the latest release's notes).
      So the flow turns the set on when the level loads ("Set Flow Object Set Enabled"), with no condition. A first
      version asked the backend for an active live event first ("Get Current Active Special Event"), and the stand
      didn't show in modded play. The Content's keep and the Lua source (6.12.1) are older than the Tome of Triumph.
      The node's set is `event_interaction`, without `flow_`: the game adds the prefix itself
      (`GameModeManager.flow_cb_set_flow_object_set_enabled`), as the keep's nodes name `weather_sunny_day` for the set
      `flow_weather_sunny_day`. With the full name the inn crashed on load ("Object set flow_event_interaction does not
      exist", 2026-12-13).
    - [x] For the user in the editor: reload the level and save it, which writes the flow the game runs.
    - [x] For the user in the game: the stand shows, and using it opens the Tome of Triumph.

Left out:

- the training dummies, which the menu opens, but one: a dummy in the cellar;
- potions and bombs;
- Olesya herself (`chr_npc_ferry_lady_upgraded`), and the keep's flow that moves her and plays her lines;
- the keep's rune effects on the lodestone;

## 4. Chaos Wastes and Versus in the cellar

Each is an interaction that starts a vote and loads its hub. A level can't give a unit extensions, so each door is the mod's
own copy of a door unit, with the interaction and an outline:

- [x] Chaos Wastes: `generic_door_01_chaos_wastes`, with the keep door's `deus_door_transition`.
- [x] Versus: `generic_wood_door_01_versus`, with the keep lever's `carousel_door_transition`.
- [x] A ladder goes up to the door that can't be reached (`generic_ladder_6m`).

## Also needed

- [x] Spawn points: the inn has 4, which the game gives each slot before its room comes. Players coming back from the Chaos
  Wastes, Versus or weaves spawn in their rooms like everyone else.
- [x] The idle camera, which shows while a player has no hero (when swapping heroes): the inn's camera, as the keep sets its
  own from its flow.
- [x] Shadows: the game gives shadows to only one or two lights at a time, so only the chandelier and the fireplace's lights
  cast them.
- [x] Sound: ambience, music and reverb. The inn's sound environment has Vermintide 1's small room reverb and the keep's room tone, its
  emitters play the keep's sounds, and the level sets the keep's rainy weather for them. Vermintide 1's inn music isn't in
  Vermintide 2: the mod's own bank plays the six of its tracks that are on the soundtrack, in random order as Vermintide 1
  does.
- [x] Vermintide 1's flow that wasn't converted: its level flow, 9 triggers and 8 stories (keyframed animations). It is
  compiled, and only the names of the game functions it calls can be read. What it did, and where it stands:
  - [x] Lohner's lines, now the keep's.
  - [x] The sound and environment volumes.
  - [x] The room doors' stories.
- [x] The fur rug by the fireplace, which Vermintide 2 doesn't have: ported from Vermintide 1's bundle by
  `tools/port_unit.py`, as Fatshark allows Vermintide 1's assets in mods, and placed where Vermintide 1 has it, in place of the
  wizard carpet that stood in for it. Checked in the game (2026-12-19).
- [x] The 4 m beams. Vermintide 2 made `generic_wood_beam_4m_01/02/03` again as uneven logs that don't match Vermintide
  1's, so the inn used the wizard tower's square beams. Since 2026-12-15 it has Vermintide 1's own beams, ported with
  `tools/port_unit.py --solid --vt1-materials` as `levels/red_moon_inn/units/generic_wood_beam_4m_01/02/03` (the user
  asked). They share Vermintide 1's material as `m_549b228b`. The inn and the five rooms were swapped in place, and
  `INN_REPLACEMENTS` places them when the inn is converted again. For the user in the editor: reload each level and save;
  for the inn, generate its nav mesh and bake Umbra first. Then check them in the game. Done (2026-12-19).
- [x] Building the mod: `vmb generate` lists the game files the mod uses, and `vmb build` builds it with them.
- [x] Reloading mods in the inn (the user asked, 2026-12-18). A reload unloads the mod's package, which has the inn's
  level, so it used to be blocked in the inn. Now the host goes to the Chaos Wastes hub (`morris_hub`), the mods reload
  there, and the host comes back to the inn. The step of the trip is kept in a persistent table, as the reload makes
  the mod again. A level of the mod's own can't be the stop between, as its package unloads too.
  - The keep was the stop at first. The user chose the Chaos Wastes hub instead, as it is much smaller (2026-12-18):
    its `world.level` in the Content is 1.9 MB to the keep's 13.4 MB, and its packages are `inn_dependencies`, which
    the inn loads too, and its own. Going there switches the game from Adventure to Chaos Wastes, as the keep's Chaos
    Wastes portal does, and coming back switches it back. Bots leave in that hub (`no_bots_allowed`) and come back in
    the inn. The Chaos Wastes map (`dlc_morris_map`) is smaller still, but its game mode reads the current expedition.
  - A client can't take the party along, so a client still can't reload in the inn.
  - Custom Missions Support now calls off a reload in any custom level, and calls the level's `on_reload` instead if
    it has one. The inn's is the trip, which used to be the inn's own reload hook (2026-12-19).
  - Left as it is (the user, 2026-12-19): a second reload during the fade out of the inn isn't blocked, since the level
    key already reads `morris_hub` then. It would reload the mods while the inn is still loaded.
- [x] For the user in the game: reload mods in the inn as host, alone and with a client.

## Order

1. The inn in place of the keep, with everyone needing the mod.
2. The keep's interactables.
3. The level's name, image and loading screen.
4. Chaos Wastes and Versus.
5. Hero rooms.

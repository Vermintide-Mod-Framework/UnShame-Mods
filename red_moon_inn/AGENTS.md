# Working on The Red Moon Inn

The Red Moon Inn replaces the keep with Vermintide 1's inn. What the keep has comes from the keep's source in the
Modding Tools Content, `levels/inn/world.level`. That covers its units, their script data and the flow they need.

## The inn in place of the keep

- The inn is a hub level of its own, `red_moon_inn`. Its settings are a copy of the keep's settings (`inn_level`) with
  the inn's level. It has the keep's packages without the keep's occlusion data. The game checks for the keep by its
  settings' `hub_level`, so those checks keep working.
- The inn is added through Custom Missions. It's a hidden level, so it isn't on the map. The mod needs Custom Missions Support.
- `level_settings.lua` has the keep's settings written out. Editor test runs read it too.
- `level_settings.lua` doesn't copy `LevelSettings.inn_level`. That crashed Toolcenter test runs, since the game loads
  the DLCs' level settings before it defines its own levels (2026-12-06).
- The keep's packages, without its tome, are in `level_settings.lua` too. Test runs add them to the inn's package in
  the Content.
- `level.lua` names the level, its pictures and the keep's packages.
- The inn's key comes from Custom Missions. Custom Missions also adds it to the network lookups, shows the inn's loading
  screen and picture, and looks up its texts.
- The sign and the loading screen are in the level's folder, under the names vmb gives a level's pictures. The lobby
  browser's small picture is cut from the loading screen with `port_level_images.py --source`.
- The music bank is made with `vmb add soundbank` from Wwise's `red_moon_inn_music.bnk`. So its event's duration type
  is vmb's `"Unknown"`, not `"Infinite"`.
- While the mod is on and its Replace The Keep option is set, the host loads the inn wherever it would load the keep.
  The option is set by default. This includes the keeps the game loads during events (`inn_level_celebrate`,
  `inn_level_halloween`, `inn_level_skulls`, `inn_level_sonnstill`). It also includes coming back from the Chaos Wastes
  and Versus hubs.
- Turning the mod or the option on or off in the keep or the inn loads the other one. Only the host can do that.
- Clients load the level the host tells them to, whatever their option. Everyone needs the mod. Custom Missions adds
  its level to the game's lookups. The lobby browser leaves out lobbies whose level it doesn't know.
- With the mod off, a player stays out of the inn. The lobby browser hides lobbies in it. A client that gets there
  leaves. It can get there by a friend join, an invite, the host loading the inn, or turning the mod off there.
- The level's name is `level_red_moon_inn` in the mod's texts. The loading view shows the mod's picture of the inn.
- The lobby browser shows the level's image. It's the inn's sign, in the shape of the keep's image
  (`level_icon_inn_level`).

## Occlusion culling

- The inn has its own Umbra tome. It's computed from one view volume around the inn (`umbra_view_volume_1x1`). It's
  listed under `tome` in the mod's `levels.package`.
- Without its own tome, the inn is culled with another level's tome after coming back from that level. Random parts are
  then hidden at random angles.
- Well Watch's tome, from the Vermintide 1 Mini-Missions mod, loads with that mod and stays loaded. The keep's tome
  would stay loaded the same way. So the inn leaves out the keep's tome packages.
- The hero rooms are spawned at runtime and have no tomes. The view volume covers them. The door blockers and fog voids
  that stand in for a room aren't occluders.

## Hero rooms

- The hero rooms are custom code. Vermintide 2 still has Vermintide 1's `RoomHandler`, `RoomManagerServer` and
  `RoomManagerClient`, unused.
- The four room anchors are at Vermintide 1's places. An anchor is the mod's `room_anchor` unit, an editor gizmo with a
  room id.
- A player's room is the anchor with the number of their slot in the party. The room's level is their hero's. The game
  syncs the slots and the heroes. So every machine spawns the same rooms, with no messages of the mod's own.
- A room changes when its player changes hero, and goes when they leave. Players in a room that goes, or in its doorway,
  are moved out in front of its door first. Its candle flames and other effects are turned off.
- A room's door opens when the room comes and closes when it goes, with its sound. It opens to Vermintide 1's open
  angles. While the room is gone, a blocker stops players in the doorway and black fog hides it.
- Players spawn in their room, at the spawn point in its level. Vermintide 1 has a spawn point there too. A player
  without a room, such as a fifth one, spawns at the inn's spawn points.
- Vermintide 1's room shell unit `cdbe953451525322` isn't in Vermintide 2. So each hero's room level has a shell built
  in the editor, as Vermintide 1 has one in each.

## The keep's interactables

- The keep's text-only interactables and paintings move the camera to the `menu_interaction_camera` with the same
  `camera_interaction_name`. They work without one, and the camera then stays where it is.
- The map is `inn_map_01` (`map_access`).
- The armory box opens the equipment (`prop_inventory_chest`).
- The inn's one `pickup_spawner` gives ammo only.
- The forge is `forge_anvil_01_tier_03`, which has the forge's interaction (`forge_access`).
- The Emporium of Wonders is `interactable_store_trigger` (`store_access`).
- Okri's challenges are `achievment_interactable` (`achievement_access`).
- The rewards are in the mod's own copy of the keep's loot chest, `gameplay_loot_chest_keep_01_rewards`. It has the
  rewards base's `loot_access`.
- The handbook is `interactive_tutorial` (`handbook_access`).
- Hero selection is `gameplay_prestige_skull_01` (`characters_access`).
- The Bridge of Shadows is `end_zone_01_inn` and `end_zone_02_inn`, with the portal's marker
  (`objective_unit_waystone`). It's outside the front door, without the pylon.
- Olesya's tally is `keep_vom_leaderboard`. The weave select book is `keep_vom_level_select`. The athanor is
  `keep_vom_magic_forge`. The weave portal is `end_zone_03_inn`, with `objective_unit_waystone_weave`.
- The lodestone (`lodestone_difficulty_interactable`, `difficulty_selection_access`) sets the difficulty of Back to
  Ubersreik's hidden level. The rune device beside it (`luckstone_rune_device_01`, `luckstone_access`) starts that
  level. The keep's flow for both is in the level. The lodestone's five `networked_boolean_lodestone_difficulty` units
  give every player its difficulty. The rune device reads the three rune achievements.
- The talents use the keep's table, in the courtyard, in place of the inn's table on the far side. It's
  `talents_interactable` with `talents_access`, which opens the talents in the hero menu.
- Cosmetics are `interactive_cosmetic` (`cosmetics_access`).

### Lohner

- Lohner is `chr_inkeeper`, with his dialogue trigger (`interactable_dialogue_trigger`) and the store. The level's flow
  hides his hammer and makes the trigger have him talk, as in the keep.
- The inn's Lohner is the same unit as the keep's. His default state cycles Vermintide 1's idles behind the bar, `idle`
  to `idle_6` with `talk_1` to `talk_3`.
- His unit also has the keep's poses. Flow can switch to them with an animation event. They are `idle_shop`,
  `idle_sitting`, `idle_table_map` and `construction_idle`.
- The keep's three random timers for his idle lines start when the inn loads.
- His greetings (`nik_greeting`, `nik_greeting_level`) come from the keep's flow. He says them when a player first comes
  into the bar room. His greetings depend on the weather. The dialogue system is told it's rainy, evening or night at
  random.

### The event stand

- The event stand (`keep_event_interaction`) is in the object set `flow_event_interaction`. The game hides every
  `flow_` set when a level starts.
- The inn's flow turns the set on when the level loads, with "Set Flow Object Set Enabled" and no condition.
- In the game the stand is the Tome of Triumph. It stays when no live event is active. It then points players to the
  Weekly Challenges and the week's Weekly Event. The Content's keep and the Lua source (6.12.1) are older than the Tome
  of Triumph.
- The flow doesn't ask the backend for an active live event first ("Get Current Active Special Event"). With that check
  the stand didn't show in modded play.
- The node's set is `event_interaction`, without `flow_`. The game adds the prefix itself
  (`GameModeManager.flow_cb_set_flow_object_set_enabled`). The keep's nodes name `weather_sunny_day` for the set
  `flow_weather_sunny_day` the same way. With the full name, the inn crashed on load with "Object set
  flow_event_interaction does not exist" (2026-12-13).

### Left out

- The training dummies, which the menu opens, are left out, but for one dummy in the cellar.
- Potions and bombs are left out.
- Olesya herself (`chr_npc_ferry_lady_upgraded`) is left out. So is the keep's flow that moves her and plays her lines.
- The keep's rune effects on the lodestone are left out.

## Chaos Wastes and Versus in the cellar

- Each is an interaction that starts a vote and loads its hub.
- A level can't give a unit extensions. So each door is the mod's own copy of a door unit, with the interaction and an
  outline.
- The Chaos Wastes door is `generic_door_01_chaos_wastes`, with the keep door's `deus_door_transition`.
- The Versus door is `generic_wood_door_01_versus`, with the keep lever's `carousel_door_transition`.
- A ladder goes up to the door that can't be reached (`generic_ladder_6m`).

## The level

- The inn has 4 spawn points. The game gives each slot one before its room comes. Players coming back from the Chaos
  Wastes, Versus or weaves spawn in their rooms like everyone else.
- The idle camera shows while a player has no hero, as when swapping heroes. It's the inn's own camera, as the keep
  sets its own from its flow.
- The game gives shadows to only one or two lights at a time. So only the chandelier and the fireplace's lights cast
  them.
- The inn's sound environment has Vermintide 1's small room reverb and the keep's room tone. Its emitters play the
  keep's sounds. The level sets the keep's rainy weather for them.
- Vermintide 1's inn music isn't in Vermintide 2. The mod's own bank plays the six of its tracks that are on the
  soundtrack. It plays them in random order, as Vermintide 1 does.
- Vermintide 1's level flow, 9 triggers and 8 stories (keyframed animations) weren't converted. They're compiled, and
  only the names of the game functions they call can be read. What they did is done another way. Lohner's lines are
  the keep's. The level has its own sound and environment volumes. The hero rooms' code opens and closes the room
  doors.
- The fur rug by the fireplace isn't in Vermintide 2. It's ported from Vermintide 1's bundle by `tools/port_unit.py`, as
  Fatshark allows Vermintide 1's assets in mods. It's placed where Vermintide 1 has it. It was checked in the game
  (2026-12-19).
- Vermintide 2 made `generic_wood_beam_4m_01/02/03` again as uneven logs that don't match Vermintide 1's. So the inn
  and the five rooms have Vermintide 1's own 4 m beams. They're ported with `tools/port_unit.py --solid
  --vt1-materials` as `levels/red_moon_inn/units/generic_wood_beam_4m_01/02/03`. They share Vermintide 1's material as
  `m_549b228b`. `INN_REPLACEMENTS` places them when the inn is converted again. They were checked in the game
  (2026-12-19).

## Building

- `vmb generate` lists the game files the mod uses, and `vmb build` builds the mod with them.

## Reloading mods in the inn

- A reload unloads the mod's package, which has the inn's level. So in the inn, the host goes to the Chaos Wastes hub
  (`morris_hub`), the mods reload there, and the host comes back to the inn.
- The step of the trip is kept in a persistent table, as the reload makes the mod again.
- A level of the mod's own can't be the stop between, as its package unloads too.
- The Chaos Wastes hub is the stop because it's much smaller than the keep. Its `world.level` in the Content is 1.9 MB
  to the keep's 13.4 MB. Its packages are its own and `inn_dependencies`, which the inn loads too.
- Going there switches the game from Adventure to Chaos Wastes, as the keep's Chaos Wastes portal does. Coming back
  switches it back. Bots leave in that hub (`no_bots_allowed`) and come back in the inn.
- The Chaos Wastes map (`dlc_morris_map`) is smaller still, but it isn't the stop. Its game mode reads the current
  expedition.
- A client can't take the party along, so a client can't reload in the inn.
- Custom Missions Support calls off a reload in any custom level. It calls the level's `on_reload` instead, if it has
  one. The inn's `on_reload` is the trip.
- A second reload during the fade out of the inn isn't blocked, since the level key already reads `morris_hub` then.
  It would reload the mods while the inn is still loaded. It's left as it is.

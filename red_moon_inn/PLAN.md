# Red Moon Inn: plan

The inn replaces the keep. What the keep has comes from the Modding Tools Content's source of the keep,
`levels/inn/world.level`: its units, their script data, and the flow they need.

## 1. The inn in place of the keep

- [x] The inn is a hub level of its own, `red_moon_inn`: a copy of the keep's settings (`inn_level`) with the inn's level, and
  the keep's packages without its occlusion data. The game checks for the keep by its settings' `hub_level`, so those checks
  keep working.
- [x] While the mod is on and its Replace The Keep option is set (the default), the host loads the inn wherever it would load
  the keep, or one of the keeps it loads during events (`inn_level_celebrate`, `inn_level_halloween`, `inn_level_skulls`,
  `inn_level_sonnstill`), including when coming back from the Chaos Wastes and Versus hubs.
- [x] Turning the mod or the option on or off in the keep or the inn loads the other one. Only the host can.
- [x] Clients load the level the host tells them to, whatever their option. Everyone needs the mod, which adds the inn's key
  to the game's lookups. The lobby browser leaves out lobbies whose level it doesn't know.
- [x] With the mod off, a player stays out of the inn: the lobby browser hides lobbies in it, and a client that gets there
  (a friend join, an invite, the host loading it, or turning the mod off there) leaves.
- [x] The level's name and loading screen: its settings name it `level_name_red_moon_inn`, which the mod looks up, and the
  loading view shows the mod's picture of the inn. The level's image (`level_icon_inn_level`) is still the keep's.

## 2. Hero rooms

Custom code. Vermintide 2 still has Vermintide 1's `RoomHandler`, `RoomManagerServer` and `RoomManagerClient`, unused.

- [x] The four room anchors: the mod's `room_anchor` unit, an editor gizmo with a room id, at Vermintide 1's places.
- [x] Which hero is in which room: a player's room is the anchor with the number of their slot in the party, and its level is
  their hero's. The game syncs the slots and the heroes, so every machine spawns the same rooms, with no messages of the
  mod's own.
- [x] A room changes when its player changes hero, and goes when they leave. Players in a room that goes are moved out to its
  anchor first.
- [x] A room's door opens when the room comes and closes when it goes, as Vermintide 1's stories swing it, with its sound.
- [ ] Players spawn in their room.
- [ ] Each room's shell (Vermintide 1's unit `cdbe953451525322`) isn't in Vermintide 2. Room 2 has a stand-in made of the
  inn's floor and plaster wall pieces, to be replaced with shells built in the editor.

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

Left out:

- the training dummies, which the menu opens;
- potions and bombs;
- Olesya herself (`chr_npc_ferry_lady_upgraded`), and the keep's flow that moves her and plays her lines;
- the keep's rune effects on the lodestone;
- spawn points for coming back from weaves (`from_game_mode = "weave"`): players come back at the default ones.

## 4. Chaos Wastes and Versus in the cellar

Each is an interaction that starts a vote and loads its hub. A level can't give a unit extensions, so each door is the mod's
own copy of a door unit, with the interaction and an outline:

- [x] Chaos Wastes: `generic_door_01_chaos_wastes`, with the keep door's `deus_door_transition`.
- [x] Versus: `generic_wood_door_01_versus`, with the keep lever's `carousel_door_transition`.
- [x] A ladder goes up to the door that can't be reached (`generic_ladder_6m`).

## 5. Cosmetics

1. - [ ] Completion banners: Vermintide 2's banners (`difficulty_banner_vt2_tier_*`, `difficulty_banner_vt1_remaster_tier_*`)
     where Vermintide 1's were. The inn has five `difficulty_banner_05`, which don't change with completion. The keep shows
     the leader's highest completed difficulty with its flow, which gives it to every player through `networked_boolean`
     units (`networked_boolean_difficulty_*`), as with the lodestone.
2. - [ ] Trophy displays on the walls, where the pieces Vermintide 2 doesn't have were (see `missing.txt`). Placed so far: two
     duellist seals, the Grey Seer trophy and a dagger. The keep shows its trophies by achievement the same way
     (`networked_boolean_trophy_*`).

## Also needed

- [x] Spawn points: the inn has 4 for the default case and 4 each for coming back from the Chaos Wastes and Versus
  (`from_game_mode` of `"deus"` and `"versus"`).
- [x] The idle camera, which shows while a player has no hero (when swapping heroes): the inn's camera, as the keep sets its
  own from its flow.
- [x] Shadows: the game gives shadows to only one or two lights at a time, so only the chandelier and the fireplace's lights
  cast them.
- [x] Sound: ambience, music and reverb. The inn's sound environment has Vermintide 1's small room reverb and the keep's room tone, its
  emitters play the keep's sounds, and the level sets the keep's rainy weather for them. Vermintide 1's inn music isn't in
  Vermintide 2: the mod's own bank plays the six of its tracks that are on the soundtrack, in random order as Vermintide 1
  does, and a louder copy of the keep's rooftop rain.
- [x] Vermintide 1's flow that wasn't converted: its level flow, 9 triggers and 8 stories (keyframed animations). It is
  compiled, and only the names of the game functions it calls can be read. What it did, and where it stands:
  - [x] Lohner's lines, now the keep's.
  - [x] The sound and environment volumes.
  - [x] The room doors' stories.
- [x] Building the mod: `vmb resolve-sources` lists the game files the mod uses, and `vmb build` builds it with them.

## Order

1. The inn in place of the keep, with everyone needing the mod.
2. The keep's interactables.
3. The level's name, image and loading screen.
4. Cosmetics.
5. Chaos Wastes and Versus.
6. Hero rooms.

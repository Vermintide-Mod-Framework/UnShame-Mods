# Red Moon Inn: plan

The inn replaces the keep. What the keep has comes from the Modding Tools Content's source of the keep,
`levels/inn/world.level`: its units, their script data, and the flow they need.

## 1. The inn in place of the keep

- [x] The inn is a hub level of its own, `red_moon_inn`: a copy of the keep's settings (`inn_level`) with the inn's level, and
  the keep's packages without its occlusion data. The game checks for the keep by its settings' `hub_level`, so those checks
  keep working.
- [x] While the mod is on, the host loads the inn wherever it would load the keep, or one of the keeps it loads during events
  (`inn_level_celebrate`, `inn_level_halloween`, `inn_level_skulls`, `inn_level_sonnstill`), including when coming back from
  the Chaos Wastes and Versus hubs.
- [x] Turning the mod on or off in the keep loads the other one. Only the host can.
- [x] Clients load the level the host tells them to. Everyone needs the mod, which adds the inn's key to the game's lookups.
  The lobby browser leaves out lobbies whose level it doesn't know.
- [ ] The level's name, image and loading screen are fields of the same settings.

## 2. Hero rooms

Custom code. Vermintide 2 still has Vermintide 1's `RoomHandler`, `RoomManagerServer` and `RoomManagerClient`, unused.

- [ ] The four room anchors, as units with `room_id` script data.
- [ ] Which hero is in which room, sent to the other players with VMF's network messages.
- [ ] A room changes when its player changes hero in the keep.
- [ ] Players spawn in their room.
- [ ] Each room's shell (Vermintide 1's unit `cdbe953451525322`) isn't in Vermintide 2, so the rooms have no walls yet.

## 3. Keep interactables

The keep's `menu_interaction_camera` units aren't needed: nothing in the game uses them anymore.

1. - [x] The map: `inn_map_01` (`map_access`).
2. - [x] Inventory: the armory box opens equipment (`prop_inventory_chest`).
3. - [ ] Ammo and potions, no bombs: the keep's `pickup_spawner` units. The inn's one spawner gives ammo only: its potions are
     turned off.
4. - [x] The forge: `forge_anvil_01_tier_03`, which has the forge's interaction (`forge_access`).
5. - [x] The Emporium of Wonders: `interactable_store_trigger` (`store_access`).
   - [x] Okri's challenges: `achievment_interactable` (`achievement_access`).
   - [ ] Rewards: `interactive_loot_piedestal` (`loot_access`). The inn has the keep's loot chest, `gameplay_loot_chest_keep_01`,
     which is only a prop.
   - [x] The handbook: `interactive_tutorial` (`handbook_access`).
   - [x] Hero selection: `gameplay_prestige_skull_01` (`characters_access`).
6. - [x] The Bridge of Shadows: `end_zone_01_inn` and `end_zone_02_inn`, with the portal's marker (`objective_unit_waystone`),
     outside the front door, without the pylon.
7. - [x] Lohner: `chr_inkeeper`, his dialogue trigger (`interactable_dialogue_trigger`) and the store.
   - [ ] Vermintide 1's animations.
8. - [x] Olesya's tally (`keep_vom_leaderboard`), the weave select book (`keep_vom_level_select`), the athanor
     (`keep_vom_magic_forge`), and the weave portal (`end_zone_03_inn`, with `objective_unit_waystone_weave`).
   - [ ] Olesya herself (`chr_npc_ferry_lady_upgraded`), with the keep's flow that moves her and plays her lines.
9. - [ ] The dwarf lodestone: `lodestone_difficulty_interactable` (`difficulty_selection_access`). Where it goes is still to be
     decided.
10. - [x] Talents: the keep's table in the courtyard (`talents_interactable`, `talents_access`, which opens the talents in the
      hero menu) in place of the inn's table on the far side.
11. - [x] Cosmetics: `interactive_cosmetic` (`cosmetics_access`).

Left out: the training dummies, which the menu opens.

## 4. Chaos Wastes and Versus in the cellar

Each is an interaction that starts a vote and loads its hub. A level can't give a unit extensions, so each door is the mod's
own copy of a door unit, with the interaction and an outline:

- [x] Chaos Wastes: `generic_door_01_chaos_wastes`, with the keep door's `deus_door_transition`.
- [x] Versus: `generic_wood_door_01_versus`, with the keep lever's `carousel_door_transition`.
- [x] A ladder goes up to the door that can't be reached (`generic_ladder_6m`).

## 5. Cosmetics

1. - [ ] Completion banners: Vermintide 2's banners (`difficulty_banner_vt2_tier_*`, `difficulty_banner_vt1_remaster_tier_*`)
     where Vermintide 1's were. The inn has five `difficulty_banner_05`, which don't change with completion.
2. - [ ] Trophy displays on the walls, where the pieces Vermintide 2 doesn't have were (see `missing.txt`). Placed so far: two
     duellist seals, the Grey Seer trophy and a dagger.
3. - [ ] Paintings: a few of the main hall's in the hero rooms. The keep's paintings are slots of `KeepDecorationSystem`, and
     what a player hangs is saved for each slot, so how slots are named has to be checked.

## Also needed

- [ ] Spawn points: the inn has 4, all for the default case. The keep also has 4 each for coming back from weaves, the Chaos
  Wastes and Versus (`from_game_mode` of `"weave"`, `"deus"` and `"versus"`).
- [ ] The names of places on the HUD (`location_keep_*`), which come from volumes.
- [ ] The keep's flow: its `networked_boolean` units and its music events.
- [ ] Sound: ambience, music and reverb. Vermintide 1's inn music isn't in Vermintide 2.
- [ ] Vermintide 1's flow that wasn't converted: 9 triggers and 8 stories.
- [x] Building the mod: `vmb resolve-sources` lists the game files the mod uses, and `vmb build` builds it with them.

## Order

1. The inn in place of the keep, with everyone needing the mod.
2. The keep's interactables.
3. The level's name, image and loading screen.
4. Cosmetics.
5. Chaos Wastes and Versus.
6. Hero rooms.

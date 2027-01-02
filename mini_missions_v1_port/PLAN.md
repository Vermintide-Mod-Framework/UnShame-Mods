# Vermintide 1 Mini-Missions: plan

This file lists what is left to do. How the mod and its levels work, and why, is in `AGENTS.md`.

## Status

- Well Watch and Waterfront are released. Their changes since the last upload are in `CHANGELOG.md`.
- Wheat and Chaff and Black Powder are on the map and have their nav mesh, ledges and spawn zones. What's left is
  below, mostly checks in the game.
- Man the Ramparts is converted up to the user's steps: the nav mesh in the editor, then a test run. It is hidden from
  the map (`hidden = true` in its `level.lua`) until work on it starts.

## Every level

Each of these was done for Well Watch and Waterfront on 2026-12-19. The section "Well Watch and Waterfront" has what
changed there since.

- [ ] For the user in the editor, for each level: generate the nav mesh again, which bakes the nav tags and writes the
  level's `world_nav_tag_volumes.lua`, and save.
- [ ] For the user in the game: the invisible walls, and no enemies spawning in the `NO_SPAWN` volumes.
- [ ] For the user in the editor: reload each level and save, for the painting scraps.
- [ ] For the user in the game: 3 painting scraps spawn on each level. Picking one up counts on the mission panel's
  counter and toward the painting achievements in the quest book, and their rewards can be claimed.
- [ ] For the user in the game: hear the sound environments in Wheat and Chaff and Black Powder.
- [ ] For the user in the editor: reload each level's environment before saving it, or the save writes back the old
  texture paths. Then the sky and the lighting look the same in the game.
- [ ] For the user in the game: the map (group, order, pictures, descriptions), a loading screen, the terror events in
  a game started from the map, and no random bosses or patrols in the four event levels.
- [ ] For the user in the game: the lobby browser's list shows the levels' pictures.
- [ ] For the user in the game: the heroes' lines in each level, with subtitles.

## Well Watch and Waterfront

- [ ] For the user in the game: the ground's moss, dirt and wet patches, the sound inside the houses, and Waterfront's
  outdoor night ambience.
- [ ] For the user in the game: enemies use the ledges connected on 2026-12-30.

## Well Watch

- [ ] For the user in the game, with a client: a player who joins during a well's objective sees the well's health bar.
- [ ] For the user in the game, with a client: the client sees a destroyed well's poison cloud, and so does a player
  who joins during its 60 seconds.

## Waterfront

- [ ] For the user in the editor: three animated spawners with no id put their rat off the navmesh, and the game kills
  it (`forced`). At (-0.26, -39.95, -1.43) and (-1.46, -11.22, -1.43) the rat dropped about 3 m and landed with no
  navmesh. At (47.30, -15.79, -1.25) it had no navmesh within 20 m below. These are spawners the pacing hordes use.
  Move them onto the navmesh, or delete them.
- [ ] Run `/test waterfront` again: no rats die on the harbour floor, now that `volume_nav_harbour_floor_exclusive`
  keeps the navmesh off it.
- [ ] For the user in the game: heroes left in a caved-in area die, bots and downed players included.
- [ ] Run the `waterfront` suite's scenario for None the Wiser again. It failed on 2026-12-30 because of the test, which
  is fixed since.

## Wheat and Chaff

- [ ] For the user in the game: a test run of the whole mission. Players fit inside the escape coach, and closing its
  door with everyone inside ends the level.
- [ ] For the user in the game: without a dropped sack, the message for Special Delivery comes at the sixth delivery, and a win
  on Champion completes it (Champion). With a drop, neither happens.
- [ ] For the user in the game: the specials keep coming during the event, and the ledges connected on 2026-12-30 work.
- [ ] For the user in the game: using a career skill drops the sack. Try a skill without a weapon and a leap (Slayer or
  Battle Wizard). The Outcast Engineer, Necromancer and Sister of the Thorn can't use theirs with a sack.
- [ ] Run `/test wheat_and_chaff:ambush`. Then, for the user in the game: taking a sack from its spawner brings berzerkers or
  plague monks, and picking up a dropped one brings nothing.

## Black Powder

- [ ] For the user in the game: Olesya stands on the captain's deck, moves with the boat, waves, and speaks with
  subtitles when the players reach the boat. The line at the end comes half the time, since a hero has it otherwise.
- [ ] For the user in the game: a test run of the whole mission. All 8 barrels come, the boat takes them, and the level
  ends.
- [ ] For the user in the game: a win on Champion without killing a Rat Ogre completes High As A Kite (Champion), and
  one with a kill doesn't.
- [ ] For the user in the game: specials come during the whole event.
- [ ] Run `/test black_powder:ambush`. Enemies from `spawner_invis_directional_7` (128.6 -66.1 44.6) stood still without a
  path. The user added `climb_unit_edge_040` and `climb_unit_edge_043` next to it (2027-01-02).
- [ ] For the user in the game: the new main event, with rat and Chaos waves taking turns until the eighth barrel is on
  the boat.
- [ ] Shielded clan rats in the main event, in place of two of its six elite squads. Waits for the user's OK.
  - The third wave is slaves and Chaos warriors now, and the eleventh is slaves and berzerkers. Both become a wave of
    shielded clan rats without a squad: `event_medium_shield` and `event_extra_spice_small`. On Legend, that's 18 to 20
    slaves, 15 to 19 clan rats and 8 or 9 shielded clan rats.
  - The other ten waves, the Rat Ogres and the specials stay. So do the squads of the sixth, seventh, ninth and tenth
    wave: plague monks, berzerkers, Chaos warriors and plague monks.
  - They come from the `bridge_event_a` spawners like the other rats. They're the same unit as clan rats, so they have the
    same animations.
  - Add `skaven_clan_rat_with_shield` to the infantry the event counts before it sends the next wave.
- [ ] For the user in the editor: generate the nav mesh again, now that the nine scaffold frames don't block their gaps.
  Then, in the game: players fit between the beams and don't get stuck on them.
- [ ] Run `/test black_powder:barrel_events` and `/test black_powder:boat`. Then, for the user in the
  game: no shielded stormvermin with the first barrels, but a pack each time new ones spawn, also when they replace lost
  ones. The second barrel placed brings two disablers, the fourth a Rat Ogre and two, the sixth a Rat Ogre and three, and
  the eighth nothing.
- [ ] Run `/test black_powder:ambush`. Then, for the user in the game: taking a barrel from its spawner brings berzerkers or
  plague monks, and picking up a dropped one brings nothing.

## Man the Ramparts

- [ ] Left out: four kinds of huge planes (`7a770f7e` x14, `9ba58fa3` x5, `ed31b313` x2, `ef4e6b65` x4), whose
  materials aren't in any of Vermintide 1's bundles. The stories animate them, and the stories' 28 curves on them are
  left out too. The scatter of one unknown kind (687 instances) and the ivy brushes on it are left out.
- [ ] For the user in the editor: open `levels/mini_missions_v1_port/man_the_ramparts/world`, generate the nav mesh
  and ledges, and save. That save also writes the stories' timed events into the flow the game runs. Look at the bell
  (cauldron) and its chains, the tower, the merged city pieces, and what the missing planes leave empty.
- [ ] For the user in the game: a test run, above all the chains, the bell's fall and the tower's.

## Download size

- [ ] To try: Vermintide 2's own HDR skies are `BC6H_UF16` (`skydome_military` is 5.6 MB with mips), about an eighth
  of `R16G16B16A16F`. Their sources are already BC6H, and there's no BC6H encoder on this machine. The SDK's texture
  compiler has NVIDIA's `nvtt.dll`, so it may compress a float source itself with `format = "BC6H_UF16"` and
  `apply_processing = true`. A build would tell. BC6H is lossy, so the skies need a look for banding. With the
  bundle's own compression it would save only a few MB a sky, not seven eighths of 33.5 MB.

## Release

- [x] Publish the mod again as a new Workshop item, so Steam shows it as new. It is 3861289194, and the old one is
  3848609062. Custom Missions' description links the new one.
- [ ] Upload the mod when the user says so. Then move the changes in `CHANGELOG.md` out of "Not uploaded yet".
- [ ] Upload Custom Missions, so its Workshop description has the new link.
- [ ] On Steam, give the new item Custom Missions Support in its Required Items.

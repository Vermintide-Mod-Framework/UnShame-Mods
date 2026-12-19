# Review before release: plan

The findings of the review of vmb, Custom Missions Support, the Vermintide 1 Mini-Missions and The Red Moon Inn
(2026-12-19), with what was done about each. The reviews were the sweeps of each part and the reviews of the two pull
requests: [Vermintide-Mod-Builder#21](https://github.com/Vermintide-Mod-Framework/Vermintide-Mod-Builder/pull/21) and
[UnShame-Mods#5](https://github.com/Vermintide-Mod-Framework/UnShame-Mods/pull/5). GitHub can't show the second one's
diff, as it has over 300 files, so it was reviewed from the local checkout against master.

## Status

- [x] All reviews are in.
- [ ] The new `vmb.exe` is built but not copied to `C:\Git\vmb`, since `vmb watch` was running. Stop watch, copy it and
  start watch again.

## vmb

- [x] An `ignored_dirs` folder whose case in `config.json` differs from the folder's was still staged and scanned for
  `sources.txt`. Fixed: staging compares the folders in lower case (6d9f150).
- [x] Linking made a junction to a mod's levels folder that wasn't there, which crashes the level editor. Fixed: there's
  no link without the folder, and an old one is deleted (c03edb4).
- [x] A level named `generic`, `weaves` or after a Chaos Wastes or Weaves level's terror events used the game's terror
  events file in Toolcenter, and removing the level deleted the game's file. Fixed: those 37 names are refused, from a
  list (3ad6134).
- [x] A mod name typed in another case than its folder's went into the mod's Lua, where VMF needs it exact. Fixed: it's
  refused with "The folder is named my_mod, not My_Mod" (1408b03). Limiting names to lower case would have broken
  existing mods with upper case folders.
- [x] The `conflict_settings` comment in the `level_settings.lua` template named conflict_settings.lua twice. Fixed
  (1523ca6).
- [x] AGENTS.md said generate doesn't clean up stale levels. It does. Fixed (40bc711).
- Left as it is (the user): watching several mods, a mod that changes while another one builds can run twice.
- Left as it is (the user): the docs call `externalize` on by default. It's on in mods made with `vmb create`, and off
  in a mod without a `config.json`.

## Custom Missions Support

- Left as it is (the user): a client with an older copy of a level mod can crash. Lobbies, votes and joins only compare level keys, which
  are the same in both copies. If the host's copy has an achievement or mission the client's doesn't, the host sends an
  index the client has no entry for, and the client's statistics or mission code errors. The review suggests a short
  hash of each level's contents in the lobby data, with a different hash counting as a missing mission. Not run in the
  game. The review of the pull request said a statistic the client lacks makes a throwaway one. It doesn't:
  `_get_or_create_stat` calls `_create_stat`, which errors without a definition (`statistics_database.lua:301`).
- [ ] A client that reloads mods in the host's game goes back to its own lookup order (`custom_content.lua:68` always
  calls `use_own_order`). With other mission mods than the host's, votes, achievement counts and dialogue lines then
  point at the wrong level, or the client crashes. Only with developer mode. The fix would apply the host's order from
  the joined lobby again.
- [x] The level picture size fix in `registry.lua:335` hooks three classes of the legacy UI
  (`StartGameWindowSettings`, `StartGameWindowAdventureModeSettings`, `StartGameWindowTwitchGameSettings`). The current
  UI's matching function is in `StartGameWindowTwitchOverviewConsole`, which isn't hooked.
  - Question: move the fix to the current UI's class and drop the legacy hooks? Answer: no. They stay, as they only
    stop a crash (below). The user had legacy UI hooks that do more removed: The Last Stronghold's armory filter on the
    legacy inventory (9e08d44f).
  - Checked: the current UI's windows don't need the fix. They set the picture without asking the atlas for its size.
    The three legacy windows do ask, and can get a custom mission. Both layouts keep the selected mission in the same
    saved table (`PlayerData.mission_selection.custom`, `start_game_state_settings_overview.lua:455`). So a player who
    picks a custom mission in the current UI and then turns on the PC menu layout opens these windows with it, and
    without the fix they crash. The fix was added with the mission vote's (06af517a), which is shared by both layouts.

## The Red Moon Inn

- [x] The lobby filter that hides inn lobbies from players with the mod off was on the legacy UI's lobby browser. Fixed:
  it's on the current one (258de371). The mods' AGENTS.md now says the game has a legacy UI and a current UI, and mods
  hook only the current one.
- [x] The mod's description in the mod options was the placeholder "The Red Moon Inn description". Fixed: it's the
  first line of the Workshop description (258de371).
- Left as it is (the user): a second reload during the fade out of the inn isn't blocked, since the level key already
  reads `morris_hub`. It would reload the mods while the inn is still loaded.
- [ ] The comment above `on_all_mods_loaded` in `red_moon_inn.lua` says Custom Missions adds the inn before it runs.
  VMF runs the inn's first. Nothing depends on it.

## Vermintide 1 Mini-Missions

- Left as it is (the user): Waterfront's escape wait doesn't wait. `docks_warehouse_end_event` asks for the big wave, then waits up to 15 s
  for it to thin out. A horde only starts spawning about 4 s after it's asked for, so with few enemies left from the
  barrel waves the wait passes at once, and the spice and Chaos waves come on top of the big wave. Every other wave in
  the port has `step_delay` before its wait. Vermintide 1's event has the same order.
  - Question: is it the looping event or the one after the objective? Answer: the one-time escape after the barrels are
    in. The looping barrel waves have the delay.
- [ ] Bots can stay in carry-event mode for the rest of Waterfront. The warehouse turns it on, and only the end of
  `docks_warehouse_end_event` turns it off. If the players get out before that, `docks_warehouse_stop_end_event` stops
  the event, and the mode stays on through the ferry. The fix would add `disable_bots_in_carry_event` to the stop
  event. Vermintide 1 has the same gap. Well Watch turns it on and never off, as Vermintide 1 did.
  - Question: what does carry-event mode do? Answer: with three or more players up, bots go to the player furthest from
    the others instead of the one with the most people around. With two humans and two bots, each bot stays by one
    human. And a hurt bot never uses its healing item to free a spare one. Nothing breaks; the bots play a bit worse.

## Other mods in the pull request

- [ ] Custom Levels Testing's 21 test missions use the testing level's world but don't get its levels package, where
  the world now is. Starting one should fail to load. The fix would give each test mission the testing level's
  `package`.
- [ ] The Last Stronghold's `level_settings.lua` sets `no_bots_allowed = true`, with a comment saying it keeps bots out.
  The game never reads it for that, and bots still fill the party. What it does is stop nav tag volumes, so bots don't
  walk around Globadier gas. The fix would drop it, or correct the comment if that's wanted.

## Found sound

The reviews traced these and found nothing wrong:

- vmb: the level templates against what Custom Missions reads, rewriting only changed files, add and remove after a
  failure, the self-update zip, the upload, sound bank and link docs.
- Custom Missions: every hooked function against the game's source, the lookups built before mods load, the level key
  and conflict director sent by name, mission lists after joins and reloads, dedicated Versus servers, the ways into
  Chaos Wastes, Versus and Weaves, achievement counts on a loss.
- The inn: replacing the keep on every path, hero rooms, the reload trip's normal path, the interactables, dropped
  dialogue lines staying in step, the Tome of Triumph stand.
- Well Watch and Waterfront: terror event steps, compositions, breeds and spawners, the names the flow uses, missions,
  achievements and their hooks, the shared sky.
- Test Level, Developer Tools, Unreal Tournament and The Last Stronghold's wiring.

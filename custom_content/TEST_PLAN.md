# Custom Missions: test plan

Every check for this mod in the game. None of them has been run unless it says so. Each case says what is needed, what
to do, and what should happen. The texts in quotes are the ones the game shows. How each thing works is in `PLAN.md`.

## What is needed

- **Custom Missions Support**, this mod.
- **Custom Levels Testing**: 20 test missions in five groups, a Testing Level, and fake achievements. Its groups are
  Campaign 1 (a part row), Campaign 2 (two missions and a hidden one), Campaign 3 (nine missions and a name too long for
  one line), Campaign 4 (one mission and the Testing Level) and Campaign 5 (a full row, sorted by `group_order`). Each
  test mission has none to five achievements: a plain one, one counted to 10, one with three parts, one with a name
  too long for a line and no description, and one with a description of several lines. Test missions 6, 12 and 18
  have all five.
- **Vermintide 1 Mini-Missions**: Well Watch and Waterfront, with two achievements each.
- **Red Moon Inn**, for the custom hub cases.
- **Developer Tools**, for the chat commands `/achievement` and `/waterfront_objective`.

## One player

### The map

- **S1. The area tile.** With a mission mod on. The Custom Missions tile is right of the area grid, the size of the
  Campaign tile, with "Custom Missions" under it and its own picture inside the frame. The frame shows the lowest
  difficulty every shown mission was beaten on. Hovering it plays its music and shows the map's 3D background with no
  video.
- **S2. No mission mods.** With only this mod on. The tile is still there, with the plain frame. Picking it, with the
  mouse or a gamepad, opens a pop-up titled "No Custom Missions Found": "To play custom missions, subscribe to a mission
  mod on the Steam Workshop, enable it in the launcher and put it below the Custom Missions Support mod." The mission
  screen doesn't open. Open Workshop opens the game's Workshop page in the Steam overlay and closes the pop-up. Back
  only closes it. The tile can be picked again after either. Nothing behind the pop-up reacts while it is open.
- **S3. Only hidden missions.** With a mission mod whose missions are all hidden. The same as S2.
- **S4. The mission screen.** With Custom Levels Testing. The missions are in rows by group, four to a row and four
  rows to a page, the groups in order of their names. Campaign 1 is a part row. Campaign 2 shows two missions, not its
  hidden one. Campaign 3 takes three rows and continues on the second page under its name again. Campaign 5's missions
  are in reverse order of their keys. The pager sits under the bottom row and both arrows work.
- **S5. A long group name.** Campaign 3's name is moved left, split into lines, and cut short on the third.
- **S6. Missions without a picture or a description.** They show the game's generic mission picture and an empty
  description.
- **S7. Hidden levels.** Mini-Missions shows Well Watch and Waterfront only: Wheat and Chaff, Black Powder and Man the
  Ramparts are hidden. Red Moon Inn's inn isn't on the map.

### The mission panel

- **S8. What it shows.** For the mission under the cursor: its name and description, the completed difficulty, and
  "Completed With" with the careers it was beaten with. A mission that spawns painting scraps shows the scrap counter
  as "0/30".
- **S9. The Mod Page button.** In the panel's top right corner, for a mission whose key has a Workshop id. It lights up
  under the cursor with the tooltip "Open Workshop Page", and opens the mission's mod's Workshop page in the Steam
  overlay. It is hidden with a gamepad.
- **S10. The Challenges button.** Under the Mod Page button, only for a mission with achievements. The skull book, with
  "X/Y" left of it: how many of the mission's achievements are complete, of how many it has. The count is white, and
  green when all are complete. Hovering the count or the book turns the count orange and makes the book glow, with the
  tooltip "Okri's Challenges". Empty space left of the count doesn't react. Clicking either opens Okri's Challenges at
  the mission's group. It is hidden with a gamepad. A mission without achievements has no button and no count.
- **S11. The difficulty window, the play button and the vote** work as for the game's missions.

### Okri's Challenges

- **S12. The category.** There is a Custom Missions category, with a part for each of the map's groups that has
  achievements, in the map's order. A part lists its missions' achievements in the missions' order. The summary page
  doesn't count them.
- **S13. A long group name.** Campaign 3's name stays on one line, smaller, and doesn't run over the next part. After
  opening another category and coming back, the game's own part names look as they always do.
- **S14. An entry.** The mission's map picture is in the icon frame's opening, cut to its octagon: it doesn't cover the
  frame's border, and no black shows in the opening's corners. There is no reward box on the right. An achievement
  with a goal of 1 has no progress bar. The one counted to 10 has a bar with its count.
- **S15. Scrolling.** An entry scrolled half out of the list is cut off at the list's edge, its picture included.
- **S16. Parts.** The achievement with three parts shows a bar with how many are done, and opens to list First Part,
  Second Part and Third Part, each checked once done.
- **S17. Long texts.** The long name and the long description fit their entry as the game's own long ones do.
- **S18. A complete one.** It shows the game's banner with "Completed", has no claim button, and sits below the ones
  that aren't complete.
- **S19. The test command.** `/achievement <level> <id>` completes one, or clears it if it is complete. With a number
  it sets the count. For the one with parts, with a part's id it marks that part done or not done. The book shows the
  change when it next opens, and the map's count follows.
- **S20. The game's own entries** look and work as before: icons, rewards and claiming.

### Playing a mission

- **S21. Starting.** Picking a custom mission starts the game's vote. The mission's own loading screen shows, and the
  level loads.
- **S22. Ending.** Standing in the end area once the level's flow has turned it on wins the level after 3 seconds.
  Stepping out starts the countdown over. Before the flow has turned the area on, standing in it does nothing.
- **S23. The end screens.** The victory screen shows the mission's picture, its name and its group's name. The score
  screen draws the mission's own picture without a crash.
- **S24. The win is recorded.** Back in the keep, the mission panel shows the completed difficulty and the career, and
  the area tile's frame follows.
- **S25. It is kept.** The win is still there after restarting the game, from the `custom_content` save file. Whether
  that file is in AppData or in Steam's cloud folder tells whether `Cloud.enabled()` is true.
- **S26. A loss records nothing.** After losing, or leaving part way, the mission is no more complete than before.
- **S27. Painting scraps.** Three spawn on each Mini-Missions level. Picking one up and winning raises the mission
  panel's counter and counts toward the painting achievements in the quest book, and their rewards can be claimed.
  Note what picking one up and then losing or leaving does, and compare with one of the game's own missions: it should
  be the same.

### Achievements in missions

- **S28. Counted on the win.** Well Watch, won on Champion without a well poisoned: "Not On Your Watch (Champion)" is
  complete, and still after a restart. A well poisoned, or a win on Veteran, completes neither. A win on Legend or
  Cataclysm completes both.
- **S29. Counted during the mission.** Waterfront on Champion, with both warehouses escaped within 45 seconds
  (`/waterfront_objective shipyard`, then the warehouse by hand, makes this possible alone). The chat says
  "'Coordinated Assault (Champion)' objectives achieved. Finish the level to complete the challenge." After the win it
  is complete. On Legend both achievements get a message and both complete.
- **S30. Too slow.** More than 45 seconds apart: no message, and nothing is complete after the win.
- **S31. Lost after the message.** As S29, then the mission is lost. It is not complete, and still isn't after a
  restart.
- **S32. Left after the message.** As S29, then leaving for the keep. It is not complete.
- **S33. Already complete.** With "Coordinated Assault (Champion)" complete, escaping in time on Champion gives no
  message.

### Reloading the mods

- **S34. In the keep.** Reloading the mods with the map closed, then opening it: the tile, the missions and their
  pictures are back, and nothing crashes. The same with Okri's Challenges: the category is back.
- **S35. The achievement manager.** Reloading the mods several times, in the keep and inside a custom mission, doesn't
  crash (it crashed once, on a custom achievement taken out during the reload). After a reload inside Waterfront,
  escaping in time still gives the chat message.
- **S36. Progress.** After a reload, the completed difficulties and achievements are as before.

## Two or more players

Every case from the plan's part 2, and from what the host does for the clients in its parts 4 and 6.

### The players

- **Full**: this mod, mission mod A and mission mod B (for example Vermintide 1 Mini-Missions and Custom Levels Testing).
- **Only A**: this mod and mission mod A.
- **No missions**: this mod and no mission mod.
- **Without the mod**: the modded realm without this mod.
- **Hub**: this mod and Red Moon Inn, with Replace The Keep on or off as the case says.

The host's log says "The lobby has the game's hash" or "The lobby has the second hash" each time its lobby's hash
changes. A client's log says "Custom levels follow the host's order: ..." when it joins a lobby.

### Finding lobbies

- **M1. Different mission mods, in the keep.** Host: Only A, in the keep, no mission picked. Client: Full. The client
  sees the host's lobby in the lobby browser and joins it. The same with the host Full and the client Only A, and with
  a No missions client.
- **M2. Without the mod, host in the keep.** Host: Full, in the keep, no mission picked. Client: Without the mod. The
  host's log says the game's hash. The client sees the lobby and joins it.
- **M3. Without the mod, host on a custom mission.** Host: Full, playing a custom mission. Client: Without the mod. The
  host's log says the second hash. The client doesn't see the lobby in the browser or through quickplay, and doesn't
  crash in the browser. A friend join or an invite fails with the game's own hash mismatch popup.
- **M4. Without the mod, custom mission picked.** Host: Full, in the keep, with a custom mission picked on the map but
  not started. The same as M3. When the host picks a game mission again, the log says the game's hash and the client
  sees the lobby again.
- **M5. With the mod, second hash.** Host: Full, on a custom mission of mod A. Client: Only A. The client sees the
  lobby in the browser with the mission's name and picture, and joins it from the browser, through quickplay, by
  invite and from the friends list.
- **M6. Quickplay leaves out missing missions.** Host: Full, on a custom mission of mod B. Client: Only A, searching
  with quickplay. Quickplay never picks that lobby.

### The level order

- **M7. Same mods.** Host and client: Full. The client's log lists the host's levels in the host's order. A custom
  mission started by vote loads for both.
- **M8. Client lacks some of the host's levels.** Host: Full. Client: Only A. The client's log lists the host's levels
  with `custom_content_missing_<n>` in the slots of mod B's levels. A mission of mod A started by vote loads for both,
  and it is the mission that was picked.
- **M9. Client has more than the host.** Host: Only A. Client: Full. The client's log lists the host's levels first,
  then mod B's. A mission of mod A started by either player loads for both.
- **M10. Host has none.** Host: No missions. Client: Full. The client joins, and the game's own missions start by vote
  as usual.
- **M11. The level's other names.** Host: Full. Client: Only A. On a mission of mod A that has terror events, missions,
  locations and its own network names (Well Watch): the client sees the objectives and their counters, the location
  names, the wells' health bars and a destroyed well's poison cloud, and hordes come when the host's events call them.
  Nothing errors on either side.
- **M12. Hosting after being a client.** Client: Only A, after leaving a Full host. It hosts its own game, and a third
  player with the same mods joins. The new host's lobby lists its own levels, sorted by key, and a custom mission
  loads for both.
- **M13. Host migration.** Host: Full, with two clients, in the keep. The host leaves. One client becomes the host, and
  the other follows the new host's order (its log lists it). A custom mission both have starts and loads for both.
- **M14. A level mod that doesn't use this mod.** Host and client both have it, in the same load order, plus mission
  mods through this mod. Its level and the custom missions all load for both.

### Who has which missions

- **M15. Told on joining.** Host: Full. Client: Only A, joining. From then on the host refuses votes for mod B's
  missions and allows mod A's (M19 and M20). No vote is needed to find out: the lists are sent when the players meet.
- **M16. A long list.** Host: Full, with more than 400 characters of level keys (Custom Levels Testing's 21 levels are
  enough). Client: Full. The list arrives in parts, and a vote for the last level by key order is allowed.
- **M17. A player leaves.** Host: Full, with an Only A client who then leaves. A vote for a mission of mod B is allowed
  again.
- **M18. A player without the mod.** Host: Full, in the keep. Client: Without the mod, joined while the lobby had the
  game's hash. The host's vote for any custom mission is refused, naming that player.

### Votes

- **M19. Host votes for a mission a client lacks.** Host: Full. Client: Only A. The host picks a mission of mod B on
  the map and starts it. No vote starts. The host gets the game's refused vote popup: "These players don't have this
  mission:" and the client's name under it. Nothing happens for the client.
- **M20. Everyone has it.** Host: Full. Client: Only A. The host starts a mission of mod A. The vote runs as for a game
  mission, and the mission starts when it passes.
- **M21. A client votes for a mission another client lacks.** Host: Full. Clients: one Full, one Only A. The Full
  client starts a mission of mod B. The host refuses it, and the client who started it gets the popup naming the Only
  A client.
- **M22. A client votes for a mission the host lacks.** Host: Only A. Client: Full. The client starts a mission of mod
  B from the map. The client gets the popup "The host doesn't have this mission." Nothing is sent, and the host
  carries on. A mission of mod A from the same client still goes to a vote.
- **M23. A client votes with a host without the mod.** Host: Without the mod. Client: Full. The same as M22 for every
  custom mission, and the host doesn't crash.
- **M24. Bots don't count.** Host: Full, alone with bots. Every custom mission starts.
- **M25. The vote for the next level.** Where a mode votes for the next level by `level_key`: the same refusals as M19
  and M21.

### The lobby browser

- **M26. A lobby on a mission the player lacks.** Host: Full, on a mission of mod B that has a Workshop id. Client:
  Only A, in the lobby browser. The lobby is listed with "Mission Not Downloaded" as its mission. Its details show the
  same name, the game's generic mission picture and "playing" as its status. The join button says "Download".
- **M27. Download.** In M26, the client presses Download. The mission's Workshop page opens in the Steam overlay, and a
  popup with the game's "needs restart" title says "Restart the game after subscribing to the mod on Steam Workshop."
  with an OK button. The client doesn't join.
- **M28. A lobby with the missing mission picked.** Host: Full, in the keep with a mission of mod B picked. Client:
  Only A. Listed as in M26, with the keep's status.
- **M29. A mission without a Workshop id.** Host: on a custom mission whose key has no Workshop id (a mod that was
  never uploaded). Client: without that mod. The lobby is not listed, as before this mod.
- **M30. A lobby on a mission the player has.** Host: Full, on a mission of mod A. Client: Only A. Listed with the
  mission's own name and picture, and the join button says "Join".
- **M31. The browser's filters.** In M26, the lobby stays listed or is left out by the browser's filters (joinable,
  difficulty, distance) as a lobby in the keep would be.
- **M32. Without the mod.** Client: Without the mod, with a second-hash lobby nearby. The lobby isn't listed and the
  browser doesn't crash (M3).

### Joining

- **M33. Friend join to a host on a mission the player lacks.** Host: Full, on a mission of mod B. Client: Only A,
  joining from the friends list. The join fails with the popup "You don't have the mission this game is on." and the
  chat says "Couldn't join: you don't have the host's mission." The client stays where it was.
- **M34. Invite, the same.** The host invites the client in M33. The same popup and chat message.
- **M35. The missing mission is only picked.** Host: Full, in the keep with a mission of mod B picked. Client: Only A,
  by friend join or invite. The same as M33.
- **M36. Joining a mission the player has.** Host: Full, on a mission of mod A, in progress. Client: Only A, by friend
  join, invite, browser and quickplay. The client loads the mission's package and joins the game in progress.

### A client in a level it doesn't have

- **M37. The host loads it anyway.** Host: Full, with an Only A client in the keep. The host loads a mission of mod B
  without a vote, with a chat command of a development mod. The client doesn't load the level and doesn't crash. It
  leaves the game, and its chat says "You left the game: the host started a mission you don't have. It is Workshop
  item <id>." once. The host carries on alone.
- **M38. No Workshop id.** As M37 with a level whose key has no Workshop id. The chat says "You left the game: the host
  started a mission you don't have."
- **M39. Back in its own keep.** After M37 the client is in its own keep, hosts its own lobby with its own level
  order, and can join other games.

### Playing a custom mission together

- **M40. Loading.** Host and client both have the mission. Both see the mission's own loading screen. Each loads the
  mission's package itself, and the client gets into the level even when it loads slower than the host.
- **M41. Ending.** All players stand in the end area once the level's flow has turned it on. The level is won after
  the 3-second countdown, for everyone at once. If one player steps out, the countdown starts over. Before the flow
  has turned the area on, standing in it does nothing.
- **M42. The end screens.** After a win, both see the mission's name and group on the end screen and the mission's own
  picture on the score screen, without a crash.
- **M43. A player joins part way.** A client with the mission joins while it is running. It loads in, sees the current
  objectives and what the level's flow has already changed, and can finish the mission.
- **M44. A client leaves part way.** The host and the other players carry on, and the mission can be won.
- **M45. The host leaves part way.** The clients get the game's own host migration or return to their keeps, without a
  crash from the custom level.
- **M46. The second hash while playing.** The host's log says the second hash from the moment the mission is picked
  until the host is back in the keep with a game mission or none picked.

### Progress and achievements

- **M47. The win is recorded for each player.** Host and client win a custom mission on Champion. Back in the keep,
  each one's own map shows the mission completed on Champion with their own career. Each has it after restarting the
  game.
- **M48. A client's win under another host's order.** As M47 with the client lacking some of the host's levels (M8).
  The client's record is for the mission that was played, not another one.
- **M49. An achievement counted on the win.** Well Watch, won on Champion without a well poisoned. "Not On Your Watch
  (Champion)" is complete for the host and for every client, in each one's Okri's Challenges, and still after a
  restart.
- **M50. An achievement counted during the mission.** Waterfront on Champion, both warehouses escaped within 45
  seconds. Each player who hasn't completed "Coordinated Assault (Champion)" gets the chat message "'Coordinated
  Assault (Champion)' objectives achieved. Finish the level to complete the challenge." in their own chat. A player
  who has completed it gets no message. After the win it is complete for all of them.
- **M51. Lost after the message.** As M50, then the party loses. The achievement is not complete for anyone, and after
  a restart it still isn't.
- **M52. Left after the message.** As M50, then a client leaves before the end. It is not complete for that client.
- **M53. Only the host counts.** In M50 the count goes up by one for each player, not once for each machine that saw
  the escape.
- **M54. Joined after it was counted.** A client joins Waterfront after the warehouses were escaped in time, and the
  party wins. Note whether the achievement is complete for that client: the host sends the count once, to the clients
  in the game at that moment.
- **M55. Parts.** On a test mission with the achievement with three parts, the host marks parts with `/achievement` or
  the level counts them. Each player's entry lists the parts with the done ones checked, and it is complete once all
  three are.
- **M56. Painting scraps.** A player picks up a painting scrap on a custom mission. Note whose scrap counter goes up,
  and compare with one of the game's own missions: it should be the same.

### A custom hub

- **M57. Replace The Keep off.** Host: Hub, with it off. In the keep and during a game mission the log says the game's
  hash, and a Without the mod player sees and joins the lobby.
- **M58. Replace The Keep on.** Host: Hub, with it on. The log says the second hash in the inn, with a game mission
  picked, and during a game mission. A Without the mod player doesn't see the lobby. A player with this mod and Red
  Moon Inn sees it and joins.
- **M59. Turning it on and off.** The host turns Replace The Keep on and then off, in the keep. The log says the
  second hash and then the game's.
- **M60. A player with the mod but without the hub joins during a game mission.** Left as it is (the plan's part 2):
  the lobby looks like any other, and when the host goes to the hub after the mission, the player leaves with the chat
  message of M37.
- **M61. The host turns the hub on with players in its game.** Left as it is (the plan's part 2): a player with this
  mod and without the hub leaves with the chat message, and a player without this mod would crash.

### Reloading mods during a game

The code doesn't handle these, so they are here to see what happens. A reload puts a player's levels back in their own
order, and the host forgets which missions each player has.

- **M62. A client reloads its mods.** Client: Full, with an Only A host, in the keep. After the reload, a mission of
  mod A is started. Note whether it loads for both and is the right mission. The client's order then differs from the
  host's where their lists differ.
- **M63. The host reloads its mods.** Host: Full, with an Only A client. After the reload, the host starts a mission
  of mod A, which both have. Note whether the vote is refused naming the client, and whether it is allowed again once
  the client rejoins.

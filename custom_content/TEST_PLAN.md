# Custom Missions: test plan

Nothing here has been run yet. Tick a box when you see what it says.

The plan is split into sessions. A session is one sitting with one set of mods, so you set up once and work down
the list.

## The mods

| Name here | Mod |
| --- | --- |
| Custom Missions | Custom Missions Support |
| Mini-Missions | Vermintide 1 Mini-Missions: Well Watch and Waterfront |
| Test Missions | Custom Levels Testing: Test Mission 1 to 20 and the Testing Level |
| Red Moon Inn | Red Moon Inn, with its Replace The Keep setting |
| Developer Tools | Needed for the chat commands |

## The players

| Name here | Has |
| --- | --- |
| **Everything** | Custom Missions, Mini-Missions, Test Missions |
| **Mini only** | Custom Missions, Mini-Missions |
| **No missions** | Custom Missions only |
| **No mod** | The modded realm without Custom Missions |

So a Test Mission is a mission that Mini only doesn't have, and Well Watch is one that both Everything and Mini only
have.

---

# Part 1: one player

## Session 1: no mission mods

**Mods on:** Custom Missions only.

### 1.1 The tile is still on the map

1. Open the map.

- [ ] The Custom Missions tile is right of the other areas, with a plain frame.

### 1.2 Picking it opens the pop-up

1. Click the tile.

- [ ] A pop-up opens. The mission screen doesn't.
- [ ] Its title is "No Custom Missions Found".
- [ ] Its text is "To play custom missions, subscribe to a mission mod on the Steam Workshop, enable it in the launcher
      and put it below the Custom Missions Support mod."
- [ ] Its buttons are "Open Workshop" and "Back".
- [ ] Clicking on the map behind the pop-up does nothing.

### 1.3 The buttons

1. Press Back.
2. Click the tile again, and press Open Workshop.

- [ ] Back closes the pop-up.
- [ ] The tile opens the pop-up again.
- [ ] Open Workshop opens Vermintide 2's Workshop page in the Steam overlay, and closes the pop-up.

### 1.4 With a gamepad

1. Pick the tile with the gamepad's confirm button.

- [ ] The same pop-up opens.

### 1.5 Only hidden missions

**Mods on:** Custom Missions and Red Moon Inn. Its inn is a hidden level.

1. Click the tile.

- [ ] The same pop-up opens.

### 1.6 Okri's Challenges

1. Open Okri's Challenges.

- [ ] There is no Custom Missions category.

---

## Session 2: the map and the book

**Mods on:** Custom Missions, Mini-Missions, Test Missions, Red Moon Inn, Developer Tools.

### 2.1 The area tile

1. Open the map and hover the Custom Missions tile.

- [ ] It is right of the other areas, the size of the Campaign tile.
- [ ] "Custom Missions" is written under it.
- [ ] Its picture sits inside its frame.
- [ ] Hovering it plays its music.
- [ ] The background is the map's 3D scene, with no video.

### 2.2 The mission screen

1. Click the tile.

- [ ] Missions are in rows by group, four to a row.
- [ ] The groups are in order of their names.
- [ ] Campaign 1 is a row with three missions.
- [ ] Campaign 2 shows Test Mission 4 and 5. Test Mission 6 is hidden.
- [ ] Campaign 3 takes three rows.
- [ ] Campaign 5's missions run from Test Mission 20 down to 17.
- [ ] Mini-Missions shows Well Watch and Waterfront only.
- [ ] Red Moon Inn's inn isn't shown.

### 2.3 The pages

1. Use the pager under the bottom row.

- [ ] A page holds four rows.
- [ ] Campaign 3 continues on the second page, under its name again.
- [ ] Both arrows work, and the page number follows.

### 2.4 A long group name

1. Look at Campaign 3's name, "Campaign 3 with a long name that does not fit on one line".

- [ ] It is moved left, split into lines, and cut short on the third line.

### 2.5 Missions without a picture or a description

1. Hover Test Mission 5 or 10, which have no picture.
2. Hover Test Mission 3 or 9, which have no description.

- [ ] The ones without a picture show the game's generic mission picture.
- [ ] The ones without a description show an empty one.

### 2.6 The mission panel

1. Hover Well Watch.

- [ ] The panel shows its name and description.
- [ ] It shows the difficulty it was beaten on.
- [ ] "Completed With" shows the careers it was beaten with.
- [ ] The painting scrap counter reads "0/30" before any scrap is found.

### 2.7 The Mod Page button

1. Hover the button in the panel's top right corner, then click it.

- [ ] It lights up, with the tooltip "Open Workshop Page".
- [ ] Clicking it opens Mini-Missions' Workshop page in the Steam overlay.
- [ ] With a gamepad it is hidden.

### 2.8 The Challenges button

1. Hover Well Watch, then look under the Mod Page button.
2. Hover the count, then the book.
3. Hover the empty space left of the count.
4. Click the count. Come back and click the book.

- [ ] A skull book is there, with "0/2" left of it.
- [ ] Hovering the count or the book turns the count orange and makes the book glow.
- [ ] The tooltip is "Okri's Challenges".
- [ ] The empty space left of the count does nothing.
- [ ] Clicking the count opens Okri's Challenges at Mini-Missions' part.
- [ ] Clicking the book does the same.
- [ ] With a gamepad the button is hidden.

### 2.9 Missions without challenges

1. Hover Test Mission 1.

- [ ] There is no book and no count.

### 2.10 The Custom Missions category in the book

1. Open Okri's Challenges and pick the Custom Missions category.

- [ ] It has a part for each group that has challenges.
- [ ] The parts are in the map's order.
- [ ] A part lists its missions' challenges in the missions' order.
- [ ] The summary page doesn't count them.

### 2.11 A long group name in the book

1. Look at Campaign 3's part.
2. Open another category, then come back.

- [ ] Its name stays on one line, in smaller letters.
- [ ] It doesn't run over the next part.
- [ ] The other categories' part names look as they always do.

### 2.12 A challenge's entry

1. Look at an entry of Well Watch.

- [ ] Well Watch's map picture is in the icon frame.
- [ ] The picture doesn't cover the frame's border.
- [ ] No black shows in the corners inside the frame.
- [ ] There is no box on the right.
- [ ] There is no progress bar.

### 2.13 Scrolling

1. Scroll until an entry is half out of the list.

- [ ] The entry is cut off at the list's edge, its picture too.

### 2.14 A counted challenge

1. Open Campaign 3's part and find "Counted Test Achievement".

- [ ] It has a progress bar, at 0 of 10.

### 2.15 A challenge with parts

1. Find "Test Achievement With Parts" and click it.

- [ ] It has a progress bar, at 0 of 3.
- [ ] It opens to list First Part, Second Part and Third Part.
- [ ] None is checked.

### 2.16 Long texts

1. Find the challenge with the long name, and the one with the long description.

- [ ] Both fit their entry, as the game's own long ones do.

### 2.17 The test command

Test Mission 12 has all five test challenges.

1. Type `/achievement test_mission_12 plain`.
2. Reopen the book.
3. Type `/achievement test_mission_12 counted 4`, and reopen the book.
4. Type `/achievement test_mission_12 parts second`, and reopen the book.
5. Type `/achievement test_mission_12 plain` again, and reopen the book.

- [ ] After step 2, the plain one shows the banner "Completed" and has no claim button.
- [ ] It has moved below the ones that aren't complete.
- [ ] After step 3, the counted one's bar is at 4 of 10.
- [ ] After step 4, the one with parts is at 1 of 3, and Second Part is checked.
- [ ] After step 5, the plain one is not complete again.
- [ ] The map's count for Test Mission 12 follows each change.

### 2.18 All complete

1. Complete both of Well Watch's challenges with `/achievement`.
2. Hover Well Watch on the map.

- [ ] The count reads "2/2" in green.

Clear them again afterwards.

### 2.19 The game's own challenges

1. Look through the game's own categories.

- [ ] Their icons, rewards and claim buttons are as before.

---

## Session 3: playing a mission

**Mods on:** as session 2. Play alone, with bots.

### 3.1 Starting

1. Pick Well Watch on Champion and press Play.

- [ ] The mission starts without a vote being refused.
- [ ] Well Watch's own loading screen shows.
- [ ] The level loads.

### 3.2 The end area

1. Play to the coach.
2. Stand in the end area before the coach's door has closed.
3. Once the door has closed, stand in it, step out after a second, and step back in.

- [ ] Before the door closes, nothing happens.
- [ ] After, the level is won 3 seconds after you step in.
- [ ] Stepping out starts the 3 seconds over.

### 3.3 The end screens

- [ ] The victory screen shows Well Watch's picture, its name and its group's name.
- [ ] The score screen shows Well Watch's picture and doesn't crash.

### 3.4 The win is recorded

1. Back in the keep, open the map and hover Well Watch.

- [ ] It shows Champion as the completed difficulty.
- [ ] "Completed With" shows the career you played.
- [ ] The area tile's frame follows the lowest difficulty of all shown missions.

### 3.5 The win is kept

1. Restart the game and look again.

- [ ] The win is still there.

Note where the `custom_content` save file is: in AppData, or in Steam's cloud folder.

### 3.6 A loss records nothing

1. Start a mission you haven't beaten, and lose.
2. Start it again, and leave for the keep part way.

- [ ] After each, the mission is no more complete than before.

### 3.7 Painting scraps

1. On Well Watch, pick up a painting scrap and win.

- [ ] Three scraps spawn on the level.
- [ ] The mission panel's scrap counter went up.
- [ ] The scrap counts toward the painting challenges in the book, and their rewards can be claimed.

2. Pick one up and lose. Pick one up and leave.

Note whether each counts. One of the game's own missions should do the same.

### 3.8 Well Watch's challenges

| Do | Champion one | Legend one |
| --- | --- | --- |
| Win on Champion, no well poisoned | complete | not |
| Win on Champion, a well poisoned | not | not |
| Win on Veteran, no well poisoned | not | not |
| Win on Legend or Cataclysm, no well poisoned | complete | complete |

- [ ] Each row gives what it says.
- [ ] A completed one is still complete after restarting the game.

### 3.9 Waterfront's challenge

Clear Waterfront's challenges first. `/waterfront_objective shipyard` finishes the shipyard, so the warehouse can be
done by hand within 45 seconds.

1. On Champion, escape both warehouses within 45 seconds of each other.
2. Win.

- [ ] At the second escape, the chat says "'Coordinated Assault (Champion)' objectives achieved. Finish the level to
      complete the challenge."
- [ ] After the win, the Champion one is complete in the book.

### 3.10 Waterfront, the other outcomes

| Do | Message | Complete after |
| --- | --- | --- |
| Escape more than 45 seconds apart, and win | none | no |
| Escape in time, then lose | yes | no |
| Escape in time, then leave for the keep | yes | no |
| Escape in time on Legend, and win | one for each | both |
| Escape in time on Champion, with the Champion one complete | none | still complete |

- [ ] Each row gives what it says.
- [ ] After the lost one, it is still not complete after restarting the game.

---

## Session 4: reloading the mods

**Mods on:** as session 2.

### 4.1 In the keep

1. Reload the mods with the map closed.
2. Open the map, then Okri's Challenges.

- [ ] Nothing crashes.
- [ ] The tile, the missions and their pictures are back.
- [ ] The Custom Missions category is back in the book.
- [ ] Completed difficulties and challenges are as before.

### 4.2 Several times

1. Reload the mods five times in a row, in the keep.
2. Do the same inside Waterfront.

- [ ] Nothing crashes. It crashed here once, in the game's achievement manager.

### 4.3 Waterfront after a reload

1. Inside Waterfront, reload the mods, then escape both warehouses in time.

- [ ] The chat message still comes.

---

# Part 2: two or more players

Two lines in the logs help here:

- The host's log says "The lobby has the game's hash" or "The lobby has the second hash" each time it changes. Players
  without Custom Missions can only see a lobby with the game's hash.
- A client's log says "Custom levels follow the host's order: ..." when it joins a lobby.

## Session 5: the host has more missions than the client

**Host:** Everything. **Client:** Mini only.

### 5.1 Finding the host

1. Host: stay in the keep with no mission picked.
2. Client: open the lobby browser.

- [ ] The client sees the host's lobby and can join it.

### 5.2 The level order

1. Client: join, then read the log.

- [ ] The log lists the host's missions in order.
- [ ] Each Test Mission's place holds `custom_content_missing_<number>`.

### 5.3 A mission both have

1. Host: pick Well Watch and press Play.

- [ ] A vote runs, as for one of the game's missions.
- [ ] Well Watch loads for both. It is Well Watch, not another mission.

### 5.4 A mission the client doesn't have

1. Host: pick a Test Mission and press Play.

- [ ] No vote starts.
- [ ] The host gets a pop-up: "These players don't have this mission:" with the client's name under it.
- [ ] Nothing happens for the client.

### 5.5 After the client leaves

1. Client: leave.
2. Host: pick a Test Mission and press Play.

- [ ] The mission starts.

### 5.6 Loading and playing Well Watch

1. Start Well Watch together.

- [ ] Both see Well Watch's loading screen.
- [ ] The client gets into the level, even if it loads slower than the host.
- [ ] The client sees the objectives and their counters.
- [ ] The client sees the location names.
- [ ] The client sees the wells' health bars.
- [ ] The client sees a destroyed well's poison cloud.
- [ ] Hordes come for both when the level calls them.
- [ ] Neither log has an error.

### 5.7 The end area with two players

1. Once the coach's door has closed, both stand in the end area. One steps out and back in.

- [ ] The level is won 3 seconds after both are in, for both at once.
- [ ] Stepping out starts the 3 seconds over.

### 5.8 After the win

- [ ] Both see Well Watch's name and group on the victory screen.
- [ ] Both see its picture on the score screen, with no crash.
- [ ] Back in the keep, each one's own map shows Well Watch completed, with their own career.
- [ ] The client's record is for Well Watch, not another mission.
- [ ] Each still has it after restarting the game.

### 5.9 Well Watch's challenge for both

1. Win Well Watch on Champion with no well poisoned.

- [ ] "Not On Your Watch (Champion)" is complete in the host's book.
- [ ] It is complete in the client's book.
- [ ] Both still have it after restarting the game.

### 5.10 Waterfront's challenge for both

Clear it for both first.

1. On Champion, escape both warehouses within 45 seconds, and win.

- [ ] At the second escape, each player gets the chat message in their own chat.
- [ ] After the win it is complete for both.
- [ ] Each player's count went up by one, not by two.

### 5.11 Waterfront, one player already has it

1. Complete it for the host only, with `/achievement`. Play 5.10 again.

- [ ] The host gets no message. The client does.

### 5.12 Waterfront, the other outcomes

| Do | Complete for |
| --- | --- |
| Escape in time, then the party loses | nobody |
| Escape in time, then the client leaves before the end | the host only |

- [ ] Each row gives what it says.
- [ ] After the lost one, nobody has it after restarting the game.

### 5.13 Joining part way

1. Host: start Well Watch alone.
2. Client: join by friend join, by invite, from the lobby browser, and through quickplay.

- [ ] Each way gets the client into the running mission.
- [ ] The client sees the current objectives, and what has already changed in the level.
- [ ] The mission can be finished.

### 5.14 Leaving part way

1. Client: leave during the mission.

- [ ] The host carries on, and the mission can be won.

### 5.15 The lobby browser, host on a Test Mission

1. Host: start a Test Mission.
2. Client: open the lobby browser and select the host's lobby.

- [ ] The lobby is listed, with "Mission Not Downloaded" as its mission.
- [ ] Its details show the same name and the game's generic mission picture.
- [ ] Its status says it is playing.
- [ ] The join button says "Download".
- [ ] The browser's filters keep or drop it as they would a lobby in the keep.

### 5.16 Download

1. Client: press Download.

- [ ] Test Missions' Workshop page opens in the Steam overlay.
- [ ] A pop-up with the game's "needs restart" title says "Restart the game after subscribing to the mod on Steam
      Workshop.", with an OK button.
- [ ] The client doesn't join.

### 5.17 The lobby browser, Test Mission only picked

1. Host: in the keep, pick a Test Mission without starting it.
2. Client: look at the lobby in the browser.

- [ ] It is listed as in 5.15, but with the keep's status.

### 5.18 The lobby browser, host on Well Watch

1. Host: start Well Watch.
2. Client: look at the lobby in the browser.

- [ ] It shows Well Watch's own name and picture.
- [ ] The join button says "Join".

### 5.19 Friend join to a mission the client doesn't have

1. Host: start a Test Mission.
2. Client: join from the friends list.

- [ ] The join fails with the pop-up "You don't have the mission this game is on."
- [ ] The chat says "Couldn't join: you don't have the host's mission."
- [ ] The client stays where it was.

### 5.20 Invite, and a mission only picked

1. Host: invite the client while on a Test Mission.
2. Host: go to the keep, pick a Test Mission without starting it. Client: join from the friends list.

- [ ] Both fail as in 5.19.

### 5.21 Quickplay

1. Host: start a Test Mission.
2. Client: search with quickplay.

- [ ] Quickplay never picks the host's lobby.

### 5.22 The host loads a Test Mission anyway

1. Both in the host's keep.
2. Host: load a Test Mission with a chat command of a development mod, with no vote.

- [ ] The client doesn't load the level and doesn't crash.
- [ ] The client leaves the game.
- [ ] Its chat says, once: "You left the game: the host started a mission you don't have. It is Workshop item
      <number>."
- [ ] The host carries on alone.

### 5.23 After being sent away

1. Client: now in its own keep, host a game. Have a third player with the same mods join.
2. Start Well Watch.

- [ ] The client's lobby lists its own missions, in order of their keys.
- [ ] Well Watch loads for both.
- [ ] The client can also join other games.

---

## Session 6: the client has more missions than the host

**Host:** Mini only. **Client:** Everything.

### 6.1 Finding and joining

- [ ] The client sees the host's lobby in the browser and joins it.
- [ ] The client's log lists the host's missions first, then the Test Missions.

### 6.2 A mission both have

1. Each player in turn picks Well Watch and presses Play.

- [ ] A vote runs each time, and Well Watch loads for both.

### 6.3 A mission the host doesn't have

1. Client: pick a Test Mission on the map and press Play.

- [ ] The client gets the pop-up "The host doesn't have this mission."
- [ ] Nothing happens for the host, and it doesn't crash.

---

## Session 7: no missions on one side

### 7.1 The host has none

**Host:** No missions. **Client:** Everything.

- [ ] The client joins.
- [ ] The game's own missions start by vote as usual.
- [ ] A Test Mission picked by the client gives the pop-up of 6.3.

### 7.2 The client has none

**Host:** Everything. **Client:** No missions.

- [ ] The client sees the host's lobby in the keep and joins it.
- [ ] Any custom mission picked by the host is refused, naming the client.

---

## Session 8: both have everything

**Host:** Everything. **Client:** Everything.

### 8.1 The level order

- [ ] The client's log lists the host's missions, with no `custom_content_missing` in it.
- [ ] A custom mission started by vote loads for both.

### 8.2 A long list of missions

The Test Missions' keys are longer than one message can carry, so the list is sent in parts.

1. Host: start the mission whose key is last in order: the Testing Level.

- [ ] The vote is allowed.

### 8.3 A challenge with parts

1. On a Test Mission with the challenge with parts, the host marks its parts with `/achievement`.

- [ ] Each player's own book follows their own count.

### 8.4 Painting scraps

1. One player picks up a painting scrap on Well Watch.

Note whose scrap counter goes up. One of the game's own missions should do the same.

### 8.5 Joined after the challenge was counted

1. Host: on Waterfront, escape both warehouses in time.
2. Client: join after that. Win together.

Note whether the challenge is complete for the client. The host sends the count once, to the players in the game at
that moment.

### 8.6 The host leaves part way

1. Host: leave during a custom mission.

- [ ] The client gets the game's host migration, or goes back to its keep.
- [ ] Nothing crashes.

---

## Session 9: a player without Custom Missions

### 9.1 The host is in the keep

**Host:** Everything, in the keep, with no mission picked. **Client:** No mod.

- [ ] The host's log says the game's hash.
- [ ] The client sees the lobby and joins it.
- [ ] Any custom mission the host picks is refused, naming the client.

### 9.2 The host picks a custom mission

**Client:** No mod, not in the host's game.

1. Host: pick a custom mission on the map, without starting it.
2. Client: open the lobby browser, and try quickplay.
3. Host: pick one of the game's missions again.

- [ ] After step 1, the host's log says the second hash.
- [ ] The client doesn't see the lobby, and the browser doesn't crash.
- [ ] Quickplay doesn't pick it.
- [ ] After step 3, the log says the game's hash, and the client sees the lobby again.

### 9.3 The host is on a custom mission

1. Host: start a custom mission.
2. Client: try a friend join, and an invite.

- [ ] The host's log says the second hash from when the mission is picked until the host is back in the keep.
- [ ] The client doesn't see the lobby.
- [ ] The friend join and the invite fail with the game's own hash mismatch pop-up.

### 9.4 The host doesn't have Custom Missions

**Host:** No mod. **Client:** Everything.

1. Client: pick any custom mission on the map and press Play.

- [ ] The client gets the pop-up "The host doesn't have this mission."
- [ ] The host doesn't crash.

---

## Session 10: three players

### 10.1 A client starts a mission another client doesn't have

**Host:** Everything. **Clients:** one Everything, one Mini only.

1. The Everything client picks a Test Mission and presses Play.

- [ ] No vote starts.
- [ ] The client who started it gets the pop-up naming the Mini only client.

### 10.2 The host leaves in the keep

**Host:** Everything, with two clients, in the keep.

1. Host: leave.

- [ ] One client becomes the host.
- [ ] The other's log lists the new host's order.
- [ ] A custom mission both have starts and loads for both.

---

## Session 11: a custom hub

**Host:** Custom Missions and Red Moon Inn.

### 11.1 Replace The Keep off

- [ ] In the keep, the host's log says the game's hash.
- [ ] During one of the game's missions, it still does.
- [ ] A No mod player sees the lobby and joins it.

### 11.2 Replace The Keep on

- [ ] In the inn, the log says the second hash.
- [ ] With one of the game's missions picked, and during it, it still does.
- [ ] A No mod player doesn't see the lobby.
- [ ] A player with Custom Missions and Red Moon Inn sees it and joins.

### 11.3 Turning it on and off

1. In the keep, turn Replace The Keep on, then off.

- [ ] The log says the second hash, then the game's.

### 11.4 Left as it is

These two are known and not handled.

- A player with Custom Missions but without Red Moon Inn joins during one of the game's missions. When the host goes to
  the inn afterwards, the player leaves with the chat message of 5.22.
- The host turns Replace The Keep on while players are in its game. A player with Custom Missions and without Red Moon
  Inn leaves with the chat message. A No mod player would crash.

---

## Session 12: other cases

### 12.1 Bots

**Host:** Everything, alone with bots.

- [ ] Every custom mission starts.

### 12.2 A level mod that doesn't use Custom Missions

Both players have it, in the same load order, plus mission mods that do use Custom Missions.

- [ ] Its level loads for both.
- [ ] The custom missions load for both.

### 12.3 A mission that was never uploaded

**Host:** on a custom mission whose mod has no Workshop id. **Client:** without that mod.

- [ ] The lobby is not listed in the client's browser.
- [ ] If the host loads it with the client in its game, the client's chat says "You left the game: the host started a
      mission you don't have.", with no Workshop item.

### 12.4 The vote for the next level

In a mode that votes for the next level:

- [ ] A custom level a player doesn't have is refused as in 5.4.

---

## Session 13: reloading mods during a game

The mod doesn't handle these. They are here to see what happens. A reload puts a player's missions back in their own
order, and the host forgets which missions each player has.

### 13.1 The client reloads

**Host:** Mini only. **Client:** Everything, in the host's keep.

1. Client: reload the mods.
2. Start Well Watch.

Note whether it loads for both, and whether it is Well Watch.

### 13.2 The host reloads

**Host:** Everything. **Client:** Mini only, in the host's keep.

1. Host: reload the mods.
2. Host: pick Well Watch and press Play.
3. If it is refused, have the client leave and join again, and try again.

Note whether the vote is refused naming the client, and whether rejoining fixes it.

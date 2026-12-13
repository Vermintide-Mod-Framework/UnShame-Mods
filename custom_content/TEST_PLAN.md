# Custom Missions: host and client test plan

Nothing here has been run yet. Tick a box when you see what it says.

A session is one sitting with one set of mods and players.

## The players

| Name here | Has |
| --- | --- |
| **Everything** | Custom Missions, Mini-Missions, Test Missions |
| **Mini only** | Custom Missions, Mini-Missions |
| **No missions** | Custom Missions only |
| **No mod** | The modded realm without Custom Missions |

Mini-Missions has Well Watch and Waterfront. Test Missions is Custom Levels Testing, with Test Mission 1 to 20 and the
Testing Level. So a Test Mission is a mission that Mini only doesn't have, and Well Watch is one that both Everything
and Mini only have.

## The logs

- The host's log says "The lobby has the game's hash" or "The lobby has the second hash" each time it changes. Players
  without Custom Missions can only see a lobby with the game's hash.
- A client's log says "Custom levels follow the host's order: ..." when it joins a lobby.

---

## Session 1: the host has more missions than the client

**Host:** Everything. **Client:** Mini only.

### 1.1 Finding the host

1. Host: stay in the keep with no mission picked.
2. Client: open the lobby browser.

- [ ] The client sees the host's lobby and can join it.

### 1.2 The level order

1. Client: join, then read the log.

- [ ] The log lists the host's missions in order.
- [ ] Each Test Mission's place holds `custom_content_missing_<number>`.

### 1.3 A mission both have

1. Host: pick Well Watch and press Play.

- [ ] A vote runs.
- [ ] Well Watch loads for both. It is Well Watch, not another mission.

### 1.4 A mission the client doesn't have

1. Host: pick a Test Mission and press Play.

- [ ] No vote starts.
- [ ] The host gets a pop-up: "These players don't have this mission:" with the client's name under it.
- [ ] Nothing happens for the client.

### 1.5 After the client leaves

1. Client: leave.
2. Host: pick a Test Mission and press Play.

- [ ] The mission starts.

### 1.6 The end area

1. On Well Watch, once the coach's door has closed, one player stands in the end area.
2. The other joins them, steps out, and steps back in.

- [ ] One player in the end area doesn't win the level.
- [ ] The level is won 3 seconds after both are in, for both at once.
- [ ] Stepping out starts the 3 seconds over.

### 1.7 The win is recorded for both

1. Win Well Watch. Back in the keep, each player hovers Well Watch on their own map.

- [ ] Each one's map shows Well Watch completed, with their own career.
- [ ] The client's record is for Well Watch, not another mission.
- [ ] Each still has it after restarting the game.

### 1.8 Well Watch's challenge for both

1. Win Well Watch on Champion with no well poisoned.

- [ ] "Not On Your Watch (Champion)" is complete in the host's book.
- [ ] It is complete in the client's book.
- [ ] Both still have it after restarting the game.

### 1.9 Waterfront's challenge for both

Clear it for both first. `/waterfront_objective shipyard` finishes the shipyard, so the warehouse can be done by hand
within 45 seconds.

1. On Champion, escape both warehouses within 45 seconds of each other, and win.

- [ ] At the second escape, each player gets "'Coordinated Assault (Champion)' objectives achieved. Finish the level to
      complete the challenge." in their own chat.
- [ ] After the win it is complete for both.
- [ ] Each player's count went up by one, not by two.

### 1.10 Waterfront, one player already has it

1. Complete it for the host only, with `/achievement`. Play 1.9 again.

- [ ] The host gets no message. The client does.

### 1.11 Waterfront, the other outcomes

| Do | Complete for |
| --- | --- |
| Escape in time, then the party loses | nobody |
| Escape in time, then the client leaves before the end | the host only |

- [ ] Each row gives what it says.
- [ ] After the lost one, nobody has it after restarting the game.

### 1.12 Joining part way

1. Host: start Well Watch alone.
2. Client: join by friend join, by invite, from the lobby browser, and through quickplay.

- [ ] Each way gets the client into the running mission.

### 1.13 The lobby browser, host on a Test Mission

1. Host: start a Test Mission.
2. Client: open the lobby browser and select the host's lobby.

- [ ] The lobby is listed, with "Mission Not Downloaded" as its mission.
- [ ] Its details show the same name and the game's generic mission picture.
- [ ] Its status says it is playing.
- [ ] The join button says "Download".
- [ ] The browser's filters keep or drop it as they would a lobby in the keep.

### 1.14 Download

1. Client: press Download.

- [ ] Test Missions' Workshop page opens in the Steam overlay.
- [ ] A pop-up with the game's "needs restart" title says "Restart the game after subscribing to the mod on Steam
      Workshop.", with an OK button.
- [ ] The client doesn't join.

### 1.15 The lobby browser, Test Mission only picked

1. Host: in the keep, pick a Test Mission without starting it.
2. Client: look at the lobby in the browser.

- [ ] It is listed as in 1.13, but with the keep's status.

### 1.16 The lobby browser, host on Well Watch

1. Host: start Well Watch.
2. Client: look at the lobby in the browser.

- [ ] It shows Well Watch's own name and picture.
- [ ] The join button says "Join".

### 1.17 Friend join to a mission the client doesn't have

1. Host: start a Test Mission.
2. Client: join from the friends list.

- [ ] The join fails with the pop-up "You don't have the mission this game is on."
- [ ] The chat says "Couldn't join: you don't have the host's mission."
- [ ] The client stays where it was.

### 1.18 Invite, and a mission only picked

1. Host: invite the client while on a Test Mission.
2. Host: go to the keep, pick a Test Mission without starting it. Client: join from the friends list.

- [ ] Both fail as in 1.17.

### 1.19 Quickplay

1. Host: start a Test Mission.
2. Client: search with quickplay.

- [ ] Quickplay never picks the host's lobby.

### 1.20 The host loads a Test Mission anyway

1. Both in the host's keep.
2. Host: load a Test Mission with a chat command of a development mod, with no vote.

- [ ] The client doesn't load the level.
- [ ] The client leaves the game.
- [ ] Its chat says, once: "You left the game: the host started a mission you don't have. It is Workshop item
      <number>."
- [ ] The host carries on alone.

### 1.21 After being sent away

1. Client: now in its own keep, host a game. Have a third player with the same mods join.
2. Start Well Watch.

- [ ] The client's lobby lists its own missions, in order of their keys.
- [ ] Well Watch loads for both.
- [ ] The client can also join other games.

---

## Session 2: the client has more missions than the host

**Host:** Mini only. **Client:** Everything.

### 2.1 Joining

- [ ] The client sees the host's lobby in the browser and joins it.
- [ ] The client's log lists the host's missions first, then the Test Missions.

### 2.2 A mission both have

1. Each player in turn picks Well Watch and presses Play.

- [ ] A vote runs each time, and Well Watch loads for both.

### 2.3 A mission the host doesn't have

1. Client: pick a Test Mission on the map and press Play.

- [ ] The client gets the pop-up "The host doesn't have this mission."
- [ ] Nothing happens for the host.

---

## Session 3: no missions on one side

### 3.1 The host has none

**Host:** No missions. **Client:** Everything.

- [ ] The client joins.
- [ ] A Test Mission picked by the client gives the pop-up of 2.3.

### 3.2 The client has none

**Host:** Everything. **Client:** No missions.

- [ ] The client sees the host's lobby in the keep and joins it.
- [ ] Any custom mission picked by the host is refused, naming the client.

---

## Session 4: both have everything

**Host:** Everything. **Client:** Everything.

### 4.1 The level order

- [ ] The client's log lists the host's missions, with no `custom_content_missing` in it.

### 4.2 A long list of missions

The Test Missions' keys are longer than one message can carry, so the list is sent in parts.

1. Host: start the mission whose key is last in order: the Testing Level.

- [ ] The vote is allowed, and the Testing Level loads for both.

### 4.3 Joined after the challenge was counted

1. Host: on Waterfront, escape both warehouses in time.
2. Client: join after that. Win together.

Note whether the challenge is complete for the client. The host sends the count once, to the players in the game at
that moment.

---

## Session 5: a player without Custom Missions

### 5.1 The host is in the keep

**Host:** Everything, in the keep, with no mission picked. **Client:** No mod.

- [ ] The host's log says the game's hash.
- [ ] The client sees the lobby and joins it.
- [ ] Any custom mission the host picks is refused, naming the client.

### 5.2 The host picks a custom mission

**Client:** No mod, not in the host's game.

1. Host: pick a custom mission on the map, without starting it.
2. Client: open the lobby browser, and try quickplay.
3. Host: pick one of the game's missions again.

- [ ] After step 1, the host's log says the second hash.
- [ ] The client doesn't see the lobby.
- [ ] Quickplay doesn't pick it.
- [ ] After step 3, the log says the game's hash, and the client sees the lobby again.

### 5.3 The host is on a custom mission

1. Host: start a custom mission.
2. Client: try a friend join, and an invite.

- [ ] The host's log says the second hash from when the mission is picked until the host is back in the keep.
- [ ] The client doesn't see the lobby.
- [ ] The friend join and the invite fail with the game's own hash mismatch pop-up.

### 5.4 The host doesn't have Custom Missions

**Host:** No mod. **Client:** Everything.

1. Client: pick any custom mission on the map and press Play.

- [ ] The client gets the pop-up "The host doesn't have this mission."
- [ ] Nothing happens for the host.

---

## Session 6: three players

### 6.1 A client starts a mission another client doesn't have

**Host:** Everything. **Clients:** one Everything, one Mini only.

1. The Everything client picks a Test Mission and presses Play.

- [ ] No vote starts.
- [ ] The client who started it gets the pop-up naming the Mini only client.

### 6.2 The host leaves in the keep

**Host:** Everything, with two clients, in the keep.

1. Host: leave.

- [ ] One client becomes the host.
- [ ] The other's log lists the new host's order.
- [ ] A custom mission both have starts and loads for both.

---

## Session 7: a custom hub

**Host:** Custom Missions and Red Moon Inn, with its Replace The Keep setting.

### 7.1 Replace The Keep off

- [ ] In the keep, the host's log says the game's hash.
- [ ] During one of the game's missions, it still does.
- [ ] A No mod player sees the lobby and joins it.

### 7.2 Replace The Keep on

- [ ] In the inn, the log says the second hash.
- [ ] With one of the game's missions picked, and during it, it still does.
- [ ] A No mod player doesn't see the lobby.
- [ ] A player with Custom Missions and Red Moon Inn sees it and joins.

### 7.3 Turning it on and off

1. In the keep, turn Replace The Keep on, then off.

- [ ] The log says the second hash, then the game's.

### 7.4 Left as it is

These two are known and not handled.

- A player with Custom Missions but without Red Moon Inn joins during one of the game's missions. When the host goes to
  the inn afterwards, the player leaves with the chat message of 1.20.
- The host turns Replace The Keep on while players are in its game. A player with Custom Missions and without Red Moon
  Inn leaves with the chat message. A No mod player would crash.

---

## Session 8: other cases

### 8.1 A level mod that doesn't use Custom Missions

Both players have it, in the same load order, plus mission mods that do use Custom Missions.

- [ ] Its level loads for both.
- [ ] The custom missions load for both.

### 8.2 A mission that was never uploaded

**Host:** on a custom mission whose mod has no Workshop id. **Client:** without that mod.

- [ ] The lobby is not listed in the client's browser.
- [ ] If the host loads it with the client in its game, the client's chat says "You left the game: the host started a
      mission you don't have.", with no Workshop item.

### 8.3 The vote for the next level

In a mode that votes for the next level:

- [ ] A custom level a player doesn't have is refused as in 1.4.

---

## Session 9: reloading mods during a game

The mod doesn't handle these. They are here to see what happens. A reload puts a player's missions back in their own
order, and the host forgets which missions each player has.

### 9.1 The client reloads

**Host:** Mini only. **Client:** Everything, in the host's keep.

1. Client: reload the mods.
2. Start Well Watch.

Note whether it loads for both, and whether it is Well Watch.

### 9.2 The host reloads

**Host:** Everything. **Client:** Mini only, in the host's keep.

1. Host: reload the mods.
2. Host: pick Well Watch and press Play.
3. If it is refused, have the client leave and join again, and try again.

Note whether the vote is refused naming the client, and whether rejoining fixes it.

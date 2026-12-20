# Custom Missions: host and client test plan

Nothing here has been run yet. Tick a box when you see what it says.

A session is one sitting with one set of mods and players.

## The players

| Name here | Has |
| --- | --- |
| **Everything** | Custom Missions, Mini-Missions, Sealed Gates (Example Mission) |
| **Mini only** | Custom Missions, Mini-Missions |
| **No missions** | Custom Missions only |
| **No mod** | The modded realm without Custom Missions |

Mini-Missions has Well Watch and Waterfront. Sealed Gates (Example Mission) has Sealed Gates. So Sealed Gates is a
mission that Mini only doesn't have, and Well Watch is one that both Everything and Mini only have.

## The logs

- The host's log says "The lobby has the game's hash" or "The lobby has the second hash" each time it changes. Players
  without Custom Missions can only see a lobby with the game's hash.
- A client's log says "Custom levels follow the host's order: ..." when it starts to connect to a host's game. A join
  that is refused doesn't write it.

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
- [ ] Sealed Gates' place holds `custom_content_missing_<number>`.

### 1.3 A mission both have

1. Host: pick Well Watch and press Play.

- [ ] A vote runs.
- [ ] Well Watch loads for both. It is Well Watch, not another mission.

### 1.4 A mission the client doesn't have

1. Host: pick Sealed Gates and press Play.

- [ ] No vote starts.
- [ ] The host gets a pop-up: "These players don't have this mission:" with the client's name under it.
- [ ] Nothing happens for the client.

### 1.5 After the client leaves

1. Client: leave.
2. Host: pick Sealed Gates and press Play.

- [ ] The mission starts.

### 1.6 The win is recorded for both

1. Win Well Watch. Back in the keep, each player hovers Well Watch on their own map.

- [ ] Each one's map shows Well Watch completed, with their own career.
- [ ] The client's record is for Well Watch, not another mission.
- [ ] Each still has it after restarting the game.

### 1.7 Joining part way

1. Host: start Well Watch alone.
2. Client: join by friend join, by invite, from the lobby browser, and through quickplay.

- [ ] Each way gets the client into the running mission.

### 1.8 The lobby browser, host on Sealed Gates

1. Host: start Sealed Gates.
2. Client: open the lobby browser and select the host's lobby.

- [ ] The lobby is listed, with "Mission Not Downloaded" as its mission.
- [ ] Its details show the same name and the game's generic mission picture.
- [ ] Its status says it is playing.
- [ ] The join button says "Download".
- [ ] The browser's filters keep or drop it as they would a lobby in the keep.

### 1.9 Download

1. Client: press Download.

- [ ] Sealed Gates' Workshop page opens in the Steam overlay.
- [ ] A pop-up with the game's "needs restart" title says "Restart the game after subscribing to the mod on Steam
      Workshop.", with an OK button.
- [ ] The client doesn't join.

### 1.10 The lobby browser, Sealed Gates only picked

1. Host: in the keep, pick Sealed Gates without starting it.
2. Client: look at the lobby in the browser.

- [ ] It is listed as in 1.8, but with the keep's status.

### 1.11 The lobby browser, host on Well Watch

1. Host: start Well Watch.
2. Client: look at the lobby in the browser.

- [ ] It shows Well Watch's own name and picture.
- [ ] The join button says "Join".

### 1.12 Friend join to a mission the client doesn't have

1. Host: start Sealed Gates.
2. Client: join from the friends list.

- [ ] The join fails with the pop-up "You don't have the mission this game is on."
- [ ] The chat says "Couldn't join: you don't have the host's mission."
- [ ] The client stays where it was.

### 1.13 Invite, and a mission only picked

1. Host: invite the client while on Sealed Gates.
2. Host: go to the keep, pick Sealed Gates without starting it. Client: join from the friends list.

- [ ] Both fail as in 1.12.

### 1.14 Quickplay

1. Host: start Sealed Gates.
2. Client: search with quickplay.

- [ ] Quickplay never picks the host's lobby.

### 1.15 After leaving the host

1. Client: leave the host's game, and host one from its own keep. Have a third player with the same mods join.
2. Start Well Watch.

- [ ] The client's lobby lists its own missions, in order of their keys.
- [ ] Well Watch loads for both.
- [ ] The client can also join other games.

---

## Session 2: the client has more missions than the host

**Host:** Mini only. **Client:** Everything.

### 2.1 Joining

- [ ] The client sees the host's lobby in the browser and joins it.
- [ ] The client's log lists the host's missions first, then Sealed Gates.

### 2.2 A mission both have

1. Each player in turn picks Well Watch and presses Play.

- [ ] A vote runs each time, and Well Watch loads for both.

### 2.3 A mission the host doesn't have

1. Client: pick Sealed Gates on the map and press Play.

- [ ] The client gets the pop-up "The host doesn't have this mission."
- [ ] Nothing happens for the host.

---

## Session 3: no missions on one side

### 3.1 The host has none

**Host:** No missions. **Client:** Everything.

- [ ] The client joins.
- [ ] Sealed Gates picked by the client gives the pop-up of 2.3.

### 3.2 The client has none

**Host:** Everything. **Client:** No missions.

- [ ] The client sees the host's lobby in the keep and joins it.
- [ ] Any custom mission picked by the host is refused, naming the client.

---

## Session 4: both have everything

**Host:** Everything. **Client:** Everything.

### 4.1 The level order

- [ ] The client's log lists the host's missions, with no `custom_content_missing` in it.

### 4.2 The mission last in order

1. Host: start the mission whose key is last in order.

- [ ] The vote is allowed, and the mission loads for both.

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

1. The Everything client picks Sealed Gates and presses Play.

- [ ] No vote starts.
- [ ] The client who started it gets the pop-up naming the Mini only client.

### 6.2 The host leaves in the keep

**Host:** Everything, with two clients, in the keep.

1. Host: leave.

- [ ] One client becomes the host.
- [ ] The other's log lists the new host's order.
- [ ] A custom mission both have starts and loads for both.

### 6.3 A host's join is refused

**Host:** Mini only, with a Mini only client, in the keep. **Third player:** Everything, hosting Sealed Gates.

1. Host: join the third player from the friends list.
2. Host: pick Well Watch and press Play.

- [ ] The join fails as in 1.12, and the host stays in its keep with its client.
- [ ] The host's log has no new "Custom levels follow the host's order" line.
- [ ] Well Watch loads for the host and its client.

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
  the inn afterwards, the player leaves, and its chat says "You left the game: the host started a mission you don't
  have. It is Workshop item <number>."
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

### 8.3 The vote for the next level

In a mode that votes for the next level:

- [ ] A custom level a player doesn't have is refused as in 1.4.

### 8.4 An invite accepted with the game closed

**Host:** Everything, on Sealed Gates. **Client:** Mini only, with the game closed.

1. Host: invite the client.
2. Client: accept the invite in Steam, so the game starts.

- [ ] The loading screen shows the pop-up "You don't have the mission this game is on."
- [ ] After the pop-up, the client is in its own keep.

---

## Session 9: reloading mods during a game

A client that reloads takes the host's order again. The host's reload isn't handled: the host forgets which missions
each player has. 9.2 is here to see what happens.

### 9.1 The client reloads

**Host:** Mini only. **Client:** Everything, in the host's keep.

1. Client: reload the mods.
2. Client: vote for Well Watch.

Well Watch loads for both. The client's log says "Custom levels follow the host's order" after the reload.

### 9.2 The host reloads

**Host:** Everything. **Client:** Mini only, in the host's keep.

1. Host: reload the mods.
2. Host: pick Well Watch and press Play.
3. If it is refused, have the client leave and join again, and try again.

Note whether the vote is refused naming the client, and whether rejoining fixes it.

### 9.3 A reload in a custom mission

**Host:** Everything. **Client:** Everything.

1. Host: start Well Watch. Once it's loaded, reload the mods.
2. Client: reload the mods.
3. Host: go back to the inn and reload the mods there.

In Well Watch, both get "Leave the custom mission to reload mods." in chat and nothing reloads. In the inn, the host
goes to the Pilgrimage Chamber, the mods reload there, and the host comes back to the inn.

---

## Session 10: what the host does for its clients in a mission

The commands in 10.1 and 10.2 need the Developer Tools mod on the host. They do what players would, so the level's
flow counts them as in play.

### 10.1 Seal the Deal

**Host:** Everything. **Client:** Everything. On Champion.

1. Play Sealed Gates to the gates. Host: `/sealed_gates_barrels a`, then `/sealed_gates_barrels b` within 15 seconds.
2. Win.

- [ ] After the second gate, each player gets "'Seal the Deal (Champion)' objectives achieved. Finish the level to
      complete the challenge." in chat.
- [ ] After the win, each player's Okri's book has Seal the Deal (Champion) complete, under Example Missions.
- [ ] Each still has it after restarting the game.
- [ ] Again with the second gate more than 15 seconds after the first: no message, and nothing counted.
- [ ] Again, losing after the message: nothing counted.

### 10.2 Coordinated Assault

**Host:** Everything. **Client:** Mini only. On Champion.

1. Play Waterfront. Host: `/waterfront_objective shipyard`, then `/waterfront_objective warehouse` within 45 seconds.
2. Win.

- [ ] Each player gets the "objectives achieved" message for Coordinated Assault (Champion) after the second area.
- [ ] After the win, each player's book has it complete, under Ubersreik: Mini-Missions.

### 10.3 Not On Your Watch and None the Wiser

**Host:** Everything. **Client:** Mini only. On Champion.

1. Win Well Watch with both wells standing.
2. Win Waterfront without a patrol noticing anyone.

- [ ] The client gets Not On Your Watch's message when the last defense ends, and has it complete after the win.
- [ ] The client has None the Wiser (Champion) complete after the Waterfront win.

### 10.4 Dialogue lines in another order

**Host:** Everything. **Client:** Everything plus Red Moon Inn, so the client's missions are in another order.

1. Play Sealed Gates to the first gate.
2. Play Well Watch.

- [ ] At the gate, the heroes' lines about it play for both players, with subtitles.
- [ ] In Well Watch, the heroes' lines and the music play for both players.

### 10.5 Terror events and flow events in another order

**Host:** Everything. **Client:** Everything plus Red Moon Inn.

1. Play Waterfront to the end, and Sealed Gates to the portal.

- [ ] The hordes, the patrols and the end events run as they do for the host alone.
- [ ] The objectives on the client's screen change when the host's do.
- [ ] The client's mission ends with the host's, with no error in its log.

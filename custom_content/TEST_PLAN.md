# Custom Missions: host and client test plan

Nothing here has been run yet. Tick a box when you see what it says.

A session is one sitting with one set of mods and players.

## The players

| Name here | Has |
| --- | --- |
| **Everything** | Custom Missions, Mini-Missions, Sealed Gates (Example Mission) |
| **Ports** | Custom Missions, Mini-Missions |
| **No missions** | Custom Missions only |
| **No mod** | The modded realm without Custom Missions |

Mini-Missions has five missions: Well Watch and Waterfront are on the map, the other three are hidden from it but still
in every list of missions. Sealed Gates (Example Mission) has Sealed Gates. So Sealed Gates is a
mission that Ports doesn't have, and Well Watch is one that both Everything and Ports have.

## The logs

- The host's log says "The lobby has the game's hash" or "The lobby has the second hash" each time it changes. Players
  without Custom Missions can only see a lobby with the game's hash.
- A client's log says "Custom levels follow the host's order: ..." when it starts to connect to a host's game. A join
  that is refused doesn't write it.

---

## Session 1: the host has more missions than the client

**Host:** Everything. **Client:** Ports.

### 1.1 Finding the host

1. Host: stay in the keep with no mission picked.
2. Client: join the host's keep from the friends list.

- [x] The client joins.

### 1.2 The level order

1. Client: join, then read the log.

- [x] The log lists the host's missions in order.
- [x] Sealed Gates' place holds `custom_content_missing_<number>`.

### 1.3 A mission both have

1. Host: pick Well Watch and press Play.

- [x] A vote runs.
- [x] Well Watch loads for both. It is Well Watch, not another mission.

### 1.4 A mission the client doesn't have

1. Host: pick Sealed Gates and press Play.

- [x] No vote starts.
- [x] The host gets a pop-up: "These players don't have this mission:" with the client's name under it.
- [x] Nothing happens for the client.

### 1.5 After the client leaves

1. Client: leave.
2. Host: pick Sealed Gates and press Play.

- [x] The mission starts.

### 1.6 The win is recorded for both

1. Win Well Watch. Back in the keep, each player hovers Well Watch on their own map.

- [x] Each one's map shows Well Watch completed, with their own career.
- [x] The client's record is for Well Watch, not another mission.
- [x] Each still has it after restarting the game.

### 1.7 Joining part way

1. Host: start Well Watch alone.
2. Client: join by friend join, by invite, and from the lobby browser.

- [x] Each join gets the client into the running mission.

### 1.8 The lobby browser, host on Sealed Gates

1. Host: start Sealed Gates.
2. Client: open the lobby browser and select the host's lobby.

- [x] The lobby is listed, with "Mission Not Downloaded" as its mission.
- [x] Its details show the same name and the game's generic mission picture.
- [x] Its status says it is playing.
- [x] The join button says "Download".
- [x] The browser's filters keep or drop it as they would a lobby in the keep.

### 1.9 Download

1. Client: press Download.

- [x] Sealed Gates' Workshop page opens in the Steam overlay.
- [x] A pop-up with the game's "needs restart" title says "Restart the game after subscribing to the mod on Steam
      Workshop.", with an OK button.
- [x] The client doesn't join.

### 1.10 The lobby browser, Sealed Gates only picked

1. Host: in the keep, pick Sealed Gates without starting it.
2. Client: look at the lobby in the browser.

- [x] It is listed as in 1.8, but with the keep's status.

### 1.11 The lobby browser, host on Well Watch

1. Host: start Well Watch.
2. Client: look at the lobby in the browser.

- [x] It shows Well Watch's own name and picture.
- [x] The join button says "Join".

### 1.12 Friend join to a mission the client doesn't have

1. Host: start Sealed Gates.
2. Client: join from the friends list.

- [x] The join fails with the pop-up "You don't have the mission this game is on."
- [x] The chat says "Couldn't join: you don't have the host's mission."
- [x] The client stays where it was.

### 1.13 Invite, and a mission only picked

1. Host: invite the client while on Sealed Gates.
2. Host: go to the keep, pick Sealed Gates without starting it. Client: join from the friends list.

- [x] Both fail as in 1.12.

### 1.14 After leaving the host

1. Client: leave the host's game, and host one from its own keep.
2. Host: join the client's game.
3. Client: start Well Watch.

- [x] The host's log lists the client's missions, in order of their keys.
- [x] Well Watch loads for both.

---

## Session 2: the client has more missions than the host

**Host:** Ports. **Client:** Everything.

### 2.1 Joining

- [x] The client sees the host's lobby in the browser and joins it.
- [x] The client's log lists the host's missions first, then Sealed Gates.

### 2.2 A mission both have

1. Each player in turn picks Well Watch and presses Play.

- [x] A vote runs each time, and Well Watch loads for both.

### 2.3 A mission the host doesn't have

1. Client: pick Sealed Gates on the map and press Play.

- [x] The client gets the pop-up "The host doesn't have this mission."
- [x] Nothing happens for the host.

---

## Session 3: no missions on one side

### 3.1 The host has none

**Host:** No missions. **Client:** Everything.

- [x] The client joins.
- [x] Sealed Gates picked by the client gives the pop-up of 2.3.

### 3.2 The client has none

**Host:** Everything. **Client:** No missions.

- [x] The client joins the host's keep from the friends list.
- [x] Any custom mission picked by the host is refused, naming the client.

---

## Session 4: both have everything

**Host:** Everything. **Client:** Everything.

### 4.1 The level order

- [x] The client's log lists the host's missions, with no `custom_content_missing` in it.

### 4.2 The mission last in order

1. Host: start the mission whose key is last in order, Sealed Gates.

- [x] The vote is allowed, and the mission loads for both.

---

## Session 5: a player without Custom Missions

### 5.1 The host is in the keep

**Host:** Everything, in the keep, with no mission picked. **Client:** No mod.

- [x] The host's log says the game's hash.
- [x] The client joins the host's keep from the friends list.
- [x] Any custom mission the host picks is refused, naming the client.

### 5.2 The host picks a custom mission

**Client:** No mod, not in the host's game.

1. Host: pick a custom mission on the map, without starting it.
2. Client: open the lobby browser, with the filter set to show unjoinable lobbies.
3. Host: pick one of the game's missions again.

- [x] After step 1, the host's log says the second hash.
- [x] The client doesn't see the lobby.
- [x] After step 3, the log says the game's hash, and the client sees the lobby again.

### 5.3 The host is on a custom mission

1. Host: start a custom mission.
2. Client: try a friend join, and an invite.

- [x] The host's log says the second hash from when the mission is picked until the host is back in the keep.
- [x] The client doesn't see the lobby.
- [x] The friend join and the invite fail with the game's own hash mismatch pop-up.

### 5.4 The host doesn't have Custom Missions

**Host:** No mod. **Client:** Everything.

1. Client: pick any custom mission on the map and press Play.

- [x] The client gets the pop-up "The host doesn't have this mission."
- [x] Nothing happens for the host.

### 5.5 The host changes the mission while the client joins

**Host:** Everything. **Client:** No mod.

1. Host: pick Military and press Play.
2. Client: join from the friends list.
3. Host: while the client is loading, pick Well Watch and press Play.

- [x] Well Watch is refused. The pop-up names the client as still joining.
- [x] The client gets into the host's game and doesn't crash.

### 5.6 The host picks a mission the client has while the client joins

**Host:** Everything. **Client:** Ports.

1. Host: pick Military and press Play.
2. Client: join from the friends list.
3. Host: while the client is loading, pick Well Watch and press Play.
4. Host: once the client is in the game, pick Well Watch and press Play again.

- [x] After step 3, Well Watch is refused. The pop-up names the client as still joining.
- [x] After step 4, the vote runs, and Well Watch loads for both.

### 5.7 A client comes back without the mod after the host left its game

**Host:** Everything. **Client:** Ports, then no mod.

1. Client: join the host from the friends list, and wait until it's in the host's keep.
2. Host: leave the game, so it hosts a new one.
3. Client: quit the game, turn off the mods in the launcher, and start the game again.
4. Client: join the host from the friends list.
5. Host: while the client is loading, pick Well Watch and press Play.
6. Host: once the client is in the game, pick Well Watch and press Play again.

- [x] After step 5, Well Watch is refused. The pop-up names the client as still joining.
- [x] After step 6, Well Watch is refused. The pop-up names the client as not having the mission.

---

## Session 6: a game that changes hands

### 6.1 The host leaves in the keep

**Host:** Everything. **Client:** Ports. Both in the host's keep.

1. Host: leave.
2. Host: join the client's game.
3. Client: start Well Watch.

- [x] The client ends up hosting its own game.
- [x] The host's log lists the client's missions, with `custom_content_missing` nowhere in it.
- [x] Well Watch loads for both.

### 6.2 A host's join is refused

**Host:** Ports, alone in its keep. **Other player:** Everything, hosting Sealed Gates.

1. Host: join the other player from the friends list.
2. Host: pick Well Watch and press Play.

- [x] The join fails as in 1.12, and the host stays in its keep.
- [x] The host's log has no new "Custom levels follow the host's order" line.
- [x] Well Watch loads.

---

## Session 7: other cases

### 7.1 A level mod that doesn't use Custom Missions

Both players have it, in the same load order, plus mission mods that do use Custom Missions.

- [x] Its level loads for both.
- [x] The custom missions load for both.

### 7.2 An invite accepted with the game closed

**Host:** Everything, on Sealed Gates. **Client:** Ports, with the game closed.

1. Host: invite the client.
2. Client: accept the invite in Steam, so the game starts.

- [x] The loading screen shows the pop-up "You don't have the mission this game is on."
- [x] After the pop-up, the client is in its own keep.

---

## Session 8: reloading mods during a game

A client that reloads takes the host's order again. A host that reloads keeps which missions each player has.

### 8.1 The client reloads

**Host:** Ports. **Client:** Everything, in the host's keep.

1. Client: reload the mods.
2. Client: vote for Well Watch.

- [x] Well Watch loads for both.
- [x] The client's log says "Custom levels follow the host's order" after the reload.

### 8.2 The host reloads

**Host:** Everything. **Client:** Ports, in the host's keep.

1. Host: reload the mods.
2. Host: pick Sealed Gates and press Play.
3. Host: pick Well Watch and press Play.

- [x] Sealed Gates is refused, naming the client.
- [x] The vote for Well Watch runs, and Well Watch loads for both.

### 8.3 A reload in a custom mission

**Host:** Everything. **Client:** Everything.

1. Host: start Well Watch. Once it's loaded, reload the mods.
2. Client: reload the mods.

- [x] Both get "Leave the custom mission to reload mods." in chat.
- [x] Nothing reloads.

---

## Session 9: what the host does for its clients in a mission

The commands in 9.1 and 9.2 need the Developer Tools mod on the host. They do what players would, so the level's
flow counts them as in play.

### 9.1 Seal the Deal

**Host:** Everything. **Client:** Everything. On Champion.

1. Play Sealed Gates to the gates. Host: `/sealed_gates_barrels a`, then `/sealed_gates_barrels b` within 15 seconds.
2. Win.

- [x] After the second gate, each player gets "'Seal the Deal (Champion)' objectives achieved. Finish the level to
      complete the challenge." in chat.
- [x] After the win, each player's Okri's book has Seal the Deal (Champion) complete, under Example Missions.
- [x] Each still has it after restarting the game.
- [x] Again with the second gate more than 15 seconds after the first: no message, and nothing counted.
- [x] Again, losing after the message: nothing counted.

### 9.2 Coordinated Assault

**Host:** Everything. **Client:** Ports. On Champion.

1. Play Waterfront. Host: `/waterfront_objective shipyard`, then `/waterfront_objective warehouse` within 45 seconds.
2. Win.

- [x] Each player gets the "objectives achieved" message for Coordinated Assault (Champion) after the second area.
- [x] After the win, each player's book has it complete, under Ubersreik: Mini-Missions.

### 9.3 Not On Your Watch and None the Wiser

**Host:** Everything. **Client:** Ports. On Champion.

1. Win Well Watch with both wells standing.
2. Win Waterfront without a patrol noticing anyone.

- [x] The client gets Not On Your Watch's message when the last defense ends, and has it complete after the win.
- [x] The client has None the Wiser (Champion) complete after the Waterfront win.

### 9.4 Dialogue lines

**Host:** Everything. **Client:** Everything.

1. Play Sealed Gates to the first gate.
2. Play Well Watch.

- [x] At the gate, the heroes' lines about it play for both players, with subtitles.
- [x] In Well Watch, the heroes' lines and the music play for both players.

### 9.5 Terror events and flow events

**Host:** Everything. **Client:** Everything.

1. Play Waterfront to the end, and Sealed Gates to the portal.

- [x] The hordes, the patrols and the end events run as they do for the host alone.
- [x] The objectives on the client's screen change when the host's do.
- [x] The client's mission ends with the host's, with no error in its log.

# Custom Missions Support

What is left to do. How the mod works, and why, is in `AGENTS.md`.

## Playing together with different level mods

To check in the game:

- The second hash hides lobbies that have to do with a custom level from players without this mod.
- A client doesn't send a vote for a custom mission the host doesn't have. It gets the popup with "The host doesn't
  have this mission."
- A level's own dialogue lines play for the host and a client.

## What the player beat

To check in the game:

- Whether the modded backend gives the rewards of the painting achievements that a custom level's scraps count toward.
- A won custom mission is still marked complete after the game restarts.
- A challenge counted in a won mission is still in Okri's Challenges after the game restarts.

## The Workshop page

- [ ] Show the mod's title, description and update time in the game. `Managers.curl` can get them with Steam's
  `GetPublishedFileDetails` web API, which needs no key.
- To check in the game: whether `Managers.curl` can reach Steam's API in the modded realm.
- Preview images ship inside the mod. There is no way to make a texture from downloaded bytes.

## Achievements in Okri's book

- [ ] For the user in the game: the category and each group's part, completed ones shown done without a claim
  button, one with parts listing them, and the button opening the book at the level's group.

## Achievement rewards

How they work is in `AGENTS.md`, under "Rewards". Left to check in the game:

- [ ] Claiming one reward, and "claim all" with a game achievement among them, in the modded realm.
- [ ] The reward's tooltip and the pop-up.
- [ ] A mod's own icon in the entry, before and after claiming, and in the pop-up. Custom Missions Testing's `reward`
  has one.
- [ ] The book takes input again after the pop-up closes.
- [ ] A claimed reward is still claimed after a restart, and its function runs again if it's set to. Custom Missions
  Testing's `reward` says so in chat.

## The test plan

- To check in the game: every case in `TEST_PLAN.md`.

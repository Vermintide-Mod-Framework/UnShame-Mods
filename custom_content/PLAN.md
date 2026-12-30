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

An achievement can have an optional reward, which the player claims in Okri's book. Claiming it calls a function of the
level mod. The mod decides what it gives. The game's own items, chests and currency are out: the game's server hands
those out.

What a level mod writes:

- `reward = { name, desc, icon, rarity }` in the achievement. `name` and `desc` are text ids. `icon` is a texture of one
  of the game's atlases. `rarity` picks the background, and is `plentiful` without one. It is data only, since
  `achievements.lua` is also read in Toolcenter, which has no mods.
- `level:on_reward_claimed(id, func)` in the mod's script sets the function. It runs once, on the machine of the player
  who claims.
- `level:reward_claimed(id)` says whether this player has claimed it. A mod that unlocks something checks it each time
  the game starts.

An achievement without a `reward` stays as it is now: it shows "Completed", with nothing to claim. An achievement that
gets a `reward` later can be claimed by players who have already completed it.

Steps:

- [ ] `achievement_builder.lua` and `Achievement.lua`: read and check `reward`. A wrong one is an error, as for the other
  fields.
- [ ] Save each claim in a statistic of its own, `<mod>_<level>_<id>//claimed`, so it's kept with the player's account.
  The two slashes keep it apart from a part with the id `claimed`. Only an achievement with a reward has one.
  `registry_parts/Achievements.lua` adds it. `Lookups.lua` doesn't, since a claim is never sent to other players. So
  players with and without the reward can still play together.
- [ ] Set the claim as `Progress.lua` sets a count for `/achievement`, and save it at once with `Managers.backend:commit()`.
- [ ] `Level.lua`: `on_reward_claimed` and `reward_claimed`.
- [ ] `QuestBook.lua`, the entry: after `_setup_achievement_data`, an achievement with a reward counts as claimed only
  once it is. After `_create_entries`, it shows its reward's icon, background and tooltip instead of hiding the slot,
  and the game's "Reward Claimed" once claimed.
- [ ] `QuestBook.lua`, claiming: hook `AchievementManager.claim_reward` and `claim_multiple_rewards`. "Claim all" can
  mix the game's achievements with custom ones. The custom ids are taken out, so the backend never gets them, and the
  rest goes on to the game. With only custom ids, the hook returns an id from `generate_reward_loot_id`, which the book
  takes as a claim with no loot. Each claim is saved before its function is called.
- [ ] The popup: after a claim, show the reward's name and icon with the book's `_present_reward`.
- [ ] `/achievement`: making an achievement 0 again also makes its reward unclaimed.
- [ ] Unit tests: a wrong `reward`, an achievement without one, one claim, a mixed "claim all", no second claim, and no network
  lookup name for a claim.
- [ ] Describe it in `AGENTS.md`, under "Declaring them" and "Rewards".

To check in the game:

- Claiming one reward, and "claim all" with a game achievement among them, in the modded realm.
- The book takes input again after the popup closes. The game turns it back on itself when a claim has no loot.
- A claimed reward is still claimed after a restart.

## The test plan

- To check in the game: every case in `TEST_PLAN.md`.

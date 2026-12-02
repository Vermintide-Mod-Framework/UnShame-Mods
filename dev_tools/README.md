# Developer Tools

Chat commands for testing, and an in-game test runner that other mods add their tests to. It needs nothing but the mod framework, so
any mod can use it. A mod's own tests and development commands stay in that mod, which adds them only when Developer Tools is there.

## How it fits together

- `dev_tools.lua` loads the rest and passes the framework's update, unload and level exit calls to the lists the other files add to.
- `cheats.lua` has Unreal Tournament's cheats as chat commands, done with the game's own mechanics. Another mod adds to `/allammo` and
  `/recharge` through `allammo_callbacks` and `recharge_callbacks`. `flight.lua` is the flight of `/fly` and `/ghost`. A mod that changes
  the player's movement leaves a character alone while `get_mod("dev_tools").flight.unit` is that character.
- `runner.lua` runs the tests, and has the development commands they build on (`/level`, `/spawn`, `/equip` and the others). Its header
  says what a suite is and what a scenario can do.

## Adding tests to another mod

A mod gets the runner with `get_mod("dev_tools").test_runner` and adds a suite with `runner.add_suite`, only when Developer Tools is
there, so the mod works without it. It does this in `on_all_mods_loaded`, so the two mods can be in either order in the load order.
A suite that names a weapon (`item` or `heroes`) is run with that weapon for each of its careers; one that names none is run with the player's own career and loadout. A mod with its
own helpers for the tests adds them to the context with `runner.context_extensions`, and clears what they watch before each scenario
with `runner.scenario_resets`.

## Running the tests from the command line

`tools/` has the PowerShell scripts that start and drive the game: `run_tests.ps1 -Suite <suite>` starts the game if it isn't running,
types `/test <suite>` into the chat, and prints the `[test]` lines of the console log until the run is done. `-Reload` reloads the mods
first and waits for them to load again. Where the games are installed is in `tools/game_paths.json`, which git ignores (copy
`game_paths.example.json`). `screenshot.ps1` and `game_input.ps1` take a picture of the game's window and send it keys and clicks.

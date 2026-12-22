# Working on the Developer Tools

Developer Tools has chat commands and a test runner that any mod can use. A mod's own tests and development commands
stay in that mod.

## The mod

- The mod is `dev_tools`, "Developer Tools", a private Workshop item (3849400197).
- Its commands have no prefix: `/test`, `/level`, `/spawn`, `/equip`, `/quiet`, `/tp`, `/where`, `/probe` and `/3p`.
- `/fly`, `/ghost` and `/walk` are this mod's. Their flight is in `flight.lua`.
- `runner.lua` is the test runner and `cheats.lua` has the cheats. `utils.lua` has copies of the Unreal Tournament
  mod's helpers they use. The helpers only use the game's code.
- The PowerShell scripts that drive the game are in `tools/`. `start_ut2004.ps1` stays in the Unreal Tournament mod's
  tools and uses them from here.

## Other mods

- The mods that use this one look for it in `on_all_mods_loaded`. So it can be anywhere in the load order, and there's
  no wrong order to handle.
- A mod adds its tests only when this mod is there, so it works without it. The Unreal Tournament mod adds its part of
  `/allammo` and `/recharge` the same way.
- The Unreal Tournament mod's `development.lua` and `tests/`, and The Red Moon Inn's `development.lua`, are loaded only
  when this mod is there. `/rmi_noticeboard` and `/rmi_rooms` are in The Red Moon Inn's `development.lua`.
- A suite with no `item` and no `heroes` runs with the player's career and loadout. The runner works without a weapon.
- `runner.context_extensions` and `runner.scenario_resets` are for a mod's own test functions. The Unreal Tournament
  mod's `t.projectiles` and `t.explosions` use them, in its `tests/ut_context.lua`.
- `allammo_callbacks` and `recharge_callbacks` let a mod add to `/allammo` and `/recharge`. The Unreal Tournament mod
  fills the Assault Rifle's grenades and the adrenaline with them, in its `development.lua`.
- The Unreal Tournament mod's movement leaves a flying character alone, with `is_flying` in its `movement.lua`.
- Well Watch's suite is in the Vermintide 1 Mini-Missions mod, in
  `scripts/mods/mini_missions_v1_port/tests/well_watch.lua`. It's added to the runner when this mod is loaded. It has
  no weapon, and it gets the level's key from the Custom Missions mod.
- In the game, the `effects` suite passed 1 test and `well_watch` passed 2 (2026-12-02). `well_watch` ran with the
  player's career, as a suite with no weapon.

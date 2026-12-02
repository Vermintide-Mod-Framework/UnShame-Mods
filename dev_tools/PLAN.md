# Developer Tools: plan

The Unreal Tournament extras mod's chat commands and test runner, made into a mod of their own that any mod can use (the user asked
on 2026-12-02). The Unreal Tournament extras mod keeps what is the Unreal Tournament mod's own, and its tests are added to this mod's
runner. Choices the user made:
- The mod is `dev_tools`, "Developer Tools", a private Workshop item (3849400197).
- Its commands have no prefix: `/test`, `/level`, `/spawn`, `/equip`, `/quiet`, `/tp`, `/where`, `/probe`, `/3p`.
- `/fly`, `/ghost` and `/walk` are this mod's: their flight moved here from the Unreal Tournament mod's `movement.lua`.
- Well Watch's test is in the Vermintide 1 Mini-Missions mod, and is added to the runner when this mod is loaded.
- The work is on the `vt1-flow` branch.
- Only one of the Unreal Tournament suites is run to check the move, not all of them.

## Status

- [x] The mod made with `vmb create`.
- [x] The runner (`runner.lua`) and the cheats (`cheats.lua`) moved here, with the Unreal Tournament mod's helpers they used copied to
  `utils.lua` (they only use the game's code).
- [x] The runner works without a weapon: a suite with no `item` and no `heroes` runs with the player's career and loadout.
- [x] `runner.context_extensions` and `runner.scenario_resets`, for a mod's own test functions. The Unreal Tournament mod's
  `t.projectiles` and `t.explosions` use them (`tests/ut_context.lua` there).
- [x] `allammo_callbacks` and `recharge_callbacks`: the Unreal Tournament mod fills the Assault Rifle's grenades and the adrenaline
  with them (`development.lua` there, with `/ut_skin`).
- [x] The flight (`flight.lua`). The Unreal Tournament mod's movement leaves a flying character alone (`is_flying` in its
  `movement.lua`).
- [x] The PowerShell scripts that drive the game moved to `tools/`. `start_ut2004.ps1` stays in the Unreal Tournament mod's tools and
  uses them from here.
- [x] Well Watch's suite in the Mini-Missions mod (`scripts/mods/mini_missions_v1_port/tests/well_watch.lua`), with no weapon and the
  level's key from the Custom Missions mod.
- [x] The mod in the game's mod list (`user_settings.config`, which the launcher writes).
- [x] Checked in the game (2026-12-02): `effects` (1 passed) and `well_watch` (2 passed, run with the player's career as a suite
  of no weapon).
- The mods that use this one look for it in `on_all_mods_loaded`, so it can be anywhere in the load order (the user said not to
  handle a wrong order; this way there is none).
- A mod adds its tests (and the Unreal Tournament mod its part of /allammo and /recharge) only when this mod is there (the
  user asked for that), so it works without it.
- [x] The extras mods merged into their main mods (the user asked on 2026-12-02): the Unreal Tournament mod's `development.lua` and
  `tests/`, and The Red Moon Inn's `development.lua` (/rmi_noticeboard, /rmi_rooms). Each is loaded only when this mod is there.
- [ ] For the user: the Workshop items of Unreal Tournament Extras (public) and The Red Moon Inn Extras (friends only) are no longer
  built. Unsubscribe from them, or they load an old build next to the main mods.

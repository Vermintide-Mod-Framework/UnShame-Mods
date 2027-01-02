# Working on these mods

## Backwards compatibility

- Every change to a released mod has to be backwards compatible.
- Custom Missions has to keep working with every level mod made for an earlier version of it, without the level mod
  being changed or built again. Those mods aren't all ours, so uploading them together with it isn't a way around this.
- When Custom Missions can use something new from a level, it checks whether the level has it. A level without it works
  as it did before.
- Fields, and what they do, aren't renamed, removed or changed. The same goes for what level mods call, such as
  `mod.levels:add`.
- Players in one game can have different versions of a mod. So the messages and lobby data they send each other keep
  working between versions.
- Saved progress is kept. So level keys and the names of statistics and settings stay the same.

## The game's menus

- The game has two menu layouts: the legacy UI and the current UI. There's no "PC UI": the game's "PC menu layout"
  setting (`use_pc_menu_layout`) is the legacy UI, and the current UI is the one whose classes end in `Console`, such as
  `StartGameWindowLobbyBrowserConsole`. It's what players see by default and with a gamepad.
- Mods hook the current UI's classes. Don't add code for the legacy UI, unless it stops a crash. Both layouts share
  some saved data, like the selected mission, so a legacy window can get what only the current UI could pick. Custom
  Missions' level picture size fix in the legacy settings windows is one such guard.

## Terror events

- A terror event never starts itself again with a `start_event` step, and no chain of `start_event` steps leads back to an
  event in it. Before a level loads, the game follows these steps to find the enemies it needs
  (`ConflictUtils.add_breeds_from_event`). It doesn't notice a loop, and crashes with a stack overflow.
- To repeat an event, end it with a `run_func` step that calls `Managers.state.conflict:start_terror_event`. The game
  doesn't follow those, so the enemies of an event started that way have to be in one that it does see.

## Checking Lua

- After editing Lua, compile it with the game's own Lua, `sdk/engine/win64/dev/lua51.dll` in the Vermintide 2 Modding
  Tools. Its `luaL_loadfile` compiles a file without running it, and returns an error message for a syntax error.
- From Python, with `tools_dir` set to the Modding Tools folder:

  ```python
  import ctypes, glob, os

  lua = ctypes.CDLL(os.path.join(tools_dir, "sdk/engine/win64/dev/lua51.dll"))
  lua.luaL_newstate.restype = ctypes.c_void_p
  lua.luaL_loadfile.argtypes = [ctypes.c_void_p, ctypes.c_char_p]
  lua.lua_tolstring.restype = ctypes.c_char_p
  lua.lua_tolstring.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_void_p]
  lua.lua_settop.argtypes = [ctypes.c_void_p, ctypes.c_int]
  state = lua.luaL_newstate()

  for file in glob.glob("custom_content/**/*.lua", recursive=True):
      if lua.luaL_loadfile(state, file.encode()) != 0:
          print(lua.lua_tolstring(state, -1, None).decode())
      lua.lua_settop(state, 0)
  ```

## Unit tests

- Custom Missions has unit tests in `custom_content/tests`. They run on the game's own Lua, outside the game, with a fake
  of the game and VMF in `tests/game.lua`. Run them after changing its Lua: `python custom_content/tests/run_tests.py`.
- The runner finds the Modding Tools through `vermintide2_modding_tools` in `dev_tools/tools/game_paths.json`.

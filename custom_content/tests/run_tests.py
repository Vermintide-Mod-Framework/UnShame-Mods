"""Runs Custom Missions' unit tests with the game's own Lua, the lua51.dll of the Vermintide 2 Modding Tools.

The Modding Tools folder is "vermintide2_modding_tools" in dev_tools/tools/game_paths.json. Run it with Python from
anywhere: python custom_content/tests/run_tests.py. It exits with 1 if a test fails.
"""

import ctypes
import glob
import json
import os
import sys

TESTS_FOLDER = os.path.dirname(os.path.abspath(__file__))
MOD_FOLDER = os.path.dirname(TESTS_FOLDER)
GAME_PATHS = os.path.join(MOD_FOLDER, "..", "dev_tools", "tools", "game_paths.json")


def load_lua():
    with open(GAME_PATHS) as file:
        tools_folder = json.load(file).get("vermintide2_modding_tools")

    if not tools_folder:
        sys.exit(f"{GAME_PATHS} has no vermintide2_modding_tools folder.")

    lua = ctypes.CDLL(os.path.join(tools_folder, "sdk", "engine", "win64", "dev", "lua51.dll"))
    lua.luaL_newstate.restype = ctypes.c_void_p
    lua.luaL_openlibs.argtypes = [ctypes.c_void_p]
    lua.luaL_loadstring.argtypes = [ctypes.c_void_p, ctypes.c_char_p]
    lua.lua_pcall.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_int, ctypes.c_int]
    lua.lua_tolstring.restype = ctypes.c_char_p
    lua.lua_tolstring.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_void_p]
    lua.lua_tointeger.restype = ctypes.c_ssize_t
    lua.lua_tointeger.argtypes = [ctypes.c_void_p, ctypes.c_int]

    return lua


def lua_string(text):
    return "[==[" + text.replace("\\", "/") + "]==]"


def main():
    lua = load_lua()
    state = lua.luaL_newstate()
    lua.luaL_openlibs(state)

    files = sorted(glob.glob(os.path.join(TESTS_FOLDER, "test_*.lua")))
    chunk = "return dofile({})({}, {{ {} }})".format(
        lua_string(os.path.join(TESTS_FOLDER, "runner.lua")),
        lua_string(MOD_FOLDER),
        ", ".join(lua_string(file) for file in files),
    )

    if lua.luaL_loadstring(state, chunk.encode()) != 0 or lua.lua_pcall(state, 0, 2, 0) != 0:
        print(lua.lua_tolstring(state, -1, None).decode(errors="replace"))
        sys.exit(1)

    print(lua.lua_tolstring(state, -2, None).decode(errors="replace"))
    sys.exit(1 if lua.lua_tointeger(state, -1) > 0 else 0)


main()

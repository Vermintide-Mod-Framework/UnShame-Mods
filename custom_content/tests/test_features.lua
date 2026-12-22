local helpers = dofile(game.mod_folder .. "/tests/helpers.lua")

-- A fake adventure game mode on a level, whose end areas are on or off
local function game_mode(level_key, in_end_area)
	return {
		_level_key = level_key,
		_end_level_areas = { "area" },
		update_end_level_areas = function ()
			return in_end_area
		end,
	}
end

-- The original end check, which says what end areas it saw
local function original_end_check(self)
	return #self._end_level_areas > 0, "end areas seen"
end

test("a game level's end check is the game's own", function ()
	require("scripts/mods/custom_content/features/ending")

	local ended, reason = game.hook("evaluate_end_conditions")(original_end_check, game_mode("inn_level", true), true, 1, 0)

	expect_equal(ended, true)
	expect_equal(reason, "end areas seen")
end)

test("in a custom level, the end areas complete the level after a countdown", function ()
	helpers.registered_level(helpers.level_mod("my_mod", "123"), "my_level")
	require("scripts/mods/custom_content/features/ending")

	local completed = false

	Managers.state.game_mode = {
		complete_level = function ()
			completed = true
		end,
	}

	local hook = game.hook("evaluate_end_conditions")
	local mode = game_mode("123_my_level", true)
	local ended = hook(original_end_check, mode, true, 2, 0)

	expect_equal(ended, false, "the game's own check, which sees no end areas")
	expect_equal(mode._end_level_areas, { "area" }, "the end areas after the check")
	expect_equal(completed, false, "completed after 2 of 3 seconds")

	hook(original_end_check, mode, true, 1, 0)

	expect_equal(completed, true, "completed after 3 seconds")
end)

test("leaving the end areas starts the countdown again", function ()
	helpers.registered_level(helpers.level_mod("my_mod", "123"), "my_level")
	require("scripts/mods/custom_content/features/ending")

	local hook = game.hook("evaluate_end_conditions")
	local mode = game_mode("123_my_level", true)

	hook(original_end_check, mode, true, 2, 0)
	mode.update_end_level_areas = function () return false end
	hook(original_end_check, mode, true, 2, 0)

	expect_equal(mode.custom_content_end_timer, nil)
end)

-- A fake level transition handler in a level
local function in_level(level_key)
	Managers.level_transition_handler = {
		get_current_level_key = function ()
			return level_key
		end,
	}
end

test("a mod reload in a game level goes ahead", function ()
	require("scripts/mods/custom_content/features/reload")
	in_level("inn_level")

	local reloaded = false

	game.hook("_reload_mods")(function () reloaded = true end, { _reload_requested = true })

	expect(reloaded, "the reload went ahead")
end)

test("a mod reload in a custom level is called off", function ()
	helpers.registered_level(helpers.level_mod("my_mod", "123"), "my_level")
	require("scripts/mods/custom_content/features/reload")
	in_level("123_my_level")

	local manager = { _reload_requested = true }
	local reloaded = false

	game.hook("_reload_mods")(function () reloaded = true end, manager)

	expect_equal(reloaded, false)
	expect_equal(manager._reload_requested, false)
	expect_equal(game.mod.echoes, { "reload_in_custom_mission" })
end)

test("a custom level with on_reload does the reload its own way", function ()
	local called = false

	helpers.registered_level(helpers.level_mod("my_mod", "123"), "my_level", {
		on_reload = function ()
			called = true
		end,
	})
	require("scripts/mods/custom_content/features/reload")
	in_level("123_my_level")

	game.hook("_reload_mods")(function () end, { _reload_requested = true })

	expect(called, "on_reload was called")
	expect_equal(game.mod.echoes, {})
end)

test("a level with a package field waits for its package to load", function ()
	local owner = helpers.level_mod("my_mod", "123")
	local status

	owner.package_status = function ()
		return status
	end
	owner.load_package = function (_, package_name)
		status = "loading " .. package_name
	end

	helpers.registered_level(owner, "my_level", { package = "packages/my_level" })
	require("scripts/mods/custom_content/features/level_packages")

	local hook = game.hook("_level_packages_loaded")
	local function game_packages_loaded()
		return true
	end

	expect_equal(hook(game_packages_loaded, {}, "123_my_level"), false, "before the package loads")
	expect_equal(status, "loading packages/my_level")

	status = "loaded"

	expect_equal(hook(game_packages_loaded, {}, "123_my_level"), true, "once the package has loaded")
end)

-- The host's lobby, with one other player in it, by their peer id. A player who is still joining isn't a player of the
-- game yet. A host that leaves its game and hosts a new one has a new lobby id.
local function host_with_client(peer_id, is_joining, lobby_id)
	Managers.player.player_from_peer_id = function (_, player_peer_id)
		return player_peer_id == peer_id and not is_joining and {} or nil
	end

	_G.Network = {
		peer_id = function ()
			return "host"
		end,
	}

	_G.Steam = {
		user_name = function (user_peer_id)
			return user_peer_id == peer_id and "Client" or "Host"
		end,
	}

	local lobby_members = {
		members_map = function ()
			return { host = true, [peer_id] = true }
		end,
	}

	Managers.state.network = {
		lobby = function ()
			return {
				id = function ()
					return lobby_id or "lobby"
				end,
				members = function ()
					return lobby_members
				end,
			}
		end,
	}
end

-- Asks the host's vote check for a vote for a mission. Returns whether it's allowed, and the refusal's message.
local function host_vote(level_key)
	local message
	local vote_manager = {
		is_server = true,
		_trigger_can_vote_fail_reply = function (_, _, _, refusal)
			message = refusal
		end,
	}
	local allowed = game.hook("can_start_vote")(function ()
		return true
	end, vote_manager, "game_settings_vote", { mission_id = level_key })

	return allowed, message
end

test("a player who left the host's game no longer counts as having its missions", function ()
	helpers.registered_level(helpers.level_mod("my_mod", "123"), "my_level")
	require("scripts/mods/custom_content/features/missing")
	host_with_client("client")

	game.mod.network.missions("client", true, "123_my_level")

	expect_equal(host_vote("123_my_level"), true, "while the player has sent the mission")

	game.hook("clear_peer_data")({}, "client")

	local allowed, message = host_vote("123_my_level")

	expect_equal(allowed, false, "after the player left")
	expect(message and string.find(message, "Client", 1, true), "the refusal names the player")
end)

test("a host that leaves its game forgets the players' missions from it", function ()
	helpers.registered_level(helpers.level_mod("my_mod", "123"), "my_level")
	require("scripts/mods/custom_content/features/missing")
	host_with_client("client", false, "first game")

	game.mod.network.missions("client", true, "123_my_level")

	expect_equal(host_vote("123_my_level"), true, "in the game the player sent the mission in")

	-- The host leaves without the game clearing the player's data, hosts again, and the player joins again
	host_with_client("client", true, "second game")

	local allowed, message = host_vote("123_my_level")

	expect_equal(allowed, false, "in the host's next game")
	expect(message and string.find(message, "custom_content_vote_players_joining\nClient", 1, true),
		"the refusal says the player is still joining")
end)

test("the host keeps the players' missions through a mod reload", function ()
	local missing = "scripts/mods/custom_content/features/missing"

	helpers.registered_level(helpers.level_mod("my_mod", "123"), "my_level")
	require(missing)
	host_with_client("client")

	game.mod.network.missions("client", true, "123_my_level")

	-- The reload runs the file again, and VMF takes the old hooks away
	package.loaded[missing] = nil
	game.mod.hooks = {}
	require(missing)

	expect_equal(host_vote("123_my_level"), true)
end)

test("a vote for a custom mission is refused while a player is still joining the host's game", function ()
	helpers.registered_level(helpers.level_mod("my_mod", "123"), "my_level")
	require("scripts/mods/custom_content/features/missing")
	host_with_client("joining", true)

	local allowed, message = host_vote("123_my_level")

	expect_equal(allowed, false)
	expect(message and string.find(message, "custom_content_vote_players_joining\nClient", 1, true),
		"the refusal says the player is still joining")
	expect(not string.find(message, "custom_content_vote_refused", 1, true),
		"the refusal doesn't say the player lacks the mission")
	expect_equal(host_vote("inn_level"), true, "a mission of the game")
end)

test("a player in the host's game who never sent missions counts as not having the mission", function ()
	helpers.registered_level(helpers.level_mod("my_mod", "123"), "my_level")
	require("scripts/mods/custom_content/features/missing")
	host_with_client("client")

	local allowed, message = host_vote("123_my_level")

	expect_equal(allowed, false)
	expect(message and string.find(message, "custom_content_vote_refused\nClient", 1, true),
		"the refusal names the player")
end)

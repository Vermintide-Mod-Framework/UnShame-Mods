local helpers = dofile(game.mod_folder .. "/tests/helpers.lua")

local ACHIEVEMENTS = {
	{ id = "hat", name = "hat_name", reward = {
		display_name = "hat_reward",
		item_type = "hat_type",
		information_text = "hat_information",
		description = "hat_description",
		inventory_icon = "hat_icon",
		rarity = "exotic",
	} },
	{ id = "coat", name = "coat_name", reward = { display_name = "coat_reward", inventory_icon = "coat_icon" } },
	{ id = "plain", name = "plain_name" },
}

-- A level with two rewards and an achievement without one, all complete, and the book with them in it
local function level_in_book()
	local level = helpers.registered_level(helpers.level_mod(), "my_level", { achievements = ACHIEVEMENTS })
	local QuestBook = require("scripts/mods/custom_content/features/QuestBook")

	LevelSettings[level.key] = { level_image = "level_image_any" }
	local book = QuestBook.new()

	book:setup()
	game.statistics_db.values["local"] = { my_mod_my_level_hat = 1, my_mod_my_level_coat = 1, my_mod_my_level_plain = 1 }

	return level, book
end

-- A fake achievement manager, whose backend makes the id "no loot"
local function achievement_manager()
	return {
		_backend_interface_loot = {
			generate_reward_loot_id = function ()
				return "no loot"
			end,
		},
	}
end

local function not_called()
	error("the game's own claim was called")
end

-- What the book shows in its pop-up after a claim, or nil without one
local function shown_rewards()
	local shown

	game.hook("_setup_reward_presentation")({
		_present_reward = function (_, presentation)
			shown = presentation
		end,
	})

	return shown
end

-- Whether the book has an achievement as claimed
local function claimed_in_book(statistic)
	local manager = { _achievement_data = { [statistic] = { completed = true } } }

	game.hook("_setup_achievement_data")(manager, statistic)

	return manager._achievement_data[statistic].claimed
end

test("a reward without a type or rarity gets the defaults, and its claim has a statistic of its own", function ()
	local level = level_in_book()
	local record = require("scripts/mods/custom_content/registry"):find(level.key)

	expect_equal(record:find_achievement("coat").reward, {
		display_name = "coat_reward",
		item_type = "custom_content_reward",
		inventory_icon = "coat_icon",
		rarity = "plentiful",
		statistic = "my_mod_my_level_coat//claimed",
	})
	expect_equal(record:find_achievement("plain").reward, nil)
end)

test("a claim's statistic is added to the game only for an achievement with a reward", function ()
	local level = level_in_book()
	local Achievements = require("scripts/mods/custom_content/registry_parts/Achievements")

	Achievements.new():add_level(require("scripts/mods/custom_content/registry"):find(level.key))

	local player = StatisticsDefinitions.player

	expect_equal(player["my_mod_my_level_hat//claimed"].database_name, "my_mod_my_level_hat//claimed")
	expect_equal(player["my_mod_my_level_plain//claimed"], nil)
end)

test("a claim has no network lookup name", function ()
	local lookups = require("scripts/mods/custom_content/registry_parts/Lookups").new()
	local registry = require("scripts/mods/custom_content/registry")

	registry:set_parts({ lookups })
	lookups:save_base_lengths()
	helpers.registered_level(helpers.level_mod(), "my_level", { achievements = ACHIEVEMENTS })
	lookups:use_current_order()

	expect(NetworkLookup.statistics.my_mod_my_level_hat, "the achievement's name")
	expect_equal(rawget(NetworkLookup.statistics, "my_mod_my_level_hat//claimed"), nil)
end)

test("claiming a reward saves the claim, then calls the level mod's function", function ()
	local level = level_in_book()
	local claimed_when_called, commits_when_called

	level:on_reward_claimed("hat", function ()
		claimed_when_called = level:reward_claimed("hat")
		commits_when_called = game.commits
	end)

	expect_equal(level:reward_claimed("hat"), false)
	expect_equal(claimed_in_book("my_mod_my_level_hat"), false)
	expect_equal(game.hook("claim_reward")(not_called, achievement_manager(), "my_mod_my_level_hat"), "no loot")
	expect_equal(claimed_when_called, true)
	expect_equal(commits_when_called, 1)
	expect_equal(claimed_in_book("my_mod_my_level_hat"), true)
	expect_equal(level:reward_claimed("coat"), false, "the other reward")
end)

test("a reward is given once", function ()
	local level = level_in_book()
	local calls = 0

	level:on_reward_claimed("hat", function ()
		calls = calls + 1
	end)

	game.hook("claim_reward")(not_called, achievement_manager(), "my_mod_my_level_hat")
	game.hook("claim_reward")(not_called, achievement_manager(), "my_mod_my_level_hat")

	expect_equal(calls, 1)
	expect_equal(#shown_rewards(), 1, "rewards shown")
	expect_equal(shown_rewards(), nil, "rewards shown again")
end)

test("a reward's function is called on launch only if it's claimed and set to be", function ()
	local level, book = level_in_book()
	local calls = {}

	local function record_call(id, call_on_launch)
		level:on_reward_claimed(id, function ()
			calls[#calls + 1] = id
		end, call_on_launch)
	end

	record_call("hat", true)
	record_call("coat")

	local values = game.statistics_db.values["local"]

	values["my_mod_my_level_hat//claimed"] = 1
	values["my_mod_my_level_coat//claimed"] = 1
	book:give_claimed_rewards()
	expect_equal(calls, { "hat" })

	book:give_claimed_rewards()
	expect_equal(calls, { "hat" }, "when the next level starts")
end)

test("a reward that isn't claimed isn't given on launch", function ()
	local level, book = level_in_book()

	level:on_reward_claimed("hat", function ()
		error("the function was called")
	end, true)
	book:give_claimed_rewards()
end)

test("claiming all gives the custom rewards and passes only the game's achievements on", function ()
	local level = level_in_book()
	local passed_on
	local id = game.hook("claim_multiple_rewards")(function (_, achievement_ids)
		passed_on = achievement_ids

		return "game loot"
	end, achievement_manager(), { "game_1", "my_mod_my_level_hat", "game_2", "my_mod_my_level_coat" })

	expect_equal(id, "game loot")
	expect_equal(passed_on, { "game_1", "game_2" })
	expect_equal(level:reward_claimed("hat"), true)
	expect_equal(level:reward_claimed("coat"), true)
	expect_equal(#shown_rewards(), 2)
end)

test("claiming all with only custom rewards doesn't reach the backend", function ()
	level_in_book()

	local ids = { "my_mod_my_level_hat", "my_mod_my_level_coat" }

	expect_equal(game.hook("claim_multiple_rewards")(not_called, achievement_manager(), ids), "no loot")
end)

test("a game achievement's claim is the game's own", function ()
	level_in_book()

	local id = game.hook("claim_reward")(function (_, achievement_id)
		return achievement_id
	end, achievement_manager(), "game_1")

	expect_equal(id, "game_1")
	expect_equal(shown_rewards(), nil)
end)

test("an achievement without a reward counts as claimed once it's complete", function ()
	level_in_book()

	expect_equal(claimed_in_book("my_mod_my_level_plain"), true)
end)

-- A fake of the book's entry for an achievement
local function entry(id)
	return {
		element = { passes = {} },
		content = { achievement_id = id, claimed_text = "Reward Claimed" },
		style = { reward_icon = { color = { 255, 255, 255, 255 } }, icon = { offset = { 0, 0, 0 } } },
	}
end

-- Makes the book's entries for the two rewards, with the materials its renderer has by name. Returns the hat icon's
-- atlas settings.
local function hat_icon_in_book(hat_icon, materials)
	level_in_book()
	UIAtlasHelper._ui_atlas_settings.hat_icon = hat_icon

	game.hook("_create_entries")({
		ui_renderer = { gui = materials },
		_achievement_widgets = { entry("my_mod_my_level_hat"), entry("my_mod_my_level_coat") },
	})

	return hat_icon
end

test("a mod's own icon is drawn with its masked material, also once claimed", function ()
	local icon = hat_icon_in_book({ material_name = "atlas", masked_material_name = "atlas_masked" },
		{ atlas = {}, atlas_masked = {} })

	expect_equal(icon.masked_material_name, "atlas_masked")
	expect_equal(icon.masked_saturated_material_name, "atlas_masked")
end)

test("a mod's own icon without a masked material is drawn with the only one it has", function ()
	local without_name = hat_icon_in_book({ material_name = "atlas" }, { atlas = {} })

	expect_equal(without_name.masked_material_name, "atlas")
	expect_equal(without_name.masked_saturated_material_name, "atlas")
end)

test("a mod's own icon whose masked material doesn't exist is drawn with the only one it has", function ()
	local icon = hat_icon_in_book({ material_name = "atlas", masked_material_name = "atlas_masked" }, { atlas = {} })

	expect_equal(icon.masked_material_name, "atlas")
	expect_equal(icon.masked_saturated_material_name, "atlas")
end)

test("a game icon keeps its materials", function ()
	local icon = hat_icon_in_book({
		material_name = "game",
		masked_material_name = "game_masked",
		masked_saturated_material_name = "game_saturated",
	}, { game = {}, game_masked = {}, game_saturated = {} })

	expect_equal(icon.masked_material_name, "game_masked")
	expect_equal(icon.masked_saturated_material_name, "game_saturated")
end)

test("the book's entries show a reward, and hide the slot without one", function ()
	level_in_book()

	local with_reward = entry("my_mod_my_level_hat")
	local without_reward = entry("my_mod_my_level_plain")

	game.hook("_create_entries")({
		ui_renderer = { gui = {} },
		_achievement_widgets = { with_reward, without_reward },
	})

	expect_equal(with_reward.content.reward_icon, "hat_icon")
	expect_equal(with_reward.content.reward_icon_background, "icon_bg_exotic")
	expect_equal(with_reward.content.reward_item.data.display_name, "hat_reward")
	expect_equal(with_reward.content.reward_item.data.item_type, "hat_type")
	expect_equal(with_reward.content.reward_item.data.description, "hat_description")
	expect_equal(with_reward.content.claimed_text, "Reward Claimed")
	expect_equal(with_reward.style.reward_icon.color[1], 255)
	expect_equal(without_reward.content.reward_item, nil)
	expect_equal(without_reward.content.claimed_text, "custom_content_achievement_completed")
	expect_equal(without_reward.style.reward_icon.color[1], 0)
end)

test("a reward's tooltip shows its information text, whatever its type", function ()
	level_in_book()

	-- Returns the height of the tooltip's information text, and the item the game drew it for
	local function draw(item)
		local drawn
		local height = game.hook("draw")(function (...)
			drawn = select(14, ...)

			return 20
		end, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, item)

		return height, drawn
	end

	local height, drawn = draw({
		custom_content_reward = true,
		data = { item_type = "hat_type", information_text = "hat_information" },
	})

	expect_equal(height, 20)
	expect_equal(drawn.data, { item_type = "frame", information_text = "hat_information" })
	expect_equal(draw({ custom_content_reward = true, data = { item_type = "hat_type" } }), 0, "without the text")

	local game_item = { data = { item_type = "melee" } }
	local _, drawn_game_item = draw(game_item)

	expect(drawn_game_item == game_item, "a game item is drawn as it is")
end)

test("a level logs an error for a reward it doesn't have", function ()
	local level = level_in_book()

	level:on_reward_claimed("plain", function () end)
	level:reward_claimed("other")

	expect_equal(level.mod.errors, {
		"Level 'my_level' has no achievement 'plain' with a reward.",
		"Level 'my_level' has no achievement 'other' with a reward.",
	})
end)

test("making an achievement 0 again with /achievement makes its reward unclaimed", function ()
	local level = level_in_book()

	_G.PlayerUtils = { unique_player_id = function () return "local" end }
	_G.Network = { peer_id = function () return "peer" end }
	_G.StatisticsUtil = {}
	_G.InteractionDefinitions = { pickup_object = { client = {} } }
	game.statistics_db.statistics = { ["local"] = {} }

	local get_mod_before = get_mod

	_G.get_mod = function (name)
		return name == "dev_tools" and {} or get_mod_before(name)
	end

	require("scripts/mods/custom_content/features/Progress").new():add_test_commands()
	game.hook("claim_reward")(not_called, achievement_manager(), "my_mod_my_level_hat")
	expect_equal(level:reward_claimed("hat"), true)

	game.mod.commands.achievement("my_level", "hat")

	expect_equal(level:achievement_completed("hat"), false)
	expect_equal(level:reward_claimed("hat"), false)
end)

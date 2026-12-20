local helpers = dofile(game.mod_folder .. "/tests/helpers.lua")

-- Registers a level with the game tables part and returns its record.
local function register(fields)
	local GameTables = require("scripts/mods/custom_content/parts/GameTables")
	local registry = require("scripts/mods/custom_content/registry")
	local game_tables = GameTables.new()

	registry:set_game_table_lookups(game_tables.network_lookups)
	registry:set_parts({ game_tables })
	helpers.registered_level(helpers.level_mod("my_mod", "123"), "my_level", fields)

	return registry:find("123_my_level"), game_tables
end

test("the game gets named copies of a level's missions", function ()
	local mission = { text = "my_mission_text" }

	register({ missions = { my_mission = mission } })

	expect_equal(Missions.my_mission, { text = "my_mission_text", name = "my_mission" })
	expect_equal(mission.name, nil, "the level's own mission")
end)

test("a level's mission templates and settings are added", function ()
	local template = {}
	local record = register({ mission_templates = { my_template = template } })

	expect_equal(MissionTemplates.my_template, template)
	expect_equal(LevelSettings["123_my_level"], record.settings)
end)

test("the game gets copies of a level's random chunks, with their dice", function ()
	local chunk = { "event_a", 1, "event_b", 2 }

	register({
		terror_events = { event_a = {}, event_b = {} },
		weighted_random_terror_events = { my_chunk = chunk },
	})

	local game_chunk = WeightedRandomTerrorEvents["123_my_level"].my_chunk

	expect(game_chunk ~= chunk, "the game's chunk is a copy")
	expect_equal(game_chunk.loaded_probability_table, { mixed = chunk })
	expect_equal(chunk.loaded_probability_table, nil, "the level's own chunk")
	expect_equal(TerrorEventBlueprints["123_my_level"], { event_a = {}, event_b = {} })
	expect_equal(game.mod.errors, {})
end)

test("a random chunk with an event the level doesn't have logs an error", function ()
	register({
		terror_events = { event_a = {} },
		weighted_random_terror_events = { my_chunk = { "event_a", 1, "missing_event", 1 } },
	})

	expect_equal(game.mod.errors, {
		"Level 'my_level' of mod 'my_mod' has a random terror event chunk 'my_chunk' with an event it doesn't have: "
			.. "'missing_event'.",
	})
end)

test("a level without random chunks has none in the game", function ()
	WeightedRandomTerrorEvents["123_my_level"] = { old = {} }

	register({ terror_events = { event_a = {} } })

	expect_equal(WeightedRandomTerrorEvents["123_my_level"], nil)
end)

test("a level's hordes and directors are set up as the game sets up its own", function ()
	Breeds.skaven_slave = { can_use_horde_spawners = true }
	Breeds.chaos_troll = {}

	local director = { horde = {} }

	register({
		conflict_settings = {
			horde_compositions = {
				my_horde = { { { weight = 3, breeds = { "skaven_slave", 10 } }, { weight = 1, breeds = { "chaos_troll", 1 } } } },
			},
			conflict_directors = { my_director = director },
		},
	})

	local variants = HordeCompositions.my_horde[1]

	expect_equal(variants.loaded_probs, { { weights = { 3, 1 } } })
	expect_equal(variants[1].must_use_hidden_spawners, nil)
	expect_equal(variants[2].must_use_hidden_spawners, true)
	expect_equal(ConflictDirectors.my_director, director)
	expect_equal(director.name, "my_director")
	expect_equal(director.contained_breeds, { normal = { normal = true }, hard = { hard = true } })
end)

test("a level's game table entries are added, and an unknown table is left alone", function ()
	local explosion = {}

	register({
		game_tables = {
			explosion_templates = { my_explosion = explosion },
			area_damage_templates = { my_area = {} },
			no_such_table = { x = {} },
		},
	})

	expect_equal(ExplosionTemplates.my_explosion, explosion)
	expect_equal(explosion.name, "my_explosion")
	expect(AreaDamageTemplates.templates.my_area, "the area damage template")
end)

test("a level's dialogue files are given to the dialogue system", function ()
	register({ dialogue = { files = { "dialogues/my_level" }, block_auto_load_files = true } })

	expect_equal(DialogueSettings.level_specific_load_files["123_my_level"], { "dialogues/my_level" })
	expect_equal(DialogueSettings.blocked_auto_load_files["123_my_level"], true)
end)

test("hordes that mods add from their scripts are set up once", function ()
	local GameTables = require("scripts/mods/custom_content/parts/GameTables")
	local set_up = { loaded_probs = "kept" }

	Breeds.skaven_slave = { can_use_horde_spawners = true }
	HordeCompositions.from_script = { { { weight = 1, breeds = { "skaven_slave", 1 } } } }
	HordeCompositions.set_up_already = { set_up }

	GameTables.new():set_up_hordes()

	expect_equal(HordeCompositions.from_script[1].loaded_probs, { { weights = { 1 } } })
	expect_equal(set_up.loaded_probs, "kept")
end)

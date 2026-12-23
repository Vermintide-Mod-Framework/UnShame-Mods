local helpers = dofile(game.mod_folder .. "/tests/helpers.lua")

-- Registers a level with one part and returns the part.
local function register_with(part_path, fields)
	local part = require(part_path).new()

	require("scripts/mods/custom_content/registry"):set_parts({ part })
	helpers.registered_level(helpers.level_mod("my_mod", "123"), "my_level", fields)

	return part
end

test("a level mod's texts and its name are added", function ()
	local Texts = require("scripts/mods/custom_content/registry_parts/Texts")
	local texts = Texts.new()
	local owner = helpers.level_mod("my_mod", "123")

	owner.readable_name = "My Mod"
	game.hook("initialize_mod_localization")(owner, { my_level_name = {} })
	require("scripts/mods/custom_content/registry"):set_parts({ texts })
	helpers.registered_level(owner, "my_level")

	expect_equal(Managers.localizer.texts.my_level_name, "my_mod:my_level_name")
	expect_equal(Managers.localizer.texts.custom_content_mod_name_my_mod, "My Mod")
end)

test("a new localization manager gets this mod's and the level mods' texts again", function ()
	local Texts = require("scripts/mods/custom_content/registry_parts/Texts")
	local texts = Texts.new()
	local owner = helpers.level_mod("my_mod", "123")

	game.hook("initialize_mod_localization")(owner, { my_level_name = {} })
	require("scripts/mods/custom_content/registry"):set_parts({ texts })
	helpers.registered_level(owner, "my_level")

	local localizer = LocalizationManager.new()

	game.hook("init")(localizer)

	expect_equal(localizer.texts.my_level_name, "my_mod:my_level_name")
	expect(localizer.texts.custom_content_area_name, "this mod's own text")
end)

test("a level's loading screen is used when it loads", function ()
	register_with("scripts/mods/custom_content/registry_parts/Pictures", { loading_screen = "my_loading_screen" })

	local function loaded(_, _, _, _, package_name)
		return package_name
	end

	local hook = game.hook("texture_resource_loaded")

	expect_equal(hook(loaded, {}, "123_my_level", 1, "hard", nil), "my_loading_screen")
	expect_equal(hook(loaded, {}, "inn_level", 1, "hard", "game_screen"), "game_screen")
end)

test("a level's own picture gets the size of the game's mission pictures while the vote window sets it", function ()
	local level_settings = helpers.definition().level_settings
	local game_size = { size = { 168, 168 } }

	level_settings.level_image = "my_image"
	UIAtlasHelper.get_atlas_settings_by_texture_name = function (texture_name)
		return texture_name == "level_image_any" and game_size or nil
	end

	local get_atlas_settings = UIAtlasHelper.get_atlas_settings_by_texture_name

	register_with("scripts/mods/custom_content/registry_parts/Pictures",
		{ level_image_material = "my_material", level_settings = level_settings })

	local own_settings, other_settings

	game.hook("_set_custom_game_presentation")(function ()
		own_settings = UIAtlasHelper.get_atlas_settings_by_texture_name("my_image")
		other_settings = UIAtlasHelper.get_atlas_settings_by_texture_name("other_image")
	end)

	expect_equal(own_settings, { size = game_size.size })
	expect_equal(other_settings, nil)
	expect(UIAtlasHelper.get_atlas_settings_by_texture_name == get_atlas_settings, "the game's function is back")
end)

test("a level's own pictures are given to the renderers, and the game's are back while the mods reload", function ()
	local definition_fields = { level_image_material = "my_material", small_level_image_material = "my_small_material" }
	local owner = helpers.level_mod("my_mod", "123")
	local definition = helpers.definition(definition_fields)

	definition.level_settings.level_image = "my_image"
	definition.level_settings.small_level_image = "my_small_image"

	local pictures = require("scripts/mods/custom_content/registry_parts/Pictures").new()

	require("scripts/mods/custom_content/registry"):set_parts({ pictures })
	owner.levels:add("my_level", definition)
	require("scripts/mods/custom_content/registry"):register_all()

	expect_equal(game.injected_materials, {
		{ "ingame_ui", "my_material" },
		{ "level_end_view_base", "my_material" },
		{ "ingame_ui", "my_small_material" },
	})

	pictures:unload()

	expect_equal(LevelSettings["123_my_level"].level_image, "level_image_any")
	expect_equal(LevelSettings["123_my_level"].small_level_image, nil)
end)

-- Registers a level with a small picture of its own, opens the lobby browser with a gui that has the given materials,
-- and returns the picture's atlas settings.
local function small_picture_in_browser(materials)
	local level_settings = helpers.definition().level_settings

	level_settings.small_level_image = "my_small_image"

	register_with("scripts/mods/custom_content/registry_parts/Pictures",
		{ small_level_image_material = "my_small_material", level_settings = level_settings })
	game.hook("_create_ui_elements")({ _ui_renderer = { gui = materials } })

	return UIAtlasHelper._ui_atlas_settings.my_small_image
end

test("the lobby browser masks a small picture that has a masked material", function ()
	local atlas_settings = small_picture_in_browser({ my_small_image = {}, my_small_image_masked = {} })

	expect_equal(atlas_settings.material_name, "my_small_image")
	expect_equal(atlas_settings.masked_material_name, "my_small_image_masked")
end)

test("the lobby browser draws an older level's small picture with the only material it has", function ()
	local atlas_settings = small_picture_in_browser({ my_small_image = {} })

	expect_equal(atlas_settings.material_name, "my_small_image")
	expect_equal(atlas_settings.masked_material_name, "my_small_image")
end)

test("a level without pictures of its own keeps its settings while the mods reload", function ()
	local pictures = register_with("scripts/mods/custom_content/registry_parts/Pictures")

	pictures:unload()

	expect_equal(LevelSettings["123_my_level"].level_image, "level_image_any")
end)

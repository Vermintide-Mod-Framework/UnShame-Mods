local mod = get_mod("custom_content")

-- The files whose UI renderers draw mission pictures.
local LEVEL_IMAGE_RENDERER_CREATORS = { "ingame_ui", "level_end_view_base" }

-- The file that creates the UI renderer which draws the small mission pictures: the in-game UI, for the lobby browser's
-- list of games.
local SMALL_LEVEL_IMAGE_RENDERER_CREATOR = "ingame_ui"

local vmf = get_mod("VMF")

local picture_atlas = require("scripts/mods/custom_content/utils/picture_atlas")
local registry = require("scripts/mods/custom_content/registry")

-- Returns whether a picture is a level's own, from its mod's package. The name comes from the level's definition,
-- because a mod reload sets the level's settings to the game's picture.
local function is_own_level_image(texture_name)
	for _, record in registry:levels() do
		local declared = record.definition

		if declared.level_image_material and declared.level_settings.level_image == texture_name then
			return true
		end
	end

	return false
end

-- Adds the mission pictures and loading screens that levels have in their mods' packages.
local Pictures = {}

Pictures.__index = Pictures

-- Makes the part that adds pictures and hooks the windows that show them.
function Pictures.new()
	local self = setmetatable({}, Pictures)

	-- The vote and the settings windows read a mission picture's size from the atlas. A mod's own picture isn't in one,
	-- so it gets the size of the game's mission pictures while they run.
	local function with_level_image_size(func, ...)
		local get_atlas_settings = UIAtlasHelper.get_atlas_settings_by_texture_name
		local size = get_atlas_settings("level_image_any").size

		UIAtlasHelper.get_atlas_settings_by_texture_name = function (texture_name, ...)
			if is_own_level_image(texture_name) then
				return { size = size }
			end

			return get_atlas_settings(texture_name, ...)
		end

		func(...)

		UIAtlasHelper.get_atlas_settings_by_texture_name = get_atlas_settings
	end

	-- MissionVotingUI is hooked by name, because the game loads it with the HUD, after mods have loaded.
	mod:hook("MissionVotingUI", "_set_custom_game_presentation", with_level_image_size)

	for _, class_name in ipairs({ "StartGameWindowSettings", "StartGameWindowAdventureModeSettings",
			"StartGameWindowTwitchGameSettings" }) do
		mod:hook(class_name, "_set_selected_level", with_level_image_size)
	end

	-- The loading view shows a level's own loading screen. The level's mod package has its material.
	mod:hook("LoadingView", "texture_resource_loaded", function (func, self, level_key, act_progression_index,
			game_difficulty, optional_loading_ui_package_name, ...)
		local record = registry:find(level_key)

		if record and record.definition.loading_screen then
			optional_loading_ui_package_name = record.definition.loading_screen
		end

		return func(self, level_key, act_progression_index, game_difficulty, optional_loading_ui_package_name, ...)
	end)

	-- The lobby browser's list draws a small picture with its masked material, which cuts it off when it's scrolled out.
	-- Older levels don't have one, and drawing with a missing material crashes, so theirs stay unmasked.
	mod:hook_safe("LobbyBrowserConsoleUI", "_create_ui_elements", function (browser)
		for _, record in registry:levels() do
			local picture = record.settings.small_level_image
			local masked_material = picture and picture .. "_masked"

			if record.definition.small_level_image_material and picture
					and Gui.material(browser._ui_renderer.gui, masked_material) then
				picture_atlas.add(picture, picture, masked_material)
			end
		end
	end)

	return self
end

-- Adds the pictures a level's record has in its mod's package.
function Pictures:add_level(record)
	local owner, declared, settings = record.mod, record.definition, record.settings

	-- A picture of the mod's own is given to every renderer that draws mission pictures. Without its material, a
	-- renderer crashes when it draws the picture.
	if declared.level_image_material then
		vmf.custom_textures(owner, settings.level_image)

		for _, creator in ipairs(LEVEL_IMAGE_RENDERER_CREATORS) do
			vmf.inject_materials(owner, creator, declared.level_image_material)
		end
	end

	-- The lobby browser shows "?" for a small picture the game doesn't know, and VMF's custom textures don't count, so
	-- the picture is added to the game's atlas textures. It has no masked material until the browser finds one.
	if declared.small_level_image_material and settings.small_level_image then
		picture_atlas.add(settings.small_level_image, settings.small_level_image, settings.small_level_image)
		vmf.inject_materials(owner, SMALL_LEVEL_IMAGE_RENDERER_CREATOR, declared.small_level_image_material)
	end
end

-- A mod reload unloads the level mods, and their pictures' materials with them, but LevelSettings keeps the levels
-- until every mod has loaded again and they are added again. A menu opened in between would crash on a mod's own
-- picture, so the levels get the game's pictures until then.
function Pictures:unload()
	for level_key, record in registry:levels() do
		local settings = LevelSettings[level_key]

		if record.definition.level_image_material then
			settings.level_image = "level_image_any"
		end

		-- Without a small picture of its own, the game uses its "any" one.
		if record.definition.small_level_image_material then
			settings.small_level_image = nil
		end
	end
end

return Pictures

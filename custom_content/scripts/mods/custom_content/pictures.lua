local mod = get_mod("custom_content")

local registered_levels = require("scripts/mods/custom_content/registered_levels")

-- Adds the mission pictures and loading screens that levels have in their mods' packages.

-- The files whose UI renderers draw mission pictures.
local LEVEL_IMAGE_RENDERER_CREATORS = { "ingame_ui", "level_end_view_base" }

-- The file that creates the UI renderer which draws the small mission pictures: the in-game UI, for the lobby browser's
-- list of games.
local SMALL_LEVEL_IMAGE_RENDERER_CREATOR = "ingame_ui"

local vmf = get_mod("VMF")

-- The names of level pictures that come from mods, as a set.
local own_level_images = {}

-- The vote and the settings windows read a mission picture's size from the atlas. A mod's own picture isn't in one, so
-- it gets the size of the game's mission pictures while they run.
local function with_level_image_size(func, ...)
	local get_atlas_settings = UIAtlasHelper.get_atlas_settings_by_texture_name
	local size = get_atlas_settings("level_image_any").size

	UIAtlasHelper.get_atlas_settings_by_texture_name = function (texture_name, ...)
		if own_level_images[texture_name] then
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
	local record = registered_levels[level_key]

	if record and record.definition.loading_screen then
		optional_loading_ui_package_name = record.definition.loading_screen
	end

	return func(self, level_key, act_progression_index, game_difficulty, optional_loading_ui_package_name, ...)
end)

-- Adds the pictures a level's record has in its mod's package.
local function add_level_pictures(record)
	local owner, declared, settings = record.mod, record.definition, record.settings

	-- A picture of the mod's own is given to every renderer that draws mission pictures. Without its material, a
	-- renderer crashes when it draws the picture.
	if declared.level_image_material then
		vmf.custom_textures(owner, settings.level_image)
		own_level_images[settings.level_image] = true

		for _, creator in ipairs(LEVEL_IMAGE_RENDERER_CREATORS) do
			vmf.inject_materials(owner, creator, declared.level_image_material)
		end
	end

	-- The lobby browser shows "?" for a small picture the game doesn't know, and VMF's custom textures don't count, so
	-- the picture is added to the game's own textures.
	if declared.small_level_image_material and settings.small_level_image then
		UIAtlasHelper.add_standalone_texture_by_name(settings.small_level_image)
		vmf.inject_materials(owner, SMALL_LEVEL_IMAGE_RENDERER_CREATOR, declared.small_level_image_material)
	end
end

-- A mod reload unloads the level mods, and their pictures' materials with them, but LevelSettings keeps the levels
-- until every mod has loaded again and they are added again. A menu opened in between would crash on a mod's own
-- picture, so the levels get the game's pictures until then.
local function use_game_pictures()
	for level_key, record in pairs(registered_levels) do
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

return {
	add_level_pictures = add_level_pictures,
	use_game_pictures = use_game_pictures,
}

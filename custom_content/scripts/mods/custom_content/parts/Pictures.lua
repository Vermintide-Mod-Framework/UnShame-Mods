local mod = get_mod("custom_content")

-- The files whose UI renderers draw mission pictures.
local LEVEL_IMAGE_RENDERER_CREATORS = { "ingame_ui", "level_end_view_base" }

-- The file that creates the UI renderer which draws the small mission pictures: the in-game UI, for the lobby browser's
-- list of games.
local SMALL_LEVEL_IMAGE_RENDERER_CREATOR = "ingame_ui"

local vmf = get_mod("VMF")

-- Adds the mission pictures and loading screens that levels have in their mods' packages.
local Pictures = {}

Pictures.__index = Pictures

-- Makes the part that adds pictures and hooks the windows that show them.
function Pictures.new()
	local self = setmetatable({
		-- The names of level pictures that come from mods, as a set.
		_own_level_images = {},
		-- The loading screen package of each level that has one, by level key
		_loading_screens = {},
		-- The settings of the levels with a picture of their own, and of those with a small picture of their own
		_settings_with_own_image = {},
		_settings_with_own_small_image = {},
	}, Pictures)
	local own_level_images = self._own_level_images
	local loading_screens = self._loading_screens

	-- The vote and the settings windows read a mission picture's size from the atlas. A mod's own picture isn't in one,
	-- so it gets the size of the game's mission pictures while they run.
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
		if loading_screens[level_key] then
			optional_loading_ui_package_name = loading_screens[level_key]
		end

		return func(self, level_key, act_progression_index, game_difficulty, optional_loading_ui_package_name, ...)
	end)

	return self
end

-- Adds the pictures a level's record has in its mod's package.
function Pictures:add_level(record)
	local owner, declared, settings = record.mod, record.definition, record.settings

	self._loading_screens[record.key] = declared.loading_screen

	-- A picture of the mod's own is given to every renderer that draws mission pictures. Without its material, a
	-- renderer crashes when it draws the picture.
	if declared.level_image_material then
		vmf.custom_textures(owner, settings.level_image)
		self._own_level_images[settings.level_image] = true
		self._settings_with_own_image[#self._settings_with_own_image + 1] = settings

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

	if declared.small_level_image_material then
		self._settings_with_own_small_image[#self._settings_with_own_small_image + 1] = settings
	end
end

-- A mod reload unloads the level mods, and their pictures' materials with them, but LevelSettings keeps the levels
-- until every mod has loaded again and they are added again. A menu opened in between would crash on a mod's own
-- picture, so the levels get the game's pictures until then.
function Pictures:unload()
	for _, settings in ipairs(self._settings_with_own_image) do
		settings.level_image = "level_image_any"
	end

	-- Without a small picture of its own, the game uses its "any" one.
	for _, settings in ipairs(self._settings_with_own_small_image) do
		settings.small_level_image = nil
	end
end

return Pictures

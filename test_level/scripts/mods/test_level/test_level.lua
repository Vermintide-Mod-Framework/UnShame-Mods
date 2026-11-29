local mod = get_mod("test_level")

-- Adds the mod's level to the game through the Custom Missions mod, and a chat command that starts it.

mod.custom_levels = {
	test_level = {
		display_name = "level_test_level",
		description_text = "level_test_level_description",
		level_name = "levels/test_level/world",
		-- Its texture is registered in test_level_data.lua
		level_image = "level_image_test_level",
		group = "level_group_test",
		no_terror_events = true,
	},
}

mod.on_all_mods_loaded = function ()
	if not get_mod("custom_levels") then
		mod:error("The Test Level needs the Custom Missions mod.")
	end
end

mod:command("test_level", "- starts the test level", function ()
	local level_key = get_mod("custom_levels").level_key(mod, "test_level")

	Managers.mechanism:debug_load_level(level_key, 0)
end)

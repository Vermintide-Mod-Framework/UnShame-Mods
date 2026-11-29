local mod = get_mod("test_level")

-- Adds the mod's level to the game through the Custom Levels mod, and a chat command that starts it.

local LEVEL_KEY = "test_level"

mod.custom_levels = {
	[LEVEL_KEY] = {
		display_name = "level_test_level",
		description_text = "mod_description",
		level_name = "levels/test_level/world",
		no_terror_events = true,
	},
}

mod.on_all_mods_loaded = function ()
	if not get_mod("custom_levels") then
		mod:error("The Test Level needs the Custom Missions mod.")
	end
end

mod:command("test_level", "- starts the test level", function ()
	Managers.mechanism:debug_load_level(LEVEL_KEY, 0)
end)

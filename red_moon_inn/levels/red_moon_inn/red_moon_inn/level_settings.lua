-- The Red Moon Inn's LevelSettings: the keep's (inn_level in the game's level_settings.lua), as the inn replaces it.
-- The game recognises a hub by hub_level, so code that checks for the keep still works.
return {
	-- Text ids in the mod's localization file
	display_name = "level_red_moon_inn",
	description_text = "level_red_moon_inn_description",
	level_name = "levels/red_moon_inn/red_moon_inn/world",
	-- The picture on the map and the small picture in the lobby browser. They are PNGs in the level's folder.
	level_image = "level_image_red_moon_inn_red_moon_inn",
	small_level_image = "level_image_red_moon_inn_red_moon_inn_small",
	ambient_sound_event = "silent_default_world_sound",
	conflict_settings = "inn_level",
	environment_state = "interior",
	game_mode = "inn",
	has_multiple_loading_images = true,
	hub_level = true,
	knocked_down_setting = "knocked_down",
	loading_ui_package_name = "loading_screen_15",
	mechanism = "adventure",
	no_bots_allowed = true,
	no_nav_mesh = false,
	no_terror_events = true,
	player_aux_bus_name = "environment_reverb_outside",
	preload_no_enemies = true,
	skip_generate_spawns = true,
	source_aux_bus_name = "environment_reverb_outside_source",
	-- When players join or leave, the keep shows their paintings in three frames. The inn has no such frames and the
	-- game would crash looking for them.
	use_keep_decorations = false,
	-- The keep's packages are listed in config.json. They also have the menu preview levels, the keep's dialogue and
	-- the handbook. The keep's tome package is left out, because its occlusion data hides parts of the inn.
	level_particle_effects = {},
	level_screen_effects = {},
	locations = {
		"location_keep_armoury",
		"location_keep_bardins_room",
		"location_keep_waystone",
		"location_keep_courtyard",
		"location_keep_forge",
		"location_keep_kerillians_room",
		"location_keep_krubers_room",
		"location_keep_saltzpyres_room",
		"location_keep_siennas_room",
		"location_keep_trophy_room",
		"location_keep_lohners_room",
		"location_keep_study",
		"location_keep_mysterious_tower",
	},
	loot_objectives = {},
	pickup_settings = {
		{
			primary = {
				ammo = 2,
				grenades = 5,
				level_events = {
					explosive_barrel = 4,
					lamp_oil = 4,
				},
			},
		},
	},
}

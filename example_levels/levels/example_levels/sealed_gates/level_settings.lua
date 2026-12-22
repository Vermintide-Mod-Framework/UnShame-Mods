return {
	-- display_name and description_text are text ids in the mod's localization file
	display_name = "level_sealed_gates",
	description_text = "level_sealed_gates_description",
	level_name = "levels/example_levels/sealed_gates/world",
	-- The picture on the map and the small picture in the lobby browser. They are PNGs in the level's folder. Overwrite
	-- them with your own of the same size.
	level_image = "level_image_example_levels_sealed_gates",
	small_level_image = "level_image_example_levels_sealed_gates_small",

	-- Picks a conflict director from the game or from conflict_settings.lua. "disabled" stops the director from spawning
	-- any enemies.
	conflict_settings = "default",
	-- "snow" puts snow on the heroes and the enemies
	climate_type = "default",
	-- Effects use this material on surfaces that have none
	default_surface_material = "stone",
	-- true spawns small groups of enemies that attack the players
	use_mini_patrols = false,
	-- Loads these packages with the level
	packages = {},

	-- If set to "hand_placed", bosses spawn at the level's boss waypoints. If nil, they spawn according to the
	-- recurring_distance boss settings below. "bypassed" spawns none
	-- boss_spawning_method = "hand_placed",
	boss_events = {
    	recurring_distance = 300,
    	safe_dist = 150,
    	max_events_of_this_kind = {
    		event_boss = 2,
    		event_patrol = 0,
    	},
    },
	-- disabled = true turns off rare events
	rare_events = {
		recurring_distance = 1500,
		safe_dist = 50,
	},

	-- These set the level's sound
	player_aux_bus_name = "environment_reverb_outside",
	source_aux_bus_name = "environment_reverb_outside_source",
	environment_state = "exterior",
	ambient_sound_event = "silent_default_world_sound",

	knocked_down_setting = "knocked_down",
	-- Plays these particle effects on the camera
	level_particle_effects = {},
	-- Puts these screen effects on the camera, like rain
	level_screen_effects = {},
	-- Lists the level's location names
	locations = {},

	-- Lists weather variations of the level's environment
	-- Example: environment_variations = {},
	-- Plays these lines on the loading screen
	-- Example: loading_screen_wwise_events = {},

	-- Lists the tomes and grimoires the map counts. This level has none.
	loot_objectives = {},

	-- Sets the pickups for each difficulty. A difficulty that isn't listed uses default.
	pickup_settings = {
		default = {
			primary = {
				-- Spawns only small ammo, no ammo crates
				ammo = {
					all_ammo_small = 4,
				},
				grenades = 6,
				painting_scrap = 3,
				potions = 4,
				healing = 6,
				level_events = {
					explosive_barrel = 4,
					lamp_oil = 4,
				},
			},
		},
		normal = {
			primary = {
				ammo = {
					all_ammo_small = 4,
				},
				grenades = 6,
				painting_scrap = 3,
				potions = 4,
				healing = 10,
				level_events = {
					explosive_barrel = 4,
					lamp_oil = 4,
				},
			},
		},
		hard = {
			primary = {
				ammo = {
					all_ammo_small = 4,
				},
				grenades = 6,
				painting_scrap = 3,
				potions = 4,
				healing = 8,
				level_events = {
					explosive_barrel = 4,
					lamp_oil = 4,
				},
			},
		},
	},
}

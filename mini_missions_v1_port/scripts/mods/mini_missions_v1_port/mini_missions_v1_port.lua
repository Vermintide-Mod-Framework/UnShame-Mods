local mod = get_mod("mini_missions_v1_port")

-- This mod adds Vermintide 1's mini-missions to the game. Each level's hordes, missions and terror events are Lua files
-- in the mod's levels folder, which editor test runs load too. The game has already loaded its own when the mod loads, so
-- the mod adds the levels' to the game's tables here.

-- Vermintide 1's conflict settings for the levels (its conflict_settings.lua), which Vermintide 2 doesn't have
local function conflict_director(settings)
	settings.debug_color = "maroon"
	settings.disabled = false
	settings.intensity = IntensitySettings.default
	settings.specials = SpecialsSettings.default
	settings.roaming = RoamingSettings.default
	settings.pack_spawning = PackSpawningSettings.default
	settings.horde = settings.horde or HordeSettings.default

	return settings
end

-- The default horde settings with the pacing's hordes off, for Well Watch. Vermintide 2's HordeSettings.disabled can't be
-- used: it is a copy made when the game loads, with the hordes there were then, so the mod's hordes aren't in it.
local NO_PACING_HORDES = {}

for key, value in pairs(HordeSettings.default) do
	NO_PACING_HORDES[key] = value
end

NO_PACING_HORDES.disabled = true

local CONFLICT_DIRECTORS = {
	-- No pacing and no bosses: the hordes come from the level's terror events
	vt1_event_level_with_roaming = conflict_director({
		pacing = PacingSettings.disabled,
		boss = BossSettings.disabled,
	}),
	-- Well Watch's, the same without the pacing's hordes, as its event leaves the pacing on so that the specials director
	-- goes on spawning specials during it
	vt1_well_watch = conflict_director({
		pacing = PacingSettings.disabled,
		boss = BossSettings.disabled,
		horde = NO_PACING_HORDES,
	}),
}

-- The game sets up which breeds each conflict director can spawn when it loads its own (conflict_settings.lua), so the
-- mod does that for the mod's, the same way.
for name, director in pairs(CONFLICT_DIRECTORS) do
	director.name = name
	director.contained_breeds = {}

	for _, difficulty in ipairs(Difficulties) do
		local breeds = {}

		ConflictUtils.find_conflict_director_breeds(director, difficulty, breeds)
		director.contained_breeds[difficulty] = breeds
	end

	ConflictDirectors[name] = director
end

-- The levels' missions and terror events, in the levels folder, which editor test runs load too.
mod:dofile("levels/mini_missions_v1_port/missions")

local well_watch_terror_events, well_watch_random_terror_events =
	unpack(mod:dofile("levels/mini_missions_v1_port/well_watch/terror_events"))
local waterfront_terror_events, waterfront_random_terror_events =
	unpack(mod:dofile("levels/mini_missions_v1_port/waterfront/terror_events"))
local wheat_and_chaff_terror_events, wheat_and_chaff_random_terror_events =
	unpack(mod:dofile("levels/mini_missions_v1_port/wheat_and_chaff/terror_events"))
local black_powder_terror_events, black_powder_random_terror_events =
	unpack(mod:dofile("levels/mini_missions_v1_port/black_powder/terror_events"))

-- The levels, for the Custom Missions mod. group_order is Vermintide 1's map order; Man the Ramparts (7) is in its own
-- mod for now. network_names lists the missions and templates the game sends between players by index.
mod.custom_levels = {
	well_watch = {
		display_name = "level_vt1_well_watch",
		description_text = "level_vt1_well_watch_description",
		level_name = "levels/mini_missions_v1_port/well_watch/world",
		level_image = "level_image_well_watch",
		level_image_material = "materials/ui/level_images/well_watch",
		small_level_image = "level_image_well_watch_small",
		small_level_image_material = "materials/ui/level_images/well_watch_small",
		group_order = 11,
		conflict_settings = "vt1_well_watch",
		terror_events = well_watch_terror_events,
		weighted_random_terror_events = well_watch_random_terror_events,
		network_names = {
			mission_names = {
				"courtyard_defend",
				"courtyard_defend_well_a",
				"courtyard_defend_well_b",
				"well_watch_keep_wells_alive",
			},
			-- The destroyed wells' poison cloud, added below
			area_damage_templates = {
				"area_dot_damage_courtyard_well_hack",
			},
		},
	},
	waterfront = {
		display_name = "level_vt1_waterfront",
		description_text = "level_vt1_waterfront_description",
		level_name = "levels/mini_missions_v1_port/waterfront/world",
		level_image = "level_image_waterfront",
		level_image_material = "materials/ui/level_images/waterfront",
		small_level_image = "level_image_waterfront_small",
		small_level_image_material = "materials/ui/level_images/waterfront_small",
		group_order = 12,
		conflict_settings = "vt1_event_level_with_roaming",
		terror_events = waterfront_terror_events,
		weighted_random_terror_events = waterfront_random_terror_events,
		network_names = {
			mission_names = {
				"docks_start_goal",
				"docks_next_warehouse",
				"docks_destroy_pillars",
				"docks_bomb_event",
				"docks_escape_house",
				"docks_back_to_boat",
				"waterfront_speed_run",
			},
		},
	},
	wheat_and_chaff = {
		display_name = "level_vt1_wheat_and_chaff",
		description_text = "level_vt1_wheat_and_chaff_description",
		level_name = "levels/mini_missions_v1_port/wheat_and_chaff/world",
		level_image = "level_image_wheat_and_chaff",
		level_image_material = "materials/ui/level_images/wheat_and_chaff",
		small_level_image = "level_image_wheat_and_chaff_small",
		small_level_image_material = "materials/ui/level_images/wheat_and_chaff_small",
		group_order = 9,
		conflict_settings = "vt1_event_level_with_roaming",
		terror_events = wheat_and_chaff_terror_events,
		weighted_random_terror_events = wheat_and_chaff_random_terror_events,
		network_names = {
			mission_names = {
				"farm_gathering_event",
				"farm_dont_drop_sacks",
			},
		},
	},
	black_powder = {
		display_name = "level_vt1_black_powder",
		description_text = "level_vt1_black_powder_description",
		level_name = "levels/mini_missions_v1_port/black_powder/world",
		level_image = "level_image_black_powder",
		level_image_material = "materials/ui/level_images/black_powder",
		small_level_image = "level_image_black_powder_small",
		small_level_image_material = "materials/ui/level_images/black_powder_small",
		group_order = 5,
		conflict_settings = "vt1_event_level_with_roaming",
		terror_events = black_powder_terror_events,
		weighted_random_terror_events = black_powder_random_terror_events,
		network_names = {
			mission_names = {
				"bridge_gathering_event",
				"black_powder_dont_kill_rat_ogre",
			},
		},
	},
}

-- Each level's settings file has the rest: pickups, locations and so on. Editor test runs read it too, so it can't
-- name the mod's conflict directors.
for key, settings in pairs(mod.custom_levels) do
	for field, value in pairs(mod:dofile("levels/mini_missions_v1_port/" .. key .. "/level_settings")) do
		settings[field] = value
	end
end

-- The hordes. The game sets up each horde's weights when it loads its own (conflict_settings.lua), so the mod does that
-- for the mod's hordes, the same way: for every horde without weights yet. The Man the Ramparts mod defines two of the
-- same hordes, so whichever of the two mods loads second replaces them with tables that have none.
mod:dofile("levels/mini_missions_v1_port/hordes")

for _, composition in pairs(HordeCompositions) do
	for _, variants in ipairs(composition) do
		if not variants.loaded_probs then
			local weights = {}

			for j, variant in ipairs(variants) do
				weights[j] = variant.weight

				for k = 1, #variant.breeds, 2 do
					if not Breeds[variant.breeds[k]].can_use_horde_spawners then
						variant.must_use_hidden_spawners = true
					end
				end
			end

			variants.loaded_probs = {
				LoadedDice.create(weights),
			}
		end
	end
end

-- Rats attack Well Watch's wells only when they see them, but the game's line of sight only counts characters (units
-- with a breed) and is false for anything else. A well (target type poison_well, as Vermintide 1's) is seen the way the
-- game sees a character: a ray from the rat to the well that hits nothing else.
local LINE_OF_SIGHT_HEIGHT = 1.5

mod:hook(AILineOfSightExtension, "has_line_of_sight", function (func, self, unit, blackboard, override_target, ...)
	local target = override_target or blackboard.attacking_target or blackboard.target_unit

	if not (target and Unit.alive(target) and Unit.get_data(target, "target_type") == "poison_well") then
		return func(self, unit, blackboard, override_target, ...)
	end

	local from = POSITION_LOOKUP[unit] + Vector3(0, 0, LINE_OF_SIGHT_HEIGHT)
	local to = Unit.world_position(target, 0) + Vector3(0, 0, LINE_OF_SIGHT_HEIGHT)
	local distance = Vector3.length(to - from)

	if distance < 0.01 then
		return true, 0
	end

	local hit, _, _, _, hit_actor = PhysicsWorld.raycast(self._physics_world, from, Vector3.normalize(to - from), distance,
		"closest", "collision_filter", "filter_ai_line_of_sight_check")

	return not hit or Actor.unit(hit_actor) == target, 1
end)

-- A rat attacks a well with the game's pouring animation, which signals when the attack is finished but has no attack
-- cooldown signal. On Champion and higher difficulties an attack only ends after both, so a rat poured once and then stood
-- at the well. The cooldown signal is given with the finished one, as other attacks do.
mod:hook_safe(AnimationCallbackTemplates.server, "anim_cb_attack_finished", function (unit)
	local blackboard = BLACKBOARDS[unit]
	local target = blackboard and blackboard.attacking_target

	if target and Unit.alive(target) and Unit.get_data(target, "target_type") == "poison_well" then
		blackboard.anim_cb_attack_cooldown = true
	end
end)

-- When a well is destroyed, the level's flow starts the poison cloud of a poison_wind unit. Vermintide 2 still has that
-- unit, but not the area damage template its data names, so the template is Vermintide 1's. It is Vermintide 1's poison
-- cloud, which damages players inside it every interval, except that it never ends. Its effects use the client code of
-- Vermintide 2's globadier cloud, which is Vermintide 1's poison cloud's.
local WELL_POISON_TEMPLATE = "area_dot_damage_courtyard_well_hack"

AreaDamageTemplates.templates[WELL_POISON_TEMPLATE] = {
	server = {
		update = function (damage_source, unit, radius, damage, life_time, life_timer, damage_interval, damage_timer,
				aoe_dot_player_take_damage)
			local area_damage_position = Unit.local_position(unit, 0)

			if damage_timer > 0 and damage_timer < damage_interval then
				return false
			end

			local damage_buffer = {}

			if aoe_dot_player_take_damage then
				for _, player in pairs(Managers.player:players()) do
					local player_unit = player.player_unit

					if player_unit ~= nil and Vector3.distance(POSITION_LOOKUP[player_unit], area_damage_position) < radius then
						damage_buffer[#damage_buffer + 1] = {
							area_damage_template = WELL_POISON_TEMPLATE,
							unit = player_unit,
							damage = damage,
							damage_source = damage_source,
						}
					end
				end
			end

			return true, damage_buffer
		end,
		do_damage = function (data)
			local unit = data.unit

			DamageUtils.add_damage_network(unit, unit, data.damage, "torso", "damage_over_time", nil, Vector3(1, 0, 0),
				data.damage_source)
		end,
	},
	client = AreaDamageTemplates.templates.globadier_area_dot_damage.client,
}

-- The host turns a cloud on and off for the clients with rpc_enable_area_damage, whose handler calls the cloud's enable
-- method. AreaDamageExtension has none, so clients crashed when a well was destroyed. It is given one.
if not AreaDamageExtension.enable then
	AreaDamageExtension.enable = function (self, enable)
		self:enable_area_damage(enable)
	end
end

-- The game doesn't tell a player who joins later which clouds are on. The host tells them about a well's cloud that is.
mod:hook_safe(AreaDamageExtension, "hot_join_sync", function (self, peer_id)
	if self.enabled and self.area_damage_template == WELL_POISON_TEMPLATE then
		local network_manager = Managers.state.network

		network_manager.network_transmit:send_rpc("rpc_enable_area_damage", peer_id,
			network_manager:level_object_id(self.unit), true)
	end
end)

-- With the Developer Tools mod loaded, the log shows what each wait in Well Watch's event was waiting for when it runs
-- its full length: how many of each breed the event has alive, which is what the waits count, then every living enemy
-- of those breeds, the event's or not. For each it logs where it is, how far it is from the nearest player, how it was
-- spawned and what it is doing.
local WAITED_BREEDS = {
	"skaven_clan_rat",
	"skaven_storm_vermin_commander",
	"skaven_slave",
	"chaos_marauder",
	"chaos_fanatic",
}
local log_waits = false

local function log_wait(event, element)
	local conflict = Managers.state.conflict
	local players = Managers.state.side:get_side(conflict.default_enemy_side_id).ENEMY_PLAYER_AND_BOT_POSITIONS
	local counts = {}

	for _, breed_name in ipairs(WAITED_BREEDS) do
		counts[#counts + 1] = string.format("%d %s", conflict:count_units_by_breed_during_event(breed_name), breed_name)
	end

	print(string.format("[mini_missions_v1_port] Well Watch: step %d, a %d s wait, ran its full length with the event's %s alive",
		event.index, element.duration, table.concat(counts, ", ")))

	for _, breed_name in ipairs(WAITED_BREEDS) do
		for unit in pairs(conflict:spawned_units_by_breed(breed_name)) do
			local position = POSITION_LOOKUP[unit]
			local blackboard = BLACKBOARDS[unit]
			local nearest = math.huge

			for _, player_position in ipairs(players) do
				nearest = math.min(nearest, Vector3.distance(position, player_position))
			end

			local target = blackboard.target_unit

			print(string.format("[mini_missions_v1_port]   %s at (%.1f, %.1f, %.1f), %.0f m from the nearest player, spawned by %s%s, %s, target %s, %s",
				breed_name, position.x, position.y, position.z, nearest, blackboard.spawn_category or "-",
				blackboard.master_event_id and " in the event" or "", blackboard.active_node and blackboard.active_node.name or "-",
				target and (Managers.player:owner(target) and "a player" or "other") or "none",
				blackboard.no_path_found and "no path" or "has a path"))
		end
	end
end

mod:hook(TerrorEventMixer.run_functions, "continue_when", function (func, event, element, t, dt)
	local done = func(event, element, t, dt)

	if done and log_waits and event.name == "courtyard_rolling_event" and element.duration and t > event.ends_at
			and not element.condition(t) then
		log_wait(event, element)
	end

	return done
end)

-- The levels end as in Vermintide 1. When every player is in the end area, such as Well Watch's closed coach, the level is
-- completed first, which sends lua_level_completed_triggered to the area's unit: the coach's "Level Finished" flow ends
-- the escape missions. The game is won 0.4 seconds later. Vermintide 2 is won at once and doesn't send the event.
local LEVEL_COMPLETE_DELAY = 0.4
local mod_level_keys = {}

mod:hook("GameModeAdventure", "evaluate_end_conditions", function (func, self, round_started, dt, t, ...)
	if not mod_level_keys[self._level_key] or script_data.disable_gamemode_end then
		return func(self, round_started, dt, t, ...)
	end

	if not self._level_completed and self:update_end_level_areas() then
		Managers.state.game_mode:complete_level()
		self.mini_missions_won_at = t + LEVEL_COMPLETE_DELAY

		return false
	end

	if self.mini_missions_won_at and t < self.mini_missions_won_at then
		return false
	end

	return func(self, round_started, dt, t, ...)
end)

-- The loading screens' materials (materials/ui/loading_screens), by level key. The mod's package has them.
local loading_screens = {}

mod:hook("LoadingView", "texture_resource_loaded", function (func, self, level_key, act_progression_index, game_difficulty,
		optional_loading_ui_package_name, ...)
	optional_loading_ui_package_name = loading_screens[level_key] or optional_loading_ui_package_name

	return func(self, level_key, act_progression_index, game_difficulty, optional_loading_ui_package_name, ...)
end)

-- The game knows the levels by the keys the Custom Missions mod gives them, so the loading screens are added by those
-- keys once it has loaded.
mod.on_all_mods_loaded = function ()
	local custom_levels = get_mod("custom_levels")

	if not custom_levels then
		mod:error("Vermintide 1 Mini-Missions needs the Custom Missions mod.")
		return
	end

	for key in pairs(mod.custom_levels) do
		local level_key = custom_levels.level_key(mod, key)

		loading_screens[level_key] = "loading_screen_" .. key
		mod_level_keys[level_key] = true
	end

	-- Well Watch's wait log, and its in-game test for the Developer Tools mod's test runner, when that mod is loaded
	local dev_tools = get_mod("dev_tools")

	if dev_tools then
		log_waits = true
		mod:dofile("scripts/mods/mini_missions_v1_port/tests/well_watch")(dev_tools.test_runner, custom_levels.level_key(mod, "well_watch"))
	end
end

-- The levels', missions' and locations' texts, from Vermintide 1: every text of the mod's localization file but its
-- description
local TEXTS = {}

for text_id in pairs(mod:dofile("scripts/mods/mini_missions_v1_port/mini_missions_v1_port_localization")) do
	if text_id ~= "mod_description" then
		TEXTS[text_id] = true
	end
end

mod:hook("LocalizationManager", "_base_lookup", function (func, self, text_id, ...)
	if TEXTS[text_id] then
		return mod:localize(text_id)
	end

	return func(self, text_id, ...)
end)

local mod = get_mod("mini_missions_v1_port")

-- This mod adds Vermintide 1's mini-missions to the game. Each level's hordes, missions and terror events are Lua files
-- in the mod's levels folder, which editor test runs load too. The game has already loaded its own when the mod loads, so
-- the mod adds the levels' to the game's tables here.

local LEVELS = {
	well_watch = "levels/mini_missions_v1_port/well_watch",
	waterfront = "levels/mini_missions_v1_port/waterfront",
	wheat_and_chaff = "levels/mini_missions_v1_port/wheat_and_chaff",
	black_powder = "levels/mini_missions_v1_port/black_powder",
	man_the_ramparts = "levels/mini_missions_v1_port/man_the_ramparts",
}

-- The levels' order on Vermintide 1's map
local MAP_ORDER = {
	black_powder = 5,
	man_the_ramparts = 7,
	wheat_and_chaff = 9,
	well_watch = 11,
	waterfront = 12,
}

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
	-- Man the Ramparts' own pacing, and a rat ogre at one of the level's boss gizmos. Vermintide 1 could send a storm
	-- vermin patrol from a gizmo instead, but Vermintide 2's patrols walk the level's patrol routes, which it doesn't
	-- have, so that is left out.
	vt1_city_wall = conflict_director({
		pacing = PacingSettings.city_wall,
		boss = {
			disabled = false,
			boss_events = {
				chance_of_encampment = 0,
				debug_color = "deep_sky_blue",
				name = "boss_events",
				terror_events_using_packs = false,
				events = {
					"event_boss",
					"nothing",
				},
				event_lookup = {
					event_boss = {
						"boss_event_rat_ogre",
					},
				},
			},
			rare_events = BossSettings.default.rare_events,
		},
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

-- Each level's conflict settings, as Vermintide 1's
local CONFLICT_SETTINGS = {
	well_watch = {
		conflict_settings = "vt1_well_watch",
	},
	waterfront = {
		conflict_settings = "vt1_event_level_with_roaming",
	},
	wheat_and_chaff = {
		conflict_settings = "vt1_event_level_with_roaming",
	},
	black_powder = {
		conflict_settings = "vt1_event_level_with_roaming",
	},
	-- Bosses spawn at the level's boss gizmos, and at most one rat ogre, as in Vermintide 1
	man_the_ramparts = {
		conflict_settings = "vt1_city_wall",
		boss_spawning_method = "hand_placed",
		boss_events = {
			max_events_of_this_kind = {
				event_boss = 1,
			},
		},
	},
}

-- The Custom Missions mod adds the levels to the game and its map. They are shown in a group named after this mod.
-- Each level's name, description, map picture, loading screen and conflict settings are Vermintide 1's, and its settings
-- file has the rest (pickups, locations and so on). The conflict settings are kept out of that file, as editor test runs
-- read it and the Content doesn't have the mod's conflict directors.
mod.custom_levels = {}

for key, folder in pairs(LEVELS) do
	local settings = {
		display_name = "level_vt1_" .. key,
		description_text = "level_vt1_" .. key .. "_description",
		level_name = folder .. "/world",
		level_image = "level_image_" .. key,
		level_image_material = "materials/ui/level_images/" .. key,
		group_order = MAP_ORDER[key],
		no_terror_events = false,
	}

	for field, value in pairs(mod:dofile(folder .. "/level_settings")) do
		settings[field] = value
	end

	for field, value in pairs(CONFLICT_SETTINGS[key]) do
		settings[field] = value
	end

	mod.custom_levels[key] = settings
end

-- The game sends these numbers between players, so players only agree on them if they have the same mods that add to
-- these lists, loaded in the same order.
local function add_to_lookup(lookup, name)
	if rawget(lookup, name) then
		return
	end

	local index = #lookup + 1
	lookup[index] = name
	lookup[name] = index
end

-- The hordes. The game sets up each horde's weights when it loads its own (conflict_settings.lua), so the mod does that
-- for the mod's hordes, the same way.
local horde_names = {}

for name in pairs(HordeCompositions) do
	horde_names[name] = true
end

mod:dofile("levels/mini_missions_v1_port/hordes")

for name, composition in pairs(HordeCompositions) do
	if not horde_names[name] then
		for _, variants in ipairs(composition) do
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

-- The missions
local missions = mod:dofile("levels/mini_missions_v1_port/missions")

for name in pairs(missions) do
	add_to_lookup(NetworkLookup.mission_names, name)
end

-- The terror events, by the key the level was declared with. The game sets up the random chunks' weights when it loads
-- its own (terror_event_blueprints.lua).
local level_terror_events = {}

for key, folder in pairs(LEVELS) do
	local terror_events, weighted_random_terror_events = unpack(mod:dofile(folder .. "/terror_events"))

	level_terror_events[key] = { terror_events, weighted_random_terror_events }

	for _, chunk in pairs(weighted_random_terror_events) do
		chunk.loaded_probability_table = LoadedDice.create_from_mixed(chunk)
	end

	-- The flow events the terror events send to the level, which the host also sends to the clients
	for _, event in pairs(terror_events) do
		for _, element in ipairs(event) do
			if element.flow_event_name and not element.disable_network_send then
				add_to_lookup(NetworkLookup.terror_flow_events, element.flow_event_name)
			end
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

add_to_lookup(NetworkLookup.area_damage_templates, WELL_POISON_TEMPLATE)

-- The levels' locations, which the flow's location volumes send between players
for _, settings in pairs(mod.custom_levels) do
	for _, location in ipairs(settings.locations or {}) do
		add_to_lookup(NetworkLookup.locations, location)
	end
end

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

-- The game knows the levels by the keys the Custom Missions mod gives them, so the terror events and loading screens are
-- added by those keys once it has loaded.
mod.on_all_mods_loaded = function ()
	local custom_levels = get_mod("custom_levels")

	if not custom_levels then
		mod:error("Vermintide 1 Mini-Missions needs the Custom Missions mod.")
		return
	end

	for key in pairs(LEVELS) do
		local level_key = custom_levels.level_key(mod, key)

		TerrorEventBlueprints[level_key], WeightedRandomTerrorEvents[level_key] = unpack(level_terror_events[key])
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

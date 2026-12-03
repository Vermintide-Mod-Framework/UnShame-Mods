local mod = get_mod("mini_missions_v1_port")

-- This mod adds Vermintide 1's mini-missions to the game. Each level's missions, terror events and settings are Lua files
-- in the mod's levels folder, which editor test runs load too. Their hordes are Vermintide 2's own.

if not mod.levels then
	mod:error("Vermintide 1 Mini-Missions needs the Custom Missions mod, loaded before it.")
	return
end

mod:dofile("scripts/mods/mini_missions_v1_port/conflict_directors")

-- The levels' terror events, in the levels folder, which editor test runs load too.
local well_watch_terror_events, well_watch_random_terror_events =
	unpack(mod:dofile("levels/mini_missions_v1_port/well_watch/terror_events"))
local waterfront_terror_events, waterfront_random_terror_events =
	unpack(mod:dofile("levels/mini_missions_v1_port/waterfront/terror_events"))
local wheat_and_chaff_terror_events, wheat_and_chaff_random_terror_events =
	unpack(mod:dofile("levels/mini_missions_v1_port/wheat_and_chaff/terror_events"))
local black_powder_terror_events, black_powder_random_terror_events =
	unpack(mod:dofile("levels/mini_missions_v1_port/black_powder/terror_events"))

-- The levels, through the Custom Missions mod. group_order is Vermintide 1's map order; Man the Ramparts (7) is in its
-- own mod for now.
local well_watch = mod.levels:add("well_watch", {
	display_name = "level_vt1_well_watch",
	description_text = "level_vt1_well_watch_description",
	level_name = "levels/mini_missions_v1_port/well_watch/world",
	level_image = "level_image_well_watch",
	level_image_material = "materials/ui/level_images/well_watch",
	small_level_image = "level_image_well_watch_small",
	small_level_image_material = "materials/ui/level_images/well_watch_small",
	loading_screen = "loading_screen_well_watch",
	group_order = 11,
	conflict_settings = "vt1_well_watch",
	terror_events = well_watch_terror_events,
	weighted_random_terror_events = well_watch_random_terror_events,
	missions = mod:dofile("levels/mini_missions_v1_port/well_watch/missions"),
	level_settings = mod:dofile("levels/mini_missions_v1_port/well_watch/level_settings"),
	network_names = {
		-- The destroyed wells' poison cloud, added below
		area_damage_templates = {
			"area_dot_damage_courtyard_well_hack",
		},
	},
	-- Counted below
	achievements = {
		{
			id = "not_on_your_watch_champion",
			name = "achievement_vt1_not_on_your_watch_champion",
			description = "achievement_vt1_not_on_your_watch_description",
		},
		{
			id = "not_on_your_watch_legend",
			name = "achievement_vt1_not_on_your_watch_legend",
			description = "achievement_vt1_not_on_your_watch_description",
		},
	},
})

mod.levels:add("waterfront", {
	display_name = "level_vt1_waterfront",
	description_text = "level_vt1_waterfront_description",
	level_name = "levels/mini_missions_v1_port/waterfront/world",
	level_image = "level_image_waterfront",
	level_image_material = "materials/ui/level_images/waterfront",
	small_level_image = "level_image_waterfront_small",
	small_level_image_material = "materials/ui/level_images/waterfront_small",
	loading_screen = "loading_screen_waterfront",
	group_order = 12,
	conflict_settings = "vt1_event_level_with_roaming",
	terror_events = waterfront_terror_events,
	weighted_random_terror_events = waterfront_random_terror_events,
	missions = mod:dofile("levels/mini_missions_v1_port/waterfront/missions"),
	level_settings = mod:dofile("levels/mini_missions_v1_port/waterfront/level_settings"),
})

mod.levels:add("wheat_and_chaff", {
	display_name = "level_vt1_wheat_and_chaff",
	description_text = "level_vt1_wheat_and_chaff_description",
	level_name = "levels/mini_missions_v1_port/wheat_and_chaff/world",
	level_image = "level_image_wheat_and_chaff",
	level_image_material = "materials/ui/level_images/wheat_and_chaff",
	small_level_image = "level_image_wheat_and_chaff_small",
	small_level_image_material = "materials/ui/level_images/wheat_and_chaff_small",
	loading_screen = "loading_screen_wheat_and_chaff",
	group_order = 9,
	conflict_settings = "vt1_event_level_with_roaming",
	terror_events = wheat_and_chaff_terror_events,
	weighted_random_terror_events = wheat_and_chaff_random_terror_events,
	missions = mod:dofile("levels/mini_missions_v1_port/wheat_and_chaff/missions"),
	level_settings = mod:dofile("levels/mini_missions_v1_port/wheat_and_chaff/level_settings"),
})

mod.levels:add("black_powder", {
	display_name = "level_vt1_black_powder",
	description_text = "level_vt1_black_powder_description",
	level_name = "levels/mini_missions_v1_port/black_powder/world",
	level_image = "level_image_black_powder",
	level_image_material = "materials/ui/level_images/black_powder",
	small_level_image = "level_image_black_powder_small",
	small_level_image_material = "materials/ui/level_images/black_powder_small",
	loading_screen = "loading_screen_black_powder",
	group_order = 5,
	conflict_settings = "vt1_event_level_with_roaming",
	terror_events = black_powder_terror_events,
	weighted_random_terror_events = black_powder_random_terror_events,
	missions = mod:dofile("levels/mini_missions_v1_port/black_powder/missions"),
	level_settings = mod:dofile("levels/mini_missions_v1_port/black_powder/level_settings"),
})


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

-- Well Watch's achievements are Vermintide 1's: winning on a difficulty or higher without a well being poisoned. They
-- were for Nightmare and Cataclysm, Vermintide 1's harder and hardest difficulties, which are Champion and Legend here.
local WELL_WATCH_ACHIEVEMENT_DIFFICULTIES = {
	not_on_your_watch_champion = "harder",
	not_on_your_watch_legend = "hardest",
}

-- Whether a well was destroyed, which poisons it. A destroyed well stays in the level with its health dead: its death is
-- what makes the level's flow poison it. Its poison cloud is no record, since the flow turns it off after 60 seconds.
local function a_well_was_destroyed()
	local level = LevelHelper:current_level(Managers.world:world("level_world"))

	for _, unit in ipairs(Level.units(level)) do
		if Unit.get_data(unit, "target_type") == "poison_well" and
			not ScriptUnit.extension(unit, "health_system"):is_alive() then
			return true
		end
	end

	return false
end

-- The host counts the achievements when the players win.
mod:hook_safe("GameModeManager", "complete_level", function (self)
	if self:level_key() ~= well_watch.key or a_well_was_destroyed() then
		return
	end

	local difficulty_rank = Managers.state.difficulty:get_difficulty_rank()

	for id, difficulty in pairs(WELL_WATCH_ACHIEVEMENT_DIFFICULTIES) do
		if difficulty_rank >= DifficultySettings[difficulty].rank then
			well_watch:increment_achievement(id)
		end
	end
end)

mod.on_all_mods_loaded = function ()
	-- Well Watch's in-game test, for the Developer Tools mod's test runner when that mod is loaded
	local dev_tools = get_mod("dev_tools")

	if dev_tools then
		mod:dofile("scripts/mods/mini_missions_v1_port/tests/well_watch")(dev_tools.test_runner, well_watch.key)
	end
end

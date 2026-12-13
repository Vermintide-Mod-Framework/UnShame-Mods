local mod = get_mod("mini_missions_v1_port")

-- This mod adds Vermintide 1's mini-missions to the game. Each level's definition, missions, terror events and settings
-- are Lua files in the mod's levels folder, which editor test runs load too. Their hordes are Vermintide 2's own.

-- Adds the mod's levels
local levels = mod:dofile("scripts/mods/mini_missions_v1_port/levels")

if not levels then
	return
end

local well_watch = levels.well_watch

-- The area damage template of Well Watch's poisoned wells, added below. Well Watch's level.lua lists it.
local WELL_POISON_TEMPLATE = "area_dot_damage_courtyard_well_hack"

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

-- Waterfront's achievements are Vermintide 1's "Coordinated Assault": escaping the second warehouse within 45 seconds
-- of escaping the first, and then winning, on a difficulty or higher. Nightmare and Cataclysm are Champion and Legend
-- here, as for Well Watch.
local WATERFRONT_ACHIEVEMENT_DIFFICULTIES = {
	coordinated_assault_champion = "harder",
	coordinated_assault_legend = "hardest",
}
local WATERFRONT_ESCAPE_SECONDS = 45

-- The text ids of Waterfront's achievements' names, for the chat message when the warehouses are escaped in time
local WATERFRONT_ACHIEVEMENT_NAMES = {
	coordinated_assault_champion = "achievement_vt1_coordinated_assault_champion",
	coordinated_assault_legend = "achievement_vt1_coordinated_assault_legend",
}

-- The ids of a level's achievements whose difficulty the game is on or above, easiest first
local function achievements_for_difficulty(achievement_difficulties)
	local difficulty_rank = Managers.state.difficulty:get_difficulty_rank()
	local ids = {}

	for id, difficulty in pairs(achievement_difficulties) do
		if difficulty_rank >= DifficultySettings[difficulty].rank then
			ids[#ids + 1] = id
		end
	end

	table.sort(ids, function (a, b)
		return DifficultySettings[achievement_difficulties[a]].rank < DifficultySettings[achievement_difficulties[b]].rank
	end)

	return ids
end

-- The level's flow starts the hidden mission waterfront_speed_run when the first warehouse collapses, and ends it when
-- the second does. Vermintide 1's goal missions kept how long they ran, and its achievements read that. Vermintide 2's
-- don't, so each machine notes the game time when it starts and ends, with the mission system of that game. The host
-- sends both to the clients.
local waterfront_speed_run = {}

local function warehouses_escaped_in_time()
	return waterfront_speed_run.ended ~= nil and
		waterfront_speed_run.ended - waterfront_speed_run.started <= WATERFRONT_ESCAPE_SECONDS
end

mod:hook_safe("MissionSystem", "start_mission", function (self, mission_name)
	if mission_name == "waterfront_speed_run" then
		waterfront_speed_run.mission_system = self
		waterfront_speed_run.started = Managers.time:time("game")
		waterfront_speed_run.ended = nil
	end
end)

-- When the second warehouse is escaped in time, the chat says so on each player's own screen, as the game's own timed
-- challenges do ("finish_level_to_complete_challenge"): once for each achievement the difficulty counts that the
-- player hasn't completed. The achievements are counted when the level is won.
mod:hook_safe("MissionSystem", "end_mission", function (self, mission_name)
	if mission_name ~= "waterfront_speed_run" or waterfront_speed_run.mission_system ~= self then
		return
	end

	waterfront_speed_run.ended = Managers.time:time("game")

	if warehouses_escaped_in_time() then
		for _, id in ipairs(achievements_for_difficulty(WATERFRONT_ACHIEVEMENT_DIFFICULTIES)) do
			if not levels.waterfront:achievement_completed(id) then
				Managers.chat:add_local_system_message(1, string.format(Localize("finish_level_to_complete_challenge"),
					Localize(WATERFRONT_ACHIEVEMENT_NAMES[id])), true)
			end
		end
	end
end)

-- Whether the second warehouse was escaped soon enough after the first, in the game being won
local function warehouses_escaped_together()
	local mission_system = Managers.state.entity:system("mission_system")

	return waterfront_speed_run.mission_system == mission_system and warehouses_escaped_in_time()
end

-- Counts a level's achievements whose difficulty the game is on or above
local function increment_difficulty_achievements(level, achievement_difficulties)
	for _, id in ipairs(achievements_for_difficulty(achievement_difficulties)) do
		level:increment_achievement(id)
	end
end

-- The host counts the achievements when the players win.
mod:hook_safe("GameModeManager", "complete_level", function (self)
	local level_key = self:level_key()

	if level_key == well_watch.key and not a_well_was_destroyed() then
		increment_difficulty_achievements(well_watch, WELL_WATCH_ACHIEVEMENT_DIFFICULTIES)
	elseif level_key == levels.waterfront.key and warehouses_escaped_together() then
		increment_difficulty_achievements(levels.waterfront, WATERFRONT_ACHIEVEMENT_DIFFICULTIES)
	end
end)

-- When Waterfront's shipyard or warehouse caves in, the level's flow registers kill volumes over it. The game's kill
-- volumes kill a player who walks in, but not a bot, and a downed player already lying inside isn't seen walking in.
-- So when one of these volumes is registered, the host kills every hero inside it, bots and downed players too.
local WATERFRONT_COLLAPSE_KILL_VOLUMES = {
	docks_shipyard_insta_kill = true,
	docks_warehouse_insta_kill = true,
	docks_warehouse_insta_kill_2 = true,
	docks_warehouse_insta_kill_3 = true,
}

mod:hook_safe("VolumeSystem", "register_volume", function (self, volume_name, volume_type)
	if volume_type ~= "damage_volume" or not WATERFRONT_COLLAPSE_KILL_VOLUMES[volume_name] then
		return
	end

	if not Managers.player.is_server or Managers.state.game_mode:level_key() ~= levels.waterfront.key then
		return
	end

	local level = LevelHelper:current_level(self.world)
	local heroes = Managers.state.side:get_side_from_name("heroes")

	for _, unit in ipairs(table.clone(heroes.PLAYER_AND_BOT_UNITS)) do
		local health_extension = ScriptUnit.has_extension(unit, "health_system")

		if health_extension and health_extension:is_alive() and Level.is_point_inside_volume(level, volume_name, POSITION_LOOKUP[unit]) then
			-- "forced", as the game's kill volume damage type moves a bot to the other players instead of killing it
			health_extension:die("forced")
		end
	end
end)

mod.on_all_mods_loaded = function ()
	-- Well Watch's in-game test, for the Developer Tools mod's test runner when that mod is loaded
	local dev_tools = get_mod("dev_tools")

	if dev_tools then
		mod:dofile("scripts/mods/mini_missions_v1_port/tests/well_watch")(dev_tools.test_runner, well_watch.key)
		-- Commands for testing the levels alone
		mod:dofile("scripts/mods/mini_missions_v1_port/dev_commands")(levels.waterfront.key)
	end
end

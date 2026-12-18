local mod = get_mod("mini_missions_v1_port")

-- This mod adds Vermintide 1's mini-missions to the game. Each level's definition, missions, terror events and settings
-- are Lua files in the mod's levels folder, which editor test runs load too. Their hordes are Vermintide 2's own.

-- Adds the mod's levels
local levels = mod:dofile("scripts/mods/mini_missions_v1_port/levels")

if not levels then
	return
end

local well_watch = levels.well_watch

-- The area damage template of Well Watch's poisoned wells, in its game_tables.lua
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

-- The achievements come in one for each difficulty (difficulty_achievements.lua)
local DIFFICULTIES = mod:dofile("scripts/mods/mini_missions_v1_port/difficulty_achievements").difficulties

-- Counts a level's achievement for the difficulty the game is on and the ones below it
local function increment_difficulty_achievements(level, id)
	local difficulty_rank = Managers.state.difficulty:get_difficulty_rank()

	for _, entry in ipairs(DIFFICULTIES) do
		if difficulty_rank >= DifficultySettings[entry.difficulty].rank then
			level:increment_achievement(id .. "_" .. entry.suffix)
		end
	end
end

-- Well Watch's achievement is Vermintide 1's "Not On Your Watch": winning without a well being poisoned. Vermintide 1
-- had it for Nightmare and Cataclysm, its harder and hardest difficulties, which are Champion and Legend here.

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

-- Waterfront's achievements: Vermintide 1's "Coordinated Assault", escaping the second warehouse within 45 seconds of
-- escaping the first, and then winning, and "None the Wiser", winning without a patrol going for a player.
local WATERFRONT_ESCAPE_SECONDS = 45

-- The level's flow starts the hidden mission waterfront_speed_run when the first warehouse collapses, and ends it when
-- the second does. Vermintide 1's goal missions kept how long they ran, and its achievements read that. Vermintide 2's
-- don't, so the game time when it starts and ends is noted, with the mission system of that game.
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

-- When the second warehouse is escaped in time, the host counts Coordinated Assault for the difficulty. As with the
-- game's own timed challenges, the game then tells each player to finish the level (display_completion_ui), and keeps
-- the counts only if the level is won.
mod:hook_safe("MissionSystem", "end_mission", function (self, mission_name)
	if mission_name ~= "waterfront_speed_run" or waterfront_speed_run.mission_system ~= self then
		return
	end

	waterfront_speed_run.ended = Managers.time:time("game")

	if warehouses_escaped_in_time() then
		increment_difficulty_achievements(levels.waterfront, "coordinated_assault")
	end
end)

-- Whether a patrol has gone for a player in this level. Only the host runs the enemies. A patrol has targets once one
-- of its members sees a player or is hit by one, and then it goes into combat. Roaming packs that walk a route are
-- patrols to the game too, but not the patrols the achievement means.
local a_patrol_went_for_a_player = false

-- A patrol's target for the log: the player's name, with "bot" for a bot, and whether it hit one of the patrol
local function describe_patrol_target(group, target)
	local owner = Managers.player:owner(target)
	local name = owner and (owner:name() .. (owner.bot_player and " (bot)" or "")) or tostring(target)

	for i = 1, group.num_indexed_members do
		local blackboard = BLACKBOARDS[group.indexed_members[i]]

		if blackboard and blackboard.previous_attacker == target then
			return name .. ", who hit it"
		end
	end

	return name .. ", seen"
end

mod:hook_safe(AIGroupTemplates.spline_patrol, "update", function (world, nav_world, group)
	if group.has_targets and group.group_type ~= "roaming_patrol" then
		-- The log says which patrol went for whom first, to tell why None the Wiser didn't count
		if not a_patrol_went_for_a_player then
			local targets = {}

			for target in pairs(group.target_units) do
				targets[#targets + 1] = describe_patrol_target(group, target)
			end

			local first_member = group.indexed_members[1]
			local position = first_member and POSITION_LOOKUP[first_member]

			mod:info("A patrol (%s, %d members, at %s) went for: %s", group.group_type, group.num_indexed_members,
				position and string.format("%.1f %.1f %.1f", position.x, position.y, position.z) or "no position",
				table.concat(targets, "; "))
		end

		a_patrol_went_for_a_player = true
	end
end)

-- Temporary, to find out why the game posts no "objectives achieved" message for an achievement counted at the win
-- (2026-12-18). The log tells, for each achievement the win counts, whether it is complete right after, whether it is
-- on the achievement manager's list of incomplete ones it checks, one each frame, and whether the manager got to it
-- before the level was left. The templates' ids are the achievements' statistics, "<level key>_<id>".
local watched_templates = {}

local function log_win_count(level, id)
	local manager = Managers.state.achievement

	for _, entry in ipairs(DIFFICULTIES) do
		local template_id = level.key .. "_" .. id .. "_" .. entry.suffix
		local place

		for i = 1, manager._incompleted_template_count do
			if manager._incompleted_achievements[i].id == template_id then
				place = i
			end
		end

		watched_templates[template_id] = place ~= nil

		mod:info("Win count: %s, complete now: %s, on the list: %s of %d, the manager is at %d", template_id,
			tostring(manager:_achievement_completed(template_id)), place and tostring(place) or "no",
			manager._incompleted_template_count, manager._incompleted_template_curr_idx)
	end
end

mod:hook("AchievementManager", "_check_for_completed_achievements", function (func, self, ...)
	local template = self._incompleted_template_count > 0 and self._incompleted_achievements[self._incompleted_template_curr_idx]

	if template and watched_templates[template.id] then
		watched_templates[template.id] = false

		mod:info("Win count: the manager checks %s, complete: %s", template.id,
			tostring(self:_achievement_completed(template.id)))
	end

	return func(self, ...)
end)

mod.on_game_state_changed = function (status, state_name)
	if state_name == "StateIngame" and status == "enter" then
		a_patrol_went_for_a_player = false
	end

	if state_name == "StateIngame" and status == "exit" then
		for template_id, waiting in pairs(watched_templates) do
			if waiting then
				mod:info("Win count: the level was left before the manager checked %s", template_id)
			end
		end

		table.clear(watched_templates)
	end
end

-- When the players win, the host counts Not On Your Watch if no well was poisoned, and None the Wiser if no patrol went
-- for a player.
mod:hook_safe("GameModeManager", "complete_level", function (self)
	local level_key = self:level_key()

	if level_key == well_watch.key and not a_well_was_destroyed() then
		increment_difficulty_achievements(well_watch, "not_on_your_watch")
		log_win_count(well_watch, "not_on_your_watch")
	elseif level_key == levels.waterfront.key and not a_patrol_went_for_a_player then
		increment_difficulty_achievements(levels.waterfront, "none_the_wiser")
		log_win_count(levels.waterfront, "none_the_wiser")
	elseif level_key == levels.waterfront.key then
		mod:info("Win count: None the Wiser isn't counted, a patrol went for someone")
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
	-- Well Watch's and Waterfront's in-game tests, for the Developer Tools mod's test runner when that mod is loaded
	local dev_tools = get_mod("dev_tools")

	if dev_tools then
		mod:dofile("scripts/mods/mini_missions_v1_port/tests/well_watch")(dev_tools.test_runner, well_watch.key)
		mod:dofile("scripts/mods/mini_missions_v1_port/tests/waterfront")(dev_tools.test_runner, levels.waterfront.key)
		-- Commands for testing the levels alone
		mod:dofile("scripts/mods/mini_missions_v1_port/dev_commands")(levels.waterfront.key)
	end
end

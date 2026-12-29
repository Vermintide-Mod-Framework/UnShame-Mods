local mod = get_mod("mini_missions_v1_port")

-- This mod adds Vermintide 1's mini-missions to the game. Each level's definition, missions, terror events and settings
-- are Lua files in the mod's levels folder, which editor test runs load too.

-- Adds the mod's levels
local levels = mod:dofile("scripts/mods/mini_missions_v1_port/levels")

if not levels then
	return
end

local well_watch = levels.well_watch

-- Well Watch's game_tables.lua adds this poison cloud template for the wells.
local WELL_POISON_TEMPLATE = "area_dot_damage_courtyard_well_hack"

-- Rats only attack a well they can see. The game's line of sight check only works on units with a breed, so for a well
-- this casts one ray from the rat and checks that it hits nothing but the well.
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

-- difficulty_achievements.lua lists the difficulties that each achievement has a version for.
local DIFFICULTIES = mod:dofile("scripts/mods/mini_missions_v1_port/difficulty_achievements").difficulties

-- Counts a level's achievement for the difficulty the game is on and the ones below it. highest_difficulty is the
-- hardest one the achievement has a version for. Without it, the achievement has one for every difficulty in the list.
local function increment_difficulty_achievements(level, id, highest_difficulty)
	local difficulty_rank = Managers.state.difficulty:get_difficulty_rank()

	if highest_difficulty then
		difficulty_rank = math.min(difficulty_rank, DifficultySettings[highest_difficulty].rank)
	end

	for _, entry in ipairs(DIFFICULTIES) do
		if difficulty_rank >= DifficultySettings[entry.difficulty].rank then
			level:increment_achievement(id .. "_" .. entry.suffix)
		end
	end
end

-- Well Watch's achievement is Vermintide 1's "Not On Your Watch": winning without a well being poisoned. Vermintide 1
-- had it for Nightmare and Cataclysm, its harder and hardest difficulties, which are Champion and Legend here.

-- Checks whether a well was destroyed. A destroyed well stays in the level with no health, so the check still works
-- after the flow turns its cloud off.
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

-- When the last defense ends, the host counts Not On Your Watch if no well was poisoned. The game tells each player to
-- finish the level and keeps the count only on a win.
mod:hook_safe("MissionSystem", "end_mission", function (self, mission_name)
	if mission_name == "courtyard_defend" and self.is_server and not a_well_was_destroyed() then
		increment_difficulty_achievements(well_watch, "not_on_your_watch")
	end
end)

-- Waterfront's None the Wiser is for winning without a patrol going for a player. The level's terror events time its
-- other achievement, Coordinated Assault.

-- Whether a patrol has gone for a player in this level. Only the host runs the enemies. A patrol has targets once one
-- of its members sees a player or is hit by one, and then it goes into combat. Roaming packs that walk a route are
-- patrols to the game too, but not the patrols the achievement means.
local a_patrol_went_for_a_player = false

-- Describes a patrol's target for the log. It gives the player's name, marks bots, and says whether the player hit the
-- patrol.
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

-- Wheat and Chaff's Special Delivery is Vermintide 1's, for winning without dropping a sack.

-- How many times a sack has left a player's hands in this level. Throwing a sack into the coach counts too, so without a
-- drop it's one for each of the six sacks.
local sacks_let_go = 0
local SACKS_TO_DELIVER = 6

-- A player who throws or drops a sack asks the host to spawn it, so only the host counts
mod:hook_safe("ProjectileSystem", "rpc_spawn_pickup_projectile_limited", function (self, channel_id, unit_name_id,
		unit_template_name_id, position, rotation, velocity, angular_velocity, pickup_name_id)
	if NetworkLookup.pickup_names[pickup_name_id] == "grain_sack" then
		sacks_let_go = sacks_let_go + 1
	end
end)

mod.on_game_state_changed = function (status, state_name)
	if state_name == "StateIngame" and status == "enter" then
		a_patrol_went_for_a_player = false
		sacks_let_go = 0
	end
end

-- When the players win, the host counts None the Wiser if no patrol went for a player, and Special Delivery if no sack
-- was dropped
mod:hook_safe("GameModeManager", "complete_level", function (self)
	local level_key = self:level_key()

	if level_key == levels.waterfront.key and not a_patrol_went_for_a_player then
		increment_difficulty_achievements(levels.waterfront, "none_the_wiser")
	elseif level_key == levels.wheat_and_chaff.key and sacks_let_go <= SACKS_TO_DELIVER then
		increment_difficulty_achievements(levels.wheat_and_chaff, "special_delivery", "hardest")
	end
end)

-- In Wheat and Chaff, a player who uses their career skill drops the sack they carry. The game already does this for the
-- skills that bring out a weapon of their own.

local function carries_a_sack(inventory_extension)
	return Managers.state.game_mode:level_key() == levels.wheat_and_chaff.key and
		inventory_extension:has_inventory_item("slot_level_event", "grain_sack")
end

-- The skills without a weapon. Each plays its voice line once it's really used, not when it's aimed or cancelled.
local SKILLS_WITHOUT_A_WEAPON = {
	"CareerAbilityBWAdept",
	"CareerAbilityBWUnchained",
	"CareerAbilityDRIronbreaker",
	"CareerAbilityDRSlayer",
	"CareerAbilityESHuntsman",
	"CareerAbilityESKnight",
	"CareerAbilityESMercenary",
	"CareerAbilityWEMaidenGuard",
	"CareerAbilityWEShade",
	"CareerAbilityWEShadeDash",
	"CareerAbilityWHCaptain",
	"CareerAbilityWHZealot",
}

for _, class_name in ipairs(SKILLS_WITHOUT_A_WEAPON) do
	mod:hook_safe(class_name, "_play_vo", function (self)
		-- The Huntsman's skill names the field without the underscore
		local inventory_extension = ScriptUnit.extension(self._owner_unit or self.owner_unit, "inventory_system")

		if carries_a_sack(inventory_extension) then
			inventory_extension:check_and_drop_pickups("career_ability")
		end
	end)
end

-- The Outcast Engineer, the Necromancer and the Sister of the Thorn can't use their skill while the item they hold keeps
-- them from switching weapons, as a sack does. Their skills drop the sack when they start, so here a sack doesn't stop
-- them.
local SKILLS_BLOCKED_BY_A_SACK = {
	"action_career_dr_4",
	"action_career_bw_necromancer",
	"action_career_we_thornsister",
}

local checking_a_blocked_skill = false

local function check_blocked_skill(condition_func, ...)
	checking_a_blocked_skill = true

	local can_use = condition_func(...)

	checking_a_blocked_skill = false

	return can_use
end

for _, action_name in ipairs(SKILLS_BLOCKED_BY_A_SACK) do
	mod:hook(ActionTemplates[action_name].default, "condition_func", check_blocked_skill)
	mod:hook(ActionTemplates[action_name].default, "chain_condition_func", check_blocked_skill)
end

mod:hook("SimpleInventoryExtension", "can_wield", function (func, self)
	return checking_a_blocked_skill and carries_a_sack(self) or func(self)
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
	-- The levels' in-game tests, for the Developer Tools mod's test runner when that mod is loaded
	local dev_tools = get_mod("dev_tools")

	if dev_tools then
		mod:dofile("scripts/mods/mini_missions_v1_port/tests/well_watch")(dev_tools.test_runner, well_watch.key)
		mod:dofile("scripts/mods/mini_missions_v1_port/tests/waterfront")(dev_tools.test_runner, levels.waterfront.key)
		mod:dofile("scripts/mods/mini_missions_v1_port/tests/wheat_and_chaff")(dev_tools.test_runner, levels.wheat_and_chaff.key)
		-- Commands for testing the levels alone
		mod:dofile("scripts/mods/mini_missions_v1_port/dev_commands")(levels.waterfront.key)
	end
end

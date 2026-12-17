-- Well Watch's conflict director and the poisoned wells' cloud
return {
	-- The game's default director without pacing, bosses or hordes, as Vermintide 1's. The hordes come from the level's
	-- terror events.
	conflict_directors = {
		vt1_event_level_with_roaming = table.merge(table.shallow_copy(ConflictDirectors.default), {
			pacing = PacingSettings.disabled,
			boss = BossSettings.disabled,
			horde = HordeSettings.disabled,
		}),
	},
	-- When a well is destroyed, the level's flow starts the poison cloud of a poison_wind unit. Vermintide 2 still has
	-- that unit, but not the area damage template its data names, so the template is Vermintide 1's. It is Vermintide 1's
	-- poison cloud, which damages players inside it every interval, except that it never ends. Its effects use the client
	-- code of Vermintide 2's globadier cloud, which is Vermintide 1's poison cloud's.
	area_damage_templates = {
		area_dot_damage_courtyard_well_hack = {
			server = {
				update = function (damage_source, unit, radius, damage, life_time, life_timer, damage_interval,
						damage_timer, aoe_dot_player_take_damage)
					local area_damage_position = Unit.local_position(unit, 0)

					if damage_timer > 0 and damage_timer < damage_interval then
						return false
					end

					local damage_buffer = {}

					if aoe_dot_player_take_damage then
						for _, player in pairs(Managers.player:players()) do
							local player_unit = player.player_unit

							if player_unit ~= nil and
								Vector3.distance(POSITION_LOOKUP[player_unit], area_damage_position) < radius then
								damage_buffer[#damage_buffer + 1] = {
									area_damage_template = "area_dot_damage_courtyard_well_hack",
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

					DamageUtils.add_damage_network(unit, unit, data.damage, "torso", "damage_over_time", nil,
						Vector3(1, 0, 0), data.damage_source)
				end,
			},
			client = AreaDamageTemplates.templates.globadier_area_dot_damage.client,
		},
	},
}

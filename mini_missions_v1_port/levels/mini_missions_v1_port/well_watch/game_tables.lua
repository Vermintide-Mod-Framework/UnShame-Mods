-- Adds the poisoned wells' cloud to the game's tables.
return {
	-- When a well is destroyed, the level's flow turns on the cloud of a poison_wind unit. Vermintide 2 doesn't have the
	-- area damage template that the unit names, so this is Vermintide 1's template. It is a poison cloud that damages
	-- players inside it every interval and never ends. Its effects use the client code of the globadier cloud.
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

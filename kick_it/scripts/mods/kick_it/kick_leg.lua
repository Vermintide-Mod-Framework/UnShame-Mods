local mod = get_mod("kick_it")

local KickMotion = mod:dofile("scripts/mods/kick_it/kick_motion")

-- Everything but the leg is shrunk to this scale
local HIDDEN_SCALE = 0.0001

-- The right leg of the player's career. It's a copy of the career's third person body with the rest of it hidden.
local KickLeg = class()

-- Gives the leg the materials of the player's skin, as PlayerUnitCosmeticExtension does for the body
local function apply_skin(unit, skin)
	if skin.material_changes then
		for slot_name, material_name in pairs(skin.material_changes.third_person) do
			Unit.set_material(unit, slot_name, material_name)
		end
	end

	if skin.material_settings_name then
		CosmeticUtils.apply_material_settings(unit, skin.material_settings_name)
	end
end

-- Stops the body's own animations, which move its cloth
local function stop_animations(unit)
	if Unit.has_animation_state_machine(unit) then
		Unit.disable_animation_state_machine(unit)
		Unit.set_animation_root_mode(unit, "ignore")
		Unit.set_animation_bone_mode(unit, "ignore")
	end
end

KickLeg.init = function(self, first_person_extension)
	local skin = first_person_extension.cosmetic_extension:get_equipped_skin()
	local body = skin.third_person_attachment or first_person_extension.profile.third_person_attachment
	local unit = Managers.state.unit_spawner:spawn_local_unit(body.unit)

	self.first_person_extension = first_person_extension
	self._world = first_person_extension.world
	self._unit = unit

	Unit.set_unit_visibility(unit, false)
	stop_animations(unit)
	apply_skin(unit, skin)

	self:_read_rest_pose()
	self:_hide_rest_of_body()

	World.link_unit(self._world, unit, 0, first_person_extension.first_person_unit, 0)
	Unit.set_local_position(unit, 0, Vector3.zero())
end

-- Remembers the rotations of the leg's bones while the body stands straight, and how long they are once enlarged
KickLeg._read_rest_pose = function(self)
	local unit = self._unit

	World.update_unit(self._world, unit)

	self._hips = Unit.node(unit, "j_hips")
	self._thigh = Unit.node(unit, "j_rightupleg")
	self._shin = Unit.node(unit, "j_rightleg")
	self._foot = Unit.node(unit, "j_rightfoot")

	local knee_position = Unit.world_position(unit, self._shin)

	local thigh_length = Vector3.distance(Unit.world_position(unit, self._thigh), knee_position)
	local shin_length = Vector3.distance(knee_position, Unit.world_position(unit, self._foot))

	self._scale = KickMotion.scale(thigh_length + shin_length)
	self._thigh_length = thigh_length * self._scale
	self._shin_length = shin_length * self._scale

	self._thigh_rest_rotation = QuaternionBox(Unit.world_rotation(unit, self._thigh))
	self._shin_rest_rotation = QuaternionBox(Unit.world_rotation(unit, self._shin))
	self._foot_rest_rotation = QuaternionBox(Unit.world_rotation(unit, self._foot))
end

-- Shrinks the body to a point at the hips, with the leg taken out of it
KickLeg._hide_rest_of_body = function(self)
	local unit = self._unit

	Unit.scene_graph_link(unit, self._thigh, 0)
	Unit.set_local_scale(unit, self._thigh, Vector3(self._scale, self._scale, self._scale))

	-- The body isn't drawn when its culling volume is out of view, so the volume stays around the camera
	if Unit.has_lod_object(unit, "lod") then
		local lod_object = Unit.lod_object(unit, "lod")
		local culling_volume = LODObject.node(lod_object)

		LODObject.set_static_height(lod_object, 1)
		Unit.scene_graph_link(unit, culling_volume, 0)
		Unit.set_local_position(unit, culling_volume, Vector3(0, 0.5, 0))
		Unit.set_local_scale(unit, culling_volume, Vector3(1, 1, 1))
	end

	Unit.scene_graph_link(unit, self._hips, 0)
	Unit.set_local_scale(unit, self._hips, Vector3(HIDDEN_SCALE, HIDDEN_SCALE, HIDDEN_SCALE))
end

KickLeg.set_visible = function(self, visible)
	local unit = self._unit

	Unit.set_unit_visibility(unit, visible)

	if visible then
		-- A leg at the height of the camera would cast a strange shadow
		for i = 0, Unit.num_meshes(unit) - 1 do
			Unit.set_mesh_visibility(unit, i, false, "shadow_caster")
		end
	end
end

-- Moves the leg to where the kick has it at the time. The leg turns left and right with the player, but stays under them
-- when they look up or down.
KickLeg.set_time = function(self, time)
	local unit = self._unit
	local look_rotation = self.first_person_extension:current_rotation()
	local look_pitch = math.radians_to_degrees(Quaternion.pitch(look_rotation))
	local body_rotation = Quaternion(Vector3.up(), Quaternion.yaw(look_rotation))

	-- The unit is linked to the first person unit, so its own rotation has to undo the pitch
	Unit.set_local_rotation(unit, 0, Quaternion.multiply(Quaternion.inverse(look_rotation), body_rotation))

	local hip_x, hip_y, hip_z, thigh_angle, shin_angle, foot_angle, turn_left =
		KickMotion.pose(time, self._thigh_length, self._shin_length, look_pitch)
	local hip_position = Vector3(hip_x, hip_y, hip_z)
	local turn = Quaternion.axis_angle(Vector3.up(), math.rad(turn_left))

	local function bone_rotation(angle, rest_rotation)
		local raise = Quaternion.axis_angle(Vector3.right(), math.rad(angle))

		return Quaternion.multiply(Quaternion.multiply(turn, raise), rest_rotation:unbox())
	end

	local thigh_rotation = bone_rotation(thigh_angle, self._thigh_rest_rotation)
	local shin_rotation = bone_rotation(shin_angle, self._shin_rest_rotation)
	local foot_rotation = bone_rotation(foot_angle, self._foot_rest_rotation)

	Unit.set_local_position(unit, self._hips, hip_position)
	Unit.set_local_position(unit, self._thigh, hip_position)
	Unit.set_local_rotation(unit, self._thigh, thigh_rotation)
	Unit.set_local_rotation(unit, self._shin, Quaternion.multiply(Quaternion.inverse(thigh_rotation), shin_rotation))
	Unit.set_local_rotation(unit, self._foot, Quaternion.multiply(Quaternion.inverse(shin_rotation), foot_rotation))
end

KickLeg.destroy = function(self)
	World.unlink_unit(self._world, self._unit)
	Managers.state.unit_spawner:mark_for_deletion(self._unit)
end

return KickLeg

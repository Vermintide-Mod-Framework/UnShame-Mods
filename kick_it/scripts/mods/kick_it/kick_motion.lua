-- The motion of the kick, as plain numbers. Positions are in meters from the player's eyes: y is forward, z is up. They
-- turn left and right with the player, but not up and down. Angles are in degrees.

-- Each keyframe is reached at its time, in seconds.
-- thigh: how far the thigh is raised. 0 points down, 90 points forward.
-- knee: how far the knee is bent. 0 is a straight leg.
-- foot: how far the toes are raised. 0 is a foot flat on the ground, 90 has the sole facing forward.
-- knee_at, ankle_at: where the knee or the ankle is. The hip goes where the leg needs it to be for that.
-- ease_in: the move to this keyframe speeds up until it ends, instead of slowing down.
local KEYFRAMES = {
	{ time = 0, thigh = 40, knee = 60, foot = 0, knee_at = { y = 0.3, z = -0.75 } },
	{ time = 0.15, thigh = 128, knee = 100, foot = 50, knee_at = { y = 0.42, z = -0.3 } },
	{ time = 0.21, thigh = 130, knee = 102, foot = 55, knee_at = { y = 0.41, z = -0.29 } },
	{ time = 0.31, thigh = 121, knee = 10, foot = 88, ankle_at = { y = 0.54, z = -0.24 }, ease_in = true },
	{ time = 0.43, thigh = 120, knee = 14, foot = 86, ankle_at = { y = 0.53, z = -0.25 } },
	{ time = 0.6, thigh = 120, knee = 100, foot = 45, knee_at = { y = 0.4, z = -0.4 } },
	{ time = 0.8, thigh = 40, knee = 60, foot = 0, knee_at = { y = 0.3, z = -0.75 } },
}

-- The leg is enlarged to this length, but at most by MAX_SCALE
local WANTED_LEG_LENGTH = 1.5
local MAX_SCALE = 1.6
-- A leg that is still shorter than that kicks closer to the eyes. Its knee is also closer and lower, to stay out of the way.
local SHORT_LEG_ANKLE_CLOSER = 0.25
local SHORT_LEG_KNEE_CLOSER = 0.6
local SHORT_LEG_KNEE_LOWER = 0.3

local HIP_RIGHT = 0.16
-- Turns the leg towards the middle of the screen
local TURN_LEFT = 6

-- The kick goes a little up or down with the view
local AIM_AMOUNT = 0.4
local MAX_AIM_DOWN = 20
local MAX_AIM_UP = 10

local KickMotion = {
	DURATION = KEYFRAMES[#KEYFRAMES].time,
}

-- Returns how much the leg is enlarged
KickMotion.scale = function(leg_length)
	return math.min(WANTED_LEG_LENGTH / leg_length, MAX_SCALE)
end

-- Returns where the hip is at the keyframe
local function hip_at(keyframe, thigh_length, shin_length)
	local thigh = math.rad(keyframe.thigh)
	local shin = math.rad(keyframe.thigh - keyframe.knee)
	-- 0 for a leg of the wanted length, close to 1 for a very short one
	local shortness = 1 - (thigh_length + shin_length) / WANTED_LEG_LENGTH

	local knee_y, knee_z

	if keyframe.ankle_at then
		knee_y = keyframe.ankle_at.y * (1 - SHORT_LEG_ANKLE_CLOSER * shortness) - shin_length * math.sin(shin)
		knee_z = keyframe.ankle_at.z + shin_length * math.cos(shin)
	else
		knee_y = keyframe.knee_at.y * (1 - SHORT_LEG_KNEE_CLOSER * shortness)
		knee_z = keyframe.knee_at.z - SHORT_LEG_KNEE_LOWER * shortness
	end

	return knee_y - thigh_length * math.sin(thigh), knee_z + thigh_length * math.cos(thigh)
end

-- Returns the keyframes before and after the time, and how far the motion is between them, from 0 to 1
local function keyframes_at(time)
	local last = #KEYFRAMES

	for i = 2, last do
		local previous, following = KEYFRAMES[i - 1], KEYFRAMES[i]

		if time < following.time then
			local t = math.max(0, (time - previous.time) / (following.time - previous.time))

			return previous, following, following.ease_in and t * t or t * t * (3 - 2 * t)
		end
	end

	return KEYFRAMES[last], KEYFRAMES[last], 1
end

-- Returns the hip's position, the angles of the thigh, shin and foot from their rest pose, and the turn to the left.
-- The lengths are of the enlarged leg. look_pitch is how far up the player looks.
KickMotion.pose = function(time, thigh_length, shin_length, look_pitch)
	local previous, following, t = keyframes_at(time)
	local previous_y, previous_z = hip_at(previous, thigh_length, shin_length)
	local following_y, following_z = hip_at(following, thigh_length, shin_length)

	local function between(a, b)
		return a + (b - a) * t
	end

	local aim = math.max(-MAX_AIM_DOWN, math.min(MAX_AIM_UP, look_pitch * AIM_AMOUNT))
	local thigh = between(previous.thigh, following.thigh) + aim
	local shin = thigh - between(previous.knee, following.knee)
	local foot = between(previous.foot, following.foot) + aim

	return HIP_RIGHT,
		between(previous_y, following_y),
		between(previous_z, following_z),
		thigh,
		shin,
		foot,
		TURN_LEFT
end

return KickMotion

-- The motion of the kick, as plain numbers. Positions are in meters from the camera: x is right, y is forward, z is up.
-- Angles are in degrees.

-- Each keyframe is reached at its time, in seconds.
-- thigh: how far the thigh is raised. 0 points down, 90 points forward.
-- knee: how far the knee is bent. 0 is a straight leg.
-- ankle: how far the toes are pulled up towards the shin.
-- ease_in: the move to this keyframe speeds up until it ends, instead of slowing down.
local KEYFRAMES = {
	{ time = 0, thigh = 10, knee = 30, ankle = 0 },
	{ time = 0.16, thigh = 112, knee = 105, ankle = 5 },
	{ time = 0.25, thigh = 118, knee = 10, ankle = -8, ease_in = true },
	{ time = 0.38, thigh = 116, knee = 15, ankle = -5 },
	{ time = 0.54, thigh = 100, knee = 100, ankle = 0 },
	{ time = 0.72, thigh = 10, knee = 30, ankle = 0 },
}
local STRIKE = KEYFRAMES[3]

-- Where the ankle is at the strike. Shorter legs strike closer to the camera, so that the hip stays out of view.
local STRIKE_DISTANCE = 0.2
local STRIKE_DISTANCE_PER_LEG_LENGTH = 0.6
local STRIKE_HEIGHT = -0.17
local STRIKE_HEIGHT_PER_LEG_LENGTH = -0.07

local HIP_RIGHT = 0.16
-- Turns the leg towards the middle of the screen
local TURN_LEFT = 6

local KickMotion = {
	DURATION = KEYFRAMES[#KEYFRAMES].time,
}

-- Returns the angles of the leg at the time
local function angles_at(time)
	local previous = KEYFRAMES[1]

	for i = 2, #KEYFRAMES do
		local next_keyframe = KEYFRAMES[i]

		if time < next_keyframe.time then
			local t = math.max(0, (time - previous.time) / (next_keyframe.time - previous.time))

			t = next_keyframe.ease_in and t * t or t * t * (3 - 2 * t)

			return previous.thigh + (next_keyframe.thigh - previous.thigh) * t,
				previous.knee + (next_keyframe.knee - previous.knee) * t,
				previous.ankle + (next_keyframe.ankle - previous.ankle) * t
		end

		previous = next_keyframe
	end

	return previous.thigh, previous.knee, previous.ankle
end

-- Returns the hip's position, the angles of the thigh, shin and foot from their rest pose, and the turn to the left
KickMotion.pose = function(time, thigh_length, shin_length)
	local leg_length = thigh_length + shin_length
	local strike_thigh = math.rad(STRIKE.thigh)
	local strike_shin = math.rad(STRIKE.thigh - STRIKE.knee)
	local ankle_y = STRIKE_DISTANCE + STRIKE_DISTANCE_PER_LEG_LENGTH * leg_length
	local ankle_z = STRIKE_HEIGHT + STRIKE_HEIGHT_PER_LEG_LENGTH * leg_length

	-- The hip stays where the leg reaches the ankle's strike position
	local hip_y = ankle_y - thigh_length * math.sin(strike_thigh) - shin_length * math.sin(strike_shin)
	local hip_z = ankle_z + thigh_length * math.cos(strike_thigh) + shin_length * math.cos(strike_shin)

	local thigh, knee, ankle = angles_at(time)
	local shin = thigh - knee

	return HIP_RIGHT, hip_y, hip_z, thigh, shin, shin + ankle, TURN_LEFT
end

return KickMotion

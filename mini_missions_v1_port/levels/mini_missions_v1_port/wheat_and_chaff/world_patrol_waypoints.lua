-- boss_waypoints table is divided into map_sections first, then all splines within that section. 
-- Each waypoint is [1] = x, [2] = y, [3] = z, [4] = travel_dist. 
local boss_waypoints = {
}
-- patrol_waypoints table is having all patrol splines in it directly. 
local patrol_waypoints = {
}
-- event_waypoints table is having all event splines in it directly. 
local event_waypoints = {
}

local patrol_spline_version = '1' 
return { 
	version=patrol_spline_version, 
	boss_waypoints=boss_waypoints, 
	patrol_waypoints=patrol_waypoints, 
	event_waypoints=event_waypoints, 
}

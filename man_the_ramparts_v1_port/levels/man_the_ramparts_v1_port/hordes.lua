-- Man the Ramparts' hordes, added to HordeCompositions. They are copies of the Vermintide 1 Mini-Missions mod's, which
-- its other short levels use too, so that this mod works without it. The mod loads this file after the game's own
-- hordes and sets up the weights itself. Editor test runs use the Mini-Missions mod's hordes.lua, which has them.
--
-- Vermintide 2 has a composition for each difficulty. Vermintide 1 had one for all, so each difficulty gets the same.

local function every_difficulty(variants)
	local composition = {}

	for i = 1, #Difficulties do
		composition[i] = table.clone(variants)
	end

	return composition
end

-- Vermintide 1's storm vermin horde for its short levels, which Onslaught keeps
HordeCompositions.event_generic_short_level_stormvermin = every_difficulty({
	{
		name = "somevermin",
		weight = 3,
		breeds = {
			"skaven_storm_vermin_commander",
			{
				3,
				4,
			},
		},
	},
})

-- Vermintide 1's extra horde for its short levels: Onslaught's, on every difficulty
HordeCompositions.event_generic_short_level_extra_spice = every_difficulty({
	{
		name = "few_clanrats",
		weight = 10,
		breeds = {
			"skaven_clan_rat",
			{
				9,
				13,
			},
			"skaven_storm_vermin_commander",
			1,
		},
	},
	{
		name = "storm_clanrats",
		weight = 3,
		breeds = {
			"skaven_clan_rat",
			{
				5,
				8,
			},
			"skaven_storm_vermin_commander",
			{
				2,
				3,
			},
		},
	},
})

-- The mini-missions' hordes, added to HordeCompositions.
-- The game loads this file as a horde composition file in editor test runs (the Modding Tools Content's mod_tools DLC
-- lists it), where conflict_settings.lua then sets up the hordes' weights. The mod loads it after the game's own hordes,
-- and sets up the weights itself.
--
-- Vermintide 2 has a composition for each difficulty. Vermintide 1 had one for all, so each difficulty gets the same.

local function every_difficulty(variants)
	local composition = {}

	for i = 1, #Difficulties do
		composition[i] = table.clone(variants)
	end

	return composition
end

-- Well Watch: Grimalackt's Onslaught hordes (his onslaught.lua for Vermintide 1), on every difficulty
HordeCompositions.event_courtyard_extra_spice = every_difficulty({
	{
		name = "plain",
		weight = 25,
		breeds = {
			"skaven_slave",
			{
				5,
				10,
			},
			"skaven_clan_rat",
			{
				12,
				18,
			},
			"skaven_storm_vermin_commander",
			{
				1,
				2,
			},
		},
	},
	{
		name = "somevermin",
		weight = 2,
		breeds = {
			"skaven_clan_rat",
			{
				10,
				14,
			},
			"skaven_storm_vermin_commander",
			{
				3,
				4,
			},
		},
	},
})

HordeCompositions.event_courtyard_extra_big_spice = every_difficulty({
	{
		name = "plain",
		weight = 10,
		breeds = {
			"skaven_clan_rat",
			{
				22,
				24,
			},
			"skaven_storm_vermin_commander",
			{
				1,
				2,
			},
		},
	},
	{
		name = "lotsofvermin",
		weight = 3,
		breeds = {
			"skaven_storm_vermin_commander",
			{
				6,
				7,
			},
		},
	},
})

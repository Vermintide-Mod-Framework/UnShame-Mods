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

-- Well Watch and Black Powder: Vermintide 1's two courtyard hordes are Vermintide 2's extra spice hordes, which have the
-- same two variants with the same weights (clan rats, or fewer clan rats with stormvermin patrol leaders), sized for each
-- difficulty. The big one is the large extra spice horde, which also has Vermintide 1's variant names.
HordeCompositions.event_courtyard_extra_spice = table.clone(HordeCompositions.event_extra_spice_small)
HordeCompositions.event_courtyard_extra_big_spice = table.clone(HordeCompositions.event_extra_spice_large)

-- Waterfront: Onslaught's hordes, on every difficulty
HordeCompositions.event_docks_warehouse_extra_spice = every_difficulty({
	{
		name = "few_clanrats",
		weight = 10,
		breeds = {
			"skaven_clan_rat",
			{
				12,
				17,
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
				8,
				11,
			},
			"skaven_storm_vermin_commander",
			{
				2,
				3,
			},
		},
	},
})

-- Wheat and Chaff: Onslaught's hordes, on every difficulty
HordeCompositions.event_farm_extra_spice = every_difficulty({
	{
		name = "plain",
		weight = 6,
		breeds = {
			"skaven_clan_rat",
			{
				15,
				22,
			},
			"skaven_storm_vermin_commander",
			2,
		},
	},
	{
		name = "avermin",
		weight = 3,
		breeds = {
			"skaven_clan_rat",
			{
				15,
				22,
			},
			"skaven_storm_vermin_commander",
			3,
		},
	},
	{
		name = "somevermin",
		weight = 1,
		breeds = {
			"skaven_clan_rat",
			{
				7,
				12,
			},
			"skaven_storm_vermin_commander",
			5,
		},
	},
})

HordeCompositions.event_farm_extra_big_spice = every_difficulty({
	{
		name = "plain",
		weight = 5,
		breeds = {
			"skaven_clan_rat",
			{
				20,
				30,
			},
			"skaven_storm_vermin_commander",
			3,
		},
	},
	{
		name = "lotsofvermin",
		weight = 5,
		breeds = {
			"skaven_slave",
			{
				13,
				19,
			},
			"skaven_storm_vermin_commander",
			6,
		},
	},
})

-- Vermintide 1's storm vermin horde for its short levels (Wheat and Chaff, and Man the Ramparts, whose mod has a copy),
-- which Onslaught keeps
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

-- Vermintide 1's extra horde for its short levels (Waterfront, and Man the Ramparts, whose mod has a copy): Onslaught's,
-- on every difficulty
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

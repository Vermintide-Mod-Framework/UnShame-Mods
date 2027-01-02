-- Black Powder's terror events, as a level's terror events file: it returns the events and the random event chunks.
-- The specials bursts and the event's second Rat Ogre come from Vermintide 1 and Grimalackt's Onslaught. The main event's
-- waves are this mod's own: rat waves and Chaos waves take turns until the boat has every barrel.
-- The event turns off the pacing's hordes with control_hordes. Vermintide 1's control_pacing would turn off the specials
-- too in Vermintide 2. The pacing turns its hordes back on when it changes state, so each wave turns them off again.
-- The mod loads this file for its level. In editor test runs, the Content's terror_events_black_powder.lua returns it.

local count_event_breed = TerrorEventUtils.count_event_breed

local CONFIG = {
	-- The next wave comes once no more than this many of the event's enemies are alive
	infantry_left = 12,
	elites_left = 4,

	-- Times in seconds
	spawn_time = 10, -- how long a wave gets to come out before the event counts who is left
	wave_wait = 20, -- the longest wait for a wave after that
	break_time = { 15, 20 },
	rat_ogre_wait = 60, -- the longest wait for the two Rat Ogres
}

local INFANTRY = {
	"skaven_clan_rat",
	"skaven_clan_rat_with_shield",
	"skaven_slave",
	"chaos_marauder",
	"chaos_marauder_with_shield",
	"chaos_fanatic",
}
local ELITES = { "skaven_storm_vermin_commander", "chaos_raider" }

-- The hordes each wave is made of. All are the game's.
local WAVES = {
	clan_rats = { "event_extra_spice_small", "event_extra_spice_small", "event_extra_spice_large" },
	shielded_clan_rats = { "event_medium_shield", "event_extra_spice_small" },
	slaves = { "event_large" },
	marauders = {
		"event_chaos_extra_spice_small",
		"event_chaos_extra_spice_small",
		"event_chaos_extra_spice_medium",
		"event_chaos_extra_spice_medium",
	},
	marauders_small = { "event_chaos_extra_spice_small", "event_chaos_extra_spice_medium" },
	fanatics = { "event_large_chaos", "event_chaos_extra_spice_medium" },
}

-- The waves that come from the spawners the flow gives the event's id
local RAT_WAVES = { clan_rats = true, shielded_clan_rats = true, slaves = true }

local function count_breeds(breed_names)
	local count = 0

	for _, breed_name in ipairs(breed_names) do
		count = count + count_event_breed(breed_name)
	end

	return count
end

local function most_are_dead()
	return count_breeds(INFANTRY) <= CONFIG.infantry_left and count_breeds(ELITES) <= CONFIG.elites_left
end

local function add(event, steps)
	for _, step in ipairs(steps) do
		event[#event + 1] = step
	end
end

-- Adds a wave, with an elite squad if it has one, and the wait until most of the wave is dead. The flow gives the
-- spawner id to spawners near the players, and only rats have the animations to come out of all of those. Everything else
-- has no id, so the game sends it from hidden spawners 10 to 35 m from the players.
local function add_wave(event, wave, squad)
	add(event, { { "control_hordes", enable = false } })

	for _, composition_type in ipairs(WAVES[wave]) do
		add(event, {
			{
				"event_horde",
				composition_type = composition_type,
				spawner_id = RAT_WAVES[wave] and "bridge_event_a" or nil,
				limit_spawners = wave == "clan_rats" and 4 or nil,
			},
		})
	end

	if squad then
		add(event, { { "event_horde", composition_type = squad } })
	end

	add(event, {
		{ "delay", duration = CONFIG.spawn_time },
		{ "continue_when", duration = CONFIG.wave_wait, condition = most_are_dead },
	})
end

-- The flow plays the retreat sound and has a hero say that it's calm
local function add_break(event)
	add(event, {
		{ "flow_event", flow_event_name = "crescendo_pause" },
		{ "delay", duration = CONFIG.break_time },
	})
end

-- The horn before a rat wave, and the one before a Chaos wave
local RAT_HORN = "enemy_horde_stinger"
local CHAOS_HORN = "enemy_horde_chaos_stinger"

local function add_horn(event, horn)
	add(event, { { "play_stinger", stinger_name = horn } })
end

-- On the flow event specials, the flow starts one of the two specials bursts
local function add_specials(event)
	add(event, { { "flow_event", flow_event_name = "specials" } })
end

local function add_rat_ogres(event)
	add(event, {
		-- Onslaught's second Rat Ogre. The event counts its own two, so it doesn't wait for those the placed barrels bring.
		{ "spawn", breed_name = "skaven_rat_ogre", spawn_counter_category = "rat_ogres" },
		{ "spawn", { 1 }, breed_name = "skaven_rat_ogre", spawn_counter_category = "rat_ogres" },
		{ "disable_kick" },
		-- They have to be out before they are counted
		{ "delay", duration = CONFIG.spawn_time },
		{
			"continue_when_spawned_count",
			duration = CONFIG.rat_ogre_wait,
			condition = function (counter)
				return counter.rat_ogres < 1
			end,
		},
	})
end

-- This isn't a start_event step. Before the level loads, the game follows those to find the event's enemies, and would
-- never get to the end of an event that starts itself.
local function start_repeat()
	Managers.state.conflict:start_terror_event("bridge_event_repeat")
end

-- One run through the waves. Only the first has the Rat Ogres. Its first marauders wave is smaller, since the players are
-- still fighting the enemies that were around when the event started. Each run ends by starting bridge_event_repeat.
local function add_all_waves(event, is_first_run)
	add_horn(event, RAT_HORN)
	add_wave(event, "clan_rats")
	add_wave(event, is_first_run and "marauders_small" or "marauders")
	add_wave(event, "shielded_clan_rats")
	add_specials(event)
	add_break(event)

	if is_first_run then
		add_rat_ogres(event)
	end

	add_horn(event, CHAOS_HORN)
	add_wave(event, "fanatics")
	add_wave(event, "clan_rats")
	add_wave(event, "marauders", "plague_monks_small")
	add_break(event)

	add_horn(event, RAT_HORN)
	add_wave(event, "slaves", "chaos_berzerkers_small")
	add_wave(event, "fanatics")
	add_wave(event, "clan_rats", "chaos_warriors_small")
	add_break(event)

	add_horn(event, CHAOS_HORN)
	add_wave(event, "marauders", "plague_monks_small")
	add_wave(event, "shielded_clan_rats")
	add_wave(event, "fanatics")
	add_specials(event)
	add_break(event)

	add(event, { { "run_func", func = start_repeat } })
end

local bridge_event = {
	{ "enable_bots_in_carry_event" },
	{ "control_hordes", enable = false },
	{ "set_master_event_running", name = "bridge" },
	{ "flow_event", flow_event_name = "crescendo_start" },
}
local bridge_event_repeat = {}

add_all_waves(bridge_event, true)
add_all_waves(bridge_event_repeat, false)

local terror_events = {
	-- Vermintide 1's specials bursts. Vermintide 1's spawn step ignored the amount after "spawn" and spawned one special.
	-- These spawn_special steps spawn the amount, picking one of its numbers at random.
	generic_specials_fun_a = {
		{
			"spawn_special",
			amount = {
				2,
				3
			},
			breed_name = "skaven_poison_wind_globadier"
		}
	},
	generic_specials_fun_b = {
		{
			"spawn_special",
			amount = {
				1,
				2
			},
			breed_name = "skaven_ratling_gunner"
		}
	},
	-- The flow starts this once, from a trigger the players walk through
	bridge_event_horde_a = bridge_event,
	bridge_event_repeat = bridge_event_repeat,
	-- The flow starts this when the boat has all eight barrels
	bridge_event_stop = {
		{
			"stop_event",
			stop_event_name = "bridge_event_horde_a"
		},
		{
			"stop_event",
			stop_event_name = "bridge_event_repeat"
		}
	},
	-- The mod starts this each time new barrels spawn, apart from the first ones. They come from spawners near the players.
	new_barrels_stormvermin = {
		{
			"event_horde",
			composition_type = "storm_vermin_shields_small"
		}
	},
	-- The flow starts these when the boat has two, four and six barrels. Each disabler is picked at random.
	two_barrels_placed = {
		{
			"spawn_special",
			breed_name = {
				"skaven_pack_master",
				"skaven_gutter_runner",
				"chaos_corruptor_sorcerer"
			}
		},
		{
			"spawn_special",
			breed_name = {
				"skaven_pack_master",
				"skaven_gutter_runner",
				"chaos_corruptor_sorcerer"
			}
		}
	},
	four_barrels_placed = {
		{
			"spawn",
			breed_name = "skaven_rat_ogre"
		},
		{
			"spawn_special",
			breed_name = {
				"skaven_pack_master",
				"skaven_gutter_runner",
				"chaos_corruptor_sorcerer"
			}
		},
		{
			"spawn_special",
			breed_name = {
				"skaven_pack_master",
				"skaven_gutter_runner",
				"chaos_corruptor_sorcerer"
			}
		}
	},
	six_barrels_placed = {
		{
			"spawn",
			breed_name = "skaven_rat_ogre"
		},
		{
			"spawn_special",
			breed_name = {
				"skaven_pack_master",
				"skaven_gutter_runner",
				"chaos_corruptor_sorcerer"
			}
		},
		{
			"spawn_special",
			breed_name = {
				"skaven_pack_master",
				"skaven_gutter_runner",
				"chaos_corruptor_sorcerer"
			}
		},
		{
			"spawn_special",
			breed_name = {
				"skaven_pack_master",
				"skaven_gutter_runner",
				"chaos_corruptor_sorcerer"
			}
		}
	},
	-- The mod starts one of these when a player takes a barrel from its spawner. They come from spawners near the players.
	pickup_berzerkers = {
		{
			"event_horde",
			composition_type = "chaos_berzerkers_small"
		}
	},
	pickup_plague_monks = {
		{
			"event_horde",
			composition_type = "plague_monks_small"
		}
	},
}

-- The chunk the flow picks an event from, as in Vermintide 1's terror_event_blueprints.lua.
local weighted_random_terror_events = {
	generic_special_fun = {
		"generic_specials_fun_a",
		1,
		"generic_specials_fun_b",
		1,
	},
}

return {
	terror_events = terror_events,
	weighted_random_terror_events = weighted_random_terror_events,
}

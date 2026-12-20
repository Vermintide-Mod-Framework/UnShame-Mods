-- Adds a level's conflict settings and other game table entries to the game's tables, set up as the game sets up its
-- own.

-- Sets up a list of horde variants as the game does: the dice that pick one by weight, and whether a variant has breeds
-- that can't come out of horde spawners (conflict_settings.lua)
local function set_up_horde_variants(variants)
	local weights = {}

	for j, variant in ipairs(variants) do
		weights[j] = variant.weight

		for k = 1, #variant.breeds, 2 do
			if not Breeds[variant.breeds[k]].can_use_horde_spawners then
				variant.must_use_hidden_spawners = true
			end
		end
	end

	variants.loaded_probs = {
		LoadedDice.create(weights),
	}
end

-- Sets up a director's horde and pack spawning settings as the game sets up its own (conflict_settings.lua): the dice
-- of its horde pacing compositions and of its pack overrides. A level puts these straight into its director, as nothing
-- looks them up by name. Ones the director takes from the game's tables are set up already.
local function set_up_director_parts(director)
	for _, variants in pairs(director.horde and director.horde.compositions_pacing or {}) do
		if not variants.loaded_probs then
			set_up_horde_variants(variants)
		end
	end

	local pack_spawning = director.pack_spawning
	local roaming_set = pack_spawning and not pack_spawning.disabled and pack_spawning.roaming_set
	local override = roaming_set and roaming_set.breed_packs_override

	if override and not roaming_set.breed_packs_override_loaded_dice then
		local weights = {}

		for i = 1, #override do
			weights[i] = override[i][2]
		end

		roaming_set.breed_packs_override_loaded_dice = {
			LoadedDice.create(weights),
		}
	end
end

-- The conflict tables a level can add to, in set-up order. Directors come last, because finding a director's breeds
-- reads the horde wave compositions.
local CONFLICT_TABLES = {
	{
		key = "horde_compositions",
		name = "HordeCompositions",
		-- A list of variants for each difficulty
		set_up = function (_, composition)
			for _, variants in ipairs(composition) do
				set_up_horde_variants(variants)
			end
		end,
	},
	{
		key = "horde_compositions_pacing",
		name = "HordeCompositionsPacing",
		set_up = function (_, variants)
			set_up_horde_variants(variants)
		end,
	},
	{ key = "horde_wave_compositions", name = "HordeWaveCompositions" },
	{ key = "patrol_formations", name = "PatrolFormationSettings" },
	{
		key = "conflict_directors",
		name = "ConflictDirectors",
		-- Sets up the director, then lists the breeds it can spawn on each difficulty.
		set_up = function (name, director)
			director.name = name

			set_up_director_parts(director)

			director.contained_breeds = {}

			for _, difficulty in ipairs(Difficulties) do
				local breeds = {}

				ConflictUtils.find_conflict_director_breeds(director, difficulty, breeds)
				director.contained_breeds[difficulty] = breeds
			end
		end,
	},
}

-- The game's table at a path such as "AreaDamageTemplates.templates"
local function game_table_at(path)
	local game_table = _G

	for name in string.gmatch(path, "[^.]+") do
		game_table = rawget(game_table, name)
	end

	return game_table
end

-- The other game tables a level can add to, in its game_tables: the key there and the game's table. The game sends
-- the names in these tables as indices in the network lookup named here, and the level's names go in it.
local GAME_TABLES = {
	{ key = "area_damage_templates", name = "AreaDamageTemplates.templates", network_lookup = "area_damage_templates" },
	{
		key = "explosion_templates",
		name = "ExplosionTemplates",
		network_lookup = "explosion_templates",
		-- The game gives each its name (explosion_templates.lua), which explosions read
		set_up = function (name, template)
			template.name = name
		end,
	},
	-- Buffs made of the game's buff functions, perks and icons. The game's set-up of its buffs is for talents' texts,
	-- burn variants and DLCs' sub-buffs (buff_templates.lua), which a level's buff doesn't need.
	{ key = "buff_templates", name = "BuffTemplates", network_lookup = "buff_templates" },
	-- Each names the buff it gives every hero. The flow node Add Group Buff takes one by name.
	{ key = "group_buff_templates", name = "GroupBuffTemplates", network_lookup = "group_buff_templates" },
}

-- The network lookup of each game_tables key
local GAME_TABLE_LOOKUPS = {}

for _, game_table in ipairs(GAME_TABLES) do
	GAME_TABLE_LOOKUPS[game_table.key] = game_table.network_lookup
end

-- Adds a level's entries to the game's tables and sets them up. An entry replaces one of the same name. A table this
-- mod doesn't know is left alone, so a level made for a later version still loads.
local function add_entries(known_tables, entries)
	for _, known_table in ipairs(known_tables) do
		local game_table = game_table_at(known_table.name)

		for name, setting in pairs(entries[known_table.key] or {}) do
			if known_table.set_up then
				known_table.set_up(name, setting)
			end

			game_table[name] = setting
		end
	end
end

-- Adds the conflict settings and game table entries of a level's record.
local function add_level_entries(record)
	local declared = record.definition

	add_entries(CONFLICT_TABLES, declared.conflict_settings or {})
	add_entries(GAME_TABLES, declared.game_tables or {})
end

-- Sets up every horde that mods added to HordeCompositions from their scripts. It runs once all mods have loaded, so a
-- horde two mods both add is set up once.
local function set_up_hordes()
	for _, composition in pairs(HordeCompositions) do
		for _, variants in ipairs(composition) do
			if not variants.loaded_probs then
				set_up_horde_variants(variants)
			end
		end
	end
end

return {
	lookups = GAME_TABLE_LOOKUPS,
	add_level_entries = add_level_entries,
	set_up_hordes = set_up_hordes,
}

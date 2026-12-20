-- The game tables a level can add to in its game_tables: the key there and the game's table. The game sends the names
-- in these tables as indices in the network lookup named here, and the level's names go in it.
return {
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

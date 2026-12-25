local texts = {
	mod_description = {
		en = "Vermintide 1's two Stromdorf missions, The Courier and Reaching Out, in Vermintide 2.",
	},
	-- The levels' names, and Lohner's briefings as their descriptions
	level_the_courier = {
		en = "The Courier",
	},
	level_the_courier_description = {
		en = "I've 'ad a courier go missing. Reckon you can track him down for me? Or at least find what's left?",
	},
	level_reaching_out = {
		en = "Reaching Out",
	},
	level_reaching_out_description = {
		en = "I'm not gonna lie. It's bad. Stromdorf's in trouble, and the skaven have some kind of alliance planned. Put a stop to it, yeah?",
	},
	-- The Courier's missions
	mission_objective_tutorial_go_to_end = {
		en = "Make Your Way To Stromdorf",
	},
	mission_stromdorf_hills_find_courier = {
		en = "Find the Courier",
	},
	mission_stromdorf_hills_search_tower = {
		en = "Search the Tower",
	},
	mission_objective_wizard_open_door = {
		en = "Get The Door Open",
	},
	mission_stromdorf_hills_goto_stromdorf = {
		en = "Get to the Ferry",
	},
	-- Reaching Out's missions
	mission_stromdorf_town_goto_town = {
		en = "Enter Stromdorf",
	},
	mission_stromdorf_town_find_tannery = {
		en = "Find the Tannery",
	},
	mission_stromdorf_town_investigate_tannery = {
		en = "Find the Emissary",
	},
	mission_stromdorf_town_kill_boss = {
		en = "Kill the Emissary",
	},
	mission_stromdorf_town_goto_coach = {
		en = "Get to Olesya",
	},
	-- Texts shown over the objectives and on what players use
	objective_stromdorf_hills_search_courier = {
		en = "Search the Courier",
	},
	objective_stromdorf_town_investigate = {
		en = "Search the table",
	},
	interact_search_body = {
		en = "Search the body",
	},
	interact_investigate_table = {
		en = "Read letter",
	},
	-- The Courier's locations
	location_stromdorf_hills_beach = {
		en = "Teufel Landing",
	},
	location_stromdorf_hills_hills = {
		en = "Stromdorf Hills",
	},
	location_stromdorf_hills_canyon = {
		en = "Carrion Canyon",
	},
	location_stromdorf_hills_tower = {
		en = "Signal Tower",
	},
	location_stromdorf_hills_marsh = {
		en = "Black Plague Mire",
	},
	location_stromdorf_hills_cemetery = {
		en = "Garden of Morr",
	},
	location_stromdorf_hills_chamber = {
		en = "Embalming Chamber",
	},
	location_stromdorf_hills_passage = {
		en = "Morr's Passage",
	},
	location_stromdorf_hills_gate = {
		en = "River Tanig",
	},
	-- Reaching Out's locations
	location_stromdorf_coffin_road = {
		en = "The Coffin Road",
	},
	location_stromdorf_west_gate = {
		en = "Reikland Gate",
	},
	location_stromdorf_west_road = {
		en = "Schumtzigstrasse",
	},
	location_stromdorf_market = {
		en = "Market Square",
	},
	location_stromdorf_east_road = {
		en = "Marschstrasse",
	},
	location_stromdorf_alleys = {
		en = "Back-alleys",
	},
	location_stromdorf_north_road = {
		en = "Sumpfstrasse",
	},
	location_stromdorf_tannery = {
		en = "Gerber Tannery",
	},
	location_stromdorf_north_gate = {
		en = "Altdorf Gate",
	},
}

-- The lines in the levels and on the loading screens, shown as subtitles of the lines with the same ids
for text_id, text in pairs(dofile("scripts/mods/stromdorf_v1_port/stromdorf_v1_port_lines")) do
	texts[text_id] = text
end

return texts

local mod = get_mod("custom_content")

-- Adds a level's own dialogue lines to the game's network lookup of lines.
--
-- The host sends a line to the clients by its index in NetworkLookup.dialogues, and that lookup only has the game's
-- lines. When the level starts, its lines that the game doesn't have go after the game's, sorted by name. Host and
-- client load the same level's dialogue files, so they get the same order.

-- The lookup's length before the levels' lines. Kept through mod reloads, as the lookup keeps the lines then.
local base_lengths = mod:persistent_table("dialogue_lookup")

mod:hook_safe("DialogueSystem", "init", function (self)
	local lookup = NetworkLookup.dialogues
	base_lengths.dialogues = base_lengths.dialogues or #lookup

	local base_length = base_lengths.dialogues

	-- The previous level's lines
	for index = #lookup, base_length + 1, -1 do
		lookup[lookup[index]] = nil
		lookup[index] = nil
	end

	local names = {}

	for name in pairs(self._dialogues) do
		if not rawget(lookup, name) then
			names[#names + 1] = name
		end
	end

	table.sort(names)

	local max_index = Network.type_info("dialogue_lookup").max

	if base_length + #names > max_index then
		mod:error("The level has %d dialogue lines the game doesn't have. Only %d more fit in the network lookup.",
			#names, max_index - base_length)
	end

	for i, name in ipairs(names) do
		local index = base_length + i

		lookup[index] = name
		lookup[name] = index
	end
end)

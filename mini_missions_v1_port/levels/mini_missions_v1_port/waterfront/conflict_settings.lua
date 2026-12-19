-- Waterfront's horde: one Chaos warrior on every difficulty. The game's compositions have a list of variants for each
-- of its 8 difficulty ranks.
local one_chaos_warrior = {}

for i = 1, 8 do
	one_chaos_warrior[i] = {
		{
			name = "plain",
			weight = 1,
			breeds = {
				"chaos_warrior",
				1,
			},
		},
	}
end

return {
	horde_compositions = {
		waterfront_chaos_warrior = one_chaos_warrior,
	},
}

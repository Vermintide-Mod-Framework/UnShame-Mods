local registry = require("scripts/mods/custom_content/registry")

-- Whether the functions have been called since the game started or the mods were reloaded
local called = false

-- Calls the functions of claimed rewards that are set to be called on launch, once the player's statistics are loaded.
-- The game loads them as the player enters the keep or a mission. Before that, and after the first time, this does
-- nothing.
local function call_functions()
	local player = Managers.state and Managers.state.network and Managers.player:local_player()

	if called or not player then
		return
	end

	called = true

	local statistics_db = Managers.player:statistics_db()

	for _, level in registry:levels() do
		for _, achievement in ipairs(level.achievements) do
			local on_claimed = level.reward_functions[achievement.id]

			if on_claimed and on_claimed.call_on_launch
				and achievement:is_reward_claimed(statistics_db, player:stats_id()) then
				on_claimed.func()
			end
		end
	end
end

return {
	call_functions = call_functions,
}

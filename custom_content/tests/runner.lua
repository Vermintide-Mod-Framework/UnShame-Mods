-- Runs the test files and returns their report and the number of failed tests. Each test gets a fresh game, so the
-- mod's files run again for it.

return function (mod_folder, files)
	package.path = mod_folder .. "/?.lua;" .. package.path

	local game = dofile(mod_folder .. "/tests/game.lua")

	game.mod_folder = mod_folder
	_G.game = game

	local lines = {}
	local passed, failed = 0, 0

	for _, file in ipairs(files) do
		local tests = {}

		-- A test file calls test(name, func) for each of its tests.
		_G.test = function (name, func)
			tests[#tests + 1] = { name = name, func = func }
		end

		dofile(file)

		local file_name = file:match("[^/]+$")

		for _, entry in ipairs(tests) do
			game.reset()

			local ok, problem = xpcall(entry.func, debug.traceback)

			if ok then
				passed = passed + 1
			else
				failed = failed + 1
				lines[#lines + 1] = string.format("FAIL %s: %s\n  %s", file_name, entry.name, problem)
			end
		end
	end

	lines[#lines + 1] = string.format("%d passed, %d failed", passed, failed)

	return table.concat(lines, "\n"), failed
end

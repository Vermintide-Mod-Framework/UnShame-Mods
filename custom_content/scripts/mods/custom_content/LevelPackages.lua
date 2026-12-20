local mod = get_mod("custom_content")

local function level_package(registry, level_key)
	local level = registry:find(level_key)

	if level and level.definition.package then
		return level.mod, level.definition.package
	end
end

-- Loads a level's package field. It's a package of the level's mod with the level in it. vmb puts a mod's levels in
-- such a package, so they only load when one of them is played.
--
-- The package may leave out game resources that the game loads with the level. The game crashes when a package uses a
-- resource that isn't loaded yet, so the package is loaded after the game's packages for the level.
local LevelPackages = {}

LevelPackages.__index = LevelPackages

-- Hooks the game's level loading. The registry has the levels' package fields.
function LevelPackages.new(registry)
	local self = setmetatable({}, LevelPackages)

	-- The game calls this every frame while it loads a level, and waits until it returns true
	mod:hook(LevelTransitionHandler, "_level_packages_loaded", function (func, self, level_key)
		local loaded = func(self, level_key)
		local owner, package_name = level_package(registry, level_key)

		if not loaded or not package_name then
			return loaded
		end

		-- The game's global packages, such as weapons and enemies, have to be loaded too
		if not GlobalResources.loaded then
			return false
		end

		local status = owner:package_status(package_name)

		if not status then
			owner:load_package(package_name)

			return false
		end

		return status == "loaded"
	end)

	-- The level's package uses the game's packages, so it's unloaded first
	mod:hook(LevelTransitionHandler, "_unload_level_packages", function (func, self, level_key)
		local owner, package_name = level_package(registry, level_key)

		if package_name and owner:package_status(package_name) then
			owner:unload_package(package_name)
		end

		return func(self, level_key)
	end)

	return self
end

return LevelPackages

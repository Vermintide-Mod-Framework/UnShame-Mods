-- The key the game knows a mod's level by is the mod's Workshop id and the name the mod gave the level, like
-- "3846702734_my_level".

-- Returns the key of a mod's level.
local function make(owner, name)
	return tostring(owner:get_internal_data("workshop_id")) .. "_" .. name
end

-- Returns the Workshop id a level key starts with, or nil if it has none.
local function workshop_id(level_key)
	return level_key:match("^(%d+)_")
end

-- Returns the address of a Workshop item's page.
local function workshop_page(id)
	return "https://steamcommunity.com/sharedfiles/filedetails/?id=" .. id
end

return {
	make = make,
	workshop_id = workshop_id,
	workshop_page = workshop_page,
}

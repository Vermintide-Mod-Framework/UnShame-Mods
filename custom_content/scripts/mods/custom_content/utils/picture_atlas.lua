-- The game masks only atlas textures, so a list doesn't cut off any other picture that is scrolled out of it.

-- Adds a picture to the game's atlas textures under a name, as an atlas of one picture. It's drawn with the picture's
-- material, and in a list with its "_masked" one.
local function add(name, picture)
	UIAtlasHelper._ui_atlas_settings[name] = {
		texture_name = name,
		uv00 = { 0, 0 },
		uv11 = { 1, 1 },
		material_name = picture,
		masked_material_name = picture .. "_masked",
	}
end

return {
	add = add,
}

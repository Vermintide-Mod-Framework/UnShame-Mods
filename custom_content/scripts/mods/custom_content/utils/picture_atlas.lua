-- The game masks only atlas textures, so a list doesn't cut off any other picture that is scrolled out of it.

-- Adds a picture to the game's atlas textures under a name, as an atlas of one picture. It's drawn with material, and in
-- a list with masked_material.
local function add(name, material, masked_material)
	UIAtlasHelper._ui_atlas_settings[name] = {
		texture_name = name,
		uv00 = { 0, 0 },
		uv11 = { 1, 1 },
		material_name = material,
		masked_material_name = masked_material,
	}
end

return {
	add = add,
}

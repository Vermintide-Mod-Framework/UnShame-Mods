-- The Red Moon Inn's LevelSettings: the keep's, since the inn replaces it. The game recognises a hub by its hub_level
-- setting, which the inn keeps, so code that checks for the keep still works.
-- Editor test runs read this file too, so it can't use the mod.
local settings = table.clone(LevelSettings.inn_level)

-- level.lua sets these in the game, and vmb's settings in editor test runs
settings.level_id = nil
settings.level_name = nil
settings.display_name = nil
settings.level_image = nil
settings.packages = nil

-- When players join or leave, the keep shows their paintings in three frames. The inn has no such frames and the game
-- would crash looking for them, so this is turned off.
settings.use_keep_decorations = false

return settings

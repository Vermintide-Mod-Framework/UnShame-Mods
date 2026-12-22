-- Put this file in the Modding Tools Content's content folder, next to the scripts folder.
-- The level editor loads it on startup, before its plugins. It loads what the game's own boot normally loads first:
-- DLCUtils, which the DLC settings need, and printf, fassert, table.tostring and table.dump, which the Path Generator
-- uses. Without it, path generation fails while loading the morris DLC settings.
pcall(require, "scripts/settings/dlc_settings")
require "scripts/helpers/dlc_utils"
require "foundation/scripts/util/misc_util"
require "foundation/scripts/util/error"
require "foundation/scripts/util/table"

# Working on these mods

## The game's menus

- The game has two menu layouts: the legacy UI and the current UI. There's no "PC UI": the game's "PC menu layout"
  setting (`use_pc_menu_layout`) is the legacy UI, and the current UI is the one whose classes end in `Console`, such as
  `StartGameWindowLobbyBrowserConsole`. It's what players see by default and with a gamepad.
- Mods hook the current UI's classes. Don't add code for the legacy UI.

-- Add the adjacent partial-config directory to Lua's module search path.
local configDir = debug.getinfo(1, "S").source:match("@(.*/)")
package.path = configDir .. "hyprland.d/?.lua;" .. package.path

local variables = require("variables")

require("monitors")()
require("autostart")()
require("env")()
require("config")()
require("animations")()
require("gestures")()
require("keybindings")(variables)
require("windowrules")()
require("features.smart-gaps")()
require("layout")()

require("features.screenshot")()

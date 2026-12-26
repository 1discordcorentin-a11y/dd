-- oink.industries
-- lua source: addons/military_stuff/lua/xeninui/libs/configurator/main.lua
XeninUI.Configurator = XeninUI.Configurator || {}

function XeninUI.Configurator:PrintMessage(msg)
  MsgC(XeninUI.Theme.Yellow, "[Xenin Configurator] ", color_white, msg .. "\n")
end


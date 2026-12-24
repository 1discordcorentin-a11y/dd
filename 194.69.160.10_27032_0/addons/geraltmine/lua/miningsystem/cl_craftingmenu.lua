-- oink.industries
-- lua source: addons/geraltmine/lua/miningsystem/cl_craftingmenu.lua
-- Ouvre l'etabli avec la presentation partagee des stations minieres.
net.Receive("OpenCraftingMenu", function()
    MININGSYSTEM.OpenStation(true)
end)


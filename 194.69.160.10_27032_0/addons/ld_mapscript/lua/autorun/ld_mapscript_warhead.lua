-- oink.industries
-- lua source: addons/ld_mapscript/lua/autorun/ld_mapscript_warhead.lua
if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("ld_mapscript/cl_warhead.lua")
    AddCSLuaFile("sam/modules/sh_ld_warhead.lua")
    include("ld_mapscript/sv_warhead.lua")
else
    include("ld_mapscript/cl_warhead.lua")
end

-- Enregistre les commandes SAM des deux cotes, y compris apres chargement differe.
local function Register()
    if _G.sam and _G.sam.command then include("sam/modules/sh_ld_warhead.lua") end
end
hook.Add("InitPostEntity", "LD.Warhead.Commands", Register)
timer.Create("LD.Warhead.Commands", 1, 30, Register)
if CLIENT then
    timer.Create("LD.Warhead.Menu", 1, 0, function()
        local sam = _G.sam
        if not sam or not sam.menu or not sam.menu.open_menu then return end
        local original = sam.menu.open_menu
        sam.menu.open_menu = function(...)
            Register()
            return original(...)
        end
        timer.Remove("LD.Warhead.Menu")
    end)
end


-- oink.industries
-- lua source: addons/kvn_inventaire/lua/autorun/kvn_inventaire.lua










KvnInv = KvnInv or {}
KvnInv.Version = "1.0.0"

local D = "kvn_inventaire/"

if SERVER then
    AddCSLuaFile(D .. "sh_config.lua")
    AddCSLuaFile(D .. "sh_objets.lua")
    AddCSLuaFile(D .. "cl_icones.lua")
    AddCSLuaFile(D .. "cl_sac.lua")
    AddCSLuaFile(D .. "cl_interface.lua")
    AddCSLuaFile(D .. "cl_coffre.lua")
    include(D .. "sh_config.lua")
    include(D .. "sh_objets.lua")
    include(D .. "sv_inventaire.lua")
    include(D .. "sv_coffre.lua")
else
    include(D .. "sh_config.lua")
    include(D .. "sh_objets.lua")
    include(D .. "cl_icones.lua")
    include(D .. "cl_sac.lua")
    include(D .. "cl_interface.lua")
    include(D .. "cl_coffre.lua")
end

MsgC(Color(34, 201, 190), "[Kaven Inventaire] ", Color(230, 240, 238), "version " .. KvnInv.Version .. " chargée (" .. (SERVER and "serveur" or "client") .. ")\n")


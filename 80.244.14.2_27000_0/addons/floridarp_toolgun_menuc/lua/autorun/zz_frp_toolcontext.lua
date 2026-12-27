-- oink.industries
-- lua source: addons/floridarp_toolgun_menuc/lua/autorun/zz_frp_toolcontext.lua
if SERVER then
    AddCSLuaFile()
    for _,file in ipairs({"config.lua","core.lua","vehicle.lua","gates.lua","context.lua","client.lua","gate_draw.lua"}) do
        AddCSLuaFile("frp_toolcontext/"..file)
    end
end
include("frp_toolcontext/config.lua")
include("frp_toolcontext/core.lua")
include("frp_toolcontext/vehicle.lua")
include("frp_toolcontext/gates.lua")
include("frp_toolcontext/context.lua")
if CLIENT then
    include("frp_toolcontext/client.lua")
    include("frp_toolcontext/gate_draw.lua")
else
    print("[Florida RP] Tool Gun & Menu C 1.2 charge : aucune restriction generale de spawn ou de deplacement.")
end


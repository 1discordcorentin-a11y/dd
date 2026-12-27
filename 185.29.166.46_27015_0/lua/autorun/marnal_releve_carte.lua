-- oink.industries
-- lua source: lua/autorun/marnal_releve_carte.lua
-- Releve de performance de la carte Highland, chez les joueurs et sur le serveur.
-- Coupure immediate, sans redemarrage : « marnal_releve 0 » dans la console du serveur.
if not string.StartsWith(game.GetMap(), "rp_highland_marnalrp") then return end

if SERVER then
    AddCSLuaFile("marnal_releve_sh.lua")
    AddCSLuaFile("marnal_releve_cl.lua")
end
include("marnal_releve_sh.lua")
include(SERVER and "marnal_releve_sv.lua" or "marnal_releve_cl.lua")


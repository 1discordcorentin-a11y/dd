-- oink.industries
-- lua source: addons/lp_artifice/lua/entities/lp_monocoup_pose.lua
--[[-------------------------------------------------------------------------
    lp_artifice 1.2.1 : chandelle monocoup posée — RETIRÉE (10/11/2026).
    Remplace l'ancien fichier s'il est resté sur le serveur : toute chandelle encore posée disparaît.
---------------------------------------------------------------------------]]
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Chandelle monocoup (retirée)"
ENT.Spawnable = false
function ENT:Initialize()
    if SERVER then timer.Simple(0, function() if IsValid(self) then self:Remove() end end) end
end
function ENT:Draw() end


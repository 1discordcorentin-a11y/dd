-- oink.industries
-- lua source: addons/marnal_vehicules/lua/entities/marnal_lvs_fort_dshk_shielded.lua
if SERVER then AddCSLuaFile() end
ENT.Type = "anim"
ENT.Base = "marnal_lvs_fort_dshk"
ENT.Spawnable = true
ENT.PrintName = "DShK avec bouclier"
ENT.Category = "[LVS] - Armes de fortification"
ENT.VehicleCategory = "Armes de fortification"
ENT.IconOverride = "lvs/weapons/belt.png"
ENT.FortShield = "models/marnal/vehicules/rvb_emplacements/dshk_shield.mdl"
ENT.FortMass = 200


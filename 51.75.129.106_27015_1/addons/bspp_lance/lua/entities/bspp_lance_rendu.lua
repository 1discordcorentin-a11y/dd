-- oink.industries
-- lua source: addons/bspp_lance/lua/entities/bspp_lance_rendu.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.Spawnable = false
ENT.DisableDuplicator = true

if SERVER then return end

function ENT:SetModele(nom)
	self.modele = nom
end

function ENT:Initialize()
	self:SetModel("models/props_junk/popcan01a.mdl")
	self:DrawShadow(false)
	self:SetNoDraw(true)
end

function ENT:Placer(pos, ang)
	self.rendu = BsppLance.ChargerModele(self.modele)
	self:SetPos(pos)
	self:SetAngles(ang)
	self:SetupBones()
end

function ENT:GetRenderMesh()
	return self.rendu
end


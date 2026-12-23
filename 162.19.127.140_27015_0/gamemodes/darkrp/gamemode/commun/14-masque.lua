-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/14-masque.lua













KAVEN.Masque = KAVEN.Masque or {}
local M = KAVEN.Masque

M.Classe = "kvn_masque_gaz"
M.Modele = "models/zerochain/props_methlab/zmlab2_gasmask.mdl"

function M.Porte(ply)
	return IsValid(ply) and ply:GetNWBool("kvn_masque", false)
end

local ENT = {}
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Masque à gaz"
ENT.Spawnable = false

if SERVER then
	function ENT:Initialize()
		self:SetModel(M.Modele)
		self:PhysicsInit(SOLID_VPHYSICS)
		self:SetMoveType(MOVETYPE_VPHYSICS)
		self:SetSolid(SOLID_VPHYSICS)
		self:SetUseType(SIMPLE_USE)
		local phys = self:GetPhysicsObject()
		if IsValid(phys) then phys:Wake() end
	end

	function ENT:Use(ply)
		if not (IsValid(ply) and ply:IsPlayer()) then return end
		if M.Porte(ply) then
			DarkRP.notify(ply, 1, 4, "Tu portes déjà un masque à gaz.")
			return
		end
		ply:SetNWBool("kvn_masque", true)
		ply:EmitSound("items/ammopickup.wav")
		DarkRP.notify(ply, 0, 5, "Masque à gaz enfilé : le gaz du labo ne te fait plus rien.")
		self:Remove()
	end
end

scripted_ents.Register(ENT, M.Classe)

if SERVER then
	local function retirer(ply) ply:SetNWBool("kvn_masque", false) end
	hook.Add("PlayerDeath", "kaven_masque", retirer)
	hook.Add("OnPlayerChangedTeam", "kaven_masque", retirer)
end


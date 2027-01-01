-- oink.industries
-- lua source: addons/bspp_lance/lua/entities/bspp_lance_tuyau.lua
AddCSLuaFile()

local CONFIG = BsppLance.Config

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Tuyau"
ENT.Spawnable = false
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "Pompe")
	self:NetworkVar("Entity", 1, "Extremite")
	self:NetworkVar("Int", 0, "Ligne")
	self:NetworkVar("Bool", 0, "BorneOuverte")
end

function ENT:Initialize()
	BsppLance.Tuyaux[self] = true
	self:DrawShadow(false)

	if SERVER then
		self:SetSolid(SOLID_NONE)
		self:SetMoveType(MOVETYPE_NONE)
	end
end

function ENT:OnRemove()
	BsppLance.Tuyaux[self] = nil
	if CLIENT then BsppLance.LibererTuyau(self) end
end

function ENT:UpdateTransmitState()
	return TRANSMIT_ALWAYS
end

function ENT:EstAlimentation()
	return self:GetLigne() == BsppLance.LIGNE_ALIMENTATION
end

function ENT:LongueurMax()
	return self:EstAlimentation() and CONFIG.LongueurAlimentation or CONFIG.LongueurLance
end

function ENT:PosDepart()
	local pompe = self:GetPompe()
	if not IsValid(pompe) then return self:GetPos(), self:GetAngles() end

	return pompe:PosPoint(self:GetLigne())
end

function ENT:SousPression()
	if self:EstAlimentation() then return self:GetBorneOuverte() end

	local pompe = self:GetPompe()

	return IsValid(pompe) and pompe:Pression(self:GetLigne()) > 8
end

function ENT:Arme()
	local porteur = self:GetExtremite()
	if not IsValid(porteur) or not porteur:IsPlayer() then return end

	local arme = porteur:GetActiveWeapon()
	if IsValid(arme) and arme.EstTuyauBsppLance and arme:GetTuyau() == self then return arme end
end

if CLIENT then
	function ENT:Draw() end

	return
end

local INTERVALLE = 0.2
local MARGE_RUPTURE = 250
local DELAI_PRISE_EN_MAIN = 1

function ENT:Think()
	self:NextThink(CurTime() + INTERVALLE)

	if not IsValid(self:GetPompe()) then
		BsppLance.Ranger(self)

		return true
	end

	local bout = self:GetExtremite()

	if not IsValid(bout) then
		BsppLance.Ranger(self)

		return true
	end

	local distance = bout:GetPos():Distance(self:PosDepart())

	if bout:IsPlayer() then
		self:VerifierPorteur(bout, distance)
	elseif distance > self:LongueurMax() + MARGE_RUPTURE then
		BsppLance.Ranger(self)
	end

	return true
end

function ENT:VerifierPorteur(ply, distance)
	if CurTime() < (self.prisEnMain or 0) + DELAI_PRISE_EN_MAIN then return end

	local lache = not ply:Alive() or self:Arme() == nil or distance > self:LongueurMax() + MARGE_RUPTURE
	if lache then BsppLance.Poser(self) end
end

function ENT:Eclater()
	local effet = EffectData()
	effet:SetOrigin(self:PosDepart())
	effet:SetScale(12)
	util.Effect("watersplash", effet)
	self:EmitSound("ambient/machines/steam_release_2.wav", 85)

	local porteur = self:GetExtremite()

	if IsValid(porteur) and porteur:IsPlayer() then
		BsppLance.Notifier(porteur, "Le tuyau a éclaté ! Trop de pression.", true)
	end

	BsppLance.Ranger(self)
end


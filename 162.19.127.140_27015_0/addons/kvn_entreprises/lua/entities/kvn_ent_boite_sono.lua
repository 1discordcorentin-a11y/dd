-- oink.industries
-- lua source: addons/kvn_entreprises/lua/entities/kvn_ent_boite_sono.lua






AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Table de mixage"
ENT.Author = "Kaven RP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "Patron")
	self:NetworkVar("Int", 0, "Mode")
	self:NetworkVar("Int", 1, "PisteA")
	self:NetworkVar("Int", 2, "PisteB")
	self:NetworkVar("Int", 3, "Fondu")
	self:NetworkVar("Int", 4, "Ambiance")
	self:NetworkVar("Int", 5, "Effet")
	self:NetworkVar("Int", 6, "Materiel")
	self:NetworkVar("Int", 7, "Theme")
	self:NetworkVar("Int", 8, "Decor")
	self:NetworkVar("Int", 9, "Danseurs")
	self:NetworkVar("Int", 10, "Graine")
	self:NetworkVar("Float", 0, "DebutA")
	self:NetworkVar("Float", 1, "DebutB")
	self:NetworkVar("Float", 2, "Drop")
	self:NetworkVar("Float", 3, "EffetT")
	self:NetworkVar("Bool", 0, "Filtre")
	self:NetworkVar("String", 0, "NomClub")
end


local BOITE = { Vector(-18, -48, 0), Vector(18, 48, 56) }

if SERVER then
	function ENT:Initialize()
		local E = KvnEntreprises
		local M = E and E.Config.Modeles and E.Config.Modeles.boite
		self:SetModel(E and E.Boite and M and E.Boite.Modele(M.sono) or "models/props_lab/reciever_cart.mdl")
		self:SetSolid(SOLID_BBOX)
		self:SetCollisionBounds(BOITE[1], BOITE[2])
		self:SetMoveType(MOVETYPE_NONE)

		self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
		self:SetUseType(SIMPLE_USE)
	end

	function ENT:UpdateTransmitState() return TRANSMIT_PVS end

	function ENT:Use() end

	function ENT:OnTakeDamage() end
else
	function ENT:Initialize()
		local BT = KvnEntreprises and KvnEntreprises.Boite
		if BT and BT.ClubSono then BT.ClubSono(self) end
	end

	function ENT:Draw()
		local BT = KvnEntreprises and KvnEntreprises.Boite

		if BT and BT.SurCabine and BT.SurCabine(self) then BT.DessinerCabine(self, "sono") else self:DrawModel() end
		if BT and BT.DessinerSono then BT.DessinerSono(self) end
	end


	function ENT:OnRemove(fullUpdate)
		if fullUpdate then return end
		local BT = KvnEntreprises and KvnEntreprises.Boite
		if BT and BT.RetirerCabine then BT.RetirerCabine(self) end
		if BT and BT.ClubSonoPartie then BT.ClubSonoPartie(self) end
	end
end


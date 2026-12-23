-- oink.industries
-- lua source: addons/kvn_entreprises/lua/entities/kvn_ent_boite_poste.lua














AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Décor du club"
ENT.Author = "Kaven RP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "Genre")
	self:NetworkVar("Vector", 0, "Dims")
	self:NetworkVar("Float", 0, "Ouvert")
end

local MODELES = { lumieres = "pupitre", porte = "poteaux", seau = "seau", magnum = "seau", echelle = "echelle", marche = "cube",
	table = "table_carre", abattant = "cube" }
local BOITES = {
	lumieres = { Vector(-18, -24, 0), Vector(18, 24, 56) },
	porte = { Vector(-10, -10, 0), Vector(10, 10, 56) },
	seau = { Vector(-8, -8, 0), Vector(8, 8, 20) },
	magnum = { Vector(-8, -8, 0), Vector(8, 8, 20) },

	echelle = { Vector(-4, -12, 0), Vector(4, 12, 128) },

	table = { Vector(-19.8, -39.5, 0), Vector(19.9, 49.6, 23.3) },

	abattant = { Vector(-12, -16, 0), Vector(12, 16, 32) },
}

local SOLIDES = { marche = true, table = true }

function ENT:Boite()
	local g = self:GetGenre()
	if g == "marche" then
		local d = self:GetDims()
		return Vector(-d.x / 2, -d.y / 2, 0), Vector(d.x / 2, d.y / 2, d.z)
	end
	local b = BOITES[g] or BOITES.seau
	return b[1], b[2]
end

if SERVER then
	function ENT:Initialize()
		local E = KvnEntreprises
		local g = self:GetGenre()
		local M = E and E.Config.Modeles and E.Config.Modeles.boite
		self:SetModel(E and E.Boite and M and E.Boite.Modele(M[MODELES[g] or "pupitre"]) or "models/props_lab/reciever01b.mdl")
		self:SetSolid(SOLID_BBOX)
		local a, b = self:Boite()
		self:SetCollisionBounds(a, b)
		self:SetMoveType(MOVETYPE_NONE)
		if SOLIDES[g] then
			self:SetCollisionGroup(COLLISION_GROUP_NONE)
		else

			self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
		end
		self:SetUseType(SIMPLE_USE)

		if (g == "seau" or g == "magnum") and E and E.Boite and E.Boite.Sol then self:SetPos(E.Boite.Sol(self:GetPos())) end
		if g == "magnum" then self:SetModelScale(1.18, 0) end
	end

	function ENT:Use(activator)
		local BT = KvnEntreprises and KvnEntreprises.Boite
		local g = self:GetGenre()
		if (g == "seau" or g == "magnum") and BT and BT.CommanderBouteille then BT.CommanderBouteille(self, activator) end
		if g == "echelle" and BT and BT.MonterEchelle then BT.MonterEchelle(self, activator) end
		if g == "abattant" and BT and BT.Passer then BT.Passer(self, activator) end
	end

	function ENT:OnTakeDamage() end
else
	function ENT:Draw()
		local g = self:GetGenre()
		local BT = KvnEntreprises and KvnEntreprises.Boite

		if g == "lumieres" and BT and BT.SurCabine and BT.SurCabine(self) then BT.DessinerCabine(self, "lumieres")
		elseif (g == "marche" or g == "abattant") and BT and BT.DessinerDecor then BT.DessinerDecor(self, g)
		else self:DrawModel() end
	end

	function ENT:OnRemove(fullUpdate)
		if fullUpdate then return end
		local BT = KvnEntreprises and KvnEntreprises.Boite
		if BT and BT.RetirerCabine then BT.RetirerCabine(self) end
		if BT and BT.RetirerDecor then BT.RetirerDecor(self) end
	end
end


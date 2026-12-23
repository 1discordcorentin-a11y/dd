-- oink.industries
-- lua source: addons/kvn_entreprises/lua/entities/kvn_ent_hotel_borne.lua



AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Borne du palace"
ENT.Author = "Kaven RP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Attente")
	self:NetworkVar("Float", 0, "Face")
end

if SERVER then
	function ENT:Initialize()
		local HO = KvnEntreprises and KvnEntreprises.Hotel
		local M = KvnEntreprises and KvnEntreprises.Config.Modeles and KvnEntreprises.Config.Modeles.hotel
		self:SetModel(HO and M and HO.Modele(M.borne) or "models/props_combine/breenconsole.mdl")
		self:SetSolid(SOLID_OBB)
		self:SetMoveType(MOVETYPE_NONE)

		self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
		self:SetUseType(SIMPLE_USE)
	end

	function ENT:Use(activator)
		local V = KvnEntreprises and KvnEntreprises.Hotel and KvnEntreprises.Hotel.Vip
		if V and V.Borne then V.Borne(self, activator) end
	end

	function ENT:OnTakeDamage() end
else
	local POS, ANG = Vector(), Angle()
	local FOND = Color(10, 31, 38, 225)
	local CRAIE = Color(244, 247, 243)
	local CRAIE_66 = Color(244, 247, 243, 168)
	local OR_ = Color(245, 195, 74)
	local VUE = 700 * 700
	surface.CreateFont("KvnEnt.Hot.Titre", { font = "Kaven Texte Fort", size = 48, weight = 500, antialias = true, extended = true })
	surface.CreateFont("KvnEnt.Hot.Petit", { font = "Kaven Texte Moyen", size = 28, weight = 500, antialias = true, extended = true })

	function ENT:Draw()
		self:DrawModel()
		local base = self:GetPos()
		if EyePos():DistToSqr(base) > VUE then return end
		local n = self:GetAttente()
		if self.kvnN ~= n then
			self.kvnN = n
			self.kvnAttente = n > 0 and (n .. (n > 1 and " clients attendent" or " client attend") .. " d'être accueilli") or "Bienvenue au palace"
		end



		if not self.kvnHaut or self.kvnHautMdl ~= self:GetModel() then
			self.kvnHautMdl = self:GetModel()
			self.kvnHaut = self:OBBMaxs().z + 6.4
		end
		POS:SetUnpacked(base.x, base.y, base.z + self.kvnHaut)
		ANG:SetUnpacked(0, EyeAngles().y - 90, 90)
		cam.Start3D2D(POS, ANG, 0.06)
			draw.RoundedBox(20, -330, -86, 660, 190, FOND)
			draw.RoundedBox(6, -300, -70, 600, 6, OR_)
			draw.SimpleText("SÉJOUR AU PALACE", "KvnEnt.Hot.Titre", 0, -24, OR_, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(self.kvnAttente, "KvnEnt.Hot.Petit", 0, 26, CRAIE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText("E · Joueur VIP : demander un séjour", "KvnEnt.Hot.Petit", 0, 70, CRAIE_66,
				TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		cam.End3D2D()
	end
end


-- oink.industries
-- lua source: addons/kvn_entreprises/lua/entities/kvn_ent_btp_ouvrage.lua




AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Ouvrage"
ENT.Author = "Kaven RP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "Ouvrage")
	self:NetworkVar("String", 1, "Entreprise")
	self:NetworkVar("Float", 0, "Fin")


	self:NetworkVar("Int", 0, "Poses")
	self:NetworkVar("Entity", 0, "Patron")
	self:NetworkVar("Float", 1, "Cache")
end

local function ouvrageDe(cle)
	local BT = KvnEntreprises and KvnEntreprises.BTP
	return BT and BT.Ouvrages and BT.Ouvrages[cle or ""]
end

if SERVER then
	function ENT:Initialize()
		self:SetModel("models/hunter/blocks/cube025x025x025.mdl")
		self:DrawShadow(false)
		self:SetMoveType(MOVETYPE_NONE)
		self:SetSolid(SOLID_NONE)
		if not self.KvnBtpChantier then self:Solidifier() end
	end


	function ENT:Solidifier()
		local o = ouvrageDe(self.KvnBtpOuvrage)
		local p = o and o.pieces[1]
		if not p then return end


		self:SetSolid(SOLID_OBB)
		self:SetCollisionBounds(Vector(p.o.x - p.p / 2, p.o.y - p.l / 2, 0), Vector(p.o.x + p.p / 2, p.o.y + p.l / 2, math.min(p.h, 60)))
	end

	function ENT:UpdateTransmitState() return TRANSMIT_PVS end

	function ENT:OnTakeDamage() end
else
	local VUE = 5000 * 5000
	local BOITE = Color(150, 146, 138)
	local LAITON, NOIR = Color(196, 160, 84), Color(28, 32, 36)
	local ANG = Angle()
	local POS = Vector()


	local PUPITRE = "models/kaven/entreprises/plaque_inauguration.mdl"
	local PU = { recul = 13, x = 0.24, z = 52.36, nx = 0.437, nz = 0.9, inclinaison = 25.9, echelle = 0.054 }
	local polices
	local function creerPolices()
		if polices then return end
		polices = true
		surface.CreateFont("KvnEnt.BtpOuv.Petit", { font = "Kaven Texte Moyen", size = 30, weight = 400, antialias = true, extended = true })
		surface.CreateFont("KvnEnt.BtpOuv.Gros", { font = "Kaven Texte Fort", size = 44, weight = 400, antialias = true, extended = true })
	end

	function ENT:Initialize()
		self:SetRenderBounds(Vector(-800, -800, -10), Vector(800, 800, 950))
		self.kvnModeles = {}
	end

	function ENT:Draw()
		if EyePos():DistToSqr(self:GetPos()) > VUE then return end
		local o = ouvrageDe(self:GetOuvrage())
		if not o then return end
		if self:GetPatron() == LocalPlayer() and CurTime() < self:GetCache() then return end
		local poses = self:GetPoses()
		local E = KvnEntreprises
		local base, ang = self:GetPos(), self:GetAngles()
		for k, p in ipairs(o.pieces) do
			local montee = poses < 0 or bit.band(poses, 2 ^ (k - 1)) ~= 0
			local valide = E.ModeleValide and E.ModeleValide(p.mdl)
			POS:Set(p.o)
			POS:Rotate(ang)
			POS:Add(base)
			if montee and valide then
				local m = self.kvnModeles[k]
				if not IsValid(m) then
					m = ClientsideModel(p.mdl, RENDERGROUP_OPAQUE)
					if IsValid(m) then m:SetNoDraw(true) end
					self.kvnModeles[k] = m
				end
				if IsValid(m) then
					m:SetPos(POS)
					m:SetAngles(ang)
					m:DrawModel()
				end
			elseif montee then
				render.SetColorMaterial()
				render.DrawBox(POS, ang, Vector(-p.p / 2, -p.l / 2, 0), Vector(p.p / 2, p.l / 2, p.h), BOITE)
			end
		end
		if poses >= 0 then return end

		creerPolices()
		local avant = 0
		for _, p in ipairs(o.pieces) do avant = math.max(avant, p.p / 2 + p.o.x) end
		local echelle = 0.08
		if E.ModeleValide and E.ModeleValide(PUPITRE) then
			local m = self.kvnModeles.pupitre
			if not IsValid(m) then
				m = ClientsideModel(PUPITRE, RENDERGROUP_OPAQUE)
				if IsValid(m) then m:SetNoDraw(true) end
				self.kvnModeles.pupitre = m
			end
			POS:SetUnpacked(avant + 4 + PU.recul, 0, 0)
			POS:Rotate(ang)
			POS:Add(base)
			if IsValid(m) then m:SetPos(POS) m:SetAngles(ang) m:DrawModel() end
			local c, s_ = math.cos(math.rad(ang.y)), math.sin(math.rad(ang.y))
			local dx = PU.x + PU.nx * 0.15
			POS:SetUnpacked(POS.x + c * dx, POS.y + s_ * dx, POS.z + PU.z + PU.nz * 0.15)
			ANG:SetUnpacked(0, ang.y + 90, PU.inclinaison)
			echelle = PU.echelle
		else
			POS:SetUnpacked(avant + 6, 0, 30)
			POS:Rotate(ang)
			POS:Add(base)
			ANG:SetUnpacked(0, ang.y + 90, 90)
		end
		cam.Start3D2D(POS, ANG, echelle)
			draw.RoundedBox(10, -230, -60, 460, 120, LAITON)
			draw.SimpleText("Réalisé par", "KvnEnt.BtpOuv.Petit", 0, -26, NOIR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(self:GetEntreprise(), "KvnEnt.BtpOuv.Gros", 0, 18, NOIR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		cam.End3D2D()
	end

	function ENT:OnRemove()
		for _, m in pairs(self.kvnModeles or {}) do if IsValid(m) then m:Remove() end end
	end
end


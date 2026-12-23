-- oink.industries
-- lua source: addons/kvn_entreprises/lua/entities/kvn_ent_client.lua



AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Client"
ENT.Author = "Kaven RP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "Patron")
	self:NetworkVar("String", 0, "NomClient")
end

if SERVER then
	function ENT:Initialize()
		local C = KvnEntreprises and KvnEntreprises.Config or {}
		local b = C.PnjBoite or { Vector(-13, -13, 0), Vector(13, 13, 72) }
		self:SetSolid(SOLID_BBOX)
		self:SetCollisionBounds(b[1], b[2])
		self:SetMoveType(MOVETYPE_NONE)

		self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
		self:SetUseType(SIMPLE_USE)

		if KvnEntreprises and KvnEntreprises.PoserAttente then KvnEntreprises.PoserAttente(self) end
	end


	function ENT:UpdateTransmitState() return TRANSMIT_PVS end

	function ENT:Use(activator)
		local P = KvnEntreprises and KvnEntreprises.Pnj
		if P and P.Utiliser then P.Utiliser(self, activator) end
	end

	function ENT:OnTakeDamage() end
else
	local ETIQUETTE = 300 * 300
	local ECHELLE = 0.08
	local FOND = Color(10, 31, 38, 215)
	local CRAIE = Color(244, 247, 243)
	local ANGLE, POS = Angle(), Vector()
	surface.CreateFont("KvnEnt.Client", { font = "Kaven Texte Fort", size = 40, weight = 400, antialias = true, extended = true })

	function ENT:Draw()
		KvnEntreprises.AnimerAttente(self)
		self:DrawModel()
		local nom = self:GetNomClient()
		if nom == "" or EyePos():DistToSqr(self:GetPos()) > ETIQUETTE then return end
		ANGLE:SetUnpacked(0, EyeAngles().y - 90, 90)
		POS:Set(self:GetPos())
		POS.z = POS.z + 80
		cam.Start3D2D(POS, ANGLE, ECHELLE)
			surface.SetFont("KvnEnt.Client")
			local w = surface.GetTextSize(nom)
			draw.RoundedBox(16, -w / 2 - 20, -28, w + 40, 56, FOND)
			draw.SimpleText(nom, "KvnEnt.Client", 0, 0, CRAIE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		cam.End3D2D()
	end
end


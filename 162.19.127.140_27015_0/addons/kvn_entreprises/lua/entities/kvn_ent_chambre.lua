-- oink.industries
-- lua source: addons/kvn_entreprises/lua/entities/kvn_ent_chambre.lua



AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Chambre de commerce"
ENT.Author = "Kaven RP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true

ENT.KvnModeles = { "models/player/suits/group3/male_06_shirt_tie.mdl", "models/player/suits/group1/male_05_open_tie.mdl",
	"models/player/breen.mdl" }






KvnEntreprises = KvnEntreprises or {}
local KE = KvnEntreprises
KE.ChambrePortee, KE.ChambreBuste, KE.ChambreCone = 150, 50, 0.866

function KE.ChambreAPortee(oeil, pos)
	local dx, dy, dz = pos.x - oeil.x, pos.y - oeil.y, pos.z + KE.ChambreBuste - oeil.z
	return dx * dx + dy * dy + dz * dz <= KE.ChambrePortee * KE.ChambrePortee
end

function KE.ChambreVisee(oeil, dir, pos)
	if not KE.ChambreAPortee(oeil, pos) then return false end
	local dx, dy, dz = pos.x - oeil.x, pos.y - oeil.y, pos.z + KE.ChambreBuste - oeil.z
	local l = math.sqrt(dx * dx + dy * dy + dz * dz)
	return l < 1 or (dx * dir.x + dy * dir.y + dz * dir.z) / l >= KE.ChambreCone
end

if SERVER then
	function ENT:Initialize()
		for _, m in ipairs(self.KvnModeles) do
			if util.IsValidModel(m) then self:SetModel(m) break end
		end
		self:SetSolid(SOLID_BBOX)
		self:SetCollisionBounds(Vector(-14, -14, 0), Vector(24, 14, 76))
		self:SetMoveType(MOVETYPE_NONE)

		self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
		self:SetUseType(SIMPLE_USE)
		self.KavenNePasSupprimer = true

		if KvnEntreprises and KvnEntreprises.PoserAttente then KvnEntreprises.PoserAttente(self) end
	end

	function ENT:Use(activator)
		local SO = KvnEntreprises and KvnEntreprises.Ordi
		if SO and SO.OuvrirChambre then SO.OuvrirChambre(self, activator) end
	end

	function ENT:OnTakeDamage() end
	function ENT:CanTool() return false end
	function ENT:PhysgunPickup() return false end
else
	local ETIQUETTE = 400 * 400

	local ECHELLE = 0.11
	local FOND = Color(10, 31, 38, 215)
	local CRAIE = Color(244, 247, 243)
	local MENTHE = Color(127, 232, 220)
	local ANGLE, POS = Angle(), Vector()
	surface.CreateFont("KvnEnt.Chambre", { font = "Kaven Texte Fort", size = 40, weight = 400, antialias = true, extended = true })
	surface.CreateFont("KvnEnt.ChambreSous", { font = "Kaven Texte Moyen", size = 30, weight = 400, antialias = true, extended = true })
	local NOM, SOUS = "Chambre de commerce", "E : acheter une entreprise"

	local SOUS_PATRON = "E : voir les entreprises"

	local SOUS_LOIN = "Approche-toi du comptoir"

	function ENT:Draw()
		KvnEntreprises.AnimerAttente(self)
		self:DrawModel()
		if EyePos():DistToSqr(self:GetPos()) > ETIQUETTE then return end
		ANGLE:SetUnpacked(0, EyeAngles().y - 90, 90)
		POS:Set(self:GetPos())
		POS.z = POS.z + 90
		cam.Start3D2D(POS, ANGLE, ECHELLE)
			surface.SetFont("KvnEnt.Chambre")
			local w = surface.GetTextSize(NOM)
			local moi = KvnEntreprises.Moi
			local sous = not KE.ChambreAPortee(EyePos(), self:GetPos()) and SOUS_LOIN or (istable(moi) and not moi.aucune) and SOUS_PATRON or SOUS
			surface.SetFont("KvnEnt.ChambreSous")
			w = math.max(w, (surface.GetTextSize(sous)))
			draw.RoundedBox(18, -w / 2 - 24, -40, w + 48, 92, FOND)
			draw.SimpleText(NOM, "KvnEnt.Chambre", 0, -12, CRAIE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(sous, "KvnEnt.ChambreSous", 0, 26, MENTHE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		cam.End3D2D()
	end
end


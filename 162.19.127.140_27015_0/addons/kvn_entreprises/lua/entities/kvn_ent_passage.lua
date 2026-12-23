-- oink.industries
-- lua source: addons/kvn_entreprises/lua/entities/kvn_ent_passage.lua






AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Passage"
ENT.Author = "Kaven RP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "Texte")
end

if SERVER then
	function ENT:Initialize()
		self:SetModel("models/hunter/blocks/cube025x025x025.mdl")
		self:SetSolid(SOLID_OBB)
		self:SetCollisionBounds(self.KvnMin or Vector(-8, -8, 0), self.KvnMax or Vector(8, 8, 64))
		self:SetMoveType(MOVETYPE_NONE)
		self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
		self:SetUseType(SIMPLE_USE)
		self:DrawShadow(false)
	end

	function ENT:Use(activator)
		local P = KvnEntreprises and KvnEntreprises.Passages
		local f = P and P[self.KvnPassage or ""]
		if not (isfunction(f) and IsValid(activator) and activator:IsPlayer()) then return end


		local tr = activator:GetEyeTrace()
		if not (tr and tr.Entity == self) then return end
		f(self, activator)
	end

	function ENT:OnTakeDamage() end
else
	local FOND = Color(14, 18, 22, 215)
	local CREME = Color(240, 236, 226, 255)
	local TURQUOISE = Color(34, 201, 190, 255)
	local POS, ANG = Vector(), Angle()
	local PRES = 130 * 130
	surface.CreateFont("KvnEnt.Passage", { font = "Kaven Texte Fort", size = 40, weight = 600, antialias = true, extended = true })


	function ENT:Draw() end
	function ENT:DrawTranslucent()
		local ply = LocalPlayer()
		if not IsValid(ply) or ply:GetEyeTrace().Entity ~= self then return end
		local c = self:WorldSpaceCenter()
		if EyePos():DistToSqr(c) > PRES then return end
		local t = self:GetTexte()
		if t == "" then return end
		if self.kvnT ~= t then self.kvnT, self.kvnTexte = t, "E · " .. t end
		POS:SetUnpacked(c.x, c.y, c.z + 30)
		ANG:SetUnpacked(0, EyeAngles().y - 90, 90)
		cam.Start3D2D(POS, ANG, 0.06)
			surface.SetFont("KvnEnt.Passage")
			local w, h = surface.GetTextSize(self.kvnTexte)
			draw.RoundedBox(14, -w / 2 - 26, -h / 2 - 12, w + 52, h + 24, FOND)
			surface.SetDrawColor(TURQUOISE)
			surface.DrawRect(-w / 2 - 26, -h / 2 - 12, 6, h + 24)
			draw.SimpleText(self.kvnTexte, "KvnEnt.Passage", 0, 0, CREME, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		cam.End3D2D()
	end
end


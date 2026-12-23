-- oink.industries
-- lua source: addons/kvn_police/lua/entities/kvn_police_plot.lua









AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Plot"
ENT.Author = "Kaven RP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH

local MODELE = "models/props_junk/trafficcone001a.mdl"
local BAS = -15.2
local HAUTEUR = 30.4

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Rang")
	self:NetworkVar("Float", 0, "Pose")
	self:NetworkVar("Entity", 0, "Agent")
end

if SERVER then
	function ENT:Initialize()
		self:SetModel(MODELE)
		self:PhysicsInit(SOLID_VPHYSICS)
		self:SetMoveType(MOVETYPE_VPHYSICS)
		self:SetSolid(SOLID_VPHYSICS)
		self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
		self:DrawShadow(false)
		local ph = self:GetPhysicsObject()
		if IsValid(ph) then
			ph:SetMass(8)
			ph:Sleep()
		end
	end

	function ENT:CanProperty() return false end
	function ENT:CanTool() return false end
	return
end



local MX
local parts

local STUDIO = {
	lumieres = {
		{ pos = Vector(-40, 50, 70), diffus = 0.62, brillance = 0.8 },
		{ pos = Vector(50, -40, 30), diffus = 0.3, brillance = 0.4 },
	},
	oeil = Vector(-80, 60, 30),
	ambiant = 0.34,
}


local function tronc(L, z0, r0, z1, r1, seg)
	local pente = (r0 - r1) / (z1 - z0)
	for i = 0, seg - 1 do
		local a0, a1 = i / seg * math.pi * 2, (i + 1) / seg * math.pi * 2
		local c0, s0, c1, s1 = math.cos(a0), math.sin(a0), math.cos(a1), math.sin(a1)
		local n0 = Vector(c0, s0, pente):GetNormalized()
		local n1 = Vector(c1, s1, pente):GetNormalized()
		local nf = Vector(math.cos((a0 + a1) / 2), math.sin((a0 + a1) / 2), pente):GetNormalized()
		MX.QuadN(L, Vector(c0 * r0, s0 * r0, z0), Vector(c1 * r0, s1 * r0, z0), Vector(c1 * r1, s1 * r1, z1),
			Vector(c0 * r1, s0 * r1, z1), n0, n1, n1, n0, nf)
	end
end

local function construire()
	MX = KvnPolice.Maille
	if not (MX and MX.Lot) then return false end
	local rouge = MX.Lot(STUDIO, { 0.78, 0.07, 0.05 }, { 12, 0.25 }, 0.15)
	local blanc = MX.Lot(STUDIO, { 0.92, 0.92, 0.9 }, { 18, 0.35 }, 0.15)
	local noir = MX.Lot(STUDIO, { 0.05, 0.05, 0.055 }, { 6, 0.08 }, 0.15)
	local lampe = MX.Lot(STUDIO, { 0.95, 0.55, 0.08 }, { 30, 0.6 })

	MX.Boite(noir, Vector(0, 0, BAS + 0.9), Vector(8.4, 8.4, 0.9), 0.5)
	local z0, z1 = BAS + 1.8, BAS + HAUTEUR - 3.2
	local r0, r1 = 6.4, 1.6
	local function r(z) return r0 + (r1 - r0) * (z - z0) / (z1 - z0) end
	local coupes = { z0, z0 + 9.5, z0 + 13.5, z0 + 17.5, z0 + 20.5, z1 }
	local lots = { rouge, blanc, rouge, blanc, rouge }
	for i = 1, #lots do
		tronc(lots[i], coupes[i], r(coupes[i]), coupes[i + 1], r(coupes[i + 1]), 16)
	end
	MX.Boite(noir, Vector(0, 0, z1 + 0.6), Vector(1.9, 1.9, 0.6), 0.2)
	MX.Boite(lampe, Vector(0, 0, z1 + 2.4), Vector(1.7, 1.2, 1.3), 0.4)
	local mat = MX.Matiere("plot_k5a", MX.Bruit("plastique", 128, 210, 22))
	local uni = MX.Matiere("uni")
	parts = { { MX.Construire(rouge), mat }, { MX.Construire(blanc), mat }, { MX.Construire(noir), mat },
		{ MX.Construire(lampe), uni } }
	return true
end

local enAttente = false
local function demander()
	if parts or enAttente then return end
	enAttente = true
	hook.Add("HUDPaint", "KvnPolice_PlotConstruire", function()
		hook.Remove("HUDPaint", "KvnPolice_PlotConstruire")
		enAttente = false
		if not parts then construire() end
	end)
end

local CHUTE = 0.28
local ECART = 0.12
local CYCLE = 1.1
local matrice = Matrix()
local decale = Vector()


local function chute(self, t)
	local d = t - self:GetPose() - (self:GetRang() - 1) * ECART
	if d < 0 then return nil end
	if d >= CHUTE then return 0 end
	local f = d / CHUTE
	return 14 * math.abs(math.cos(f * math.pi * 1.5)) * (1 - f)
end

function ENT:Think()
	local t = CurTime()
	if not self.KvnPose then
		local d = t - self:GetPose() - (self:GetRang() - 1) * ECART
		if d > 1 then
			self.KvnPose = true
		elseif d >= CHUTE * 0.35 then
			self.KvnPose = true
			sound.Play("physics/plastic/plastic_box_impact_soft" .. math.random(1, 4) .. ".wav", self:GetPos(), 65, 115, 0.8)
		end
	end
	if self.KvnPose then self:SetNextClientThink(t + 1) end
	return true
end

function ENT:Draw()
	if not parts then return demander() end
	local h = chute(self, CurTime())
	if not h then return end
	decale:SetUnpacked(0, 0, h)
	matrice:SetTranslation(self:LocalToWorld(decale))
	matrice:SetAngles(self:GetAngles())
	MX.Dessiner(parts, matrice, MX.Lumiere(self:GetPos()))
end

local LUEUR = Material("sprites/light_glow02_add")
local ORANGE = Color(255, 150, 30, 255)
local haut = Vector(0, 0, BAS + HAUTEUR - 0.6)


surface.CreateFont("KvnPlotNom", { font = "Kaven Texte", size = 44, weight = 700, antialias = true, extended = true })
local nomHaut = Vector(0, 0, BAS + HAUTEUR + 10)
local NOM_BLANC, NOM_FOND = Color(255, 255, 255), Color(12, 28, 64)
local function dessinerNom(self)
	if self:GetRang() ~= 1 then return end
	local ag = self:GetAgent()
	if not IsValid(ag) or EyePos():DistToSqr(self:GetPos()) > 600 * 600 then return end
	cam.Start3D2D(self:LocalToWorld(nomHaut), Angle(0, EyeAngles().y - 90, 90), 0.07)
		draw.SimpleTextOutlined(ag:Nick(), "KvnPlotNom", 0, 0, NOM_BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 3, NOM_FOND)
	cam.End3D2D()
end


function ENT:DrawTranslucent()
	local t = CurTime()
	if not chute(self, t) then return end
	dessinerNom(self)
	local phase = (t - (self:GetRang() - 1) * ECART) % CYCLE
	if phase > 0.1 then return end
	local a = 1 - phase / 0.1
	render.SetMaterial(LUEUR)
	ORANGE.a = 255 * a
	render.DrawSprite(self:LocalToWorld(haut), 34 * a + 10, 34 * a + 10, ORANGE)
end


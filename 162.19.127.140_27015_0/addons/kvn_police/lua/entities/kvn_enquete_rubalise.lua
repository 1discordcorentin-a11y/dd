-- oink.industries
-- lua source: addons/kvn_police/lua/entities/kvn_enquete_rubalise.lua








AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Rubalise"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

function ENT:SetupDataTables()
	self:NetworkVar("Vector", 0, "BoutA")
	self:NetworkVar("Vector", 1, "BoutB")
	self:NetworkVar("Bool", 0, "PiquetA")
	self:NetworkVar("Bool", 1, "PiquetB")
	self:NetworkVar("Float", 0, "Debut")
	self:NetworkVar("String", 0, "Nom")
end


function ENT:DistanceBande(p)
	local a, b = self:GetBoutA(), self:GetBoutB()
	local ab = b - a
	local l2 = ab:LengthSqr()
	if l2 < 1 then return p:Distance(a) end
	local t = math.Clamp((p - a):Dot(ab) / l2, 0, 1)
	return p:Distance(a + ab * t)
end

if SERVER then
	function ENT:Initialize()
		self:SetModel("models/props_junk/PopCan01a.mdl")
		self:SetSolid(SOLID_NONE)
		self:SetMoveType(MOVETYPE_NONE)
		self:DrawShadow(false)
		local d = KvnPolice and KvnPolice.Enquete and KvnPolice.Enquete.Config.DureePose or 1200
		SafeRemoveEntityDelayed(self, d)
	end

	function ENT:MettreBornes() end
	return
end



local HAUT = Vector(0, 0, 1)


surface.CreateFont("KvnRubaliseNom", { font = "Kaven Texte", size = 44, weight = 700, antialias = true, extended = true })
local NOM_PORTEE = 600 * 600
local NOM_BLANC, NOM_FOND = Color(255, 255, 255), Color(12, 28, 64)
local LARGEUR = 4.2
local MOTIF = 70
local DEROULE = 0.7



local PIQUET = CreateMaterial("kvn_rubalise_piquet", "UnlitGeneric", {
	["$basetexture"] = "vgui/white", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1,
})
local PIQUET_C = Color(236, 236, 230)
local BOUT_C = Color(214, 44, 38)

function ENT:Initialize()
	self.LumiereT = 0
end


function ENT:MettreBornes()
	local a, b = self:GetBoutA(), self:GetBoutB()
	local o = self:GetPos()
	local mn = Vector(math.min(a.x, b.x), math.min(a.y, b.y), math.min(a.z, b.z)) - o - Vector(8, 8, 60)
	local mx = Vector(math.max(a.x, b.x), math.max(a.y, b.y), math.max(a.z, b.z)) - o + Vector(8, 8, 8)
	self:SetRenderBounds(mn, mx)
	self.Bornes = a.x + a.y * 3 + a.z * 7 + b.x * 11 + b.y * 13 + b.z * 17
end


local QW, QL = HAUT, 255
local function quad(pa, pb, ua, ub)
	mesh.Position(pa + QW) mesh.TexCoord(0, ua, 0) mesh.Color(QL, QL, QL, 255) mesh.AdvanceVertex()
	mesh.Position(pb + QW) mesh.TexCoord(0, ub, 0) mesh.Color(QL, QL, QL, 255) mesh.AdvanceVertex()
	mesh.Position(pb - QW) mesh.TexCoord(0, ub, 1) mesh.Color(QL, QL, QL, 255) mesh.AdvanceVertex()
	mesh.Position(pa - QW) mesh.TexCoord(0, ua, 1) mesh.Color(QL, QL, QL, 255) mesh.AdvanceVertex()
end

local function point(a, d, t, creux, onde)
	local p = a + d * t
	p.z = p.z - creux * 4 * t * (1 - t) + onde * math.sin(t * 9 + CurTime() * 2.6) * 4 * t * (1 - t)
	return p
end

local function piquet(pos)
	render.SetMaterial(PIQUET)
	render.DrawBeam(pos - HAUT * 38, pos + HAUT, 1.4, 0, 1, PIQUET_C)
	render.DrawBeam(pos - HAUT * 4, pos + HAUT * 1.2, 1.7, 0, 1, BOUT_C)
end

function ENT:DrawTranslucent()
	local en = KvnPolice and KvnPolice.Enquete
	if not en or not en.Matiere then return end
	local a, b = self:GetBoutA(), self:GetBoutB()
	if a == b then return end
	local cle = a.x + a.y * 3 + a.z * 7 + b.x * 11 + b.y * 13 + b.z * 17
	if cle ~= self.Bornes then self:MettreBornes() end


	local t = CurTime()
	if t > (self.LumiereT or 0) then
		self.LumiereT = t + 1
		local l = render.GetLightColor((a + b) * 0.5)
		local v = math.Clamp(math.max(l.x, l.y, l.z) * 1.6, 0.22, 1)
		self.Lum = math.floor(255 * v)
	end
	local lum = self.Lum or 255

	if self:GetPiquetA() then piquet(a) end
	if self:GetPiquetB() then piquet(b) end


	local droite = EyeAngles():Right()
	if (b - a):Dot(droite) < 0 then a, b = b, a end
	local d = b - a
	local long = d:Length()
	local f = math.Clamp((t - self:GetDebut()) / DEROULE, 0, 1)
	if f <= 0 then return end
	local creux = math.min(10, long * 0.018)
	local onde = 0.5


	local vue = (a + b) * 0.5 - EyePos()
	local w = vue:Cross(d)
	w:Normalize()
	if w.z < 0 then w = -w end
	if math.abs(w.z) < 0.3 then w = HAUT end
	w = w * (LARGEUR / 2)

	local n = math.max(2, math.min(14, math.ceil(long / 40)))


	local nb, u0 = 0, 0
	for k = 1, n do
		local u1 = k / n * f * long / MOTIF
		nb = nb + ((math.floor(u1 - 1e-6) > math.floor(u0)) and 2 or 1)
		u0 = u1
	end

	QW, QL = w, lum

	render.SetMaterial(en.Matiere("bande"))
	mesh.Begin(MATERIAL_QUADS, nb)
	local p0
	p0, u0 = point(a, d, 0, creux, onde), 0
	for k = 1, n do
		local tk = k / n * f
		local p1 = point(a, d, tk, creux, onde)
		local u1 = tk * long / MOTIF
		local r0 = math.floor(u0)
		if math.floor(u1 - 1e-6) > r0 then
			local pc = point(a, d, (r0 + 1) * MOTIF / long, creux, onde)
			quad(p0, pc, u0 - r0, 1)
			quad(pc, p1, 0, u1 - r0 - 1)
		else
			quad(p0, p1, u0 - r0, u1 - r0)
		end
		p0, u0 = p1, u1
	end
	mesh.End()

	local nom = self:GetNom()
	if nom ~= "" and f >= 1 and EyePos():DistToSqr((a + b) * 0.5) < NOM_PORTEE then
		local m = point(a, d, 0.5, creux, onde) + HAUT * 8
		NOM_BLANC.a, NOM_FOND.a = lum, lum
		cam.Start3D2D(m, Angle(0, EyeAngles().y - 90, 90), 0.07)
			draw.SimpleTextOutlined(nom, "KvnRubaliseNom", 0, 0, NOM_BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 3, NOM_FOND)
		cam.End3D2D()
	end
end

function ENT:Draw() end


-- oink.industries
-- lua source: addons/kvn_police/lua/entities/kvn_police_stinger.lua








AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Herse"
ENT.Author = "Kaven RP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Cellules")
	self:NetworkVar("Float", 0, "Debut")
	self:NetworkVar("Float", 1, "Repli")
	self:NetworkVar("Entity", 0, "Agent")
end

local function HS() return KvnPolice and KvnPolice.Herse end


local function bornes(n)
	local H = HS()
	local long = H.X(n) + H.PAS / 2 + 4
	return Vector(-H.BOITIER.x, -H.BRAS, -H.MARCHE * 2 - 4), Vector(long, H.BRAS, H.MARCHE * 2 + 12)
end

if SERVER then
	function ENT:Initialize()

		self:SetModel("models/hunter/blocks/cube025x025x025.mdl")
		self:SetMoveType(MOVETYPE_NONE)
		self:SetSolid(SOLID_NONE)
		self:DrawShadow(false)
		local mn, mx = bornes(self:GetCellules())
		self:SetCollisionBounds(mn, mx)
	end


	function ENT:CanProperty() return false end
	function ENT:CanTool() return false end
	return
end



local MX
local cos, rad, Clamp = math.cos, math.rad, math.Clamp


local STUDIO = {
	lumieres = {
		{ pos = Vector(-60, 80, 160), diffus = 0.62, brillance = 0.9 },
		{ pos = Vector(120, -90, 70), diffus = 0.3, brillance = 0.5 },
		{ pos = Vector(0, 0, 300), diffus = 0.22, brillance = 0.3 },
	},
	oeil = Vector(-120, 160, 110),
	ambiant = 0.32,
}

local pieces
local mats
local enAttente = false


local function bras(L, M, A, ang, centre)
	MX.Repere(L, ang, centre) MX.Repere(M, ang, centre) MX.Repere(A, ang, centre)
	local demi = HS().BRAS / 2

	MX.Boite(L, Vector(0, 0, 0.8), Vector(demi, 0.75, 0.8), 0.22)

	for _, x in ipairs({ -demi * 0.45, demi * 0.45 }) do
		MX.Boite(M, Vector(x, 0, 1.75), Vector(0.45, 0.45, 0.2), 0)
		local base, pointe = Vector(x - 0.45, 0, 1.9), Vector(x + 0.55, 0, 4.1)
		local r = 0.32
		local pas = 6
		for k = 0, pas - 1 do
			local a0, a1 = k / pas * math.pi * 2, (k + 1) / pas * math.pi * 2
			local p0 = base + Vector(0, math.cos(a0) * r, math.sin(a0) * r * 0.6)
			local p1 = base + Vector(0, math.cos(a1) * r, math.sin(a1) * r * 0.6)
			local nm = Vector(-0.4, math.cos((a0 + a1) / 2), math.sin((a0 + a1) / 2) + 0.5):GetNormalized()
			MX.Tri(M, p0, p1, pointe, nm)
		end
	end

	for _, x in ipairs({ -demi + 0.7, 0, demi - 0.7 }) do
		MX.Boite(M, Vector(x, 0, 1.65), Vector(0.38, 0.38, 0.12), 0)
	end

	MX.Boite(A, Vector(demi - 0.6, 0, 1.62), Vector(0.5, 0.78, 0.04), 0)
	MX.Boite(A, Vector(-demi + 0.6, 0, 1.62), Vector(0.5, 0.78, 0.04), 0)
	MX.Repere(L, nil, nil) MX.Repere(M, nil, nil) MX.Repere(A, nil, nil)
end


local function boitier(L, M, A, ang, centre)
	MX.Repere(L, ang, centre) MX.Repere(M, ang, centre) MX.Repere(A, ang, centre)
	local B = HS().BOITIER
	MX.Boite(L, Vector(0, 0, B.z / 2), Vector(B.x / 2, B.y / 2, B.z / 2), 0.9)
	MX.Boite(A, Vector(0, 0, B.z * 0.62), Vector(B.x / 2 + 0.03, B.y / 2 + 0.03, 0.55), 0.1)
	MX.Boite(M, Vector(0, -B.y / 2 + 1.2, B.z + 0.9), Vector(4.5, 0.45, 0.45), 0.15)
	MX.Boite(M, Vector(-4.2, -B.y / 2 + 1.2, B.z + 0.45), Vector(0.35, 0.35, 0.5), 0.1)
	MX.Boite(M, Vector(4.2, -B.y / 2 + 1.2, B.z + 0.45), Vector(0.35, 0.35, 0.5), 0.1)
	MX.Repere(L, nil, nil) MX.Repere(M, nil, nil) MX.Repere(A, nil, nil)
end

local function lots()
	return MX.Lot(STUDIO, { 0.055, 0.058, 0.062 }, { 8, 0.12 }, 0.12),
		MX.Lot(STUDIO, { 0.6, 0.62, 0.66 }, { 40, 0.8 }),
		MX.Lot(STUDIO, { 0.95, 0.72, 0.05 }, { 20, 0.35 })
end

local function liste(L, M, A)
	return { { MX.Construire(L), mats.plastique }, { MX.Construire(M), mats.uni }, { MX.Construire(A), mats.uni } }
end

local function construire()
	MX = KvnPolice.Maille
	if not (MX and MX.Lot) then return false end
	mats = {
		plastique = MX.Matiere("herse_plastique", MX.Bruit("gomme", 128, 190, 30)),
		uni = MX.Matiere("uni"),
	}
	local L, M, A = lots()
	bras(L, M, A, nil, nil)
	local partsBras = liste(L, M, A)
	L, M, A = lots()
	boitier(L, M, A, nil, nil)
	pieces = { bras = partsBras, boitier = liste(L, M, A) }
	return true
end



local function demander()
	if pieces or enAttente then return end
	enAttente = true
	hook.Add("HUDPaint", "KvnPolice_HerseConstruire", function()
		hook.Remove("HUDPaint", "KvnPolice_HerseConstruire")
		enAttente = false
		if not pieces then construire() end
	end)
end
KvnPolice.HerseMaillages = function() if not pieces then demander() end return pieces end


local function cuire(self, n, sols)
	local H = HS()
	local L, M, A = lots()
	boitier(L, M, A, Angle(0, 0, 0), Vector(0, 0, 0))
	local th = H.ANGLE_DEPLIE
	for i = 1, n do
		local c = Vector(H.X(i), 0, sols[i] or 0)
		bras(L, M, A, Angle(0, th, 0), c)
		bras(L, M, A, Angle(0, -th, 0), c + Vector(0, 0, 1.62))
	end
	self.KvnCuit = liste(L, M, A)
end

local function libererCuit(self)
	for _, p in ipairs(self.KvnCuit or {}) do
		if p[1] then p[1]:Destroy() end
	end
	self.KvnCuit = nil
end


local function sol(self)
	local n = self:GetCellules()
	if self.KvnSolN == n and self.KvnSols then return self.KvnSols end
	local H = HS()
	local pts = H.Profil(self:GetPos(), self:GetAngles().y, n)
	local sols = {}
	for i = 1, n do
		sols[i] = pts[i] and self:WorldToLocal(pts[i]).z or (sols[i - 1] or 0)
	end
	self.KvnSols, self.KvnSolN = sols, n
	return sols
end


local function hauteur(sols, n, x)
	local H = HS()
	local f = (x - H.BOITIER.x / 2) / H.PAS + 0.5
	if f <= 1 then return sols[1] or 0 end
	if f >= n then return sols[n] or 0 end
	local i = math.floor(f)
	local t = f - i
	return (sols[i] or 0) * (1 - t) + (sols[i + 1] or 0) * t
end


local function majBornes(self)
	local n = self:GetCellules()
	if self.KvnBornesN == n then return end
	self.KvnBornesN = n
	local mn, mx = bornes(math.max(n, 1))
	self:SetRenderBounds(mn - Vector(80, 80, 20), mx + Vector(0, 80, 80))
end

function ENT:Initialize()
	self.KvnSons = {}
	majBornes(self)
end

function ENT:OnRemove(miseAJour)
	if miseAJour then return end
	libererCuit(self)
end


local function phase(self, t)
	local H = HS()
	local r = self:GetRepli()
	if r > 0 then return "repli", Clamp((t - r) / H.REPLIAGE, 0, 1) end
	local d = t - self:GetDebut()
	if d < H.VOL then return "vol", Clamp(d / H.VOL, 0, 1) end
	d = d - H.VOL
	if d < H.DEPLIAGE then return "depli", d / H.DEPLIAGE end
	return "posee", 1
end



local CLICS = { "physics/metal/metal_chainlink_impact_soft1.wav", "physics/metal/metal_chainlink_impact_soft2.wav",
	"physics/metal/metal_chainlink_impact_soft3.wav" }
function ENT:Think()
	local t = CurTime()
	local ph, f = phase(self, t)
	local s = self.KvnSons
	if not s then s = {} self.KvnSons = s end

	if s.vu == nil then
		s.vu = true
		if t - self:GetDebut() > 2 then s.pose, s.fin, s.clics = true, true, 99 end
	end
	majBornes(self)
	local H = HS()
	local n = self:GetCellules()
	local dir = self:GetForward()
	if ph == "depli" or ph == "posee" then
		if not s.pose then
			s.pose = true
			sound.Play("physics/plastic/plastic_box_impact_hard" .. math.random(1, 4) .. ".wav", self:GetPos(), 70, 95, 1)
		end
		local k = math.floor(Clamp(f, 0, 1) * 5)
		while (s.clics or 0) < k do
			s.clics = (s.clics or 0) + 1
			local x = H.X(math.max(1, math.floor(n * s.clics / 5)))
			sound.Play(CLICS[math.random(#CLICS)], self:GetPos() + dir * x, 68, 100 + s.clics * 6, 0.9)
		end
		if ph == "posee" and not s.fin then
			s.fin = true
			sound.Play("physics/metal/metal_solid_impact_soft" .. math.random(1, 3) .. ".wav", self:GetPos() + dir * H.X(n), 70, 110, 1)
		end
	elseif ph == "repli" then
		if not s.repli then
			s.repli = true
			sound.Play("physics/metal/metal_chainlink_impact_soft" .. math.random(1, 3) .. ".wav", self:GetPos() + dir * H.X(n), 68, 90, 1)
			sound.Play("physics/plastic/plastic_box_impact_soft" .. math.random(1, 4) .. ".wav", self:GetPos(), 66, 100, 0.9)
		end
	end

	if ph == "posee" and s.fin then self:SetNextClientThink(t + 0.5) end
	return true
end

local matrice = Matrix()
local vpos, vang = Vector(), Angle()
local LOIN = 2000


local function dessinerA(self, parts, x, y, z, lacet, nl, pos0, ang0)
	vpos:SetUnpacked(x, y, z)
	vang:SetUnpacked(0, lacet, 0)
	local p, a = LocalToWorld(vpos, vang, pos0, ang0)
	matrice:SetTranslation(p)
	matrice:SetAngles(a)
	MX.Dessiner(parts, matrice, nl)
end

function ENT:Draw()
	local P = KvnPolice.HerseMaillages()
	if not P then return end
	local H = HS()
	local n = self:GetCellules()
	if n < 1 then return end
	local t = CurTime()
	local ph, f = phase(self, t)
	local pos0, ang0 = self:GetPos(), self:GetAngles()

	if EyePos():DistToSqr(pos0) > LOIN * LOIN then return end
	local nl = MX.Lumiere(pos0 + vector_up * 8)
	local sols = sol(self)

	if ph == "posee" then
		if not self.KvnCuit then cuire(self, n, sols) end
		matrice:SetTranslation(pos0)
		matrice:SetAngles(ang0)
		MX.Dessiner(self.KvnCuit, matrice, nl)
		return
	end

	if ph == "vol" then
		local agent = self:GetAgent()
		local depart = IsValid(agent) and (agent:GetPos() + vector_up * 38 + agent:GetForward() * 8) or pos0
		local loc = WorldToLocal(depart, angle_zero, pos0, ang0)
		local e = f
		local x, y = loc.x * (1 - e), loc.y * (1 - e)
		local z = loc.z * (1 - e) + 26 * 4 * e * (1 - e)
		dessinerA(self, P.boitier, x, y, z, (1 - e) * 120, nl, pos0, ang0)
		return
	end

	local k
	if ph == "depli" then
		k = H.SortieRessort(Clamp(f, 0, 1))
	else
		k = 1 - H.Doux(f)
	end
	local th = H.ANGLE_PLIE + (H.ANGLE_DEPLIE - H.ANGLE_PLIE) * k
	local pas = H.BRAS * cos(rad(th))

	local recul = 0
	if ph == "repli" and f > 0.75 then recul = -(f - 0.75) * 4 * 10 end
	dessinerA(self, P.boitier, recul, 0, 0, 0, nl, pos0, ang0)
	for i = 1, n do
		local x = H.BOITIER.x / 2 + (i - 0.5) * pas + recul
		local z = hauteur(sols, n, x)
		dessinerA(self, P.bras, x, 0, z, th, nl, pos0, ang0)
		dessinerA(self, P.bras, x, 0, z + 1.62, -th, nl, pos0, ang0)
	end
end


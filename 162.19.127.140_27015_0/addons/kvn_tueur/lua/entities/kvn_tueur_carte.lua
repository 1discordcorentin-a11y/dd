-- oink.industries
-- lua source: addons/kvn_tueur/lua/entities/kvn_tueur_carte.lua

















AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Carte de visite"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}
ENT.KvnTueurCarte = true

local DUREE = 90
local LARGEUR = 6
local MINS, MAXS = Vector(-3.2, -2.1, 0), Vector(3.2, 2.1, 0.6)

if SERVER then
	function ENT:Initialize()
		self:SetModel("models/hunter/plates/plate025x025.mdl")
		self:SetMoveType(MOVETYPE_NONE)
		self:SetSolid(SOLID_BBOX)
		self:SetCollisionBounds(MINS, MAXS)
		self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
		self:SetUseType(SIMPLE_USE)
		self:DrawShadow(false)
		SafeRemoveEntityDelayed(self, DUREE)
	end


	function ENT:Use(ply)
		if not (IsValid(ply) and ply:IsPlayer() and ply:Alive()) then return end
		if (ply.KvnTueurCarteT or 0) > CurTime() then return end
		ply.KvnTueurCarteT = CurTime() + 1
		if ply:EyePos():DistToSqr(self:GetPos()) > 120 * 120 then return end
		local G = KvnTueur and KvnTueur.Gadgets
		if G and G.Envoyer then G.Envoyer(ply, G.MSG.CARTE, self) end
	end

	function ENT:CanTool() return false end
	return
end



local TOILE = 300
local ECHELLE = LARGEUR / TOILE
local LOIN2 = 420 * 420
local CUITE = 512
local CUITE_V = math.Round(CUITE / 1.54) / CUITE
local PLACES = 4
local OPT_CUITE = { fixe = true, ombre = false, message = false, lum = 1 }

local places = {}
local aCuire = {}

local function place(i)
	local p = places[i]
	if p then return p end
	local nom = "kvn_tueur_carte_" .. i
	local rt = GetRenderTargetEx(nom, CUITE, CUITE, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 16, 2, IMAGE_FORMAT_BGRA8888)
	p = { rt = rt, mat = CreateMaterial(nom .. "_m", "UnlitGeneric", { ["$basetexture"] = nom, ["$vertexcolor"] = 1 }),
		prete = false, cuite = 0, vu = 0 }
	places[i] = p
	return p
end


local function cuire()
	local e = table.remove(aCuire, 1)
	if e == nil then hook.Remove("PostRenderVGUI", "KvnTueur_CarteCuite") return end
	if not IsValid(e) then return end
	e.KvnAttente = nil
	local p, d = e.KvnPlace, e.KvnCarte
	local CV = KvnTueur and KvnTueur.CarteVisite
	if not (p and p.ent == e and d and CV) then return end
	local T = KvnTueur.Teinte
	render.PushRenderTarget(p.rt)
	render.Clear(T.Carton.r, T.Carton.g, T.Carton.b, 255)
	cam.Start2D()
	CV.Dessiner(d, 0, 0, CUITE, 1, OPT_CUITE)
	cam.End2D()
	render.PopRenderTarget()
	p.prete, p.cuite = true, RealTime()
end

local function demander(e)
	if e.KvnAttente then return end
	e.KvnAttente = true
	aCuire[#aCuire + 1] = e
	hook.Add("PostRenderVGUI", "KvnTueur_CarteCuite", cuire)
end


hook.Add("KvnTueur_PolicesRefaites", "KvnTueur_CarteCuite", function()
	for _, p in pairs(places) do
		if IsValid(p.ent) then p.prete = false demander(p.ent) end
	end
end)


function ENT:Place()
	local t = RealTime()
	local p = self.KvnPlace
	if p and p.ent == self then
		p.vu = t
		if p.prete and t - p.cuite > 10 then demander(self) end
		return p
	end
	local choix
	for i = 1, PLACES do
		local q = place(i)
		if not IsValid(q.ent) then choix = q break end
		if t - q.vu > 1 and (not choix or q.vu < choix.vu) then choix = q end
	end
	if not choix then return nil end
	if IsValid(choix.ent) then choix.ent.KvnPlace = nil end
	choix.ent, choix.prete, choix.vu = self, false, t
	self.KvnPlace = choix
	demander(self)
	return choix
end

function ENT:OnRemove()
	local p = self.KvnPlace
	if p and p.ent == self then p.ent, p.prete = nil, false end
end


function ENT:Relire()
	local t = RealTime()
	if (self.KvnRelu or 0) > t then return end
	self.KvnRelu = t + 0.5
	local CV = KvnTueur and KvnTueur.CarteVisite
	if not CV then return end
	local code, grade = self:GetNW2String("kvn_code", ""), self:GetNW2String("kvn_grade", "")
	if not self.KvnCarte or code ~= self.KvnCode or grade ~= self.KvnGrade then
		self.KvnCode, self.KvnGrade = code, grade
		self.KvnCarte = code ~= "" and CV.Nouvelle(code, grade, "") or nil
		if self.KvnCarte then

			CV.Preparer(self.KvnCarte, true, CUITE / CV.LARGEUR)
			CV.Preparer(CV.Nouvelle(code, grade, self:GetNW2String("kvn_message", "")), false)
			local p = self.KvnPlace
			if p and p.ent == self then p.prete = false demander(self) end
		end
	end
	self.KvnOpt = self.KvnOpt or { fixe = true, ombre = false, message = false, lum = 1 }
	local l = render.GetLightColor(self:GetPos() + self:GetUp() * 2)
	self.KvnOpt.lum = math.Clamp(0.3 + (l.x + l.y + l.z) * 1.2, 0.3, 1)
end

function ENT:Draw()
	local pos = self:GetPos()
	if EyePos():DistToSqr(pos) > LOIN2 then return end
	self:Relire()
	local d = self.KvnCarte
	if not d then return end
	local haut = self:GetUp()
	pos.x, pos.y, pos.z = pos.x + haut.x * 0.08, pos.y + haut.y * 0.08, pos.z + haut.z * 0.08
	local hp = TOILE / KvnTueur.CarteVisite.RAPPORT
	local p = self:Place()
	cam.Start3D2D(pos, self:GetAngles(), ECHELLE)
	if p and p.prete then
		local l = 255 * self.KvnOpt.lum
		surface.SetMaterial(p.mat)
		surface.SetDrawColor(l, l, l, 255)
		surface.DrawTexturedRectUV(-TOILE / 2, -hp / 2, TOILE, hp, 0, 0, 1, CUITE_V)
	else
		KvnTueur.CarteVisite.Dessiner(d, -TOILE / 2, -hp / 2, TOILE, 1, self.KvnOpt)
	end
	cam.End3D2D()
end


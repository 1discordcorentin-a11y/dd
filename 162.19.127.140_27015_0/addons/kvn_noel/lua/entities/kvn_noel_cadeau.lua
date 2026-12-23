-- oink.industries
-- lua source: addons/kvn_noel/lua/entities/kvn_noel_cadeau.lua







AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Cadeau de Noël"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}
ENT.KavenNePasSupprimer = true

local MIN, MAX = Vector(-12, -12, 0), Vector(12, 12, 20)

if SERVER then
	function ENT:Initialize()
		self:SetModel("models/hunter/blocks/cube025x025x025.mdl")
		self:DrawShadow(false)
		self:SetMoveType(MOVETYPE_NONE)
		self:SetSolid(SOLID_BBOX)
		self:SetCollisionBounds(MIN, MAX)
		self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
		self:SetUseType(SIMPLE_USE)
	end

	function ENT:Use(ply)
		if KVN_NOEL and KVN_NOEL.PrendreCadeau and IsValid(ply) and ply:IsPlayer() then KVN_NOEL.PrendreCadeau(ply, self) end
	end

	function ENT:OnTakeDamage() end
	function ENT:CanTool() return false end
	return
end



local LUEUR = Material("sprites/light_glow02_add")
local OR_CHAUD = Color(255, 206, 120)
local OR_PALE = Color(255, 236, 190)
local PROCHE2 = 700 * 700
local SON_D2 = 420 * 420
local TMP, TMP2 = Vector(), Vector()

local presentModele, presentSon
local function modeleVoulu(n)
	local C = KVN_NOEL and KVN_NOEL.Cadeaux
	if not C then return "models/props_junk/cardboard_box004a.mdl", false end
	local m = C.Modeles[KVN_NOEL.PapierDe(n)]
	if presentModele == nil then presentModele = file.Exists(C.Modeles[1], "GAME") end
	return presentModele and m or C.ModeleSecours, presentModele
end

function ENT:Initialize()
	self:SetRenderBounds(MIN - Vector(8, 8, 0), MAX + Vector(8, 8, 24))
	self.kvnPhase = (self:EntIndex() % 17) * 0.37
	self.kvnSon = CurTime() + math.Rand(2, 6)
	if KVN_NOEL and KVN_NOEL.CadeauVu then KVN_NOEL.CadeauVu(self, true) end
end

function ENT:OnRemove(fullUpdate)
	if IsValid(self.kvnModele) then self.kvnModele:Remove() end
	if KVN_NOEL and KVN_NOEL.CadeauVu then KVN_NOEL.CadeauVu(self, false, fullUpdate) end
end

local function modele(ent)
	if IsValid(ent.kvnModele) then return ent.kvnModele end
	local chemin, vrai = modeleVoulu(ent:EntIndex())
	local m = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
	if not IsValid(m) then return nil end
	m:SetNoDraw(true)
	if not vrai then m:SetModelScale(0.55, 0) end
	ent.kvnModele, ent.kvnVrai = m, vrai
	return m
end

function ENT:Draw()
	if self.kvnOuvert then return end
	local m = modele(self)
	if not IsValid(m) then return end
	m:SetPos(self:GetPos())
	m:SetAngles(self:GetAngles())
	if self.kvnVrai then
		m:DrawModel()
	else

		render.SetColorModulation(0.85, 0.12, 0.14)
		TMP:Set(self:GetPos())
		TMP.z = TMP.z + 6
		m:SetPos(TMP)
		m:DrawModel()
		render.SetColorModulation(1, 1, 1)
	end
end



function ENT:DrawTranslucent()
	if self.kvnOuvert then return end
	local pos = self:GetPos()
	local d2 = EyePos():DistToSqr(pos)
	if d2 > PROCHE2 then return end
	local t = CurTime() + self.kvnPhase
	local fondu = 1 - math.Clamp((d2 - 300 * 300) / (PROCHE2 - 300 * 300), 0, 1)
	render.SetMaterial(LUEUR)
	local bx, by, bz = pos.x, pos.y, pos.z + 22
	OR_CHAUD.a = 26 * fondu
	TMP:SetUnpacked(pos.x, pos.y, pos.z + 10)
	render.DrawSprite(TMP, 46, 46, OR_CHAUD)
	for i = 0, 2 do
		local ph = t * 1.3 + i * 2.1
		local k = math.max(0, math.sin(ph)) ^ 8
		if k > 0.02 then
			local a = i * 2.094 + math.floor(ph / (2 * math.pi)) * 1.7
			TMP2:SetUnpacked(bx + math.cos(a) * 9, by + math.sin(a) * 9, bz + (i - 1) * 4)
			OR_PALE.a = 255 * k * fondu
			local s = 4 + 9 * k
			render.DrawSprite(TMP2, s, s, OR_PALE)
		end
	end

	if d2 < SON_D2 and CurTime() > self.kvnSon then
		self.kvnSon = CurTime() + math.Rand(7, 11)
		local C = KVN_NOEL and KVN_NOEL.Cadeaux
		if C then
			if presentSon == nil then presentSon = file.Exists("sound/" .. C.SonScintille, "GAME") end
			if presentSon then sound.Play(C.SonScintille, Vector(bx, by, bz), 50, math.random(96, 104), 0.35) end
		end
	end
end


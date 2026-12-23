-- oink.industries
-- lua source: addons/kvn_gangs/lua/entities/kvn_gangs_mallette.lua



AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Mallette"
ENT.Author = "Kaven RP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true

local REPLI = "models/props_c17/suitcase_passenger_physics.mdl"

local function modele()
	local m = KvnGangs and KvnGangs.Config and KvnGangs.Config.Mallette and KvnGangs.Config.Mallette.Modele
	if isstring(m) and util.IsValidModel(m) then return m end
	return REPLI
end

if SERVER then
	function ENT:Initialize()
		self:SetModel(modele())
		self:PhysicsInit(SOLID_VPHYSICS)
		self:SetMoveType(MOVETYPE_VPHYSICS)
		self:SetSolid(SOLID_VPHYSICS)

		self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
		self:SetUseType(SIMPLE_USE)
		local phys = self:GetPhysicsObject()
		if IsValid(phys) then
			phys:EnableMotion(false)
			phys:Sleep()
		end
	end

	function ENT:Use(ply)
		if not (IsValid(ply) and ply:IsPlayer()) then return end
		if (ply.KvnMalletteUseA or 0) > CurTime() then return end
		ply.KvnMalletteUseA = CurTime() + 0.5
		local M = KvnGangs and KvnGangs.Mallette
		if not (M and M.Ramasser) then return end
		local ok, raison = M.Ramasser(ply, self)
		if not ok and raison then KvnGangs.Notifier(ply, "info", raison, { label = "Mallette" }) end
	end

	function ENT:OnTakeDamage() end
	return
end



local MAT_FAISCEAU = Material("trails/laser")
local MAT_LUEUR = Material("sprites/light_glow02_add")
local OR = Color(255, 209, 102)
local OR_DOUX = Color(255, 196, 80)
local ENCRE = Color(10, 31, 38, 215)
local CRAIE = Color(244, 247, 243)
local HAUT = 520
local PORTEE_E = 150

surface.CreateFont("KvnGangs.MalletteE", { font = "Kaven Texte Fort", size = 40, weight = 400, antialias = true, extended = true })

local HAUT_V, BAS_V, LUEUR_V, POS_E, ANG_E = Vector(0, 0, 0), Vector(0, 0, 0), Vector(0, 0, 0), Vector(0, 0, 0), Angle(0, 0, 0)
local COUL = Color(255, 209, 102, 255)

function ENT:Initialize()
	self:SetRenderBounds(Vector(-24, -24, -8), Vector(24, 24, HAUT + 20))
end

function ENT:Draw()
	self:DrawModel()
end

local function portee()
	local C = KvnGangs and KvnGangs.Config and KvnGangs.Config.Mallette
	return C and C.PorteeFaisceau or 2600
end

function ENT:DrawTranslucent()
	local pos = self:GetPos()
	local d = EyePos():Distance(pos)
	local p = portee()
	if d > p then return end

	local a = math.Clamp((p - d) / (p * 0.35), 0, 1)
	local bat = 0.75 + 0.25 * math.sin(CurTime() * 2.2 + self:EntIndex())
	COUL.r, COUL.g, COUL.b, COUL.a = OR.r, OR.g, OR.b, math.floor(200 * a * bat)
	BAS_V:SetUnpacked(pos.x, pos.y, pos.z + 4)
	HAUT_V:SetUnpacked(pos.x, pos.y, pos.z + HAUT)
	render.SetMaterial(MAT_FAISCEAU)
	render.DrawBeam(BAS_V, HAUT_V, 18, 0, 1, COUL)
	COUL.a = math.floor(110 * a * bat)
	render.SetMaterial(MAT_LUEUR)
	render.DrawBeam(BAS_V, HAUT_V, 70, 0, 1, COUL)
	COUL.r, COUL.g, COUL.b, COUL.a = OR_DOUX.r, OR_DOUX.g, OR_DOUX.b, math.floor(230 * a)
	LUEUR_V:SetUnpacked(pos.x, pos.y, pos.z + 12)
	render.DrawSprite(LUEUR_V, 64 * bat, 64 * bat, COUL)

	if d > PORTEE_E then return end
	local txt = "E · Prendre la mallette"
	surface.SetFont("KvnGangs.MalletteE")
	local l = surface.GetTextSize(txt) + 56
	POS_E:SetUnpacked(pos.x, pos.y, pos.z + 34)
	ANG_E:SetUnpacked(0, EyeAngles().y - 90, 90)
	cam.Start3D2D(POS_E, ANG_E, 0.05)
		draw.RoundedBox(24, -l / 2, -32, l, 64, ENCRE)
		draw.SimpleText(txt, "KvnGangs.MalletteE", 0, 0, CRAIE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end


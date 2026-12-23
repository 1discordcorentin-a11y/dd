-- oink.industries
-- lua source: addons/kvn_tueur/lua/weapons/kvn_tueur_mallette.lua









AddCSLuaFile()

SWEP.PrintName = "Mallette"
SWEP.Author = "Kaven RP"
SWEP.Instructions = "Clic gauche tenu : monter ou ranger le fusil"
SWEP.Category = "Kaven RP"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 3
SWEP.SlotPos = 7
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.ViewModelFOV = 54
SWEP.UseHands = false
SWEP.WorldModel = "models/weapons/w_bugbait.mdl"
SWEP.HoldType = "normal"
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.m_bPlayPickupSound = false
SWEP.KvnTueurMallette = true

local C = KvnTueur and KvnTueur.Config or {}
local MONTER, RANGER = 1, 2

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "Debut")
	self:NetworkVar("Int", 0, "Mode")
end

function SWEP:Initialize() self:SetHoldType(self.HoldType) end
function SWEP:Deploy() self:SetHoldType(self.HoldType) self:SetMode(0) return true end
function SWEP:Holster() self:SetMode(0) return true end
function SWEP:PrimaryAttack() self:SetNextPrimaryFire(CurTime() + 0.2) end
function SWEP:SecondaryAttack() end
function SWEP:Reload() end


local function posture(ply)
	if not ply:OnGround() then return false end
	if ply:Crouching() then return true end
	local v = ply:GetVelocity()
	return v.x * v.x + v.y * v.y < 144
end

function SWEP:Duree(mode)
	return mode == MONTER and C.TempsMontage or C.TempsDemontage
end

function SWEP:Fraction()
	local mode = self:GetMode()
	if mode == 0 then return 0 end
	return math.Clamp((CurTime() - self:GetDebut()) / self:Duree(mode), 0, 1)
end

if SERVER then


	local SONS = {
		[MONTER] = {
			{ 0.00, "weapons/shotgun/shotgun_empty.wav", 100, 0.6 },
			{ 0.06, "weapons/shotgun/shotgun_empty.wav", 108, 0.7 },
			{ 0.12, "items/ammocrate_open.wav", 115, 0.45 },
			{ 0.34, "weapons/ar2/ar2_reload_rotate.wav", 90, 0.5 },
			{ 0.54, "weapons/smg1/switch_single.wav", 80, 0.6 },
			{ 0.72, "weapons/ar2/ar2_reload_push.wav", 85, 0.55 },
			{ 0.92, "weapons/shotgun/shotgun_cock.wav", 92, 0.5 },
		},
		[RANGER] = {
			{ 0.00, "weapons/ar2/ar2_reload_rotate.wav", 95, 0.5 },
			{ 0.38, "weapons/smg1/switch_single.wav", 80, 0.6 },
			{ 0.74, "items/ammocrate_close.wav", 108, 0.55 },
			{ 0.88, "weapons/shotgun/shotgun_empty.wav", 92, 0.55 },
			{ 0.95, "weapons/shotgun/shotgun_empty.wav", 96, 0.55 },
		},
	}

	local function dire(ply, texte)
		if KvnTueur.Notifier then KvnTueur.Notifier(ply, "erreur", texte) end
	end

	function SWEP:Arreter()
		if self:GetMode() ~= 0 then self:SetMode(0) end
		self.KvnEtape = nil
	end

	function SWEP:Think()
		local ply = self:GetOwner()
		if not IsValid(ply) then return end
		local G = KvnTueur.Gadgets
		local tenu = ply:KeyDown(IN_ATTACK)
		if not tenu then self.KvnAttendre = nil end
		local mode = self:GetMode()
		if mode == 0 then
			if not tenu or self.KvnAttendre or not G then return end
			self.KvnAttendre = true
			local ok, msg = G.Peut(ply)
			if not ok then if msg then dire(ply, msg) end return end
			if not posture(ply) then dire(ply, "Accroupis-toi ou arrête-toi pour ouvrir la mallette.") return end
			local monte = G.AWPDe(ply) ~= nil
			if not monte then
				if not weapons.GetStored(C.AWP) then dire(ply, "Le fusil n'est pas disponible sur ce serveur.") return end
				if ply:HasWeapon(C.AWP) then dire(ply, "Tu portes déjà un fusil de précision.") return end
			end
			self:SetMode(monte and RANGER or MONTER)
			self:SetDebut(CurTime())
			self.KvnEtape = 1
			self.KvnAttendre = nil
			return
		end

		if not tenu or not posture(ply) or not G or not G.Peut(ply) then
			self:Arreter()
			self.KvnAttendre = true
			ply:EmitSound("physics/plastic/plastic_box_impact_soft2.wav", 55, 110, 0.35)
			return
		end
		local f = self:Fraction()
		local sons = SONS[mode]
		local e = self.KvnEtape or 1
		while sons[e] and f >= sons[e][1] do
			local s = sons[e]
			ply:EmitSound(s[2], 60, s[3], s[4])
			e = e + 1
		end
		self.KvnEtape = e
		if f >= 1 then
			self:Arreter()
			self.KvnAttendre = true
			local ok, msg
			if mode == MONTER then ok, msg = G.MonterAWP(ply) else ok, msg = G.RangerAWP(ply) end
			if not ok and msg then dire(ply, msg) end
		end
	end

	function SWEP:Holster()
		self:Arreter()
		return true
	end
	return
end





local MODELE, REPLI = "models/sterling/ubs_briefcase.mdl", "models/props_c17/briefcase001a.mdl"
local FORMAT = {
	poignee = { pos = Vector(10.8, 0, 1.3), ang = Angle(0, 90, 90) },
	demiEpaisseur = 3.7,
}
local PENDRE_BAS, PENDRE_AVANT = 1.6, 0.6

local HL = Matrix()
HL:SetTranslation(FORMAT.poignee.pos)
HL:SetAngles(FORMAT.poignee.ang)
local HL_INV = HL:GetInverse()
local MAT, ANG = Matrix(), Angle()

local function modele()
	local m = KvnTueur.MalletteMdl
	if IsValid(m) then return m end


	local chemin = file.Exists(MODELE, "GAME") and MODELE or REPLI
	m = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
	if not IsValid(m) then return nil end
	m:SetNoDraw(true)
	m.KvnSeq = m:LookupSequence("open") or -1
	m.KvnSterling = chemin == MODELE

	local M = KvnMallette
	if m.KvnSterling and M and isfunction(M.Habiller) and M.Formats and M.Formats.courte then
		pcall(M.Habiller, m, M.Formats.courte)
		m.KvnHabille = true
	end
	KvnTueur.MalletteMdl = m
	return m
end

local function dessiner(m, pos, ang, ouverture, flags)
	m:SetPos(pos)
	m:SetAngles(ang)
	if m.KvnSeq and m.KvnSeq >= 0 then
		if m:GetSequence() ~= m.KvnSeq then m:SetSequence(m.KvnSeq) end
		m:SetCycle(ouverture)
		m:SetPlaybackRate(0)
	end
	m:SetupBones()
	if m.KvnHabille then
		m:DrawModel(flags)
	else
		render.SetColorModulation(0.42, 0.44, 0.48)
		m:DrawModel(flags)
		render.SetColorModulation(1, 1, 1)
	end
end


local function ouverture(mode, f)
	if mode == MONTER then
		local k = math.Clamp((f - 0.08) / 0.22, 0, 1)
		return 1 - (1 - k) ^ 3
	end
	if f < 0.7 then return 1 end
	local k = math.Clamp((f - 0.7) / 0.2, 0, 1)
	return 1 - k * k
end


function SWEP:DessinerAuSol(ply, flags)
	local m = modele()
	if not m then return end
	local lacet = ply:GetRenderAngles().y
	local avant = Angle(0, lacet, 0):Forward()
	local pos = ply:GetPos() + avant * 20
	pos.z = pos.z + FORMAT.demiEpaisseur

	dessiner(m, pos, Angle(0, lacet + 180, 0), m.KvnSterling and ouverture(self:GetMode(), self:Fraction()) or 0, flags)
end


function SWEP:DrawWorldModel(flags)
	local ply = self:GetOwner()
	if not IsValid(ply) then return end
	if self:GetMode() ~= 0 then self:DessinerAuSol(ply, flags) return end
	local b = ply:LookupBone("ValveBiped.Bip01_R_Hand")
	local mat = b and ply:GetBoneMatrix(b)
	if not mat then return end
	local m = modele()
	if not m then return end
	local lacet = ply:GetRenderAngles().y
	local v = ply:GetVelocity()
	local ar = math.rad(lacet)
	local fx, fy = math.cos(ar), math.sin(ar)
	local cible = math.Clamp(-(v.x * fx + v.y * fy) / 30, -9, 9) + math.sin(CurTime() * 7.5) * math.min(v:Length2D() / 200, 1) * 3
	local s = self.KvnBalance or 0
	s = Lerp(math.min(FrameTime() * 6, 1), s, cible)
	self.KvnBalance = s
	local p = mat:GetTranslation()
	p.x, p.y, p.z = p.x + fx * PENDRE_AVANT, p.y + fy * PENDRE_AVANT, p.z - PENDRE_BAS
	if not m.KvnSterling then
		p.z = p.z - 8
		ANG.p, ANG.y, ANG.r = s, lacet + 90, 0
		dessiner(m, p, ANG, 0, flags)
		return
	end
	MAT:Identity()
	MAT:SetTranslation(p)
	ANG.p, ANG.y, ANG.r = s, lacet, 0
	MAT:SetAngles(ANG)
	MAT:Mul(HL_INV)
	dessiner(m, MAT:GetTranslation(), MAT:GetAngles(), 0, flags)
end

function SWEP:DrawWorldModelTranslucent() end


function SWEP:PreDrawViewModel() return true end

hook.Add("PostDrawOpaqueRenderables", "KvnTueur_Mallette", function(profondeur, ciel)
	if profondeur or ciel then return end
	local ply = LocalPlayer()
	if not IsValid(ply) or ply:ShouldDrawLocalPlayer() then return end
	local w = ply:GetActiveWeapon()
	if not (IsValid(w) and w.KvnTueurMallette and w:GetMode() ~= 0) then return end
	w:DessinerAuSol(ply)
end)

function SWEP:DrawHUD()
	local GC = KvnTueur.GadgetsCl
	if not GC then return end
	local mode = self:GetMode()
	if mode ~= 0 then
		local f = self:Fraction()
		GC.Barre(f, mode == MONTER and "Montage du fusil" or "Rangement du fusil", (1 - f) * self:Duree(mode), false)
		return
	end
	local w = LocalPlayer():GetWeapon(C.AWP)
	local monte = IsValid(w)
	GC.Invite("Clic gauche tenu", monte and "Ranger le fusil" or "Monter le fusil", "Accroupi ou immobile", true)
end


-- oink.industries
-- lua source: addons/kvn_police/lua/weapons/kvn_enquete_kit.lua













AddCSLuaFile()

SWEP.PrintName = "Mallette PTS"
SWEP.Author = "Kaven RP"
SWEP.Instructions = "Clic gauche : agir · Clic droit : outil · R : dossier"
SWEP.Category = "Kaven RP"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 4
SWEP.SlotPos = 10
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.ViewModelFOV = 54
SWEP.UseHands = false
SWEP.WorldModel = ""
SWEP.HoldType = "slam"
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.m_bPlayPickupSound = false

local function E() return KvnPolice and KvnPolice.Enquete end

function SWEP:SetupDataTables()
	self:NetworkVar("Int", 0, "Mode")
	self:NetworkVar("Float", 0, "Fin")
	self:NetworkVar("Bool", 0, "AEnCours")
	self:NetworkVar("Vector", 0, "PointA")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
	self:SetMode(1)
end

function SWEP:Deploy()
	self:SetFin(0)
	return true
end

function SWEP:Holster()
	self:SetFin(0)
	self:SetAEnCours(false)
	return true
end

function SWEP:PreDrawViewModel() return true end

local function trace(ply, dist)
	local yeux = ply:EyePos()
	return util.TraceLine({ start = yeux, endpos = yeux + ply:GetAimVector() * dist, filter = ply, mask = MASK_SOLID })
end

local function dire(ply, t)
	if SERVER and KvnPolice.Indice then KvnPolice.Indice(ply, t) end
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.3)
	if CLIENT then return end
	local ply, en = self:GetOwner(), E()
	if not IsValid(ply) or not en then return end
	if not en.PeutEnqueter(ply) then return dire(ply, "Réservé à la gendarmerie en service.") end
	local mode = en.Modes[self:GetMode()] or "prelever"

	if mode == "prelever" then
		local cible = en.Cible(ply)
		if not cible then return dire(ply, "Rien à prélever ici.") end
		self.Cible = cible
		self:SetFin(CurTime() + en.Config.DureePrelever)
		ply:EmitSound("physics/cardboard/cardboard_box_impact_soft" .. math.random(1, 3) .. ".wav", 60, 120)
		return
	end

	local tr = trace(ply, mode == "rubalise" and 320 or 200)
	if not tr.Hit then return dire(ply, "Trop loin.") end
	if en.Reprendre(ply, tr.HitPos) then
		ply:EmitSound("physics/plastic/plastic_box_impact_soft1.wav", 60)
		return dire(ply, mode == "plot" and "Plot repris." or "Repris.")
	end

	if mode == "plot" then
		if tr.HitNormal.z < 0.6 then return dire(ply, "Un plot se pose au sol.") end
		local e, raison = en.PoserPlot(ply, tr.HitPos, ply:EyeAngles().y + 180)
		if not e then return dire(ply, raison or "Impossible ici.") end
		ply:EmitSound("physics/plastic/plastic_box_impact_soft" .. math.random(1, 4) .. ".wav", 65)
		return dire(ply, "Plot n° " .. e:GetNumero() .. " posé.")
	end


	local sol = tr.HitNormal.z > 0.6
	local p = sol and (tr.HitPos + Vector(0, 0, 38)) or (tr.HitPos + tr.HitNormal * 1.5)
	if not self:GetAEnCours() then
		self:SetPointA(p)
		self:SetAEnCours(true)
		self.PiquetA = sol
		ply:EmitSound("physics/cardboard/cardboard_box_impact_soft1.wav", 55, 140)
		return dire(ply, "Premier bout posé : vise le second.")
	end
	local e, raison = en.PoserRubalise(ply, self:GetPointA(), p, self.PiquetA, sol)
	if not e then return dire(ply, raison or "Impossible ici.") end
	self:SetAEnCours(false)
	ply:EmitSound("physics/cardboard/cardboard_box_scrape_smooth_loop1.wav", 55, 160)
	timer.Simple(0.6, function() if IsValid(ply) then ply:StopSound("physics/cardboard/cardboard_box_scrape_smooth_loop1.wav") end end)
	dire(ply, "Rubalise posée.")
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.25)
	local en = E()
	if not en then return end
	self:SetMode(self:GetMode() % #en.Modes + 1)
	self:SetFin(0)
	self:SetAEnCours(false)
	if CLIENT and IsFirstTimePredicted() then surface.PlaySound("buttons/lightswitch2.wav") end
end

function SWEP:Reload()
	if SERVER then return end
	if not IsFirstTimePredicted() or (self.DossierT or 0) > RealTime() then return end
	self.DossierT = RealTime() + 0.6
	local en = E()
	if en and en.OuvrirDossier then en.OuvrirDossier() end
end

function SWEP:Think()
	if CLIENT then return end
	local fin = self:GetFin()
	if fin <= 0 then return end
	local ply, en = self:GetOwner(), E()
	if not IsValid(ply) or not en then return end
	if not ply:KeyDown(IN_ATTACK) then
		self:SetFin(0)
		return
	end
	if CurTime() < fin then return end
	self:SetFin(0)

	local c = en.Cible(ply)
	local avant = self.Cible
	self.Cible = nil
	if not c or not avant or (c.indice and (not avant.indice or c.indice.id ~= avant.indice.id)) or (c.ent and c.ent ~= avant.ent) then
		return dire(ply, "Garde l'indice en visée pendant le prélèvement.")
	end
	local s, raison = en.Prelever(ply, c)
	if not s then return dire(ply, raison) end
	ply:EmitSound("physics/plastic/plastic_barrel_impact_soft" .. math.random(1, 3) .. ".wav", 60, 130)
	dire(ply, "Scellé n° " .. s.n .. " : " .. s.titre .. " (" .. #(ply.KvnEnqPoche or {}) .. "/" .. en.Config.PocheMax .. ").")
end

if SERVER then return end



local FOND = Color(10, 16, 30, 215)
local ACTIF = Color(255, 205, 40, 255)
local TEXTE = Color(232, 236, 244, 255)
local DOUX = Color(150, 163, 188, 255)
local BARRE = Color(255, 205, 40, 255)
local VIDE = Color(255, 255, 255, 30)
local OMBRE = Color(0, 0, 0, 200)
local AIDE = {
	prelever = "Vise un indice et tiens le clic gauche  ·  R : dossier",
	plot = "Clic gauche au sol : poser  ·  sur un plot : le reprendre",
	rubalise = "Clic gauche : un bout, puis l'autre  ·  sur une bande : la reprendre",
}

function SWEP:DrawHUD()
	local en = E()
	if not en then return end
	local s = math.max(0.72, math.min(ScrW() / 1920, ScrH() / 1080))
	local cx, cy = ScrW() / 2, ScrH() / 2
	local mode = en.Modes[self:GetMode()] or "prelever"


	surface.SetDrawColor(OMBRE)
	surface.DrawRect(cx - 2, cy - 2, 4, 4)
	surface.SetDrawColor(ACTIF)
	surface.DrawRect(cx - 1, cy - 1, 2, 2)


	local fin = self:GetFin()
	if fin > 0 then
		local d = en.Config.DureePrelever
		local f = math.Clamp(1 - (fin - CurTime()) / d, 0, 1)
		local w = math.floor(220 * s)
		draw.RoundedBox(3, cx - w / 2, cy + 40 * s, w, 8 * s, VIDE)
		draw.RoundedBox(3, cx - w / 2, cy + 40 * s, w * f, 8 * s, BARRE)
		draw.SimpleTextOutlined("Prélèvement…", en.Police("gras", 16 * s), cx, cy + 58 * s, TEXTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, OMBRE)
	end


	if mode == "rubalise" and self:GetAEnCours() then
		local a = self:GetPointA():ToScreen()
		if a.visible then
			surface.SetDrawColor(ACTIF)
			surface.DrawLine(a.x, a.y, cx, cy)
			surface.DrawRect(a.x - 3, a.y - 3, 6, 6)
		end
	end


	local bw, bh = math.floor(560 * s), math.floor(74 * s)
	local bx, by = math.floor(cx - bw / 2), math.floor(ScrH() - bh - 120 * s)
	draw.RoundedBox(math.floor(8 * s), bx, by, bw, bh, FOND)
	local n = #en.Modes
	local cw = bw / n
	for k, m in ipairs(en.Modes) do
		local actif = m == mode
		local x = bx + (k - 1) * cw
		if actif then
			surface.SetDrawColor(ACTIF)
			surface.DrawRect(x + 14 * s, by + 6 * s, cw - 28 * s, 3 * s)
		end
		draw.SimpleText(en.NomsModes[m], en.Police(actif and "gras" or "fort", 17 * s), x + cw / 2, by + 26 * s, actif and TEXTE or DOUX, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	draw.SimpleText(AIDE[mode], en.Police("texte", 14 * s), cx, by + 54 * s, DOUX, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end


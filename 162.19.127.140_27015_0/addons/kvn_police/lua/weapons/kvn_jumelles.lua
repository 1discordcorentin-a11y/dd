-- oink.industries
-- lua source: addons/kvn_police/lua/weapons/kvn_jumelles.lua













AddCSLuaFile()

SWEP.PrintName = "Jumelles"
SWEP.Author = "Kaven RP"
SWEP.Instructions = "Clic droit : regarder · Molette : zoom"
SWEP.Category = "Kaven RP"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 4
SWEP.SlotPos = 9
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.ViewModelFOV = 54
SWEP.UseHands = false
SWEP.WorldModel = ""
SWEP.HoldType = "normal"
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.m_bPlayPickupSound = false

local FOV_MIN, FOV_MAX, FOV_DEFAUT = 5, 40, 18
local PAS = 1.25
local FOV_REFERENCE = 75

function SWEP:SetupDataTables()
	self:NetworkVar("Bool", 0, "Vise")
end

local function viser(self, oui)
	self:SetVise(oui)
	self:SetHoldType(oui and "camera" or "normal")
end

function SWEP:Initialize()
	self:SetHoldType("normal")
end

function SWEP:Deploy()
	viser(self, false)
	return true
end

function SWEP:Holster()
	viser(self, false)
	return true
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.5)
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.3)
	local oui = not self:GetVise()
	viser(self, oui)
	if CLIENT and IsFirstTimePredicted() then self:EmitSound("buttons/lightswitch2.wav", 40, oui and 125 or 100, 0.35) end
end

function SWEP:Reload() end


function SWEP:VeutMolette()
	return self:GetVise()
end

if SERVER then return end



local fov = FOV_DEFAUT
local texteZoom

local function grossissement()
	return math.tan(math.rad(FOV_REFERENCE / 2)) / math.tan(math.rad(fov / 2))
end

local function majTexte()
	texteZoom = "Zoom x" .. math.floor(grossissement() + 0.5)
end
majTexte()

local function regler(sens)
	local avant = fov
	fov = math.Clamp(sens > 0 and fov * PAS or fov / PAS, FOV_MIN, FOV_MAX)
	if fov ~= avant then
		majTexte()
		surface.PlaySound("buttons/lightswitch2.wav")
	end
end

function SWEP:TranslateFOV(actuel)
	if self:GetVise() then return math.min(actuel, fov) end
	return actuel
end

function SWEP:AdjustMouseSensitivity()
	if self:GetVise() then return fov / FOV_REFERENCE end
end

function SWEP:PreDrawViewModel()
	return true
end

function SWEP:DrawWorldModel() end


hook.Add("PlayerBindPress", "kvn_jumelles", function(ply, bind, presse)
	local w = IsValid(ply) and ply:GetActiveWeapon()
	if not (IsValid(w) and w:GetClass() == "kvn_jumelles" and w:GetVise()) then return end
	if string.find(bind, "invprev", 1, true) then
		if presse then regler(-1) end
		return true
	end
	if string.find(bind, "invnext", 1, true) then
		if presse then regler(1) end
		return true
	end
end)


local cercles, pourL, pourH
local function construire(L, H)
	local r = H * 0.44
	local cy = H / 2
	local ecart = r * 0.62
	local function cercle(cx)
		local p = {}
		for i = 0, 71 do
			local a = i / 72 * math.pi * 2
			p[#p + 1] = { x = cx + math.cos(a) * r, y = cy + math.sin(a) * r }
		end
		return p
	end
	cercles = { cercle(L / 2 - ecart), cercle(L / 2 + ecart) }
	pourL, pourH = L, H
end

local OMBRE = Color(0, 0, 0, 255)
local BLANC = Color(236, 240, 245, 255)

function SWEP:DrawHUD()
	if not self:GetVise() then return end
	local L, H = ScrW(), ScrH()
	if L ~= pourL or H ~= pourH then construire(L, H) end

	render.ClearStencil()
	render.SetStencilEnable(true)
	render.SetStencilWriteMask(255)
	render.SetStencilTestMask(255)
	render.SetStencilReferenceValue(1)
	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.SetStencilPassOperation(STENCIL_REPLACE)
	render.SetStencilFailOperation(STENCIL_KEEP)
	render.SetStencilZFailOperation(STENCIL_KEEP)

	render.OverrideColorWriteEnable(true, false)
	draw.NoTexture()
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawPoly(cercles[1])
	surface.DrawPoly(cercles[2])
	render.OverrideColorWriteEnable(false, false)

	render.SetStencilCompareFunction(STENCIL_NOTEQUAL)
	render.SetStencilPassOperation(STENCIL_KEEP)
	surface.SetDrawColor(0, 0, 0, 255)
	surface.DrawRect(0, 0, L, H)
	render.SetStencilEnable(false)


	local D = KvnPolice and KvnPolice.Dessin
	if not (D and D.TexteHaut) then return end
	local k = D.k or 1
	local y = H - 70 * k
	D.TexteHaut(texteZoom, "fort", 18, L / 2 + 1, y + 1, OMBRE, 1, 255)
	D.TexteHaut(texteZoom, "fort", 18, L / 2, y, BLANC, 1, 255)
	D.TexteHaut("Molette : zoom · Clic droit : baisser", "moyen", 14, L / 2, y + 28 * k, BLANC, 1, 150)
end


-- oink.industries
-- lua source: addons/courrier_militaire/lua/weapons/courrier_enveloppe.lua
--[[ ARME — Enveloppe militaire tenue en main
     Clic gauche : rédiger / modifier la lettre (éditeur réaliste).
     Une fois cachetée, allez la poster à la boîte aux lettres. ]]--

AddCSLuaFile()

SWEP.PrintName = "Enveloppe militaire"
SWEP.Author    = "Courrier Militaire"
SWEP.Category  = "LBDH"
SWEP.Spawnable = false
SWEP.AdminOnly = false

SWEP.ViewModel  = "models/weapons/c_slam.mdl"
SWEP.WorldModel = "models/props_lab/clipboard.mdl"
SWEP.UseHands   = true

SWEP.Primary.ClipSize    = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic   = false
SWEP.Primary.Ammo        = "none"
SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

SWEP.Slot    = 5
SWEP.SlotPos = 4
SWEP.DrawAmmo      = false
SWEP.DrawCrosshair = false

function SWEP:SetupDataTables()
	self:NetworkVar("Bool",   0, "Scellee")
	self:NetworkVar("String", 0, "Destinataire")
end

function SWEP:Initialize()
	self:SetHoldType("normal")
end

-- On cache le viewmodel : l'enveloppe est représentée par l'indication HUD.
function SWEP:PreDrawViewModel()
	return true
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.5)
	if CLIENT and IsFirstTimePredicted() then
		COURRIER.DemanderEditeur()
	end
end

function SWEP:SecondaryAttack()
	self:PrimaryAttack()
end

if CLIENT then
	-- Indication en bas de l'écran (vierge ou cachetée), dessinée avec LimuleLib v3
	-- (lua/courrier_militaire/cl_etiquettes.lua).
	function SWEP:DrawHUD()
		if COURRIER and COURRIER.DessinerHUDEnveloppe then
			COURRIER.DessinerHUDEnveloppe(self:GetScellee(), self:GetDestinataire())
		end
	end
end


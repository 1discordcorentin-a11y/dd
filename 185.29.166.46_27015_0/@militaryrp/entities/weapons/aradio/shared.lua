-- oink.industries
-- lua source: @militaryrp/entities/weapons/aradio/shared.lua
SWEP.PrintName = "Radio AN/PRC-163"
SWEP.Author = "Paradox MilitaryRP · modèle Akulla / EasyEasy"
SWEP.Category = "Paradox MilitaryRP"
SWEP.Instructions = "Clic gauche pour utiliser l’écran. Clic droit pour zoomer ou fermer."
SWEP.Spawnable = false
SWEP.Slot = 4
SWEP.SlotPos = 1


SWEP.ViewModel = "models/marnal/equipements/radio/v_prc163.mdl"
SWEP.WorldModel = "models/marnal/equipements/radio/w_prc163.mdl"
SWEP.ViewModelFOV = 65
SWEP.UseHands = true
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.BobScale = 0
SWEP.SwayScale = 0

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
self:SetHoldType("normal")
end


local function localAction(self, method)
if SERVER then
if game.SinglePlayer() then self:CallOnClient(method) end
elseif IsFirstTimePredicted() then
self[method](self)
end
end

function SWEP:Deploy()
localAction(self, "BeginRadioView")
return true
end

function SWEP:PrimaryAttack()
self:SetNextPrimaryFire(CurTime() + 0.25)
localAction(self, "OpenRadioControls")
end

function SWEP:SecondaryAttack()
self:SetNextSecondaryFire(CurTime() + 0.25)
localAction(self, "ToggleRadioZoom")
end

function SWEP:Reload() end

function SWEP:Holster()
if CLIENT then self:EndRadioView() end
return true
end


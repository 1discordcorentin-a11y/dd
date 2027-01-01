-- oink.industries
-- lua source: addons/lp_presse/lua/weapons/lp_presse_carte.lua
--[[ Liberty Paris : carte de presse (lp_presse). Clic gauche : la montrer au joueur visé · Clic droit : la regarder ]]
AddCSLuaFile()
SWEP.PrintName = "Carte de presse"
SWEP.Author = "Liberty Paris"
SWEP.Instructions = "Clic gauche : montrer · Clic droit : regarder"
SWEP.Category = "Liberty Paris"
SWEP.Spawnable = false
SWEP.Slot = 1
SWEP.SlotPos = 7
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.ViewModel = ""
SWEP.WorldModel = ""
SWEP.HoldType = "normal"
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

function SWEP:Initialize() self:SetHoldType(self.HoldType) end
function SWEP:ShouldDropOnDie() return false end
function SWEP:Reload() end
function SWEP:DrawWorldModel() end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 2)
    local o = self:GetOwner()
    if not SERVER or not IsValid(o) then return end
    local tr = util.TraceLine({ start = o:EyePos(), endpos = o:EyePos() + o:GetAimVector() * 110, filter = o })
    local cible = tr.Entity
    if not (IsValid(cible) and cible:IsPlayer()) then return LPPresse.Notifier(o, "Vise quelqu'un à moins de 2 m.", 1, 3) end
    o:DoAnimationEvent(ACT_GMOD_GESTURE_ITEM_GIVE)
    LPPresse.MontrerCarte(o, cible)
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 2)
    if SERVER and IsValid(self:GetOwner()) then LPPresse.MontrerCarte(self:GetOwner(), nil) end
end


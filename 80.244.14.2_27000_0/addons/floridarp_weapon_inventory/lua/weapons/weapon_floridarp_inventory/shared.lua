-- oink.industries
-- lua source: addons/floridarp_weapon_inventory/lua/weapons/weapon_floridarp_inventory/shared.lua
if SERVER then AddCSLuaFile() end

SWEP.Base = "weapon_base"
SWEP.PrintName = "Inventaire"
SWEP.Author = "Florida RP"
SWEP.Category = "Florida RP"
SWEP.Purpose = "Inventaire personnel"
SWEP.Instructions = "Clic gauche : ouvrir ton inventaire."
SWEP.Spawnable = false
SWEP.AdminOnly = false
SWEP.Slot = 0
SWEP.SlotPos = 4
SWEP.Weight = -10
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = true
SWEP.AllowDrop = false
function SWEP:ShouldDropOnDie() return false end
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.UseHands = false
SWEP.HoldType = "normal"
-- Modèles HL2 de secours, volontairement non dessinés : aucun contenu externe.
SWEP.ViewModel = "models/weapons/c_crowbar.mdl"
SWEP.WorldModel = "models/weapons/w_crowbar.mdl"
SWEP.Primary = {ClipSize=-1, DefaultClip=-1, Automatic=false, Ammo="none"}
SWEP.Secondary = {ClipSize=-1, DefaultClip=-1, Automatic=false, Ammo="none"}

function SWEP:Initialize()
    self:SetHoldType("normal")
end
function SWEP:Deploy()
    self:SetHoldType("normal")
    self:SetNextPrimaryFire(CurTime()+0.15)
    return true
end
function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime()+0.5)
    if CLIENT then return end
    local inv = FloridaRPWeaponInventory
    if inv and inv.OpenFromItem then inv.OpenFromItem(self:GetOwner(), self) end
end
function SWEP:SecondaryAttack() end
function SWEP:Reload() end
function SWEP:OnDrop()
    if SERVER then self:Remove() end
end
function SWEP:DrawWorldModel() end
function SWEP:DrawWorldModelTranslucent() end
function SWEP:ShouldDrawViewModel() return false end
function SWEP:PreDrawViewModel() return true end
if CLIENT then
    -- Icône originale visible dans le sélecteur d'armes de base.
    function SWEP:DrawWeaponSelection(x,y,w,h,alpha)
        local size=math.min(w*0.52,h*0.64)
        local cx,cy=x+w/2,y+h*0.46
        local cell=size/3
        surface.SetDrawColor(96,210,188,alpha or 255)
        for i=0,4 do
            local col=i%3
            local row=math.floor(i/3)
            surface.DrawOutlinedRect(cx-size/2+col*cell,cy-size/2+row*cell,cell-3,cell-3,2)
        end
        draw.SimpleText("Inventaire","DermaDefaultBold",cx,y+h*0.83,Color(235,247,247,alpha or 255),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    end
end


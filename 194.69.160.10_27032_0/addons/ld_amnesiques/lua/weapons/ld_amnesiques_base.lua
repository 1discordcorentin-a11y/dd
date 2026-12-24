-- oink.industries
-- lua source: addons/ld_amnesiques/lua/weapons/ld_amnesiques_base.lua
if SERVER then AddCSLuaFile() end
SWEP.Base = "weapon_base"
SWEP.PrintName = "Appareil amnésique"
SWEP.Spawnable = false
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.Primary = {ClipSize = -1, DefaultClip = -1, Ammo = "none", Automatic = false}
SWEP.Secondary = {ClipSize = -1, DefaultClip = -1, Ammo = "none", Automatic = false}
SWEP.Instructions = "Ouvrez les protocoles avec la touche de rechargement."

-- Sélection visible et échéance de l’animation du piston.
function SWEP:SetupDataTables()
    self:NetworkVar("String", 0, "Protocol")
    self:NetworkVar("Float", 0, "InjectEnd")
end

function SWEP:Initialize()
    self:SetHoldType(self.HoldType or "pistol")
end

-- R ouvre le dossier une fois par pression, même en prédiction multijoueur.
function SWEP:Reload()
    local ply = self:GetOwner()
    if SERVER and IsValid(ply) and ply:KeyPressed(IN_RELOAD) then
        LDAmnesiques.OpenDevice(ply, self, false)
    end
end

function SWEP:PrimaryAttack()
    if SERVER then LDAmnesiques.Fire(self) end
end

function SWEP:SecondaryAttack()
    if CLIENT or self:GetClass() ~= "ld_amnesiques_injecteur" then return end
    self:SetNextSecondaryFire(CurTime() + 0.8)
    LDAmnesiques.OpenDevice(self:GetOwner(), self, true)
end

-- Une arme rangée perd toute action différée et confirmation en attente.
function SWEP:Holster()
    if SERVER then
        self.Pending = nil
        self.ConfirmOwner = nil
        self:SetInjectEnd(0)
    end
    return true
end

-- Une nouvelle prise en main exige une nouvelle préparation.
function SWEP:OwnerChanged()
    if SERVER then
        self:Holster()
        self.PreparedContext = nil
        self:SetProtocol("")
    end
end

if CLIENT then
    function SWEP:DrawHUD()
        LDAmnesiques.DrawDeviceHUD(self)
    end
end


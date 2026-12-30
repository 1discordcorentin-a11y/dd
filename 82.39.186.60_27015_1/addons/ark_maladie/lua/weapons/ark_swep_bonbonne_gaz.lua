-- oink.industries
-- lua source: addons/ark_maladie/lua/weapons/ark_swep_bonbonne_gaz.lua
-- Bonbonne de gaz. Clic gauche : la poser au sol devant soi. La pose se decide au
-- serveur (ARK_MALADIE.TenterPose) : le client n'envoie rien, surtout pas une position.
AddCSLuaFile()

local MDL = "models/props_junk/propane_tank001a.mdl"

SWEP.Base = "weapon_base"
SWEP.PrintName = "Bonbonne de gaz"
SWEP.Author = "Arkaia"
SWEP.Purpose = "Poser la bonbonne au sol."
SWEP.Instructions = "Clic gauche : poser au sol"
SWEP.Spawnable = false
SWEP.AdminSpawnable = false
SWEP.Category = "Arkaia – Utilitaire"

SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = MDL
SWEP.UseHands = true
SWEP.HoldType = "slam"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary = SWEP.Primary
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.5)
    if SERVER and ARK_MALADIE and ARK_MALADIE.TenterPose then
        ARK_MALADIE.TenterPose(self:GetOwner(), self)
    end
end

function SWEP:SecondaryAttack() end
function SWEP:Reload() end

if CLIENT then
    -- Le modele est un accessoire, pas une arme riggee : on l'ancre sur la main.
    local WM_BONE = "ValveBiped.Bip01_R_Hand"
    local WM_POS  = Vector(4, 2, -2)
    local WM_ANG  = Angle(0, 0, 180)

    function SWEP:DrawWorldModel()
        local ply = self:GetOwner()
        if not IsValid(ply) or not ply:IsPlayer() then
            self:DrawModel()
            return
        end

        -- Index d'os cache, invalide si le modele du joueur change.
        if self._wmBoneModel ~= ply:GetModel() then
            self._wmBoneModel = ply:GetModel()
            self._wmBoneIdx = nil
        end
        if self._wmBoneIdx == nil then
            self._wmBoneIdx = ply:LookupBone(WM_BONE) or false
        end
        local m = self._wmBoneIdx and ply:GetBoneMatrix(self._wmBoneIdx)
        if not m then
            self:DrawModel()
            return
        end

        local pos, ang = LocalToWorld(WM_POS, WM_ANG, m:GetTranslation(), m:GetAngles())
        self:SetRenderOrigin(pos)
        self:SetRenderAngles(ang)
        self:DrawModel()
        self:SetRenderOrigin(nil)
        self:SetRenderAngles(nil)
    end
end


-- oink.industries
-- lua source: addons/lbdh_capture/lua/weapons/lbdh_outil_points.lua
--[[ LBDH Capture - l'outil des points (admins).

     Clic gauche : poser / dessiner ; clic droit : fiche du point visé ;
     R : forme suivante ; molette : hauteur. Toute la logique est dans
     lbdh_capture/cl_outil.lua (client) et sv_outil.lua (serveur) ; l'arme
     ne fait que relayer les clics. ]]

AddCSLuaFile()

SWEP.PrintName = "Outil des points"
SWEP.Author = "LBDH"
SWEP.Purpose = "Poser et régler les points de capture."
SWEP.Instructions = "Clic gauche : poser · Clic droit : fiche · R : forme"
SWEP.Category = "LBDH"
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.ViewModel = "models/weapons/c_toolgun.mdl"
SWEP.WorldModel = "models/weapons/w_toolgun.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 54

SWEP.Slot = 5
SWEP.SlotPos = 9
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

local function Outil() return LBDH_Capture and LBDH_Capture.Outil end

function SWEP:Initialize()
    self:SetHoldType("pistol")
end

-- En solo, les clics ne passent que côté serveur : on les relaie au client.
local function Relayer(self, nom)
    if SERVER and game.SinglePlayer() then self:CallOnClient(nom) end
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.12)
    Relayer(self, "PrimaryAttack")
    if CLIENT and IsFirstTimePredicted() and Outil() then Outil().ClicGauche() end
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.2)
    Relayer(self, "SecondaryAttack")
    if CLIENT and IsFirstTimePredicted() and Outil() then Outil().ClicDroit() end
end

function SWEP:Reload() end

function SWEP:Deploy()
    if SERVER then
        local ply = self:GetOwner()
        if LBDH_Capture and LBDH_Capture.EstEditeur and not LBDH_Capture.EstEditeur(ply) then
            timer.Simple(0, function() if IsValid(self) then self:Remove() end end)
            return false
        end
        Relayer(self, "Deploy")
    end
    if CLIENT and Outil() then Outil().Sortir() end
    return true
end

function SWEP:Holster()
    if SERVER then Relayer(self, "Holster") end
    if CLIENT and Outil() then Outil().Ranger() end
    return true
end

function SWEP:OnRemove()
    if CLIENT and Outil() then Outil().Ranger() end
end

-- Aucun tir, aucun bruit.
function SWEP:ShouldDropOnDie() return false end


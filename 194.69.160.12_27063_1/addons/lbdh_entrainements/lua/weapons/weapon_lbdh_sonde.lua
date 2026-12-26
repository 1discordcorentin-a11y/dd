-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/weapons/weapon_lbdh_sonde.lua
-- weapon_lbdh_sonde : sonde de déminage (couteau de combat CoD WW2 déjà livré par Content TFA LBDH 3745630116).
-- Clic gauche = un coup de sonde devant soi : le SERVEUR trace, juge l'angle et dit ce qu'il y a (rien, contact,
-- leurre, ou mine sautée si l'on sonde à la verticale sur un allumeur). Aucun dégât, aucun coup de mêlée.
-- LBDH_ENTR est lu au moment de servir.
AddCSLuaFile()

-- Repli (menu Q des admins) ; chez le joueur, nom et aide sont traduits dans sa langue (Initialize / Deploy).
SWEP.PrintName = "Sonde de déminage"
SWEP.Author = "LBDH"
SWEP.Category = "LBDH Entraînements"
SWEP.Instructions = "Clic gauche : sonder devant soi, en biais (accroupi, on atteint plus loin)"

local function traduire(self)
    if CLIENT and Limule and Limule.L then
        self.PrintName = Limule.L("lbdh_entr.mines.arme.sonde")
        self.Instructions = Limule.L("lbdh_entr.mines.arme.sonde_aide")
    end
end
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Slot = 4
SWEP.SlotPos = 9
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.ViewModel = "models/weapons/tfa_codww2/combatknife/c_combatknife.mdl"
SWEP.WorldModel = "models/weapons/tfa_codww2/combatknife/w_combatknife.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 62

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

local function M() return LBDH_ENTR and LBDH_ENTR.Mines end

function SWEP:Initialize()
    self:SetHoldType("knife")
    traduire(self)
end

-- Joue la première animation qui existe sur le viewmodel (les séquences du modèle TFA ne sont pas connues ici).
local function anim(self, liste)
    local owner = self:GetOwner()
    local vm = IsValid(owner) and owner:GetViewModel()
    if not IsValid(vm) then return end
    for _, act in ipairs(liste) do
        if vm:SelectWeightedSequence(act) >= 0 then self:SendWeaponAnim(act) return end
    end
end

function SWEP:Deploy()
    traduire(self)
    anim(self, { ACT_VM_DRAW, ACT_VM_IDLE })
    return true
end

function SWEP:PrimaryAttack()
    local m = M()
    self:SetNextPrimaryFire(CurTime() + (m and m.Sonde.Delai or 0.6))
    local owner = self:GetOwner()
    if not IsValid(owner) then return end
    anim(self, { ACT_VM_HITCENTER, ACT_VM_PRIMARYATTACK, ACT_VM_MISSCENTER })
    owner:SetAnimation(PLAYER_ATTACK1)
    if SERVER and LBDH_ENTR and LBDH_ENTR.MinesSonder then LBDH_ENTR.MinesSonder(owner) end
end

function SWEP:SecondaryAttack() end
function SWEP:Reload() end

if CLIENT then
    function SWEP:DrawHUD()
        local m = M()
        if m and m.HUDSonde and m.EnExercice and m.EnExercice() then m.HUDSonde() end
    end
end


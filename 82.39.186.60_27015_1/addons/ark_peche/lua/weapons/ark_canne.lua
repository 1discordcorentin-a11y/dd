-- oink.industries
-- lua source: addons/ark_peche/lua/weapons/ark_canne.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- Canne à pêche (base). Les 5 cannes héritent de cette arme et fixent SWEP.ArkCanne.
AddCSLuaFile()

SWEP.PrintName = "Canne à pêche"
SWEP.Author = "Arkaia"
SWEP.Category = "Arkaia — Pêche"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.ArkCanne = "bambou"
SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = "models/slayn/arkaia/arkaia_peche/arkaia_peche_canne_bambou.mdl"
SWEP.UseHands = false
SWEP.HoldType = "passive"
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.Slot = 1
SWEP.SlotPos = 6
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
  self:SetHoldType("passive")
end

function SWEP:Deploy()
  self.ArkHoldActuel = nil
  if SERVER and IsValid(self:GetOwner()) and ARK_PECHE.SkinChoisi then
    self:SetNW2Int("ArkSkin", ARK_PECHE.SkinChoisi(self:GetOwner(), self.ArkCanne))
  end
  return true
end

function SWEP:Think()
  local h = self:GetNW2String("ArkHold", "passive")
  if self.ArkHoldActuel ~= h then
    self.ArkHoldActuel = h
    self:SetHoldType(h)
  end
end

function SWEP:PrimaryAttack() end
function SWEP:SecondaryAttack() end
function SWEP:Reload() end
function SWEP:ShouldDrawViewModel() return false end

if CLIENT then
  function SWEP:DrawWorldModel()
    if ARK_PECHE and ARK_PECHE.DessinerCanne then ARK_PECHE.DessinerCanne(self) end
  end
  function SWEP:OnRemove()
    if IsValid(self.ArkModele) then self.ArkModele:Remove() end
  end
  function SWEP:Holster()
    return true
  end
end


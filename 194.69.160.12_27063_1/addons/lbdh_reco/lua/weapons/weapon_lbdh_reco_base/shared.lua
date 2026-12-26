-- oink.industries
-- lua source: addons/lbdh_reco/lua/weapons/weapon_lbdh_reco_base/shared.lua
--[[---------------------------------------------------------------------------
    Socle des jumelles de reconnaissance.

    Dérive des jumelles de `military_stuff` : tout le comportement (zoom,
    animations, vitesse de déplacement, vision nocturne) est hérité tel quel.
    On n'ajoute que la désignation de cible sur la touche Recharger.

    Ce SWEP n'est pas destiné à être donné aux joueurs : voir les variantes
    weapon_lbdh_reco_vintage / _scout / _explorer / _nvg / _standard.
-----------------------------------------------------------------------------]]

if SERVER then
    AddCSLuaFile("shared.lua")
end

SWEP.Base           = "weapon_rpw_binoculars"
SWEP.Category       = "RP Weapons"

SWEP.Spawnable      = false
SWEP.AdminSpawnable = false

SWEP.LBDH_Reco      = true

function SWEP:Reload()
    if not self.Zoom_InZoom then return end

    if CLIENT then
        -- Simple retour visuel : la validation fait autorité côté serveur.
        if IsFirstTimePredicted() then
            self.LBDH_NextMarkHint = CurTime() + (LBDH_Reco.Config.Cooldown or 2)
        end
        return
    end

    LBDH_Reco.TryMark(self:GetOwner())
end


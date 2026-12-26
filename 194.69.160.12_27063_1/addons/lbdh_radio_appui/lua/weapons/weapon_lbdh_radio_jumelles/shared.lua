-- oink.industries
-- lua source: addons/lbdh_radio_appui/lua/weapons/weapon_lbdh_radio_jumelles/shared.lua
-- Jumelles d'appui du radio : celles d'époque de military_stuff, avec la
-- désignation de cible [R] et l'appel de fumigène [E maintenu].

if SERVER then
    AddCSLuaFile("shared.lua")
end

DEFINE_BASECLASS("weapon_rpw_binoculars_vintage")

SWEP.Base           = "weapon_rpw_binoculars_vintage"

-- Redéclarée ici : weapons.Register lit Category sur la table brute, avant toute
-- résolution de SWEP.Base.
SWEP.Category       = "RP Weapons"

SWEP.Spawnable      = true
SWEP.AdminSpawnable = true

SWEP.LBDH_RadioAppui = true

function SWEP:Reload()
    if not self.Zoom_InZoom then return end
    if CLIENT then return end
    LBDH_RadioAppui.DesignerCible(self:GetOwner())
end

-- E maintenu à la lunette : appel de fumigène, une fois par appui.
function SWEP:Think()
    if BaseClass.Think then BaseClass.Think(self) end

    local owner = self:GetOwner()
    if not IsValid(owner) then return end

    if self.Zoom_InZoom and owner:KeyDown(IN_USE) then
        self.FumiDebut = self.FumiDebut or CurTime()
        if not self.FumiEnvoye and CurTime() - self.FumiDebut >= LBDH_RadioAppui.Config.FumiMaintien then
            self.FumiEnvoye = true
            if SERVER then LBDH_RadioAppui.DemanderFumigene(owner) end
        end
    else
        self.FumiDebut = nil
        self.FumiEnvoye = nil
    end
end


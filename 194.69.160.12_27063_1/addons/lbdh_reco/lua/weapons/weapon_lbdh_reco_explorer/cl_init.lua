-- oink.industries
-- lua source: addons/lbdh_reco/lua/weapons/weapon_lbdh_reco_explorer/cl_init.lua
include("shared.lua")

language.Add("weapon_lbdh_reco_explorer", "Jumelles Explorer · Recon")

SWEP.PrintName            = "Jumelles Explorer · Recon"
SWEP.Slot                 = 0
SWEP.SlotPos              = 1
SWEP.DrawAmmo             = false
SWEP.DrawCrosshair        = false
SWEP.ViewModelFlip        = false

SWEP.WepSelectIcon        = surface.GetTextureID("vgui/swepicons/weapon_rpw_binoculars_explorer")
SWEP.DrawWeaponInfoBox    = false
SWEP.BounceWeaponIcon     = false

SWEP.ViewModelFOV         = 65

local mat_bino_overlay = Material("vgui/hud/rpw_binoculars_overlay_uk")

function SWEP:DrawHUD()
    if not self.Zoom_InZoom then return end

    local w, h = ScrW(), ScrH()

    surface.SetMaterial(mat_bino_overlay)
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawTexturedRect(0, -(w - h) / 2, w, w)

    LBDH_Reco.DrawBinocularOverlay(self)
end

function SWEP:AdjustMouseSensitivity()
    if self.Zoom_InZoom then
        return 1 / (90 / self.Owner:GetFOV())
    end
end


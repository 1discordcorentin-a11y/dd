-- oink.industries
-- lua source: addons/lbdh_reco/lua/weapons/weapon_lbdh_reco_standard/cl_init.lua
include("shared.lua")

language.Add("weapon_lbdh_reco_standard", "Jumelles · Recon")

SWEP.PrintName            = "Jumelles · Recon"
SWEP.Slot                 = 0
SWEP.SlotPos              = 1
SWEP.DrawAmmo             = false
SWEP.DrawCrosshair        = false
SWEP.ViewModelFlip        = false

SWEP.WepSelectIcon        = surface.GetTextureID("vgui/swepicons/weapon_rpw_binoculars")
SWEP.DrawWeaponInfoBox    = false
SWEP.BounceWeaponIcon     = false

SWEP.ViewModelFOV         = 65

local mat_bino_overlay = Material("vgui/hud/rpw_binoculars_overlay")

function SWEP:DrawHUD()
    if not self.Zoom_InZoom then return end

    local w, h = ScrW(), ScrH()

    surface.SetMaterial(mat_bino_overlay)
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawTexturedRect(0, -(w - h) / 2, w, w)

    surface.SetFont("rangefinder")
    surface.SetTextColor(255, 255, 255, 255)

    -- LBDH entr : télémètre masqué pendant l'exercice de repérage (lbdh_entrainements, client/reco/20_stand.lua)
    if not LBDH_Reco.TelemetreMasque then
        local tr = self.Owner:GetEyeTrace()
        local range = math.ceil(100 * (tr.StartPos:Distance(tr.HitPos) * 0.024)) / 100
        range = tr.HitSky and "-" or (range .. "m")

        surface.SetTextPos(w * 0.165, h / 2 + 16)
        surface.DrawText("Range: " .. range)
    end

    surface.SetTextPos(w * 0.775, h / 2 + 16)
    surface.DrawText("Zoom: " .. math.ceil(90 / self.Owner:GetFOV()) .. "x")

    LBDH_Reco.DrawBinocularOverlay(self)
end

function SWEP:AdjustMouseSensitivity()
    if self.Zoom_InZoom then
        return 1 / (90 / self.Owner:GetFOV())
    end
end


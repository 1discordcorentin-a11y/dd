-- oink.industries
-- lua source: addons/lbdh_reco/lua/weapons/weapon_lbdh_reco_nvg/cl_init.lua
include("shared.lua")

language.Add("weapon_lbdh_reco_nvg", "Jumelles NV · Recon")

SWEP.PrintName            = "Jumelles NV · Recon"
SWEP.Slot                 = 0
SWEP.SlotPos              = 1
SWEP.DrawAmmo             = false
SWEP.DrawCrosshair        = false
SWEP.ViewModelFlip        = false

SWEP.WepSelectIcon        = surface.GetTextureID("vgui/swepicons/weapon_rpw_binoculars_nvg")
SWEP.DrawWeaponInfoBox    = false
SWEP.BounceWeaponIcon     = false

SWEP.ViewModelFOV         = 65

local mat_bino_overlay = Material("vgui/hud/rpw_binoculars_overlay")
local mat_color = Material("pp/colour")
local mat_noise = Material("vgui/hud/nvg_noise")

function SWEP:DrawHUD()
    if not self.Zoom_InZoom then return end

    local w, h = ScrW(), ScrH()
    local nvon = self:GetNWBool("nvon", true)

    if nvon then
        render.UpdateScreenEffectTexture()

        mat_color:SetTexture("$fbtexture", render.GetScreenEffectTexture())

        mat_color:SetFloat("$pp_colour_addr", -255)
        mat_color:SetFloat("$pp_colour_addg", 0)
        mat_color:SetFloat("$pp_colour_addb", -255)
        mat_color:SetFloat("$pp_colour_mulr", 0)
        mat_color:SetFloat("$pp_colour_mulg", 0)
        mat_color:SetFloat("$pp_colour_mulb", 0)
        mat_color:SetFloat("$pp_colour_brightness", 0.01)
        mat_color:SetFloat("$pp_colour_contrast", 5)
        mat_color:SetFloat("$pp_colour_colour", 1)

        render.SetMaterial(mat_color)
        render.DrawScreenQuad()

        surface.SetMaterial(mat_noise)
        surface.SetDrawColor(0, 255, 0, 100)
        surface.DrawTexturedRect(math.Rand(-128, 128), math.Rand(-128, 128), w, h)

        surface.SetMaterial(mat_noise)
        surface.SetDrawColor(0, 255, 0, 100)
        surface.DrawTexturedRect(math.Rand(-64, 64), math.Rand(-64, 64), w, h)
    end

    surface.SetMaterial(mat_bino_overlay)
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawTexturedRect(0, -(w - h) / 2, w, w)

    if nvon then
        DrawBloom(0.5, 1, 10, 10, 2, 1, 1, 1, 1)
    end

    surface.SetTextColor(nvon and Color(255, 255, 0) or color_white)
    surface.SetFont("rangefindernvg")

    -- LBDH entr : télémètre masqué pendant l'exercice de repérage (lbdh_entrainements, client/reco/20_stand.lua)
    if not LBDH_Reco.TelemetreMasque then
        local tr = self.Owner:GetEyeTrace()
        local range = math.ceil(10 * (tr.StartPos:Distance(tr.HitPos) * 0.024)) / 10
        range = tr.HitSky and "-" or (range .. "m")

        surface.SetTextPos(w * 0.165, h / 2 + 16)
        surface.DrawText("RANGE: " .. range)
    end

    local zoom = math.ceil((90 / self.Owner:GetFOV()) * 10) / 10

    surface.SetTextPos(w * 0.165, h / 2 + 42)
    surface.DrawText("ZOOM: " .. zoom .. "x")

    surface.SetTextPos(w * 7 / 10, h * 2 / 3)
    surface.DrawText(nvon and "PASSIVE NV" or "NV OFF")

    LBDH_Reco.DrawBinocularOverlay(self)
end

function SWEP:AdjustMouseSensitivity()
    if self.Zoom_InZoom then
        return 1 / (90 / self.Owner:GetFOV())
    end
end


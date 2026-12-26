-- oink.industries
-- lua source: addons/lbdh_chien_police/lua/weapons/weapon_lbdh_chien.lua
--[[----------------------------------------------------------------------------
    Chien de police : la gueule (seule « arme » du chien, RP passif)
      clic gauche : aboyer      clic droit : grogner
      R           : s'asseoir / se relever      Ctrl : se coucher
------------------------------------------------------------------------------]]

AddCSLuaFile()

SWEP.PrintName    = "Chien"
SWEP.Author       = "LBDH"
SWEP.Category     = "LBDH"
SWEP.Spawnable    = false
SWEP.AdminOnly    = true
SWEP.Slot         = 0
SWEP.SlotPos      = 1
SWEP.DrawAmmo     = false
SWEP.DrawCrosshair = false
SWEP.UseHands     = false
SWEP.ViewModel    = "models/weapons/c_arms.mdl"
SWEP.WorldModel   = ""
SWEP.HoldType     = "normal"

SWEP.Primary.ClipSize    = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic   = false
SWEP.Primary.Ammo        = "none"
SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

local DELAI_ABOI, DELAI_GROGNE, DELAI_ASSIS = 0.9, 2.6, 0.8

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
end

function SWEP:Deploy()
    self.LBDH_AideJusqua = CurTime() + 12
    return true
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + DELAI_ABOI)
    local ply = self:GetOwner()
    if not IsValid(ply) then return end
    self:EmitSound("LBDH.Chien.Aboi")
    if SERVER then ply:SetNW2Float("LBDH_ChienAboi", CurTime()) end
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + DELAI_GROGNE)
    self:SetNextPrimaryFire(CurTime() + 0.6)
    local ply = self:GetOwner()
    if not IsValid(ply) then return end
    self:EmitSound("LBDH.Chien.Grogne")
    if SERVER then ply:SetNW2Float("LBDH_ChienGrogne", CurTime()) end
end

function SWEP:Reload()
    if CLIENT then return end
    local ply = self:GetOwner()
    if not IsValid(ply) or (self.LBDH_ProchainAssis or 0) > CurTime() then return end
    self.LBDH_ProchainAssis = CurTime() + DELAI_ASSIS
    if not ply:OnGround() or ply:Crouching() then return end
    ply:SetNW2Bool("LBDH_ChienAssis", not ply:GetNW2Bool("LBDH_ChienAssis", false))
end

-- Le chien se relève dès qu'il se met en marche.
function SWEP:Think()
    if CLIENT then return end
    local ply = self:GetOwner()
    if IsValid(ply) and ply:GetNW2Bool("LBDH_ChienAssis", false) and ply:GetVelocity():Length2D() > 40 then
        ply:SetNW2Bool("LBDH_ChienAssis", false)
    end
end

if CLIENT then
    function SWEP:PreDrawViewModel() return true end
    function SWEP:DrawWorldModel() end
    function SWEP:DoDrawCrosshair() return true end

    -- 21 px en 1080p ; jamais 16-18 px (glyphes mal espacés dans GMod)
    local px = math.Round(ScrH() * 0.0195)
    if px >= 16 and px <= 18 then px = 19 end
    surface.CreateFont("LBDH_Chien_Aide", { font = "Montserrat", size = px, weight = 600, antialias = true })

    -- touche (dorée) + action, sans fond, avec une ombre d'un pixel
    local LIGNES = {
        { "CLIC GAUCHE", "aboyer" },
        { "CLIC DROIT", "grogner" },
        { "R", "s'asseoir / se relever" },
        { "CTRL", "se coucher" },
    }

    function SWEP:DrawHUD()
        local reste = (self.LBDH_AideJusqua or 0) - CurTime()
        if reste <= 0 then return end
        local a = math.Clamp(reste, 0, 1) * 255
        local x, y = math.Round(ScrW() * 0.5), math.Round(ScrH() * 0.80)
        local h = draw.GetFontHeight("LBDH_Chien_Aide")
        local ombre, dore, blanc = Color(0, 0, 0, a * 0.8), Color(210, 160, 50, a), Color(235, 230, 220, a)
        for i, l in ipairs(LIGNES) do
            local ly = y + (i - 1) * h
            draw.SimpleText(l[1], "LBDH_Chien_Aide", x - 7, ly + 1, ombre, TEXT_ALIGN_RIGHT)
            draw.SimpleText(l[1], "LBDH_Chien_Aide", x - 8, ly, dore, TEXT_ALIGN_RIGHT)
            draw.SimpleText(l[2], "LBDH_Chien_Aide", x + 9, ly + 1, ombre, TEXT_ALIGN_LEFT)
            draw.SimpleText(l[2], "LBDH_Chien_Aide", x + 8, ly, blanc, TEXT_ALIGN_LEFT)
        end
    end
end


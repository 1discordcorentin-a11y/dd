-- oink.industries
-- lua source: addons/ld_site_ai/lua/weapons/weapon_ld_blackwall.lua
if SERVER then AddCSLuaFile() end

SWEP.Base = "weapon_base"
SWEP.PrintName = "Blackwall"
SWEP.Category = "LockDown"
SWEP.Instructions = "Clic gauche : activer · Clic droit : désactiver"
SWEP.Spawnable = false
SWEP.Slot = 2
SWEP.ViewModel = ""
SWEP.WorldModel = ""
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.LDSCPWeapon = true
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

-- Demande un changement de vision au serveur (Weapon, booléen).
local function setEnabled(tool, enabled)
    if CLIENT then return end
    tool:SetNextPrimaryFire(CurTime() + 0.6)
    tool:SetNextSecondaryFire(CurTime() + 0.6)
    if LD_Blackwall then LD_Blackwall.SetEnabled(tool, enabled) end
end

function SWEP:PrimaryAttack()
    setEnabled(self, true)
end

function SWEP:SecondaryAttack()
    setEnabled(self, false)
end

-- Pouvoir lié au métier, sans objet récupérable à la mort.
function SWEP:ShouldDropOnDie()
    return false
end

function SWEP:OnDrop()
    if SERVER then self:Remove() end
end

if SERVER then return end

local cyan = Color(135, 212, 219)

-- Affiche l'état de la vision et les deux actions disponibles.
function SWEP:DrawHUD()
    if not LDUI then return end
    local ply = LocalPlayer()
    local scp = ply:Team() == TEAM_SCP079
    local enabled = ply:GetNWInt("LD.Blackwall.Mode", 0) > 0
    local S, C = LDUI.S, LDUI.C
    local w, h = S(340), S(64)
    local x, y = (ScrW() - w) / 2, ScrH() * 0.64
    local tint = scp and C.scpBright or cyan
    LDUI.PaintBevel(x, y, w, h, S(8), scp and C.scpBg or C.void, tint)
    draw.SimpleText("BLACKWALL", "LD.Subhead", x + S(16), y + S(10), C.text)
    draw.SimpleText(enabled and "Activé" or "Désactivé", "LD.Subhead", x + w - S(16), y + S(10),
        enabled and tint or C.muted, TEXT_ALIGN_RIGHT)
    local primary = input.LookupBinding("+attack") or "Non assignée"
    local secondary = input.LookupBinding("+attack2") or "Non assignée"
    local controls = "Activer · " .. primary .. "     Désactiver · " .. secondary
    draw.SimpleText(LDUI.Truncate(controls, "LD.Body", w - S(32)), "LD.Body", x + S(16), y + S(36), C.text)
end


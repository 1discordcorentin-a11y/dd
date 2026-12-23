-- oink.industries
-- lua source: addons/ld_site_ai/lua/weapons/weapon_ld_site_ai.lua
if SERVER then AddCSLuaFile() end

SWEP.Base = "weapon_base"
SWEP.PrintName = "IA du site · Relais"
SWEP.Spawnable = false
SWEP.Slot = 1
SWEP.ViewModel = ""
SWEP.WorldModel = ""
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

-- Lance l'action du mode courant (booléen secondaire), sans cible client.
local function actuate(tool, secondary)
    if CLIENT then return end
    tool:SetNextPrimaryFire(CurTime() + 0.4)
    tool:SetNextSecondaryFire(CurTime() + 0.4)
    LD_SiteAI.Action(tool, secondary)
end

function SWEP:PrimaryAttack()
    actuate(self, false)
end

function SWEP:SecondaryAttack()
    actuate(self, true)
end

-- Le moteur rappelle Reload tant que la touche reste enfoncée.
function SWEP:Reload()
    if SERVER then
        local ply = self:GetOwner()
        if IsValid(ply) and ply:KeyPressed(IN_RELOAD) then LD_SiteAI.Mode(self) end
    end
end

if SERVER then return end

local cyan = Color(135, 212, 219)
local red = Color(255, 88, 85)
local amber = Color(234, 184, 107)
local message, expires, feedbackOK = "", 0, true

-- Couleur du relais selon le métier du joueur (Player -> Color).
local function tintFor(ply)
    return ply:Team() == TEAM_SCP079 and red or cyan
end

net.Receive("LD_SiteAI.Result", function()
    local text, ok, pending, stateOnly = net.ReadString(), net.ReadBool(), net.ReadBool(), net.ReadBool()
    if not stateOnly then
        message, feedbackOK = text, ok or pending
        expires = CurTime() + (pending and 13 or 4)
    end
    if not pending then surface.PlaySound(ok and "buttons/blip1.wav" or "buttons/button10.wav") end
    if not LDUI then chat.AddText((ok or pending) and tintFor(LocalPlayer()) or amber, text) end
end)

-- Les hologrammes conservent leur profil de métier pendant le masquage.
hook.Add("PrePlayerDraw", "LD_SiteAI.Hide", function(ply)
    local job = ply:Team()
    if job == TEAM_SCP079 and LD_SCP079 and LD_SCP079.IsOffline(ply) then return true end
    if (job == TEAM_IA or job == TEAM_SCP079) and ply:Alive() and ply:GetNWBool("LD_SiteAI.Hidden") then return true end
end)

-- Front lumineux de matérialisation, limité au modèle visible (Player).
local beam = Material("sprites/physbeam")
hook.Add("PostPlayerDraw", "LD_SiteAI.Reveal", function(ply)
    local job = ply:Team()
    if (job ~= TEAM_IA and job ~= TEAM_SCP079) or not ply:Alive() then return end
    if ply:GetNWBool("LD_SiteAI.Hidden") or (job == TEAM_SCP079 and LD_SCP079 and LD_SCP079.IsOffline(ply)) then return end
    local remaining = ply:GetNWFloat("LD_SiteAI.Reveal", 0) - CurTime()
    if remaining <= 0 then return end
    local center = ply:GetPos() + vector_up * ply:OBBMaxs().z * (1 - remaining / 0.65)
    local half = EyeAngles():Right() * 18
    render.SetMaterial(beam)
    render.DrawBeam(center - half, center + half, 3, 0, 1, tintFor(ply))
end)

local keyNames = {
    mouse1 = "Clic gauche", mouse2 = "Clic droit",
    shift = "Maj", lshift = "Maj", rshift = "Maj",
    ctrl = "Ctrl", lctrl = "Ctrl", rctrl = "Ctrl"
}
local bindings = { primary = "+attack", secondary = "+attack2", reload = "+reload", sprint = "+speed", walk = "+walk" }
local keys, nextBindings = {}, 0

-- Libellé de la touche réellement liée (commande du moteur -> texte).
local function boundKey(command)
    local key = input.LookupBinding(command)
    if not key then return "Non assignée" end
    key = string.lower(key)
    return keyNames[key] or string.upper(key)
end

-- Cartouche du relais et retour de la dernière action sous le viseur.
function SWEP:DrawHUD()
    if not LDUI then return end
    local S, C = LDUI.S, LDUI.C
    local ply = LocalPlayer()
    local scp = ply:Team() == TEAM_SCP079
    if scp and LD_SCP079 and LD_SCP079.IsOffline(ply) then return end
    local tint = tintFor(ply)
    local now = CurTime()
    if now >= nextBindings then
        for field, command in pairs(bindings) do keys[field] = boundKey(command) end
        nextBindings = now + 1
    end

    local locks = self:GetNWBool("LD_SiteAI.Locks")
    local ia = ply:Team() == TEAM_IA or scp
    local w = math.min(S(ia and 560 or 356), ScrW() - S(24))
    local x, y = (ScrW() - w) / 2, math.floor(ScrH() * 0.64)
    local pad, gap, rowH = S(8), S(6), S(96)
    local innerW = w - pad * 2
    local doorW = ia and math.floor(innerW * 0.60) or innerW
    local left, top = x + pad, y + pad
    local doorX, doorRight = left + S(12), left + doorW - S(12)
    local secondX = left + math.floor(doorW * 0.53)
    local controlW = math.min(secondX - doorX, doorRight - secondX) - S(6)

    LDUI.PaintBevel(x, y, w, S(scp and 160 or 140), S(10), scp and C.scpBg or C.void, scp and C.scp or C.borderHover)
    LDUI.PaintBevel(left, top, doorW, rowH, S(5), C.card, C.border)
    draw.SimpleText("PORTES", "LD.Caption", doorX, top + S(9), C.muted)
    draw.SimpleText(locks and "Verrouillage" or "Passage", "LD.Subhead", doorRight, top + S(7),
        locks and amber or tint, TEXT_ALIGN_RIGHT)

    surface.SetDrawColor(C.borderHover)
    surface.DrawRect(doorX, top + S(27), doorRight - doorX, 1)
    draw.SimpleText(locks and "Verrouiller" or "Ouvrir", "LD.Body", doorX, top + S(34), C.text)
    draw.SimpleText(locks and "Déverrouiller" or "Fermer", "LD.Body", secondX, top + S(34), C.text)
    draw.SimpleText(LDUI.Truncate(keys.primary, "LD.Small", controlW), "LD.Small", doorX, top + S(53), C.muted)
    draw.SimpleText(LDUI.Truncate(keys.secondary, "LD.Small", controlW), "LD.Small", secondX, top + S(53), C.muted)
    local modeKey = "Changer de mode · " .. keys.reload
    draw.SimpleText(LDUI.Truncate(modeKey, "LD.Small", doorRight - doorX - S(48)), "LD.Small",
        doorX, top + S(75), C.text)
    draw.SimpleText("320 u", "LD.Small", doorRight, top + S(75), C.muted, TEXT_ALIGN_RIGHT)

    if ia then
        local avatarLeft = left + doorW + gap
        local avatarW = innerW - doorW - gap
        local avatarX, avatarTextW = avatarLeft + S(12), avatarW - S(24)
        local hidden = ply:GetNWBool("LD_SiteAI.Hidden")
        local remaining = math.ceil(ply:GetNWFloat("LD_SiteAI.AvatarReady", 0) - now)
        local action = hidden and "Rendre visible" or "Masquer"
        if remaining > 0 then action = action .. " · " .. remaining .. " s" end
        LDUI.PaintBevel(avatarLeft, top, avatarW, rowH, S(5), C.inset, C.border)
        draw.SimpleText("HOLOGRAMME", "LD.Caption", avatarX, top + S(9), C.muted)
        draw.SimpleText(hidden and "Invisible" or "Visible", "LD.Subhead", avatarX, top + S(28),
            hidden and C.muted or tint)
        draw.SimpleText(action, "LD.Body", avatarX, top + S(54), remaining > 0 and C.muted or C.text)
        local shortcut = keys.sprint .. " + " .. keys.reload
        draw.SimpleText(LDUI.Truncate(shortcut, "LD.Small", avatarTextW), "LD.Small", avatarX, top + S(75), C.muted)
    end

    local recent = expires > now
    local text = recent and message or "Visez une porte ou son lecteur."
    local feedbackY = top + rowH + S(9)
    if scp then
        draw.SimpleText("Diagnostic · " .. keys.walk .. " + " .. keys.reload .. " · 600 u", "LD.Small",
            x + S(16), feedbackY, C.text)
        feedbackY = feedbackY + S(20)
    end
    draw.SimpleText(LDUI.Truncate(text, "LD.Body", w - S(32)), "LD.Body",
        x + S(16), feedbackY, recent and (feedbackOK and tint or amber) or C.muted)
end


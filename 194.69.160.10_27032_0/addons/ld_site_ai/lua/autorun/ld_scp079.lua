-- oink.industries
-- lua source: addons/ld_site_ai/lua/autorun/ld_scp079.lua
if SERVER then AddCSLuaFile() end

LD_SCP079 = LD_SCP079 or {}
local api = LD_SCP079
local powerKey = "LD.SCP079.Active"

-- État global synchronisé par le serveur (-> booléen).
function api.IsActive()
    return GetGlobalBool(powerKey, false)
end

-- Identifie le joueur du SCP-079 hors ligne (Player -> booléen).
function api.IsOffline(ply)
    return ply:Team() == TEAM_SCP079 and not api.IsActive()
end

-- Accès numérique du relais, uniquement pour le SCP-079 actif (Player -> nombre ou nil).
function api.GetAccessLevel(ply)
    if not IsValid(ply) or not ply:IsPlayer() or ply:Team() ~= TEAM_SCP079 then return end
    if not api.IsActive() or not ply:Alive() or (SERVER and ply.LDSpectateurActive) then return end
    return 5
end

if SERVER then
    -- L'ancienne variable de déconfinement sert provisoirement de commande serveur.
    local power = CreateConVar("079deconf", "0", 0, "Enable SCP-079 and allow noclip", 0, 1)

    -- Diffuse une transition unique vers les systèmes de jeu (booléen).
    local function sync(active)
        if api.IsActive() == active then return end
        SetGlobalBool(powerKey, active)
        hook.Run("LD.SCP079.PowerChanged", active)
    end

    -- Point d'entrée des futures mécaniques d'activation (booléen -> succès).
    function api.SetActive(active)
        if not isbool(active) then return false end
        power:SetBool(active)
        sync(power:GetBool())
        return true
    end

    cvars.AddChangeCallback("079deconf", function(_, _, value)
        sync((tonumber(value) or 0) ~= 0)
    end, "LD.SCP079.Power")
    sync(power:GetBool())
    return
end

-- Indique l'état hors ligne même quand le mode spectateur a retiré le relais.
hook.Add("HUDPaint", "LD.SCP079.Offline", function()
    local ply = LocalPlayer()
    local ui = _G.LDUI
    if not ui or not IsValid(ply) or not api.IsOffline(ply) then return end
    local S, C = ui.S, ui.C
    local w, h = S(340), S(64)
    local x, y = (ScrW() - w) / 2, ScrH() * 0.64
    ui.PaintBevel(x, y, w, h, S(8), C.scpBg, C.scpBright)
    draw.SimpleText("SCP-079 · DÉSACTIVÉ", "LD.Subhead", x + S(16), y + S(10), C.text)
    draw.SimpleText("Système hors ligne · Observation", "LD.Body", x + S(16), y + S(34), C.muted)
end)


-- oink.industries
-- lua source: addons/ark_voice/lua/ark_voice/cl_voice_binds.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

local function RSY(size)
    return math.Round(size * (ScrH() / 1080))
end

surface.CreateFont("ARK_RadioStatus", {
    font = "Poppins SemiBold",
    size = RSY(20),
    weight = 600,
    antialias = true
})

local radioReceptionMuted = false
local radioEmissionMuted = false

local function ToggleRadioReception()
    radioReceptionMuted = not radioReceptionMuted

    net.Start("ARK_VOICE_ToggleRadioReception")
        net.WriteBool(radioReceptionMuted)
    net.SendToServer()
end

local function ToggleRadioEmission()
    radioEmissionMuted = not radioEmissionMuted

    net.Start("ARK_VOICE_ToggleRadioEmission")
        net.WriteBool(radioEmissionMuted)
    net.SendToServer()
end

function ARK_GetRadioMuteState() return radioReceptionMuted, radioEmissionMuted end

hook.Add("HUDPaint", "ARK_VOICE_RadioStatusHUD", function()
    if ArkHUD and ArkHUD.IsEnabled and ArkHUD.IsEnabled() then return end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local inSquad = _G.SquadMembers and #_G.SquadMembers > 0

    if not inSquad then return end

    local scrW, scrH = ScrW(), ScrH()
    local x = scrW - 25
    local y = 120

    local receptionStatus = radioReceptionMuted and "OFF" or "ON"
    local emissionStatus = radioEmissionMuted and "OFF" or "ON"

    draw.SimpleText("Réception radio : " .. receptionStatus, "ARK_RadioStatus", x, y, Color(255, 255, 255), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
    draw.SimpleText("Émission radio : " .. emissionStatus, "ARK_RadioStatus", x, y + 25, Color(255, 255, 255), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
end)

concommand.Add("ark_radio_mute_reception", ToggleRadioReception, nil, "Toggle la réception radio de l'escouade")
concommand.Add("ark_radio_mute_emission", ToggleRadioEmission, nil, "Toggle l'émission radio de l'escouade")

_G.ARK_ToggleRadioReception = ToggleRadioReception
_G.ARK_ToggleRadioEmission = ToggleRadioEmission


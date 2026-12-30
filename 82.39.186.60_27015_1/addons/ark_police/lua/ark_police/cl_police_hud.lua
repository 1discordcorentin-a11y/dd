-- oink.industries
-- lua source: addons/ark_police/lua/ark_police/cl_police_hud.lua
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

-- HUD Keisatsu : countdown de garde à vue (détenu), badge en service,
-- cinématique de serment (nomination / recrutement).
-- Règles perf : early-out première ligne, zéro alloc par frame (couleurs et
-- vecteurs hoistés, scratchs mutés), état piloté par net (pas de scan NW).

local UI = ARK_POLICE_UI

-- ── État local (net-driven) ─────────────────────────────────────────────────
local gavEndsAt = 0
local oathEndsAt = 0
local oathLabel = ""

net.Receive("ArkPolice_GAVState", function()
    local remaining = net.ReadUInt(16)
    gavEndsAt = remaining > 0 and (CurTime() + remaining) or 0
end)

-- ── Serment ─────────────────────────────────────────────────────────────────
-- Orbite lente autour du nouveau gradé. Le fondu depuis/vers la caméra de jeu
-- est géré par ARK_CINE : on ne décrit ici que le plan lui-même.
local ORBIT_SWEEP = 260      -- degrés parcourus autour du joueur
local ORBIT_START = 200      -- décalage de départ (derrière l'épaule)
local _shotPos = Vector()

local function StartOathCinematic()
    local lp = LocalPlayer()
    if not IsValid(lp) or not ARK_CINE then return end

    local center = lp:GetPos() + Vector(0, 0, 45)
    local baseYaw = lp:EyeAngles().y + ORBIT_START

    ARK_CINE.Play({
        duration = 5.0,
        blendIn  = 0.9,
        blendOut = 1.2,
        shot = function(ply, t)
            local yaw  = math.rad(baseYaw + t * ORBIT_SWEEP)
            local dist = 165 - t * 40                 -- se rapproche doucement
            _shotPos.x = center.x + math.cos(yaw) * dist
            _shotPos.y = center.y + math.sin(yaw) * dist
            _shotPos.z = center.z + 30 - t * 10
            return _shotPos, (center - _shotPos):Angle(), 68 - t * 6
        end,
    })
end

net.Receive("ArkPolice_Oath", function()
    local rank = net.ReadString()
    oathLabel = (rank == "chef") and "CHEF KEISATSU" or
        ("KEISATSU — " .. string.upper(ARK_POLICE_CONFIG.RankLabel[rank] or rank))
    oathEndsAt = CurTime() + 5.0
    surface.PlaySound("ambient/energy/whiteflash.wav")
    local lp = LocalPlayer()
    if IsValid(lp) then
        lp:ScreenFade(SCREENFADE.IN, Color(230, 168, 60, 90), 0.6, 0.2)
    end
    StartOathCinematic()
end)

-- ── HUD ─────────────────────────────────────────────────────────────────────
local COL_BAR_BG   = Color(8, 10, 14, 200)
local COL_BAR_FILL = Color(186, 60, 60)
local COL_TEXT     = Color(236, 240, 246)
local COL_GOLD     = Color(255, 199, 88)
local COL_OATH     = Color(230, 168, 60)
local COL_DUTY_BG  = Color(8, 10, 14, 160)
local _oathCol     = Color(230, 168, 60, 255)
local _timeText, _timeVal = "", -1

local dutyCached, dutyNextCheck = false, 0

hook.Add("HUDPaint", "ArkPolice_HUD", function()
    local now = CurTime()
    local hasGAV = gavEndsAt > 0
    local hasOath = oathEndsAt > now

    -- Badge service : NW du LocalPlayer seul, throttlé à 2Hz.
    if now > dutyNextCheck then
        dutyNextCheck = now + 0.5
        local lp = LocalPlayer()
        dutyCached = IsValid(lp) and lp:GetNWBool("Ark_PoliceDuty", false) or false
    end

    if not hasGAV and not hasOath and not dutyCached then return end

    local sw, sh = ScrW(), ScrH()

    if hasGAV then
        if now >= gavEndsAt then
            gavEndsAt = 0
        else
            local remaining = math.floor(gavEndsAt - now)
            if remaining ~= _timeVal then
                _timeVal = remaining
                _timeText = string.format("%d:%02d", math.floor(remaining / 60), remaining % 60)
            end
            local w, h = sw * 0.24, sh * 0.052
            local x, y = (sw - w) / 2, sh * 0.08
            draw.RoundedBox(10, x, y, w, h, COL_BAR_BG)
            draw.SimpleText("GARDE À VUE", "ArkPolice_HUD", x + w * 0.03, y + h / 2, COL_GOLD,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(_timeText, "ArkPolice_HUD", x + w * 0.97, y + h / 2, COL_TEXT,
                TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end

    if hasOath then
        local left = oathEndsAt - now
        local a = math.Clamp(left < 1 and left * 255 or 255, 0, 255)
        _oathCol.a = a
        draw.SimpleText("SERMENT PRÊTÉ", "ArkPolice_HUD", sw / 2, sh * 0.72, _oathCol,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(oathLabel, "ArkPolice_Title", sw / 2, sh * 0.72 + sh * 0.045, _oathCol,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    if dutyCached then
        local w, h = sw * 0.105, sh * 0.03
        local x, y = sw - w - sw * 0.012, sh - h - sh * 0.16
        draw.RoundedBox(8, x, y, w, h, COL_DUTY_BG)
        draw.SimpleText("KEISATSU · EN SERVICE", "ArkPolice_Small", x + w / 2, y + h / 2, COL_GOLD,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end)


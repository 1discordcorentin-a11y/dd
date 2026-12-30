-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/revive/cl_revive.lua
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

-- Hmz

if not CLIENT then return end

local RNDX = include("rndx.lua")

ARK_Revive = ARK_Revive or {}
ARK_Revive.ClientCorpses = ARK_Revive.ClientCorpses or {}

surface.CreateFont("ARK_ReviveFont", {
    font      = "Chinese Rocks Rg",
    size      = 44,
    weight    = 800,
    antialias = true,
})

surface.CreateFont("ARK_ReviveKeyFont", {
    font      = "Chakra Petch",
    size      = 34,
    weight    = 900,
    antialias = true,
})

surface.CreateFont("ARK_ReviveSmallFont", {
    font      = "Roboto",
    size      = 24,
    weight    = 600,
    antialias = true,
})

net.Receive("ARK_Revive_Mark", function()
    local victim  = net.ReadEntity()
    local pos     = net.ReadVector()
    local ang     = net.ReadAngle()
    local faction = net.ReadString()
    local expire  = net.ReadFloat()
    if not IsValid(victim) then return end

    ARK_Revive.ClientCorpses[victim] = {
        pos     = pos,
        ang     = ang,
        faction = faction,
        expire  = expire,
    }
end)

net.Receive("ARK_Revive_Unmark", function()
    local victim = net.ReadEntity()
    if not IsValid(victim) then return end
    ARK_Revive.ClientCorpses[victim] = nil
end)

local function CanLocalRevive(data)
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() then return false end

    local myFaction = lp:GetNWString("CharacterFaction", "")
    if myFaction == "" or myFaction == data.faction then return false end

    return true
end

local COL_BG     = Color(18, 18, 22, 235)
local COL_ACCENT = Color(214, 48, 49)
local COL_TEXT   = Color(245, 245, 245)
local COL_SUB    = Color(190, 190, 195)

hook.Add("PostDrawTranslucentRenderables", "ARK_Revive_DrawPrompts", function(_, bSkybox)
    if ArkCam and ArkCam.Propre then return end   -- mode propre de l'outil de tournage (ark_tournage)
    if bSkybox then return end

    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local now    = CurTime()
    local eyePos = lp:EyePos()

    for victim, data in pairs(ARK_Revive.ClientCorpses) do
        if now > data.expire then
            ARK_Revive.ClientCorpses[victim] = nil
        elseif CanLocalRevive(data) then
            local base = data.pos + Vector(0, 0, 78)
            local dist = eyePos:Distance(base)

            if dist <= ARK_Revive.DrawDistance then
                local ang = Angle(0, (eyePos - base):Angle().y + 90, 90)
                local remain = math.max(0, math.ceil(data.expire - now))

                cam.Start3D2D(base, ang, 0.1)
                    local w, h = 280, 84

                    RNDX.Draw(14, -w / 2, -h / 2, w, h, COL_BG)
                    RNDX.Draw(14, -w / 2, -h / 2, 6, h, COL_ACCENT, RNDX.NO_TR + RNDX.NO_BR)

                    local keySize = 52
                    local keyX = -w / 2 + 22
                    local keyY = -keySize / 2
                    RNDX.Draw(8, keyX, keyY, keySize, keySize, COL_ACCENT)
                    draw.SimpleText("E", "ARK_ReviveKeyFont", keyX + keySize / 2, 0,
                        COL_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

                    local textX = keyX + keySize + 18
                    draw.SimpleText("Relever", "ARK_ReviveFont", textX, -12,
                        COL_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                    draw.SimpleText(remain .. "s restantes", "ARK_ReviveSmallFont", textX, 20,
                        COL_SUB, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                cam.End3D2D()
            end
        end
    end
end)

local nextReviveTry = 0
local chatOpen = false

hook.Add("StartChat", "ARK_Revive_ChatOpen", function() chatOpen = true end)
hook.Add("FinishChat", "ARK_Revive_ChatClose", function() chatOpen = false end)

hook.Add("Think", "ARK_Revive_InputCheck", function()
    local now = CurTime()
    if now < nextReviveTry then return end
    if chatOpen then return end

    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() then return end
    if not input.IsKeyDown(KEY_E) then return end

    local myPos = lp:GetPos()
    local best, bestDist

    for victim, data in pairs(ARK_Revive.ClientCorpses) do
        if now <= data.expire and IsValid(victim) and CanLocalRevive(data) then
            local d = myPos:Distance(data.pos)
            if d <= ARK_Revive.Distance and (not bestDist or d < bestDist) then
                best, bestDist = victim, d
            end
        end
    end

    if IsValid(best) then
        nextReviveTry = now + 1
        net.Start("ARK_Revive_Do")
            net.WriteEntity(best)
        net.SendToServer()
    end
end)


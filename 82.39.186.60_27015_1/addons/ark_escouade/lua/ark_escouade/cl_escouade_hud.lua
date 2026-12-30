-- oink.industries
-- lua source: addons/ark_escouade/lua/ark_escouade/cl_escouade_hud.lua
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

if not _G.SquadMembers then _G.SquadMembers = {} end

include("ark_escouade/cl_escouade_shared_drawing.lua")

local RNDX        = include("rndx.lua")
local RNDX_Draw   = RNDX.Draw

local baseW, baseH = 1920, 1080
local scaleX, scaleY = ScrW() / baseW, ScrH() / baseH
local function RSX(v) return v * scaleX end
local function RSY(v) return v * scaleY end
local function RFS(v) return v * math.min(scaleX, scaleY) end

local GOLD        = Color(255, 199, 88)
local TEXT_WHITE  = Color(232, 239, 248)
local TEXT_SHADOW = Color(0, 0, 0, 230)

local HP_BG       = Color(38, 16, 18, 210)
local HP_FG       = Color(232, 72, 72)
local CK_BG       = Color(16, 26, 46, 210)
local CK_FG       = Color(58, 140, 245)

local LEADER_ICON = "ark_escouade/ark_leader_crown.png"

local function RefreshFonts()
    surface.CreateFont("SquadHUDName", { font = "Poppins SemiBold", size = RFS(18), weight = 600, antialias = true })
    surface.CreateFont("SquadHUDVal",  { font = "Poppins SemiBold", size = RFS(13), weight = 600, antialias = true })
end
RefreshFonts()

local crownMat = Material(LEADER_ICON, "noclamp smooth")

local LAYOUT
local function RebuildLayout()
    scaleX, scaleY = ScrW() / baseW, ScrH() / baseH
    LAYOUT = {
        startX  = RSX(20),
        startY  = RSY(220),
        gap     = RSX(14),
        avatar  = RSY(56),
        barW    = RSX(190),
        barH    = RSY(16),
        barTop  = RSY(26),
        barGap  = RSY(6),
        spacing = RSY(14),
    }
    local barsBottom = LAYOUT.barTop + LAYOUT.barH * 2 + LAYOUT.barGap
    LAYOUT.avatarOffsetY = math.max(0, barsBottom - LAYOUT.avatar)
    LAYOUT.height = math.max(LAYOUT.avatar + LAYOUT.avatarOffsetY, barsBottom)
    LAYOUT.width  = LAYOUT.avatar + LAYOUT.gap + LAYOUT.barW
end
RebuildLayout()

hook.Add("OnScreenSizeChanged", "Ark_Squad_RescaleHUD", function()
    RebuildLayout()
    RefreshFonts()
end)

local anim = {}

local function Ark_Escouade_HasOtherSquadMember()
    if not _G.SquadMembers or #_G.SquadMembers == 0 then return false end
    local me = LocalPlayer()
    if not IsValid(me) then return false end
    local sid = me:SteamID64()
    for _, d in ipairs(_G.SquadMembers) do
        if d.steamid and d.steamid ~= sid then return true end
    end
    return false
end

local function DrawMemberCard(memberData, x, y, ft)
    local L = LAYOUT
    local sid = memberData.steamid or memberData.name or tostring(memberData)
    local ply = memberData.ply

    local hpCur, hpMax = memberData.hp or 0, memberData.maxHp or 100
    local ckCur, ckMax = memberData.chakra or 0, memberData.maxChakra or 100
    local hpPct = math.Clamp(hpCur / math.max(hpMax, 1), 0, 1)
    local ckPct = math.Clamp(ckCur / math.max(ckMax, 1), 0, 1)

    local st = anim[sid]
    if not st then
        st = { hp = hpPct, ck = ckPct }
        anim[sid] = st
    end
    st.hp   = Lerp(ft * 9, st.hp, hpPct)
    st.ck   = Lerp(ft * 9, st.ck, ckPct)
    st.seen = true

    local av = L.avatar
    local cx = x + av / 2
    local cy = y + L.avatarOffsetY + av / 2

    if IsValid(ply) then
        DrawHeadPreview(cx, cy, av, ply)
    else
        draw.SimpleText("?", "SquadHUDName", cx, cy, TEXT_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local contentX = x + av + L.gap

    local displayName = memberData.name or "???"
    if IsValid(ply) and ARK_KnowList_ClientIsKnown and not ARK_KnowList_ClientIsKnown(ply) then
        displayName = "???"
    end

    local isLeader = memberData.isLeader
    local nameY = y + RSY(2)
    local nameX = contentX
    if isLeader then
        local icon = RSY(16)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(crownMat)
        surface.DrawTexturedRect(contentX, nameY + RSY(2), icon, icon)
        nameX = contentX + icon + RSX(6)
    end
    draw.SimpleTextOutlined(displayName, "SquadHUDName", nameX, nameY, isLeader and GOLD or TEXT_WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, TEXT_SHADOW)

    local barX = contentX
    local barW = L.barW
    local barH = L.barH
    local r = barH / 2
    local hpY = y + L.barTop
    local ckY = hpY + barH + L.barGap
    local valCX = barX + barW / 2

    RNDX_Draw(r, barX, hpY, barW, barH, HP_BG)
    if st.hp > 0.001 then
        RNDX_Draw(r, barX, hpY, math.max(barW * st.hp, barH), barH, HP_FG)
    end
    -- texte formate seulement quand la valeur change (cache dans st)
    if st.lhc ~= hpCur or st.lhm ~= hpMax then
        st.lhc, st.lhm = hpCur, hpMax
        st.hpText = string.format("%d / %d", math.Round(hpCur), math.Round(hpMax))
    end
    draw.SimpleTextOutlined(st.hpText,
        "SquadHUDVal", valCX, hpY + barH / 2, TEXT_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, TEXT_SHADOW)

    RNDX_Draw(r, barX, ckY, barW, barH, CK_BG)
    if st.ck > 0.001 then
        RNDX_Draw(r, barX, ckY, math.max(barW * st.ck, barH), barH, CK_FG)
    end
    if st.lcc ~= ckCur or st.lcm ~= ckMax then
        st.lcc, st.lcm = ckCur, ckMax
        st.ckText = string.format("%d / %d", math.Round(ckCur), math.Round(ckMax))
    end
    draw.SimpleTextOutlined(st.ckText,
        "SquadHUDVal", valCX, ckY + barH / 2, TEXT_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, TEXT_SHADOW)
end

hook.Add("HUDPaint", "ARK_Escouade_DrawHUD", function()
    if ArkHUD and ArkHUD.IsEnabled and ArkHUD.IsEnabled() then return end
    if _G.ARK_CINEMA_ACTIVE then return end
    if not Ark_Escouade_HasOtherSquadMember() then return end

    local localPly = LocalPlayer()
    if not IsValid(localPly) then return end
    local mySid = localPly:SteamID64()
    local ft = FrameTime()

    for _, st in pairs(anim) do st.seen = false end

    local L = LAYOUT
    local y = L.startY
    for _, memberData in ipairs(_G.SquadMembers) do
        if memberData.steamid ~= mySid and memberData.name and memberData.name ~= "" then
            DrawMemberCard(memberData, L.startX, y, ft)
            y = y + L.height + L.spacing
        end
    end

    for sid, st in pairs(anim) do
        if not st.seen then anim[sid] = nil end
    end
end)


-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/channel/sh_channel.lua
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

AddCSLuaFile()

if SERVER then
    util.AddNetworkString("ARK_Channel_Start")
    util.AddNetworkString("ARK_Channel_Stop")
    util.AddNetworkString("ARK_Channel_Sync")
end

ARK_CHANNEL = ARK_CHANNEL or {}

if SERVER then include("ark_sv_blocs/ark_core/channel/sh_channel.lua")() end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/ark_core/channel/sh_channel.lua, plus envoyee aux joueurs

if CLIENT then

    local channelAlpha = 0

    -- Couleurs mutables réutilisées + cache du nom formaté (gsub/upper par frame évités)
    local COL_BG   = Color(0, 0, 0, 255)
    local COL_FILL = Color(180, 100, 255, 255)
    local COL_TIME = Color(255, 255, 255, 255)
    local COL_NAME = Color(200, 150, 255, 255)
    local cachedChannelID, cachedDisplayName = nil, ""
    local cachedLabelSrc = nil

    hook.Add("HUDPaint", "ARK_Channel_Bar", function()
        local ply = LocalPlayer()
        if not IsValid(ply) then return end

        local endTime = ply:GetNWFloat("Ark_ChannelEnd", 0)
        if endTime <= 0 then
            channelAlpha = math.Approach(channelAlpha, 0, FrameTime() * 500)
            if channelAlpha <= 0 then return end
        else
            channelAlpha = math.Approach(channelAlpha, 255, FrameTime() * 1000)
        end

        if not ply:GetNWBool("Ark_Channeling", false) and channelAlpha <= 0 then return end

        if ply:GetNWFloat("Ark_CastEndTime", 0) > 0 then return end

        -- LES ACTIONS RP ONT LEUR PROPRE BARRE (rp_actions/cl_rp_bar.lua).
        -- Sans cette sortie, les deux se dessinaient l'une sur l'autre.
        if ply:GetNWString("Ark_ChannelStyle", "") == "rp" then return end

        local remaining = math.max(0, endTime - CurTime())
        local channelID = ply:GetNWString("Ark_ChannelID", "")

        if not ply._channelBarStart then
            ply._channelBarStart = CurTime()
            ply._channelBarDuration = endTime - CurTime()
        end

        if remaining <= 0 and endTime > 0 then
            ply._channelBarStart = nil
            ply._channelBarDuration = nil
        end

        local total = ply._channelBarDuration or 1
        local progress = 1 - (remaining / total)
        progress = math.Clamp(progress, 0, 1)

        local barW = 300
        local barH = 20
        local x = ScrW() / 2 - barW / 2
        local y = ScrH() * 0.65

        local alpha = channelAlpha

        COL_BG.a   = alpha * 0.8
        COL_FILL.a = alpha
        COL_TIME.a = alpha
        COL_NAME.a = alpha

        draw.RoundedBox(6, x - 2, y - 2, barW + 4, barH + 4, COL_BG)
        draw.RoundedBox(4, x, y, barW * progress, barH, COL_FILL)

        local timeText = string.format("%.1fs", remaining)
        draw.SimpleText(timeText, "DermaDefaultBold", x + barW + 10, y + barH / 2,
            COL_TIME, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        -- LE LIBELLE VIENT DE L'APPELANT quand il en fournit un. Auparavant on
        -- affichait la cle technique avec ses tirets bas remplaces par des
        -- espaces : le joueur lisait "Eat ramen (Canalisation)".
        local label = ply:GetNWString("Ark_ChannelLabel", "")
        if label ~= cachedLabelSrc or channelID ~= cachedChannelID then
            cachedLabelSrc = label
            cachedChannelID = channelID
            if label ~= "" then
                cachedDisplayName = label
            else
                local displayName = string.gsub(channelID, "_", " ")
                displayName = string.upper(string.sub(displayName, 1, 1)) .. string.sub(displayName, 2)
                cachedDisplayName = displayName .. " (Canalisation)"
            end
        end
        draw.SimpleText(cachedDisplayName, "DermaDefaultBold",
            x + barW / 2, y - 12, COL_NAME, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
    end)
end

hook.Add("SetupMove", "ARK_Channel_Movement", function(ply, mv)
    if not IsValid(ply) then return end

    local isChanneling = false
    if SERVER then
        isChanneling = ply.Ark_ChannelActive and ply.Ark_ChannelData and ply.Ark_ChannelData.opts.canMove == false
    else
        -- MEME condition que le serveur : seule une canalisation qui interdit
        -- le deplacement ralentit. Sans le second test, toute action RP ou l'on
        -- marche librement bridait quand meme le joueur, chez lui seulement.
        isChanneling = ply:GetNWBool("Ark_Channeling", false)
                   and ply:GetNWBool("Ark_ChannelSlow", false)
    end

    if isChanneling then
        local mult = ARK_E and ARK_E("channel_move_speed_mult") or 0.3
        if mult <= 0 then
            mv:SetMaxSpeed(0)
        else
            mv:SetMaxSpeed(mv:GetMaxSpeed() * mult)
            mv:SetMaxClientSpeed(mv:GetMaxSpeed())
        end
    end
end)

print("[ARKAIA CHANNEL] Systeme Channeled Abilities charge")


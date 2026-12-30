-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/hud/cl_hide_default.lua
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

local HideElement = {

    ["CHudHealth"] = true,
    ["CHudBattery"] = true,
    ["CHudAmmo"] = true,
    ["CHudSecondaryAmmo"] = true,
    ["CHudWeaponSelection"] = true,
    ["CHudWeaponName"] = true,
    ["CHudCrosshair"] = true,
    ["CHudPickupHistory"] = true,
    ["CHudDamageIndicator"] = true,

    ["CHudDeathNotice"] = true,

    ["DarkRP_HUD"] = true,
    ["DarkRP_EntityDisplay"] = true,
    ["DarkRP_LocalPlayerHUD"] = true,
    ["DarkRP_Hungermod"] = true,
    ["DarkRP_Agenda"] = true,
    ["DarkRP_LockdownHUD"] = true,
    ["DarkRP_ArrestedHUD"] = true,
    ["DarkRP_ChatReceivers"] = true,
}

-- Un seul hook HUDShouldDraw consolidé (le moteur appelle ce hook ~20x par frame,
-- chaque hook séparé multiplie le coût). Regroupe : éléments Sandbox/DarkRP,
-- CHudVoiceStatus et tout ce qui contient "Voice"/"voice_".
-- 09/12/2026 (FPS) : appele ~50 fois par image. La reponse pour un nom ne change jamais : gardee par nom
-- (true = a cacher, false = rien a dire) ; seul le test du joueur reste a chaque appel pour un nom a cacher.
-- Coupe-circuit serveur : ark_hud_masquage_rapide 0 (sh_ark_hud_reglages.lua), lu une fois par image.
local masqueParNom = {}
local masqueImage, masqueOn, cvMasquage = -1, true, nil

hook.Add("HUDShouldDraw", "ARK_HideAllSandboxDarkRP", function(name)
    if not name then return end

    local img = FrameNumber()
    if img ~= masqueImage then
        masqueImage = img
        cvMasquage = cvMasquage or GetConVar("ark_hud_masquage_rapide")
        masqueOn = cvMasquage == nil or cvMasquage:GetBool()
    end
    if masqueOn then
        local m = masqueParNom[name]
        if m == nil then
            m = (HideElement[name] or name == "CHudVoiceStatus" or string.find(name, "Voice") or string.find(name, "voice_")) and true or false
            masqueParNom[name] = m
        end
        if m and IsValid(LocalPlayer()) then return false end
        return
    end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    -- Weapon selector GMod toujours cache : le staff utilise la roue de modes
    -- custom (ark_staff/ark_mode/cl_staff_modewheel), pas le selecteur natif.
    if HideElement[name] then return false end

    if name == "CHudVoiceStatus" then return false end
    if string.find(name, "Voice") then return false end
    if string.find(name, "voice_") then return false end
end)

hook.Add("InitPostEntity", "ARK_KillGamemodeDeathNotice", function()
    timer.Simple(0, function()
        local gm = gmod.GetGamemode()
        if gm then
            gm.AddDeathNotice = function() end
            gm.DrawDeathNotice = function() end
        end
    end)
end)

hook.Add("PrePlayerDrawName", "ARK_HidePlayerNameAndHealth", function(ply)
    return false
end)

hook.Add("HUDDrawTargetID", "ARK_HideTargetID", function()
    return false
end)

hook.Add("DrawEntityDisplay", "ARK_HideDarkRPNames", function()
    return false
end)

hook.Add("EntityEmitSound", "ARK_BlockWeaponSwitch", function(data)
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    if ply:GetNWBool("BuilderMode", false) then return end

    if string.find(data.SoundName, "Weapon_Switch", 1, true) then
        return false
    end
end)

hook.Add("HUDItemPickedUp", "ARK_BlockItemPickupHUD", function() return true end)
hook.Add("HUDWeaponPickedUp", "ARK_BlockWeaponPickupHUD", function() return true end)
hook.Add("HUDAmmoPickedUp", "ARK_BlockAmmoPickupHUD", function() return true end)

-- Closures hoistées : créer 6 fonctions anonymes par frame = pression GC inutile.
-- Réassigner la même référence chaque frame est quasi gratuit.
local NOOP = function() end

hook.Add("HUDPaint", "ARK_KillSandboxPickupHistory", function()
    local gm = gmod.GetGamemode()
    if not gm then return end

    gm.HUDPickupHistory     = NOOP
    gm.HUDItemPickedUp      = NOOP
    gm.HUDWeaponPickedUp    = NOOP
    gm.HUDAmmoPickedUp      = NOOP
    gm.HUDDrawPickupHistory = NOOP
    gm.HUDDrawTargetID      = NOOP
end)

hook.Add("HUDPaintBackground", "ARK_BlockBackgroundHUD", function() return false end)
hook.Add("PostDrawHUD", "ARK_BlockPostDrawHUD", function() end)
hook.Add("PreDrawHUD", "ARK_BlockPreDrawHUD", function() end)

hook.Add("HUDPaint", "ARK_ForceHideSteamVoice", function()
    if GAMEMODE and GAMEMODE.DrawVoiceHUD then
        GAMEMODE.DrawVoiceHUD = NOOP
    end
end)

hook.Add("InitPostEntity", "ARK_KillSteamVoicePanels", function()
    timer.Simple(0, function()

        if IsValid(g_VoicePanelList) then
            g_VoicePanelList:SetVisible(false)
            g_VoicePanelList:SetAlpha(0)
            g_VoicePanelList.Paint = function() end
            g_VoicePanelList.Think = function() end
        end

        -- Enforce throttlé : pas besoin de forcer l'invisibilité à chaque frame
        local nextKill = 0
        hook.Add("Think", "ARK_ForceKillVoicePanels", function()
            local now = CurTime()
            if now < nextKill then return end
            nextKill = now + 0.5

            if IsValid(g_VoicePanelList) then
                g_VoicePanelList:SetVisible(false)
                g_VoicePanelList:SetAlpha(0)
            end
        end)
    end)
end)

-- (30/09/2026) Plus de hook PlayerStartVoice qui renvoie true : il ARRETAIT la chaine,
-- et le HUD de qui parle (cl_voice.lua), le volume d'escouade et la bulle Jikuton
-- n'etaient jamais prevenus. Le panneau vocal d'origine reste coupe par le
-- remplacement de GAMEMODE.PlayerStartVoice ci-dessous et par ARK_KillSteamVoicePanels.


hook.Add("InitPostEntity", "ARK_OverrideVoicePanelCreation", function()
    if GAMEMODE then
        GAMEMODE.PlayerStartVoice = function(self, ply) end
        GAMEMODE.PlayerEndVoice   = function(self, ply) end
    end
end)


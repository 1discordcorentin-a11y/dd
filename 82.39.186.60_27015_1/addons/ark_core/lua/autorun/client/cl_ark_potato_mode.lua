-- oink.industries
-- lua source: addons/ark_core/lua/autorun/client/cl_ark_potato_mode.lua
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

-- DEPRECIE : remplace par le menu /fps (ark_fpsboost, carte ULTRA).
--
-- L'ancien mode potato posait des cvars BLOQUEES par GMod (mat_picmip,
-- r_waterforceexpensive... -> erreurs "Command is blocked!"), supprimait
-- les herbes de la map (r_drawdetailprops, interdit map) et rechargeait
-- les materiaux en pleine partie (mat_specular/bumpmap -> freeze/crash).
--
-- Ce fichier ne garde que :
--  - la migration ONE-SHOT des anciens utilisateurs (restaure les cvars
--    posees par l'ancien potato, efface le flag, pointe vers /fps)
--  - l'API ArkPotato.IsEnabled() (consommee par cl_ark_reshade)
--  - la redirection /potato -> menu /fps
--  - l'auto-detect FPS bas qui suggere /fps
-- ───────────────────────────────────────────────────────────────

if SERVER then return end

ArkPotato = ArkPotato or {}

local function IsPotatoMode()
    return file.Read("ark_potato_mode.txt", "DATA") == "enabled"
end

local _potatoCached = IsPotatoMode()

function ArkPotato.IsEnabled()
    return _potatoCached
end

-- Valeurs a restaurer chez les ex-potato (uniquement ce que l'ancien mode
-- posait REELLEMENT — les bloquees n'ont jamais pu etre appliquees).
local MIGRATE_RESTORE = {
    r_lod               = "-1",
    r_shadows           = "1",
    r_shadowmaxrendered = "32",
    r_3dsky             = "1",
    r_drawdetailprops   = "1",
    -- mat_specular/bumpmap : reload materiaux, fait au spawn (le chargement
    -- absorbe le hitch) — meme fenetre que ULTRA_HEAVY de cl_fpsboost
    mat_specular        = "1",
    mat_bumpmap         = "1",
}

hook.Add("InitPostEntity", "ArkPotato_Migrate", function()
    timer.Simple(4, function()
        if not IsPotatoMode() then return end

        _potatoCached = false
        file.Write("ark_potato_mode.txt", "disabled")

        for cvar, value in pairs(MIGRATE_RESTORE) do
            pcall(RunConsoleCommand, cvar, value)
        end

        chat.AddText(
            Color(255, 200, 0), "[Arkaïa Potato] ",
            color_white, "Le mode potato est remplacé par le menu ",
            Color(255, 255, 100), "/fps",
            color_white, " (carte ULTRA pour les petits PC). Tes réglages ont été restaurés."
        )
    end)

    -- Auto-detect FPS bas : suggere le menu /fps (plus de /potato)
    timer.Simple(10, function()
        local samples = {}
        local sampleHook = "ArkPotato_FPSSample_" .. tostring(SysTime())

        hook.Add("Think", sampleHook, function()
            samples[#samples + 1] = 1 / FrameTime()
        end)

        timer.Simple(30, function()
            hook.Remove("Think", sampleHook)
            if #samples == 0 then return end

            local sum = 0
            for _, fps in ipairs(samples) do sum = sum + fps end
            local avgFPS = sum / #samples

            print(string.format("[ARK POTATO] FPS moyen sur 30s = %.1f", avgFPS))

            if avgFPS < 40 then
                chat.AddText(
                    Color(255, 100, 0), "[Arkaïa Performance] ",
                    color_white, string.format("Tu tournes à %.0f FPS. Tape ", avgFPS),
                    Color(255, 255, 100), "/fps",
                    color_white, " et choisis PERFORMANCE ou ULTRA."
                )
            end
        end)
    end)
end)

-- /potato -> menu /fps (l'ancien systeme n'existe plus)
hook.Add("OnPlayerChat", "ArkPotato_Cmd", function(ply, text)
    if ply ~= LocalPlayer() then return end
    local cmd = string.lower(string.Trim(text or ""))

    if cmd == "/potato" or cmd == "/potato on" or cmd == "/potato off" or cmd == "/potato status" then
        chat.AddText(Color(255, 200, 0), "[Arkaïa Potato] ", color_white,
            "Remplacé par le menu ", Color(255, 255, 100), "/fps", color_white, ".")
        if ARK_FPS_OpenMenu then ARK_FPS_OpenMenu() end
        return true
    end
end)

print("[ARK POTATO] Deprecie — redirige vers /fps (carte ULTRA)")


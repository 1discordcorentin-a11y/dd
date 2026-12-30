-- oink.industries
-- lua source: addons/ark_no_hints/lua/autorun/client/cl_no_sandbox_hints.lua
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

local HINT_CLASSES = {
    "OpeningMenu",
    "Annoy1", "Annoy2", "Annoy3",
    "Undone",
    "ContextMenu",
    "DisableSpawnEffects",
    "PhysgunFreeze", "PhysgunUse",
    "FlashlightUsed",
    "ToolgunHelp",
}

local function ArkaiaNoop() end

local function KillHints()

    for _, class in ipairs(HINT_CLASSES) do
        timer.Remove("HintSystem_" .. class)
    end

    local ply = LocalPlayer()
    if IsValid(ply) and ply.SuppressHint then
        for _, class in ipairs(HINT_CLASSES) do
            ply:SuppressHint(class)
        end
    end

    HintSystem_DisplayHint = ArkaiaNoop
    HintSystem_OpenHelp    = ArkaiaNoop
end

hook.Add("Initialize",       "ArkaiaKillSandboxHints_Init", KillHints)
hook.Add("InitPostEntity",   "ArkaiaKillSandboxHints_Post", KillHints)
hook.Add("OnEntityCreated",  "ArkaiaKillSandboxHints_FirstEnt", function()
    KillHints()
    hook.Remove("OnEntityCreated", "ArkaiaKillSandboxHints_FirstEnt")
end)

hook.Add("HUDPaint", "ArkaiaKillSandboxHints_Watchdog", function()
    if HintSystem_DisplayHint ~= ArkaiaNoop then
        HintSystem_DisplayHint = ArkaiaNoop
    end
end)

local BLOCKED_PATTERNS = {
    "menu principal",
    "Shift enfonc",
    "touche %u?chap",
    "force the main menu",
}

if notification and notification.AddLegacy then
    local orig = notification.AddLegacy
    notification.AddLegacy = function(text, ntype, length)
        if isstring(text) then
            for _, pat in ipairs(BLOCKED_PATTERNS) do
                if string.find(text, pat) then return end
            end
        end
        return orig(text, ntype, length)
    end
end


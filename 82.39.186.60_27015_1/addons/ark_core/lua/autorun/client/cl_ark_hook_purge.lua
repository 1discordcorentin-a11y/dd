-- oink.industries
-- lua source: addons/ark_core/lua/autorun/client/cl_ark_hook_purge.lua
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

if SERVER then return end

local function PurgeHooks()

    if widgets and widgets.PlayerTick then
        widgets.PlayerTick = function() end
    end
    hook.Remove("PlayerTick", "TickWidgets")

    hook.Remove("PreventScreenClicks",       "SuperDOFPreventClicks")
    hook.Remove("PostRender",                "RenderFrameBlend")
    hook.Remove("PreRender",                 "PreRenderFrameBlend")
    hook.Remove("Think",                     "DOFThink")
    hook.Remove("RenderScreenspaceEffects",  "RenderBokeh")
    hook.Remove("NeedsDepthPass",            "NeedsDepthPass_Bokeh")
end

hook.Add("PreGamemodeLoaded", "ARK_HookPurge_Early", PurgeHooks)
hook.Add("InitPostEntity",    "ARK_HookPurge_Late",  PurgeHooks)

timer.Create("ARK_HookPurge_Persist", 30, 0, PurgeHooks)

print("[ARK HookPurge] Client charge - widgets/DOF/Bokeh purges")


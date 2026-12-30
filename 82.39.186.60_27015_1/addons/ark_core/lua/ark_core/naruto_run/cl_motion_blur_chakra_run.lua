-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/naruto_run/cl_motion_blur_chakra_run.lua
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

local function cvApply(name, val)
    -- 09/12 : les pp_motion_blur* viennent du mode Sandbox, absents ici : « Unknown command » a chaque appel.
    if not ConVarExists(name) then return end
    RunConsoleCommand(name, tostring(val))
end

local function applyDefaultMotionBlur()
    cvApply("mat_motion_blur_enabled", 1)
    cvApply("pp_motion_blur", 0)
    cvApply("pp_motion_blur_vel", 1)
    cvApply("pp_motion_blur_vel_mul", 24000)
    cvApply("pp_motion_blur_vel_adv", 0)
    cvApply("pp_motion_blur_mouse", 0)
    cvApply("pp_motion_blur_view_punch", 0)
    cvApply("pp_motion_blur_shoot", 0)
end

local wasChakraRun = false

hook.Add("InitPostEntity", "Ark_MotionBlur_ChakraDefaults", function()
    applyDefaultMotionBlur()
    wasChakraRun = false
end)

hook.Add("Think", "Ark_MotionBlur_ChakraRun", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then
        if wasChakraRun then
            cvApply("pp_motion_blur", 0)
            wasChakraRun = false
        end
        return
    end

    if not lp:Alive() then
        if wasChakraRun then
            cvApply("pp_motion_blur", 0)
            wasChakraRun = false
        end
        return
    end

    local inChakraRun = lp:GetNWBool("IsNarutoRunning", false)
    if inChakraRun == wasChakraRun then return end
    wasChakraRun = inChakraRun
    cvApply("pp_motion_blur", inChakraRun and 1 or 0)
end)


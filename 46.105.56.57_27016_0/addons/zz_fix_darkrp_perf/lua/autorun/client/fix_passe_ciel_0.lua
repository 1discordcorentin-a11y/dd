-- oink.industries
-- lua source: addons/zz_fix_darkrp_perf/lua/autorun/client/fix_passe_ciel.lua
-- =====================================================================
--  Sunset EasyRP — Dessin du monde : rien a dessiner dans la passe du ciel
--
--  SUNSET PERF 21/12/2026 : capture client du 21/12 a 21h32 (114 joueurs, 28 images/s).
--  Les evenements Pre/PostDrawOpaqueRenderables et Pre/PostDrawTranslucentRenderables
--  coutent 2,8 ms par image (81 fonctions) et tournent 2 fois par image : une pour la
--  carte, une pour le decor lointain (ciel 3D). Personne n'a rien a y dessiner : ces
--  fonctions dessinent des pancartes, cartes, cordes, plantes, neige... dans la carte.
--  La plupart le verifient deja, une par une ; les autres refaisaient tout leur travail
--  (corde des menottes, plaques, poissons, livraisons, tableaux, plantations...) et
--  dessinaient une 2e fois, au mauvais endroit.
--
--  Ici : un seul test, passe avant tous les autres, arrete l'evenement pendant la passe
--  du ciel 3D (3e argument de l'evenement, jamais vrai pour la carte, meme quand le
--  joueur a coupe le ciel 3D avec r_3dsky 0).
--  « return false » : le moteur continue de dessiner normalement (true l'en empecherait).
--
--  Coupure, chez soi : sunset_passe_ciel 0. Nouveau fichier : arrive au prochain
--  redemarrage. Un addon qui voudrait vraiment dessiner dans le ciel 3D doit poser son
--  hook avec HOOK_MONITOR_HIGH (passe avant celui-ci).
-- =====================================================================

local EVENTS = {
    "PreDrawOpaqueRenderables", "PostDrawOpaqueRenderables",
    "PreDrawTranslucentRenderables", "PostDrawTranslucentRenderables",
}

local cvActif = CreateClientConVar("sunset_passe_ciel", "1", true, false,
    "1 = les addons ne dessinent rien pendant la passe du ciel 3D, 0 = comme avant")

local function passeCiel(_, _, bCiel3D)
    if bCiel3D then return false end
end

-- L'ordre des hooks n'est garanti qu'avec la bibliotheque de Srlion (celle de la prod)
local function poser()
    local b = cvActif:GetBool() and hook.Author == "Srlion" and HOOK_HIGH ~= nil
    for _, sEvent in ipairs(EVENTS) do
        if b then
            hook.Add(sEvent, "SunsetPasseCiel", passeCiel, HOOK_HIGH)
        else
            hook.Remove(sEvent, "SunsetPasseCiel")
        end
    end
end

poser()
cvars.AddChangeCallback("sunset_passe_ciel", poser, "SunsetPasseCiel")


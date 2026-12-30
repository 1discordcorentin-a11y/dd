-- oink.industries
-- lua source: addons/ark_core/lua/autorun/ark_lawless_zone.lua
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

-- Zone "Vallée sans loi" (RETIREE le 23/12/2026) : etait le SEUL endroit ou tomber au combat etait relevable (systeme
-- de releve, cf ark_core/revive). Plus de mort definitive automatique (RPK) ici :
-- la releve remplace le RPK. Message d'entree a l'ecran (style bulle NLR).
-- Contour du bassin (polygone vu de dessus) defini dans ARK_COORDS.LawlessZones
-- (sh_ark_coordinates.lua), le meme que ARK_COORDS.ReviveZones.

-- ─── Helper partage (serveur + client) ──────────────────────────
function ARK_IsInLawlessZone(pos)
    if not pos or not ARK_ZoneContient then return false end
    local zones = ARK_COORDS and ARK_COORDS.LawlessZones
        and (ARK_COORDS.LawlessZones[game.GetMap()] or ARK_COORDS.LawlessZones[ARK_MAP])
    if not zones then return false end

    for _, z in ipairs(zones) do
        if ARK_ZoneContient(z, pos) then return true, z end
    end
    return false
end

-- Le RPK automatique a ete retire (la releve le remplace). En hot-reload sans restart,
-- l'ancien hook resterait enregistre en memoire -> on le retire explicitement.
if SERVER then
    hook.Remove("PlayerDeath", "ARK_Lawless_RPKOnDeath")
end

-- 23/12/2026 : l'alerte d'entree (« VALLÉE SANS LOI ») est retiree avec la vallee (Slayn : « Il n'y a plus
-- de vallée sans loi sur le serveur »). ARK_COORDS.LawlessZones est vide : ARK_IsInLawlessZone rend toujours
-- false. En rechargement a chaud, les anciens crochets resteraient en memoire : on les retire.
if CLIENT then
    hook.Remove("Think", "ARK_Lawless_EnterCheck")
    hook.Remove("HUDPaint", "ARK_Lawless_Message")
    hook.Remove("OnScreenSizeChanged", "ARK_Lawless_Fonts")
end


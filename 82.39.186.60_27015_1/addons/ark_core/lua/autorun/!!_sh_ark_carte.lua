-- oink.industries
-- lua source: addons/ark_core/lua/autorun/!!_sh_ark_carte.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- LA MAP DE PROD (14/11/2026) : arkaia_v1_1 devient rp_arkaia_v2 au reboot de 21 h.
--
-- Chargé AVANT tout le reste (préfixe « !! ») : ARK_MAP vaut la map réellement
-- chargée quand c'est une map de prod, si bien que toutes les tables de positions
-- indexées par [ARK_MAP] (sh_ark_coordinates.lua…) répondent sous le bon nom, et
-- que game.GetMap() les y retrouve. Hors prod (DEV, event, construct), rien ne
-- change : ARK_MAP reste arkaia_v1_1, comme avant.
--
-- Seul Kiri change de géométrie entre les deux maps : ses positions ont leur
-- propre surcharge pour rp_arkaia_v2. Le reste est commun.
--
-- Les données rangées par nom de map (fichiers data, PermaProps…) sont recopiées
-- au premier démarrage sur la nouvelle map (!!_sv_ark_carte.lua, serveur seul) ; celles
-- de la base MySQL gardent leur clé d'origine (ARK_CarteDonnees).

if SERVER then AddCSLuaFile() end

ARK_CARTE_ANCIENNE = "arkaia_v1_1"
ARK_CARTE_NOUVELLE = "rp_arkaia_v2"
ARK_CARTES_PROD = ARK_CARTES_PROD or { [ARK_CARTE_ANCIENNE] = true, [ARK_CARTE_NOUVELLE] = true }

do
    local m = game.GetMap()
    if ARK_CARTES_PROD[m] then ARK_MAP = m end
end
ARK_MAP = ARK_MAP or ARK_CARTE_ANCIENNE

--- Vrai sur une map de prod (l'ancienne ou la nouvelle).
function ARK_EstCarteProd(m)
    return ARK_CARTES_PROD[m or game.GetMap()] == true
end

--- Vrai sur la nouvelle map (les surcharges de Kiri n'y valent que là).
function ARK_EstNouvelleCarte()
    return game.GetMap() == ARK_CARTE_NOUVELLE
end

--- Clé des données gardées en base MySQL (drapeaux : propriétaires, coffres,
--- opérations, historique). La nouvelle map reprend celles de l'ancienne, telles
--- quelles : une copie au démarrage ne pourrait pas garantir de passer avant leur
--- lecture.
function ARK_CarteDonnees()
    local m = game.GetMap()
    if m == ARK_CARTE_NOUVELLE then return ARK_CARTE_ANCIENNE end
    return m
end

--- Une table indexée par nom de map en clé littérale (`arkaia_v1_1 = {...}`) :
--- la nouvelle map reprend la même entrée si elle n'a pas la sienne.
function ARK_CarteAlias(t)
    if istable(t) and t[ARK_CARTE_ANCIENNE] ~= nil and t[ARK_CARTE_NOUVELLE] == nil then
        t[ARK_CARTE_NOUVELLE] = t[ARK_CARTE_ANCIENNE]
    end
    return t
end


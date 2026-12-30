-- oink.industries
-- lua source: addons/ark_zone_paisible/lua/autorun/sh_zone_paisible.lua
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

-- ============================================================================
--  LES ZONES PAISIBLES — ou l'on ne se bat pas
--
--  En entrant dans une zone marquee, un message discret s'affiche en bas a
--  droite pour rappeler qu'on n'y combat pas. Si le joueur frappe quand meme,
--  il recoit un rappel.
--
--  ELLES N'EMPECHENT RIEN. Les coups passent, les degats aussi : c'est une
--  regle de jeu de role, pas une barriere — choix de Slayn, 4 septembre 2026.
--  Il faut le lire ici, sinon on cherchera longtemps pourquoi les degats ne
--  sont pas annules quelque part dans le code.
--
--  ─────────────────────────────────────────────────────────────────────────
--  POURQUOI CE FICHIER EST PARTAGE
--
--  Le client teste sa propre position pour savoir s'il vient d'entrer : c'est
--  immediat, et ca ne coute pas un message reseau tous les quarts de seconde.
--  Le serveur teste la meme chose quand un coup part. Les deux lisent donc la
--  MEME fonction et la MEME liste — deux copies finiraient par diverger, et le
--  joueur verrait un message qui ne correspond plus a ce que le serveur croit.
-- ============================================================================

ARK_ZONE_PAISIBLE = ARK_ZONE_PAISIBLE or {}

--- La phrase par defaut, quand une zone n'en precise pas.
ARK_ZONE_PAISIBLE.MessageDefaut =
    "Zone paisible : les combats n'ont pas leur place ici."

--- Les zones de la carte en cours.
---
--- LE SERVEUR LA REMPLIT au chargement (configuration + zones enregistrees en
--- jeu), LE CLIENT LA RECOIT. Elle n'est jamais `nil` : un fichier de donnees
--- absent ou une carte sans zone donnent une liste vide, et tout le reste
--- continue de fonctionner sans un seul test supplementaire.
ARK_ZONE_PAISIBLE.Liste = ARK_ZONE_PAISIBLE.Liste or {}

function ARK_ZONE_PAISIBLE.Zones()
    return ARK_ZONE_PAISIBLE.Liste
end

--- Remet les deux coins d'une zone dans l'ordre.
---
--- ILS SONT RELEVES AU `getpos`, DONC DANS N'IMPORTE QUEL ORDRE. Rien ne
--- garantit que le premier coin soit le plus petit sur chaque axe.
--- `WithinAABox` l'exige : une boite a l'envers est VIDE, en silence. Le
--- message ne s'afficherait alors jamais, et on chercherait la panne du cote
--- de l'affichage.
function ARK_ZONE_PAISIBLE.Bornes(zone)
    local a, b = zone.min, zone.max
    if not a or not b then return nil, nil end

    return Vector(math.min(a.x, b.x), math.min(a.y, b.y), math.min(a.z, b.z)),
           Vector(math.max(a.x, b.x), math.max(a.y, b.y), math.max(a.z, b.z))
end

--- Cette position est-elle dans cette zone ?
function ARK_ZONE_PAISIBLE.Dedans(pos, zone)
    local mini, maxi = ARK_ZONE_PAISIBLE.Bornes(zone)
    if not mini then return false end
    return pos:WithinAABox(mini, maxi)
end

--- Dans quelle zone paisible se trouve cette position, s'il y en a une.
---
--- @return table|nil la zone, ou nil
function ARK_ZONE_PAISIBLE.Trouver(pos)
    if not pos then return nil end

    local liste = ARK_ZONE_PAISIBLE.Liste
    for i = 1, #liste do
        if ARK_ZONE_PAISIBLE.Dedans(pos, liste[i]) then return liste[i] end
    end
    return nil
end

--- La phrase a montrer pour une zone.
function ARK_ZONE_PAISIBLE.Message(zone)
    local m = zone and zone.message
    if isstring(m) and m ~= "" then return m end
    return ARK_ZONE_PAISIBLE.MessageDefaut
end

--- Le nom affiche d'une zone, pour les listes d'administration.
function ARK_ZONE_PAISIBLE.Nom(zone)
    local n = zone and zone.name
    if isstring(n) and n ~= "" then return n end
    return "sans nom"
end


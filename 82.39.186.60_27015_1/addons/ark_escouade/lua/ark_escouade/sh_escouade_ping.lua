-- oink.industries
-- lua source: addons/ark_escouade/lua/ark_escouade/sh_escouade_ping.lua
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

--
-- PING D'ESCOUADE — regles communes aux deux realms.
--
-- Clic molette (touche reglable dans le menu des touches, « Ping d'escouade », 02/12/2026) : on marque l'endroit
-- qu'on regarde. Le marqueur porte la
-- couleur de celui qui l'a pose, s'affiche pour TOUTE l'escouade, ou qu'elle
-- soit sur la carte, et s'efface tout seul.
--
-- Ce fichier ne fait que definir ce que les deux cotes doivent voir PAREIL :
-- la palette, les durees, les bornes. Le serveur valide, le client dessine.
-- ───────────────────────────────────────────────────────────────

ARK_SQUAD_PING = ARK_SQUAD_PING or {}

-- Duree de vie d'un marqueur, en secondes. Assez pour qu'on tourne la tete et
-- qu'on le trouve, assez court pour que la carte ne se couvre pas de vieux
-- reperes dont personne ne sait plus a quoi ils servaient.
ARK_SQUAD_PING.DUREE = 8

-- Duree du fondu final, pris SUR la duree de vie : le marqueur ne disparait
-- pas d'un coup, on comprend qu'il expire.
ARK_SQUAD_PING.FONDU = 1.5

-- Delai minimum entre deux marqueurs d'un meme joueur. C'est un signal, pas un
-- outil de harcelement visuel : sans lui, un membre peut noyer l'ecran de ses
-- coequipiers en maintenant le clic.
ARK_SQUAD_PING.DELAI = 1.5

-- Portee maximale du marquage, en unites. Le trace du regard part des yeux ;
-- au-dela, on marque le ciel ou une montagne a l'autre bout de la carte, ce qui
-- n'aide personne. Sert aussi de borne de validation cote serveur.
ARK_SQUAD_PING.PORTEE = 20000

-- Nombre de marqueurs simultanes conserves PAR ESCOUADE. Au-dela, le plus
-- ancien cede sa place : cinq joueurs qui marquent en meme temps restent
-- lisibles, et la liste ne peut pas grossir indefiniment.
ARK_SQUAD_PING.MAX = 8

-- Conversion unites Source -> metres. Une unite vaut 0,75 pouce, soit 1,905 cm.
-- C'est ce facteur qui donne des distances credibles a l'ecran : sans lui, une
-- distance de 5000 unites s'annoncerait comme « 5000 m » alors qu'on parle
-- d'une centaine de metres.
ARK_SQUAD_PING.METRE = 0.01905

--- Distance formatee, telle qu'affichee sous le marqueur.
function ARK_SQUAD_PING.Distance(unites)
    local m = (tonumber(unites) or 0) * ARK_SQUAD_PING.METRE
    if m >= 1000 then
        return string.format("%.1f km", m / 1000)
    end
    return string.format("%d m", math.Round(m))
end

-- Palette des membres. Choisie pour rester distinguable a petite taille et sur
-- un fond clair comme sombre — c'est la seule chose qui permet de savoir QUI a
-- marque sans lire le nom.
ARK_SQUAD_PING.PALETTE = {
    Color(255, 196,  64),   -- ambre
    Color( 96, 190, 255),   -- cyan
    Color(126, 226, 130),   -- vert
    Color(232, 130, 232),   -- magenta
    Color(255, 122,  96),   -- corail
    Color(180, 160, 255),   -- violet
    Color(240, 240, 240),   -- blanc
    Color(190, 214, 120),   -- olive
}

--- Couleur d'un membre, DETERMINISTE a partir de son SteamID64.
---
--- Elle ne peut pas dependre de la position dans la liste : cette liste est
--- reordonnee a chaque depart ou arrivee, et la couleur de chacun changerait
--- sous ses yeux en plein combat. Derivee du SteamID, elle est stable pour la
--- partie ET identique chez tous les clients, sans rien faire transiter.
function ARK_SQUAD_PING.CouleurMembre(sid)
    sid = tostring(sid or "")
    if sid == "" then return ARK_SQUAD_PING.PALETTE[1] end

    -- Somme des chiffres de poids faible : deux SteamID voisins tombent sur des
    -- couleurs differentes, ce que ferait mal un simple modulo sur le nombre
    -- (les identifiants d'un meme lot sont quasi consecutifs).
    local somme = 0
    for i = math.max(1, #sid - 6), #sid do
        somme = somme + (tonumber(sid:sub(i, i)) or 0) * i
    end

    local n = #ARK_SQUAD_PING.PALETTE
    return ARK_SQUAD_PING.PALETTE[(somme % n) + 1]
end


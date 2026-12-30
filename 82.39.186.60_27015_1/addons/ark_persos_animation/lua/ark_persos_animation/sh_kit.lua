-- oink.industries
-- lua source: addons/ark_persos_animation/lua/ark_persos_animation/sh_kit.lua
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

-- Le kit d'un personnage d'animation : sa forme, ses limites, ses statuts.
-- Partage : le menu construit la demande avec les memes regles que celles que
-- le serveur reapplique a la reception. Le serveur, lui, juge en plus le SENS
-- (l'element existe, il est autorise) contre son catalogue.

ARK_PERSOS_ANIM = ARK_PERSOS_ANIM or {}
local PA = ARK_PERSOS_ANIM

-- brouillon : cree, kit pas encore envoye      -> injouable
-- attente   : kit envoye, un RMJ doit trancher  -> injouable
-- refuse    : kit refuse, a corriger et renvoyer -> injouable
-- accepte   : kit donne, personnage jouable
PA.STATUTS = { brouillon = true, attente = true, refuse = true, accepte = true }

-- Un element de kit : { t = type, c = cle, n = niveau (techniques), q = quantite (objets) }.
--   tech     : une technique (sub-jutsu, taijutsu, kenjutsu, nature, clan) ; jamais un KG
--   heritage : un heritage entier (ARK_HERITAGES_CONFIG), un seul par personnage ;
--              n = niveau donne a ses techniques
--   tenue    : un objet porte (vetement, masque, accessoire, chapeau, collier...)
--   objet    : tout autre objet d'inventaire (arme, consommable, materiau...)
--   animal   : un animal ou un compagnon
-- b = 1 : article de la boutique du site (tenue ou animal). Le serveur le repose
-- d'apres son catalogue, ce que dit le client ou le hub ne compte pas.
PA.TYPES = { tech = true, heritage = true, tenue = true, objet = true, animal = true }
PA.ORDRE_TYPES = { "tenue", "tech", "heritage", "objet", "animal" }

PA.MAX_ELEMENTS = 90
PA.MAX_PAR_TYPE = { tech = 40, heritage = 1, tenue = 20, objet = 24, animal = 6 }
PA.MAX_BOUTIQUE = 6      -- articles de la boutique du site, par personnage
PA.MAX_QTE      = 50
PA.MAX_NIVEAU   = 5
PA.MAX_NOTE     = 300

PA.NET = {
    statuts  = "ArkPA_Statuts",   -- C->S demande / S->C liste des statuts des persos du joueur
    ouvrir   = "ArkPA_Ouvrir",    -- C->S ouvrir le kit d'un perso
    etat     = "ArkPA_Etat",      -- S->C etat du kit d'un perso (demande, statut, contexte)
    envoyer  = "ArkPA_Envoyer",   -- C->S enregistrer la demande (et l'envoyer au RMJ)
    resultat = "ArkPA_Resultat",  -- S->C reponse a un envoi
    ouvre    = "ArkPA_Ouvre",     -- S->C ouvre le menu (apres une creation)
}
PA.BIGNET_CATALOGUE = "ArkPA_Catalogue"

PA.LIBELLE_STATUT = {
    brouillon = "KIT À CHOISIR",
    attente   = "EN ATTENTE D'UN RMJ",
    refuse    = "KIT REFUSÉ",
    accepte   = "VALIDÉ",
}

-- Le complement d'un personnage deja valide : "" (rien), attente, refuse. Il vit a
-- cote du statut, qui reste « accepte » : le personnage se joue pendant l'attente.
PA.LIBELLE_COMPLEMENT = {
    attente = "COMPLÉMENT EN ATTENTE",
    refuse  = "COMPLÉMENT REFUSÉ",
}

function PA.Cle(t, c) return t .. ":" .. c end

--- Coupe un texte a `max` octets sans laisser une moitie de lettre accentuee : la
--- base refuserait toute la ligne.
function PA.Couper(s, max)
    if #s <= max then return s end
    while max > 0 do
        local o = string.byte(s, max + 1)
        if o < 128 or o >= 192 then break end
        max = max - 1
    end
    return string.sub(s, 1, max)
end

-- Les cles d'objets et de techniques du jeu : lettres, chiffres, _ - et point.
function PA.CleValide(c)
    return isstring(c) and #c > 0 and #c <= 100 and string.match(c, "^[%w_%-%.]+$") ~= nil
end

-- Les niveaux d'avant un heritage ({ [technique] = niveau }), ecrits par le serveur.
local function NiveauxAvant(av)
    local out = {}
    if not istable(av) then return out end
    for k, n in pairs(av) do
        n = math.floor(tonumber(n) or 0)
        if PA.CleValide(k) and n > 0 then out[k] = math.min(n, PA.MAX_NIVEAU) end
    end
    return out
end

--- Une liste venue de l'exterieur (client, hub) ramenee a la forme attendue :
--- types connus, cles propres, sans doublon, bornee par type et au total.
--- Le niveau et la quantite sont bornes ici ; le niveau maximal REEL d'une
--- technique se borne au serveur, contre le catalogue.
--- `interne` : le kit relu dans la base. Lui seul garde `av`, les niveaux que le
--- personnage avait avant son heritage ; venu du client ou du hub, `av` tombe.
function PA.Normaliser(liste, interne)
    local out, vus, parType = {}, {}, {}
    if not istable(liste) then return out end
    for _, e in ipairs(liste) do
        if #out >= PA.MAX_ELEMENTS then break end
        if istable(e) and PA.TYPES[e.t] and PA.CleValide(e.c) then
            local k = PA.Cle(e.t, e.c)
            local nb = parType[e.t] or 0
            if not vus[k] and nb < PA.MAX_PAR_TYPE[e.t] then
                vus[k] = true
                parType[e.t] = nb + 1
                local el = { t = e.t, c = e.c }
                if e.t == "tech" then
                    el.n = math.Clamp(math.floor(tonumber(e.n) or 1), 1, PA.MAX_NIVEAU)
                elseif e.t == "heritage" then
                    el.n = math.Clamp(math.floor(tonumber(e.n) or PA.MAX_NIVEAU), 1, PA.MAX_NIVEAU)
                    if interne then el.av = NiveauxAvant(e.av) end
                elseif e.t == "objet" then
                    el.q = math.Clamp(math.floor(tonumber(e.q) or 1), 1, PA.MAX_QTE)
                elseif tonumber(e.b) == 1 then
                    el.b = 1
                end
                out[#out + 1] = el
            end
        end
    end
    return out
end

--- Index { [cle canonique] = element } d'une liste normalisee.
function PA.Indexer(liste)
    local idx = {}
    for _, e in ipairs(liste or {}) do idx[PA.Cle(e.t, e.c)] = e end
    return idx
end

--- Ce qu'il faut faire pour passer de `ancien` (ce qui a ete donne) a `cible`.
--- ajouts  : elements a donner (une technique dont le niveau change est
---           redonnee a son nouveau niveau ; un objet dont la quantite monte
---           est donne pour la difference) ;
--- retraits : elements a reprendre (un objet dont la quantite baisse est
---           repris pour la difference).
function PA.Diff(ancien, cible)
    local a, b = PA.Indexer(ancien), PA.Indexer(cible)
    local ajouts, retraits = {}, {}
    for _, e in ipairs(cible or {}) do
        local avant = a[PA.Cle(e.t, e.c)]
        if not avant then
            ajouts[#ajouts + 1] = e
        elseif (e.t == "tech" or e.t == "heritage") and (avant.n or 1) ~= (e.n or 1) then
            ajouts[#ajouts + 1] = e
        elseif e.t == "objet" and (avant.q or 1) ~= (e.q or 1) then
            local d = (e.q or 1) - (avant.q or 1)
            if d > 0 then
                ajouts[#ajouts + 1] = { t = e.t, c = e.c, q = d }
            else
                retraits[#retraits + 1] = { t = e.t, c = e.c, q = -d }
            end
        end
    end
    for _, e in ipairs(ancien or {}) do
        if not b[PA.Cle(e.t, e.c)] then retraits[#retraits + 1] = e end
    end
    return ajouts, retraits
end

--- Y a-t-il la place pour `el` dans cette liste ? (true) ou (false, motif).
--- Un element deja present y change de niveau ou de quantite : il ne prend rien.
function PA.Place(liste, el)
    local total, duType, boutique = 0, 0, 0
    for _, e in ipairs(liste or {}) do
        if e.t == el.t and e.c == el.c then return true end
        total = total + 1
        if e.t == el.t then duType = duType + 1 end
        if e.b then boutique = boutique + 1 end
    end
    if duType >= (PA.MAX_PAR_TYPE[el.t] or 0) then
        if el.t == "heritage" then return false, "un seul héritage par personnage" end
        return false, "limite de " .. tostring(PA.MAX_PAR_TYPE[el.t] or 0) .. " atteinte pour ce type"
    end
    if total >= PA.MAX_ELEMENTS then return false, "kit complet (" .. PA.MAX_ELEMENTS .. " éléments)" end
    if el.b and boutique >= PA.MAX_BOUTIQUE then
        return false, "pas plus de " .. PA.MAX_BOUTIQUE .. " articles de boutique par personnage"
    end
    return true
end

--- Un complement pose sur un kit deja donne. Il ne fait qu'AJOUTER : un element
--- nouveau, un niveau plus haut, une quantite en plus.
--- Rend (cible, gardes, rejetes) : le kit voulu, les ajouts retenus (quantite = ce
--- qui s'ajoute), et { { el, motif } } pour le reste.
function PA.Completer(kit, ajouts)
    local cible, gardes, rejetes, place = {}, {}, {}, {}
    for i, e in ipairs(kit or {}) do
        cible[i] = e
        place[PA.Cle(e.t, e.c)] = i
    end
    for _, el in ipairs(ajouts or {}) do
        local k = PA.Cle(el.t, el.c)
        local i = place[k]
        local avant = i and cible[i]
        if not avant then
            local ok, motif = PA.Place(cible, el)
            if ok then
                cible[#cible + 1] = el
                place[k] = #cible
                gardes[#gardes + 1] = el
            else
                rejetes[#rejetes + 1] = { el = el, motif = motif }
            end
        elseif (el.t == "tech" or el.t == "heritage") and (el.n or 1) > (avant.n or 1) then
            cible[i] = { t = el.t, c = el.c, n = el.n }
            gardes[#gardes + 1] = el
        elseif el.t == "objet" and (avant.q or 1) < PA.MAX_QTE then
            local q = math.min(el.q or 1, PA.MAX_QTE - (avant.q or 1))
            cible[i] = { t = "objet", c = el.c, q = (avant.q or 1) + q }
            gardes[#gardes + 1] = { t = "objet", c = el.c, q = q }
        else
            rejetes[#rejetes + 1] = { el = el, motif = "déjà dans le kit" }
        end
    end
    return cible, gardes, rejetes
end

--- Les ecritures d'un personnage sans clan (meme liste que les heritages).
function PA.SansClan(clan)
    if ARK_HERITAGE and ARK_HERITAGE.SansClan then return ARK_HERITAGE.SansClan(clan) end
    clan = string.lower(string.Trim(tostring(clan or "")))
    return clan == "" or clan == "aucun" or clan == "aucun clan" or clan == "none" or clan == "sans clan"
end

--- Ce qu'exige une entree du catalogue est-il rempli ? (menu et serveur)
--- x = "" | "nature:Katon" | "clan:Uchiha" | "sans_clan"
--- ctx = { natures = { [Nature] = true }, clan = "Uchiha" }
function PA.ExigenceOK(x, ctx)
    if x == nil or x == "" then return true end
    if not istable(ctx) then return false end
    if x == "sans_clan" then return PA.SansClan(ctx.clan) end
    local genre, val = string.match(x, "^(%a+):(.+)$")
    if genre == "nature" then return istable(ctx.natures) and ctx.natures[val] == true end
    if genre == "clan" then return isstring(ctx.clan) and string.lower(ctx.clan) == string.lower(val) end
    return false
end

function PA.TexteExigence(x)
    if x == "sans_clan" then return "réservé à un personnage sans clan" end
    local _, val = string.match(tostring(x or ""), "^(%a+):(.+)$")
    return "réservé à " .. tostring(val or "?")
end

--- Texte d'un statut inconnu ramene au plus prudent.
function PA.StatutPropre(s)
    return PA.STATUTS[s] and s or "attente"
end


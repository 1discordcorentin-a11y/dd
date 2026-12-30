-- oink.industries
-- lua source: addons/ark_academy/lua/autorun/sh_academy_cahier.lua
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
--  ARK_ACADEMY — le cahier : les fiches d'objets, des deux côtés du réseau
--
--  Un cahier est un OBJET D'INVENTAIRE. Or une case d'inventaire ne transporte
--  que deux champs, `item` et `qty` : tout ce qu'on y accrocherait d'autre est
--  perdu au premier déplacement. L'identité vit donc DANS l'identifiant —
--  `ark_cahier_17` — et le catalogue (`ArkItemConfig`) reçoit la fiche à la
--  volée, DES DEUX CÔTÉS. C'est mot pour mot le mécanisme des documents de
--  l'hôpital (`ARK_MED_DOCS`), qui tourne en production.
--
--  Trois objets :
--    · `ark_cahier_vierge` — statique, achetable, empilable. À l'ouverture, le
--      serveur le transforme en cahier NOMINATIF.
--    · `ark_cahier_<n>`   — dynamique, unique. Son contenu vit en base ; la
--      fiche ne porte que le titre et l'auteur.
--    · `ark_encrier`      — statique, consommable : recharge l'encre d'un coup.
-- ============================================================================

if SERVER then AddCSLuaFile() end

ARK_ACADEMY = ARK_ACADEMY or {}
ARK_ACADEMY.CahierLib = ARK_ACADEMY.CahierLib or {}

local CA = ARK_ACADEMY.CahierLib

-- [id] = { titre, auteur, cree } — la fiche ALLÉGÉE, celle qu'il faut pour
-- afficher la case. Le TEXTE des pages n'y est jamais : il ne voyage qu'à
-- l'ouverture du cahier.
CA.Defs = CA.Defs or {}

CA.MODELE = "models/props_lab/binderblue.mdl"
CA.ICONE  = "slayn/arkaia/arkaia_pharmacie/arkaia_med_30"

--- Le nom affiché dans la case. Écrit ICI et recopié à l'identique des deux
--- côtés : deux formules différentes, et le même cahier change de nom en
--- traversant le réseau.
function CA.Nom(def)
    local t = def and def.titre or ""
    return t ~= "" and ("Cahier — " .. t) or "Cahier"
end

--- Inscrit (ou met à jour) la fiche d'un cahier nominatif dans le catalogue.
function CA.Inscrire(itemID, def)
    if not itemID or not def then return end

    ArkItemConfig = ArkItemConfig or {}
    ArkItemConfig[itemID] = {
        name        = CA.Nom(def),
        description = "Notes manuscrites de " .. (def.auteur or "?")
            .. ". Se lit, se prete, se vole.",
        weight      = 0.25,
        rarity      = "commun",
        stackable   = false,
        consommable = false,
        model       = CA.MODELE,
        icon        = CA.ICONE,
        -- C'est CE drapeau que le sac regarde pour proposer « Ouvrir le
        -- cahier » (même mécanique que `scroll` pour les rouleaux).
        cahier      = true,
        no_hdv      = true,
    }
    CA.Defs[itemID] = def
end

--- Reconnaît un identifiant de cahier nominatif.
function CA.EstCahier(itemID)
    return isstring(itemID) and string.match(itemID, "^ark_cahier_%d+$") ~= nil
end

-- ── Les objets statiques ────────────────────────────────────────────────────
--
--  Même précaution que la pharmacie : le catalogue est reconstruit par d'autres
--  addons au chargement, on réinscrit donc au load, à l'init, et cinq secondes
--  après — l'ordre de chargement cesse d'être un pari.
local function InscrireStatiques()
    ArkItemConfig = ArkItemConfig or {}

    ArkItemConfig["ark_cahier_vierge"] = {
        name        = "Cahier vierge",
        description = "Des pages blanches et une couverture solide. "
            .. "S'ouvre une premiere fois pour y inscrire son nom.",
        weight      = 0.25,
        rarity      = "commun",
        stackable   = true,
        consommable = false,
        model       = CA.MODELE,
        icon        = CA.ICONE,
        price       = 150,
        cahier_vierge = true,
        no_hdv      = false,
    }

    ArkItemConfig["ark_encrier"] = {
        name        = "Encrier",
        description = "De l'encre de seiche, epaisse et durable. "
            .. "Recharge la plume d'un seul coup.",
        weight      = 0.30,
        rarity      = "commun",
        stackable   = true,
        consommable = true,
        model       = "models/props_lab/jar01a.mdl",
        icon        = "slayn/arkaia/arkaia_pharmacie/arkaia_med_21",
        price       = 90,
        -- `OnUse` n'est lu que côté serveur : la recharge est branchée dans
        -- sv_academy_cahier.lua, où vit le compte d'encre.
        OnUse       = function(ply)
            if SERVER and ARK_ACADEMY.Cahier and ARK_ACADEMY.Cahier.BoireEncrier then
                ARK_ACADEMY.Cahier.BoireEncrier(ply)
            end
        end,
    }
end

InscrireStatiques()
hook.Add("InitPostEntity", "ARK_Academie_CahierItems", function()
    InscrireStatiques()
    timer.Simple(5, InscrireStatiques)
end)


-- oink.industries
-- lua source: addons/ark_core/lua/autorun/client/cl_000_ark_pp_colour_singleton_guard.lua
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
-- LA COULEUR D'ECRAN NE S'HERITE PLUS.
--
-- DrawColorModify ne dessine pas dans le vide : il ecrit ses valeurs dans UN
-- materiau partage et permanent, "pp/colour", puis peint un quad plein ecran
-- avec. Les cles qu'on ne lui donne pas gardent donc ce que le dernier appel y
-- avait laisse — meme s'il venait d'un autre effet, d'un autre addon, de la
-- frame d'avant.
--
-- C'ETAIT LE CAS CHEZ NOUS : sur 64 tables de couleur du projet, la grande
-- majorite est incomplete. Le pire n'est pas les effets, ce sont leurs REMISES
-- A ZERO : plusieurs ne reposent qu'une ou deux cles, en laissant les huit
-- autres teintees. L'effet suivant partait donc d'un fond sale, et lequel
-- dependait de l'ordre d'execution.
--
-- CE QUI NE MARCHAIT PAS. Deux hooks posaient une remise a zero, l'un cense
-- passer avant tout le monde, l'autre apres, au moyen d'un quatrieme argument
-- de priorite. Ce quatrieme argument N'EXISTE PAS : hook.Add en prend trois, et
-- l'ordre d'execution des hooks n'est pas specifie. Les deux tournaient donc a
-- une place arbitraire, et le premier des deux desarmait l'autre.
--
-- CE QU'ON FAIT A LA PLACE. On complete la table AU MOMENT DE L'APPEL. Chaque
-- DrawColorModify ecrit desormais les dix cles, toujours : celles que l'appelant
-- donne gardent sa valeur, les autres reprennent le neutre. Il n'y a plus rien a
-- heriter, donc plus d'ordre a imposer, donc plus de course. Les deux hooks ont
-- disparu avec le probleme qu'ils essayaient de contenir.

if not CLIENT then return end

-- Le neutre du projet. Volontairement identique a la remise a zero d'avant :
-- ce fichier corrige un non-determinisme, il ne change aucun reglage existant.
--
-- A savoir pour plus tard : le neutre documente du moteur pour mulr/mulg/mulb
-- est 0, pas 1. Une quinzaine de nos effets omettent ces trois cles et heritent
-- donc d'un multiplicateur qui n'a jamais ete voulu. Les aligner changerait leur
-- rendu — c'est une decision de gout, pas de correction, et elle se prend en
-- regardant l'ecran. On garde 1 ici tant qu'elle n'est pas prise.
local NEUTRE = {
    ["$pp_colour_addr"]       = 0,
    ["$pp_colour_addg"]       = 0,
    ["$pp_colour_addb"]       = 0,
    ["$pp_colour_brightness"] = 0,
    ["$pp_colour_contrast"]   = 1,
    ["$pp_colour_colour"]     = 1,
    ["$pp_colour_inv"]        = 0,
    ["$pp_colour_mulr"]       = 1,
    ["$pp_colour_mulg"]       = 1,
    ["$pp_colour_mulb"]       = 1,
}

-- Les dix cles dans un tableau indexe : parcourir un tableau ne coute rien,
-- parcourir une table associative alloue un iterateur. Ce chemin tourne dans le
-- rendu, on n'y alloue pas (OPTIMISATION.md §2).
local CLES = {
    "$pp_colour_addr", "$pp_colour_addg", "$pp_colour_addb",
    "$pp_colour_brightness", "$pp_colour_contrast", "$pp_colour_colour",
    "$pp_colour_inv", "$pp_colour_mulr", "$pp_colour_mulg", "$pp_colour_mulb",
}

-- Table de travail unique, reutilisee a chaque appel.
local SCRATCH = {}

local matPpColour

-- Toujours publique : trois techniques l'appellent pour se rendre la main
-- proprement en fin d'effet.
function ARK_ResetPpColourSingleton()
    if not matPpColour then
        matPpColour = Material("pp/colour")
    end
    local m = matPpColour
    for i = 1, 10 do
        local k = CLES[i]
        m:SetFloat(k, NEUTRE[k])
    end
end

-- Enchainement idempotent : on ne se re-enveloppe jamais soi-meme au
-- rechargement Lua (sinon la pile de wrappers grandit a chaque lua_refresh).
ARK_PP_OrigDrawColorModify = ARK_PP_OrigDrawColorModify or DrawColorModify

DrawColorModify = function(t)
    if not t then
        return ARK_PP_OrigDrawColorModify(NEUTRE)
    end

    for i = 1, 10 do
        local k = CLES[i]
        local v = t[k]
        if v == nil then v = NEUTRE[k] end
        SCRATCH[k] = v
    end

    return ARK_PP_OrigDrawColorModify(SCRATCH)
end


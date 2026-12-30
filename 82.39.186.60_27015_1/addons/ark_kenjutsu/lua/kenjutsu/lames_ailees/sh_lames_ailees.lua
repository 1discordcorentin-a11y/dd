-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/lames_ailees/sh_lames_ailees.lua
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

-- ENKETSU, LE SANG D'ENCRE (dossier lames_ailees) : arme personnalisee Inkuton. Deux lames d'encre flottantes et deux
-- creatures d'encre ailees, l'une blanche, l'autre noire. Rangees, les lames sont croisees dans le dos et les creatures
-- volent librement autour du porteur ; au degainage, elles vont les prendre et les portent de chaque cote de lui, qui
-- les commande de la main sans jamais les tenir.
--   M1 : cinq coups (slash droit, ascendant, gauche, plongeant, croix d'encre) ;
--   E  : la Chaine d'encre, qui ramene la cible et l'etourdit, puis donne ses bonus (sv_lames_ailees.lua).
-- Ce fichier : ce que le serveur et les clients doivent lire pareil (cadence des coups, gestes, modeles).
ARK_LAMES_AILEES = ARK_LAMES_AILEES or {}
local LA = ARK_LAMES_AILEES

LA.CLASSE = "ark_swep_lames_ailees"
LA.OBJET = "lames_ailees"
LA.NOM = "Enketsu - Le Sang d'Encre"

local M = "models/slayn/arkaia/"
-- [1] a gauche du porteur (encre blanche), [2] a droite (encre noire) : le choix de la creatrice
LA.LAMES = {
    M .. "arkaia_lame_ailee_blanche/arkaia_lame_ailee_blanche.mdl",
    M .. "arkaia_lame_ailee_noire/arkaia_lame_ailee_noire.mdl",
}
LA.AILEES = {
    M .. "arkaia_ailee_blanche/arkaia_ailee_blanche.mdl",
    M .. "arkaia_ailee_noire/arkaia_ailee_noire.mdl",
}

-- Les cinq coups, en secondes a la cadence de base (attackDelay 0.5 au panel) : duree du geste des lames, instant du
-- contact, et a partir de quand le coup suivant peut partir. `reaction` = recul classique de la cible.
LA.COUPS = {
    { nom = "Slash droit",     duree = 0.50, contact = 0.17, suite = 0.26, reaction = "right" },
    { nom = "Slash ascendant", duree = 0.52, contact = 0.18, suite = 0.27, reaction = "front" },
    { nom = "Slash gauche",    duree = 0.50, contact = 0.17, suite = 0.26, reaction = "left" },
    { nom = "Slash plongeant", duree = 0.66, contact = 0.28, suite = 0.38, reaction = "heavy" },
    { nom = "Croix d'encre",    duree = 0.80, contact = 0.30, suite = 0.55, reaction = "heavy", finisseur = true },
}
-- sans nouveau clic apres la fin d'un coup, l'enchainement repart du premier
LA.RESET = 0.9

function LA.Cfg()
    return ARK_SWORD_CONFIG and ARK_SWORD_CONFIG:GetConfig(LA.CLASSE)
end
function LA.Capacite()
    local c = LA.Cfg()
    return c and c.ability
end

-- La cadence suit l'attackDelay du panel (0.5 = cadence de base). Serveur et client lisent le meme nombre : le
-- porteur predit son coup sans attendre le serveur.
function LA.Cadence()
    local c = LA.Cfg()
    return math.Clamp((tonumber(c and c.attackDelay) or 0.5) / 0.5, 0.5, 2)
end

-- Le coup qui part maintenant, apres le coup k lance a `debut` (0 = aucun).
function LA.Prochain(k, debut, now)
    local c = LA.COUPS[k]
    if not c or k >= #LA.COUPS then return 1 end
    if now > debut + c.duree * LA.Cadence() + LA.RESET then return 1 end
    return k + 1
end

-- LES GESTES DU PORTEUR. Il ne tient pas ses lames : il les commande, bras tendus. Chaque coup joue un montage
-- ARK_COMBO d'un seul clip sur la couche du corps (comme le M1 classique) : on garde ses jambes pour avancer.
local GESTES = {
    { seq = "arkaia_m_ni_def_ninjutsu_d82nj1_start",       dur = 0.50, c0 = 0.05, c1 = 0.70 },
    { seq = "arkaia_m_attack_chakrafist_b_palm",           dur = 0.52, c0 = 0.00, c1 = 0.75 },
    { seq = "arkaia_naruto_juk_a_stanceb_push_rt",         dur = 0.50, c0 = 0.10, c1 = 0.40 },
    { seq = "arkaia_m_throw_paperseal",                    dur = 0.66, c0 = 0.12, c1 = 0.62 },
    { seq = "arkaia_m_ni_atk_ninjutsu_almightypush_start", dur = 0.80, c0 = 0.05, c1 = 0.60 },
}
local GESTE_CHAINE = { seq = "arkaia_m_throw_kunai_front", dur = 0.70, c0 = 0.08, c1 = 0.72 }

function LA.Geste(k) return "arkaia_lames_ailees_" .. tostring(k) end

local function Monter(nom, g)
    ARK_COMBOS[nom] = { duration = g.dur, events = {},
        clips = { { seq = g.seq, layer = 1, start = 0, dur = g.dur, cycleIn = g.c0, cycleOut = g.c1, blendIn = 0.08, cancelAt = 1 } } }
end
ARK_COMBOS = ARK_COMBOS or {}
for k, g in ipairs(GESTES) do Monter(LA.Geste(k), g) end
Monter(LA.Geste("chaine"), GESTE_CHAINE)


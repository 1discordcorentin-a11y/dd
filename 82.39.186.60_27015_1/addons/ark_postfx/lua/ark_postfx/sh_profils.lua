-- oink.industries
-- lua source: addons/ark_postfx/lua/ark_postfx/sh_profils.lua
-- Profils du post-process (donnees partagees). Une piste = un canal + une enveloppe (t, monte, tenue, descente, en s).
-- Les pistes de « charge » partent du declenchement ; monte = "charge" prend la duree de charge de l'appel. Les autres
-- partent de la LIBERATION (declenchement + charge).
--
-- Canaux et parametres :
--   secousse  amp (fraction de la largeur d'ecran), freq (Hz), roulis (degres), coup (a-coup d'une image vers le bas,
--             fraction de la largeur, retour en ~60 ms)
--   zoom      force (fraction : 0,06 = image agrandie de 6 % puis relachee = coup de FOV puis recul)
--   flash     alpha (0..1), couleur {r,g,b} (sans couleur : opts.couleur de l'appel, sinon blanc chaud)
--   etal      sat (saturation +/-), contraste (+/-), lum (luminosite +/-), r, g, b (ajouts), teinte (ajout de la
--             couleur de l'appel x teinte), mul {r, g, b} (teinte multiplicative <= 1 : bascule chaude ou froide)
--   chaud     force, couleur {r, g, b} 0..1 : lueur ADDITIVE teintee proportionnelle a l'image (le ciel clair vire a
--             l'orange, les ombres restent sombres) ; meme copie d'ecran que le voile, aucun cout en plus
--   vignette  force (0..1 ; au-dela de 0,5 jusqu'a 4 passes : bords quasi noirs a 1) ;
--             bloom force (voile lumineux : copie additive de l'ecran, 1 = +22 %) ;
--             nettete force (bref coup de contraste) ; mvt force (flou de mouvement)
--   radial    force (etalement du flou radial, 0,1 = 10 %) ; lignes force (lignes de vitesse radiales)
--   cadre     force (hauteur de chaque bande noire, fraction de la hauteur)
--   poussiere n (nombre de poussieres et d'eclats a l'ecran), duree, eclats (part d'eclats de roche, 0..1)
--   anneau    rayon (u), duree, alpha, couleur {r,g,b} : anneau de poussiere AU SOL qui s'etend (onde visible de loin)
--   onde      rayon (u), duree, force (refraction), hauteur (u), vertical (anneau face camera au lieu du sol)
--   son       fichier, vol
-- cine : plan « heros » du pilote via ARK_CINE.Play (opts.cine) : duree, avance (u vers le geant), cote (u), dz (u), vise (hauteur
--        regardee), fov (+degres).
-- pilote : multiplicateur par canal quand le joueur local pilote l'entite (lisibilite pour celui qui joue).

local P = ARK_POSTFX
P.NET = "arkaia_postfx"
P.cvServeur = P.cvServeur or CreateConVar("ark_postfx_serveur", "1", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED),
    "Post-process des grandes invocations : plafond pour tous les joueurs (0 = coupe, 1 = plein)", 0, 1)

P.PILOTE_DEFAUT = { secousse = 0.45, zoom = 0.4, radial = 0.2, lignes = 0.25, flash = 0.5, etal = 0.8, vignette = 0.5,
                    bloom = 0.7, mvt = 0, nettete = 0.8, poussiere = 0.3, cadre = 0, son = 1, onde = 1 }

P.PROFILS = P.PROFILS or {}

-- opts.sans = { "anneau", "onde", ... } : canaux retires pour CET appel (ex. une forme dont l'origine n'a ni anneau au
-- sol ni onde). Ordre fixe : il sert de masque de bits dans le net message.
P.CANAUX = { "secousse", "zoom", "flash", "etal", "chaud", "vignette", "bloom", "nettete", "mvt", "radial", "lignes",
             "cadre", "poussiere", "anneau", "onde", "son" }
function P.MasqueSans(sans)
    local m = 0
    if istable(sans) then
        for i, c in ipairs(P.CANAUX) do
            for _, x in ipairs(sans) do if x == c then m = bit.bor(m, bit.lshift(1, i - 1)) end end
        end
    end
    return m
end

local function Normaliser(pi)
    pi.canal = pi.canal or pi[1]
    pi.t = pi.t or 0
    pi.monte = pi.monte or 0
    pi.tenue = pi.tenue or 0
    pi.descente = pi.descente or (pi.duree or 0.5)
    return pi
end

function P.DefinirProfil(nom, def)
    def.nom = nom
    def.pistes = def.pistes or {}
    def.charge = def.charge or {}
    for _, pi in ipairs(def.pistes) do Normaliser(pi) end
    for _, pi in ipairs(def.charge) do Normaliser(pi) end
    local pil = {}
    for k, v in pairs(P.PILOTE_DEFAUT) do pil[k] = v end
    for k, v in pairs(def.pilote or {}) do pil[k] = v end
    def.pilote = pil
    def.rayon = def.rayon or 3000
    def.anti_doublon = def.anti_doublon or 0.3
    P.PROFILS[nom] = def
    return def
end

-- Anciens noms -> recettes validees le 24/10 : "demon" pour TOUS les demons, "grande_invocation" pour
-- toutes les autres grandes invocations.
P.ALIAS = { transformation = "demon", invocation = "grande_invocation" }
function P.Resoudre(profil)
    return P.ALIAS[profil] or profil
end

local SON_IMPACT, SON_CHOC, SON_GRONDEMENT = "arkaia_postfx/grave_impact.wav", "arkaia_postfx/grave_choc.wav",
    "arkaia_postfx/grave_grondement.wav"
P.SONS = { SON_IMPACT, SON_CHOC, SON_GRONDEMENT }
local POUSSIERE = { 225, 205, 175 }

-- RECETTE GAMABUNTA (validee 24/10) = toutes les grandes invocations (Katsuyu, Aoda...). Apparition dans la fumee :
-- souffle, recul de camera, bascule chaude ORANGE (ciel compris), lignes de vitesse, debris, anneau de poussiere au
-- sol, grave. L'atterrissage du geant se declenche a part (atterrissage_geant), au contact du sol.
P.DefinirProfil("grande_invocation", {
    rayon = 3500, anti_doublon = 2.0, duree_max = 5, couleur_defaut = { 255, 110, 40 },
    pilote = { secousse = 0.3 },
    cine = { duree = 2.6, avance = 950, cote = 650, dz = -720, vise = 420, fov = 4 },
    pistes = {
        { "secousse", t = 0, monte = 0.04, tenue = 0.35, descente = 1.4, amp = 0.014, freq = 6.5, roulis = 0.7, coup = 0.016 },
        { "zoom", t = 0, monte = 0.07, tenue = 0.08, descente = 1.2, force = 0.1 },
        { "radial", t = 0, monte = 0.03, tenue = 0.12, descente = 0.45, force = 0.035 },
        { "lignes", t = 0.04, monte = 0.03, tenue = 0.3, descente = 0.2, force = 1.2 },
        { "lignes", t = 0.36, monte = 0.02, tenue = 0.15, descente = 0.2, force = 0.9 },
        { "flash", t = 0, monte = 0.02, tenue = 0.04, descente = 0.32, alpha = 0.15, couleur = { 255, 238, 205 } },
        { "etal", t = 0.05, monte = 0.6, tenue = 2.6, descente = 1.0, sat = 0.3, contraste = 0.14, lum = 0.03, r = 0.12, g = 0.01, mul = { 1, 0.6, 0.38 }, mul_force = 0.72 },
        { "chaud", t = 0.05, monte = 0.6, tenue = 2.6, descente = 1.0, force = 0.55, couleur = { 1, 0.4, 0.05 } },
        { "bloom", t = 0, monte = 0.08, tenue = 0.5, descente = 1.0, force = 0.5 },
        { "vignette", t = 0, monte = 0.3, tenue = 2.4, descente = 1.0, force = 0.45 },
        { "poussiere", t = 0.08, duree = 1.8, n = 40, eclats = 0.4 },
        { "anneau", t = 0, duree = 1.4, rayon = 1800, alpha = 0.75, couleur = POUSSIERE },
        { "onde", t = 0, duree = 0.9, rayon = 1400, force = 0.06, hauteur = 0 },
        { "onde", t = 0.12, duree = 0.8, rayon = 900, force = 0.035, hauteur = 260, vertical = true },
        { "son", t = 0, fichier = SON_IMPACT, vol = 1 },
    },
})

-- Un geant retombe au sol (apparition, reception de bond, coup qui plante) : a-coup d'une image vers le bas puis
-- tremblement amorti, voile de coup, lignes d'impact, poussiere et debris, anneau de poussiere, onde, choc grave.
P.DefinirProfil("atterrissage_geant", {
    rayon = 3000, anti_doublon = 0.3, duree_max = 2.5, couleur_defaut = { 255, 110, 40 },
    pilote = { secousse = 0.3 },
    pistes = {
        { "secousse", t = 0, monte = 0, tenue = 0.12, descente = 1.1, amp = 0.026, freq = 7, roulis = 1.0, coup = 0.04 },
        { "zoom", t = 0, monte = 0.04, tenue = 0.03, descente = 0.45, force = 0.05 },
        { "radial", t = 0, monte = 0.02, tenue = 0.06, descente = 0.3, force = 0.025 },
        { "lignes", t = 0, monte = 0.02, tenue = 0.1, descente = 0.15, force = 0.8 },
        { "flash", t = 0, monte = 0.015, tenue = 0.03, descente = 0.2, alpha = 0.25, couleur = { 235, 215, 185 } },
        { "etal", t = 0, monte = 0.05, tenue = 0.25, descente = 0.7, contraste = 0.14, sat = 0.1, lum = -0.01 },
        { "bloom", t = 0, monte = 0.03, tenue = 0.1, descente = 0.4, force = 0.7 },
        { "nettete", t = 0, monte = 0.02, tenue = 0.1, descente = 0.4, force = 1 },
        { "poussiere", t = 0.03, duree = 1.6, n = 48, eclats = 0.5 },
        { "anneau", t = 0, duree = 1.1, rayon = 1300, alpha = 0.8, couleur = POUSSIERE },
        { "onde", t = 0, duree = 0.7, rayon = 1100, force = 0.06, hauteur = 0 },
        { "son", t = 0, fichier = SON_CHOC, vol = 1 },
    },
})

-- RECETTE DEMON (validee 24/10) = toutes les formes demoniaques. Charge (monde desature,
-- vignette qui se referme jusqu'au noir aux bords, tremblement fin, grondement) puis liberation (flash de la couleur du
-- demon, voile lumineux, gros tremblement, flou radial, lignes, debris, anneau, onde, impact grave). Couleur :
-- opts.couleur (bleu par defaut).
P.DefinirProfil("demon", {
    rayon = 2800, anti_doublon = 2.5, duree_max = 6, charge_defaut = 0.5, couleur_defaut = { 70, 150, 255 },
    cine = { duree = 2.2, avance = 120, dz = -60, vise = 120, fov = 8 },
    charge = {
        { "vignette", t = 0, monte = "charge", tenue = 0.05, descente = 0.6, force = 1.0 },
        { "etal", t = 0, monte = "charge", tenue = 0.05, descente = 0.35, sat = -0.5, contraste = 0.12, lum = -0.08 },
        { "secousse", t = 0, monte = "charge", tenue = 0, descente = 0.1, amp = 0.006, freq = 10, roulis = 0.3 },
        { "son", t = 0, fichier = SON_GRONDEMENT, vol = 0.8 },
    },
    pistes = {
        { "flash", t = 0, monte = 0.02, tenue = 0.04, descente = 0.3, alpha = 0.35 },
        { "secousse", t = 0, monte = 0, tenue = 0.2, descente = 1.2, amp = 0.022, freq = 11, roulis = 0.8, coup = 0.02 },
        { "zoom", t = 0, monte = 0.05, tenue = 0.08, descente = 0.8, force = 0.08 },
        { "radial", t = 0, monte = 0.03, tenue = 0.2, descente = 0.5, force = 0.035 },
        { "lignes", t = 0, monte = 0.03, tenue = 0.25, descente = 0.25, force = 1.1 },
        { "etal", t = 0, monte = 0.43, tenue = 1.0, descente = 0.5, lum = 0.02, sat = -0.35, contraste = 0.06, teinte = 0.04 },
        { "bloom", t = 0, monte = 0.43, tenue = 1.0, descente = 0.5, force = 0.85 },
        { "vignette", t = 0, monte = 0.1, tenue = 1.2, descente = 0.8, force = 0.35 },
        { "poussiere", t = 0.05, duree = 2.0, n = 40, eclats = 0.25 },
        { "anneau", t = 0, duree = 1.0, rayon = 1200, alpha = 0.6, couleur = POUSSIERE },
        { "onde", t = 0, duree = 0.9, rayon = 1300, force = 0.06, hauteur = 0 },
        { "onde", t = 0.05, duree = 0.8, rayon = 800, force = 0.035, hauteur = 150, vertical = true },
        { "son", t = 0, fichier = SON_IMPACT, vol = 1 },
    },
})

-- Profils LEGERS des grandes formes pilotables (24/10) : secousse dosee, aucun flash, aucune couleur, aucun son (les kits
-- jouent deja leurs bruits de pas et d'impact). leger = jamais prioritaire sur un gros effet ; max_actifs = cumul borne
-- par profil (plusieurs creatures ne s'emballent pas).
-- Appui de patte ou de pied : a-coup bas et court, plus fort pres de la creature, quasi nul pour le pilote. Anti-doublon
-- 0,25 s par creature = 4 declenchements par seconde au maximum.
P.DefinirProfil("pas_geant", {
    rayon = 1800, anti_doublon = 0.25, duree_max = 0.6, leger = true, max_actifs = 3,
    pilote = { secousse = 0.05, zoom = 0 },
    pistes = {
        { "secousse", t = 0, monte = 0, tenue = 0.03, descente = 0.35, amp = 0.005, freq = 9, roulis = 0.15, coup = 0.006 },
    },
})

-- Coup de la creature qui porte (impact) : secousse moyenne + petit coup de FOV ; pilote attenue (secousse x0,2).
P.DefinirProfil("coup_geant", {
    rayon = 2200, anti_doublon = 0.15, duree_max = 1.0, leger = true, max_actifs = 3,
    pilote = { secousse = 0.2, zoom = 0.4 },
    pistes = {
        { "secousse", t = 0, monte = 0, tenue = 0.05, descente = 0.5, amp = 0.012, freq = 10, roulis = 0.4, coup = 0.018 },
        { "zoom", t = 0, monte = 0.03, tenue = 0.02, descente = 0.25, force = 0.025 },
    },
})

-- Technique ultime : bandes noires fines, flash magenta-rouge, a-coup puis camera nerveuse, flou de mouvement,
-- contraste fort, voile, debris, anneau, grave.
P.DefinirProfil("ultime", {
    rayon = 3200, anti_doublon = 1.0, duree_max = 4.5,
    pilote = { cadre = 0, mvt = 0, secousse = 0.25 },
    pistes = {
        { "cadre", t = 0, monte = 0.25, tenue = 2.6, descente = 0.5, force = 0.075 },
        { "flash", t = 0, monte = 0.01, tenue = 0.03, descente = 0.26, alpha = 0.45, couleur = { 255, 60, 110 } },
        { "secousse", t = 0, monte = 0, tenue = 0.05, descente = 0.12, amp = 0.03, freq = 12, coup = 0.03 },
        { "secousse", t = 0.15, monte = 0.3, tenue = 2.0, descente = 0.8, amp = 0.013, freq = 4.6, roulis = 1.2 },
        { "zoom", t = 0, monte = 0.03, tenue = 0.1, descente = 0.6, force = 0.06 },
        { "radial", t = 0, monte = 0.02, tenue = 0.15, descente = 0.4, force = 0.035 },
        { "lignes", t = 0, monte = 0.02, tenue = 0.25, descente = 0.25, force = 1 },
        { "mvt", t = 0.15, monte = 0.2, tenue = 1.8, descente = 0.6, force = 0.6 },
        { "etal", t = 0, monte = 0.15, tenue = 2.4, descente = 0.8, contraste = 0.2, sat = 0.3, r = 0.02, b = 0.01 },
        { "bloom", t = 0, monte = 0.1, tenue = 0.8, descente = 0.8, force = 0.5 },
        { "vignette", t = 0, monte = 0.2, tenue = 2.4, descente = 0.8, force = 0.55 },
        { "poussiere", t = 0.05, duree = 1.8, n = 40, eclats = 0.4 },
        { "anneau", t = 0, duree = 1.2, rayon = 1600, alpha = 0.7, couleur = POUSSIERE },
        { "onde", t = 0, duree = 0.9, rayon = 1500, force = 0.06, hauteur = 0 },
        { "son", t = 0, fichier = SON_IMPACT, vol = 1 },
    },
})

for ancien, nouveau in pairs(P.ALIAS) do P.PROFILS[ancien] = P.PROFILS[nouveau] end


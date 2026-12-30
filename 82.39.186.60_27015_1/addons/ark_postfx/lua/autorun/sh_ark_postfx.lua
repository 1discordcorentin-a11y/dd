-- oink.industries
-- lua source: addons/ark_postfx/lua/autorun/sh_ark_postfx.lua
-- Post-process des grandes invocations et des transformations (secousse d'ecran, flash, etalonnage, flous, onde de
-- choc, poussiere a l'ecran, grave). Module commun, client, sans hook permanent : les crochets de rendu ne vivent que
-- pendant un effet.
--
-- API (partagee) : ARK_POSTFX.Declencher(profil, pos, rayon, ent, opts)
--   profil : recettes validees (24/10) : "demon" (pour TOUS les demons ; couleur = opts.couleur,
--            bleu par defaut) et "grande_invocation" (recette de Gamabunta, pour toutes les autres grandes invocations) ;
--            plus "atterrissage_geant" (contact au sol, coups lourds) et "ultime". Alias : "transformation"
--            -> "demon", "invocation" -> "grande_invocation". Autres profils : ARK_POSTFX.DefinirProfil.
--   pos    : Vector, centre de l'evenement ; rayon : portee en unites (intensite pleine a 30 % du rayon, 0,2 au rayon, nulle a 1,5 x le rayon)
--   ent    : l'invocation, le joueur transforme ou le lanceur ; son PILOTE (ent == joueur, proprietaire, conducteur,
--            NW2Entity « ArkPilote ») recoit un effet attenue pour garder la main
--   opts   : { force = 0..2 (1), charge = s de montee avant la liberation (demon), couleur = Color du flash,
--              sans = { "anneau", "onde", "lignes", ... } : canaux retires pour cet appel (liste ARK_POSTFX.CANAUX),
--              cine = true : plan « heros » du pilote via ARK_CINE.Play (part de la camera de jeu et y revient en fondu) }
-- Cote SERVEUR : un seul net message par appel, vers tous les clients (chacun calcule son intensite selon sa distance).
-- Cote CLIENT : effet local immediat (meme API).
-- ARK_POSTFX.Arreter(ent) : coupe les effets lies a ent (nil = tous).
-- Convars client : ark_postfx_intensite, ark_postfx_secousse, ark_postfx_flash, ark_postfx_flou, ark_postfx_son (0..1).
-- Convar serveur (repliquee) : ark_postfx_serveur (0..1) plafonne ou coupe l'effet pour tous.

ARK_POSTFX = ARK_POSTFX or {}

if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("ark_postfx/sh_profils.lua")
    AddCSLuaFile("ark_postfx/cl_postfx.lua")
end

include("ark_postfx/sh_profils.lua")

if SERVER then
    include("ark_postfx/sv_postfx.lua")
else
    include("ark_postfx/cl_postfx.lua")
end


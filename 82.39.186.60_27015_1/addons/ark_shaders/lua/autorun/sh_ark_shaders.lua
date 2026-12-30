-- oink.industries
-- lua source: addons/ark_shaders/lua/autorun/sh_ark_shaders.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- ARK_SHADERS : post-traitement de l'image par shaders (étalonnage de la zone, tonemap, exposition automatique,
-- bloom, brume de profondeur ; Ultra = effets GShaders du joueur réglés par zone). Tout se passe chez le client.
--
-- CONTENU : article Workshop 1 « V1-1 Content #1 » (3747776732, déjà dans la collection du serveur) depuis le
-- 20/11/2026 : shaders/fxc/arkaia_*.vcs, materials/slayn/arkaia/arkaia_shaders/.
-- TANT QUE SES .vcs NE SONT PAS CHEZ LE JOUEUR, LE CLIENT NE FAIT RIEN : aucun hook de rendu, aucune entrée de menu.
--
-- Réglages serveur (répliqués, sans FCVAR_ARCHIVE : OPTIMISATION.md §8 bis) :
--   ark_shaders_serveur 0|1          coupe tout chez tous les joueurs (secours de session)
--   ark_shaders_qualite_defaut 0-3   qualité des joueurs qui n'ont rien choisi (2 = Moyen)
--   ark_shaders_style_defaut         style des extérieurs de jour pour ceux qui n'ont rien choisi : arkaia | dore
--                                    (arkaia par défaut depuis le 22/11 : le doré, ajouté à l'exposition de jour 1,2
--                                    de la map, jaunissait tout ; il reste au choix du joueur dans le menu)
-- Joueur : menu Échap > « Effets visuels », /shaders, ark_shaders_menu (choix mémorisé sur son PC).

ARK_SHADERS = ARK_SHADERS or {}
local P = ARK_SHADERS

-- Article à faire télécharger EN PLUS de la collection (nil = rien : le contenu est dans l'article 1). À renseigner
-- seulement si le contenu part un jour dans un article à part.
P.ARTICLE = nil

-- GShaders (Workshop) : NikNaks, GShader Library, SSAO, SMAA, rayons de soleil, DDoF. Jamais embarqués dans nos
-- articles (aucune licence de redistribution) : seulement téléchargés par le serveur si on le décide ici.
P.GSHADERS = { "2861839844", "3542644649", "3453258660", "3455761038", "3647783822", "3614258237" }
-- false : la qualité Ultra ne s'ouvre qu'aux joueurs déjà abonnés à GShaders. true : le serveur les fait télécharger à
-- tout le monde, mais la bibliothèque tourne alors chez TOUS les joueurs, Ultra ou non (≈ 3 ms par image mesurées sur
-- Konoha, 80 -> 64 FPS).
P.GSHADERS_DEPENDANCES = false

P.cvServeur = CreateConVar("ark_shaders_serveur", "1", FCVAR_REPLICATED,
    "Effets visuels par shaders : 1 permis, 0 coupés chez tous les joueurs", 0, 1)
P.cvQualiteDefaut = CreateConVar("ark_shaders_qualite_defaut", "2", FCVAR_REPLICATED,
    "Qualité des effets visuels des joueurs qui n'ont rien choisi : 0 coupé, 1 bas, 2 moyen, 3 haut", 0, 3)
P.cvStyleDefaut = CreateConVar("ark_shaders_style_defaut", "arkaia", FCVAR_REPLICATED,
    "Style des extérieurs de jour des joueurs qui n'ont rien choisi : arkaia ou dore")

if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("ark_shaders/cl_ark_shaders.lua")
    AddCSLuaFile("ark_shaders/cl_ark_shaders_menu.lua")
    include("ark_shaders/sv_ark_shaders.lua")
else
    include("ark_shaders/cl_ark_shaders.lua")
    include("ark_shaders/cl_ark_shaders_menu.lua")
end


-- oink.industries
-- lua source: addons/lp_glide/lua/entities/lp_gl_base.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : base des véhicules Glide construits sur nos modèles
    Source « jeep » (roues incluses dans le modèle, avant du modèle vers +Y).

    Glide attend un modèle tourné vers +X. Plutôt que de recompiler les
    modèles, cette base :
      - construit la physique à partir de celle du modèle, tournée de -90° ;
      - n'affiche pas l'entité elle-même mais un modèle client tourné de -90°
        (même modèle, même skin, mêmes bodygroups) ;
      - place les os des roues du modèle sur les roues physiques de Glide
        (qui, elles, sont invisibles) : rotation, braquage et suspension ;
      - affiche les rampes et feux de pénétration (anciens composants Photon)
        en modèles client attachés au véhicule.

    Repère Glide utilisé dans les fichiers des véhicules : X avant, Y gauche,
    Z haut. Les accessoires (ENT.LPProps) restent dans le repère du modèle,
    comme dans Photon, pour reprendre leurs positions telles quelles.

    Données lues par la base (définies par chaque véhicule) :
      ENT.LPWheels      = { { bone = "nom de l'os", att = "wheel_fl", pos = Vector(), mz = 25, steer = 1 }, ... }
                          (pos = centre de la roue physique ; mz = hauteur du centre
                           de la roue dans le modèle, si la roue physique est abaissée)
      ENT.LPWheelMode   = "os" (défaut : l'os de roue suit la roue Glide)
                        ou "axe" (l'os tourne autour de son propre axe : anti-voile)
                          ou "pose" (rotation par l'animation du modèle, plus fidèle
                          quand le pivot de l'os n'est pas au centre de la roue)
      ENT.LPSpinSign / ENT.LPSteerSign = 1 ou -1 (sens de rotation en mode « pose », 1 par défaut / braquage)
      ENT.LPWheelRadius = rayon des roues
      ENT.LPSeats       = { { pos = Vector(), ang = Angle(), exit = Vector() }, ... }
      ENT.LPEngine      = { SuspensionLength = 8, MaxRPMTorque = 4000, ... }
                          (chaque clé appelle self:Set<Clé>(valeur))
      ENT.LPSkin, ENT.LPBodygroups = { [id] = valeur }, ENT.LPMaterial,
      ENT.LPSmartSkin (livrée Photon : matériau de carrosserie), ENT.LPColor
      ENT.LPBulletProofWheels = true (pneus increvables, ex. blindés)
      ENT.LPProps       = { { model, pos, ang, scale, skin, bodygroups, submaterials }, ... }
      ENT.LPHiddenMaterials = { "morceau de nom de matériau", ... }
                          (parties du modèle à cacher, ex. un pare-soleil mal placé ;
                           noms affichés par la commande lp_glide_mats)
---------------------------------------------------------------------------]]
AddCSLuaFile()
AddCSLuaFile("lp_glide/sh_base_vehicule.lua")

ENT.Type = "anim"
ENT.Base = "base_glide_car"
ENT.PrintName = "Liberty Paris (base)"
ENT.Author = "Liberty Paris"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH

-- Tout le code (physique tournée, affichage, roues, accessoires) est commun
-- aux voitures et aux motos : lua/lp_glide/sh_base_vehicule.lua
include("lp_glide/sh_base_vehicule.lua")(ENT, baseclass.Get("base_glide_car"))

-- Tenue de route Liberty Paris (centre de gravité, pneus, direction, antipatinage, stabilité) :
-- lua/lp_glide/sv_conduite.lua (serveur). Sans ce fichier, conduite Glide d'origine.
if SERVER and LPGlide and LPGlide.Conduite and LPGlide.Conduite.Installer then
    LPGlide.Conduite.Installer(ENT, baseclass.Get("base_glide_car"))
end


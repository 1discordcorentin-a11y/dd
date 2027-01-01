-- oink.industries
-- lua source: addons/lp_cigarettes/lua/autorun/lp_cigarettes_init.lua
--[[-------------------------------------------------------------------------
    lp_cigarettes : paquet de cigarettes (Liberty Paris)
    Reprise propre du « TPS Gaming: Smoke System » (Workshop 1373918283, CYBER NINJA) : on ne garde que les
    cigarettes. Seuls les modèles, sons et l'effet de briquet de l'addon sont utilisés ; son code n'est pas installé.

    1.0.0 (06/12/2026)
    - Arme lp_cigarettes = un PAQUET : nombre de cigarettes = Clip1 (gardé par le sac à dos lp_inventaire).
      Clic gauche : sortir une cigarette → l'allumer → tirer une bouffée. Clic droit : offrir une cigarette.
    - Vendu à la supérette (lp_magasin 1.0.8, rubrique Spécial). Aucun effet de jeu (tabac légal, ambiance seulement).
    - Contenu : client = Workshop 1373918283 (resource.AddWorkshop) ; serveur = copie des fichiers des cigarettes
      dans ce dossier (models/customhq, materials, sound/drugsmokeables, particles/lighter.pcf).
    - Si l'addon d'origine est aussi installé (collection du serveur) : ses cargaisons F4 (joints, blunts, meth…)
      et ses effets (buffs de dégâts / saut) sont retirés.
---------------------------------------------------------------------------]]
LPCig = LPCig or {}
LPCig.Version = "1.0.0"

AddCSLuaFile("lp_cigarettes/sh_config.lua")
AddCSLuaFile("lp_cigarettes/cl_cigarettes.lua")
include("lp_cigarettes/sh_config.lua")

if SERVER then
    resource.AddWorkshop("1373918283")      -- modèles, sons et effet de briquet côté joueurs
    include("lp_cigarettes/sv_cigarettes.lua")
else
    include("lp_cigarettes/cl_cigarettes.lua")
end

-- effet de briquet (particles/lighter.pcf, du même contenu)
if file.Exists("particles/lighter.pcf", "GAME") then
    game.AddParticles("particles/lighter.pcf")
    PrecacheParticleSystem("lighter_flame")
    LPCig.Flamme = true
end


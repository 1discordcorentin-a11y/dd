-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/modules/weaponbases/sh_module.lua
--[[ Manifeste — module Bases d'armes.

     Contient les adaptateurs qui traduisent chaque base d'armes tierce (TFA, MW,
     ARC9) vers le descripteur normalisé de LimuleLib.Weapons. Le cœur de la lib
     (shared/sh_weapons.lua) garde le registre et le fallback moteur, et ne
     connaît le nom d'aucune API tierce : tout le vocabulaire spécifique
     (GetFireModeName, GLDeployed, GetStatL, GetUBGL...) est confiné ici.

     Ajouter une base = déposer un sh_<base>.lua dans ce dossier. Rechargeable à
     chaud sans doublon : RegisterBase écrase par identifiant. ]]

MODULE.Name = "Bases d'armes"
MODULE.Author = "Limule"
MODULE.Version = "1.0.0"
MODULE.Description = "Adaptateurs TFA / MW Base / ARC9 vers le descripteur normalisé LimuleLib.Weapons. Chaque adaptateur est inerte si sa base n'est pas installée."


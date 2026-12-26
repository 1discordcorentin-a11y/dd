-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/modules/arc9tweaks/sh_module.lua
--[[ Manifeste — module Réglages ARC9.

     Réglages de jeu appliqués aux armes ARC9 après leur chargement, sans jamais
     éditer les addons Workshop (qui seraient écrasés à la prochaine mise à jour).

     Contrairement au reste de la lib, ce module contient des VALEURS DE JEU et
     pas de la mécanique générique : il est destiné à être déplacé vers l'addon
     de contenu du serveur le jour où celui-ci reprend la main. ]]

MODULE.Name = "Réglages ARC9"
MODULE.Author = "Limule"
MODULE.Version = "1.0.0"
MODULE.Description = "Applique des réglages de jeu aux armes ARC9 après chargement : surchauffe des mitrailleuses, enrayage. Inerte si ARC9 n'est pas installé."

-- Reactive : les animations "fix" et "jam" manquantes ont desormais un repli
-- (cf. les tables FALLBACK dans sh_overheat.lua et sh_malfunction.lua), donc les
-- deux systemes ont un retour visuel au lieu d'un simple clic a vide.
MODULE.Enabled = true


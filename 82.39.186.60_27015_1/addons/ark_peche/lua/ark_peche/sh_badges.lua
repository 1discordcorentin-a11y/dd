-- oink.industries
-- lua source: addons/ark_peche/lua/ark_peche/sh_badges.lua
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

-- Généré par outils/gen_badges.py
ARK_PECHE = ARK_PECHE or {}
ARK_PECHE.Badges = {
  {id = "rang_novice", nom = "Novice", forme = "rond", skin = 0, metal = "bois", condition = "Niveau 1"},
  {id = "rang_pecheur", nom = "Pêcheur", forme = "rond", skin = 1, metal = "bronze", condition = "Niveau 5"},
  {id = "premiere_prise", nom = "Première prise", forme = "rond", skin = 2, metal = "argent", condition = "Pêcher un poisson"},
  {id = "cent_prises", nom = "Cent prises", forme = "rond", skin = 3, metal = "or", condition = "100 prises"},
  {id = "chasseur_koi", nom = "Chasseur de koïs", forme = "rond", skin = 4, metal = "or", condition = "Les 3 koïs"},
  {id = "pecheur_nuit", nom = "Pêcheur de nuit", forme = "rond", skin = 5, metal = "argent", condition = "10 poissons de nuit"},
  {id = "rang_confirme", nom = "Confirmé", forme = "hexa", skin = 0, metal = "argent", condition = "Niveau 12"},
  {id = "rang_expert", nom = "Expert", forme = "hexa", skin = 1, metal = "or", condition = "Niveau 20"},
  {id = "collection_lac", nom = "Seigneur du lac", forme = "hexa", skin = 2, metal = "jade", condition = "Tout le lac"},
  {id = "collection_mer", nom = "Seigneur des mers", forme = "hexa", skin = 3, metal = "argent", condition = "Toute la mer"},
  {id = "rang_maitre", nom = "Maître pêcheur", forme = "bouclier", skin = 0, metal = "jade", condition = "Niveau 30"},
  {id = "dompteur_requin", nom = "Dompteur de requin", forme = "bouclier", skin = 1, metal = "noir", condition = "Requin de la Brume"},
  {id = "record", nom = "Record", forme = "bouclier", skin = 2, metal = "or", condition = "Poisson à 95 % de sa taille max"},
  {id = "carnet_complet", nom = "Carnet complet", forme = "bouclier", skin = 3, metal = "diamant", condition = "23 espèces"},
  {id = "rang_legende", nom = "Légende du lac", forme = "losange", skin = 0, metal = "diamant", condition = "Niveau 50"},
  {id = "prise_doree", nom = "Main d'or", forme = "losange", skin = 1, metal = "or", condition = "Un poisson doré"},
  {id = "mythe_vivant", nom = "Mythe vivant", forme = "losange", skin = 2, metal = "diamant", condition = "Ryūgyo de la Brume"},
  {id = "vip", nom = "Mécène du Lac", forme = "losange", skin = 3, metal = "vip", condition = "VIP"},
}
ARK_PECHE.BadgeParId = {}
for _, b in ipairs(ARK_PECHE.Badges) do ARK_PECHE.BadgeParId[b.id] = b end


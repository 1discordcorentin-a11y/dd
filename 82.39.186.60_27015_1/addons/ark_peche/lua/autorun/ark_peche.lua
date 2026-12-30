-- oink.industries
-- lua source: addons/ark_peche/lua/autorun/ark_peche.lua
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

-- PÊCHE ET CUISINE (14/11/2026) : chargement.
--
-- Les modèles, textures, sons et la police arrivent par un article Workshop de la collection du
-- serveur. Tant que ce contenu n'est pas monté (article pas encore publié, ou client qui ne l'a pas
-- téléchargé), le système reste EN VEILLE de ce côté : aucun hook, aucun net, aucune entrée. Le Lua
-- peut donc partir en ligne avant le contenu sans rien casser ; il s'allume au premier démarrage
-- qui trouve le contenu.

ARK_PECHE = ARK_PECHE or {}

-- ORDRE : sh_boutique.lua parcourt P.Recettes au chargement, creee par sh_cuisine.lua : il passe APRES lui.
-- sh_cuisine_reglages.lua aussi (une clé du panel par recette).
-- (16/11/2026 : place avant, il cassait la connexion, et tout le reste du chargement de la peche.)
local partages = {"ark_peche/sh_config.lua", "ark_peche/sh_glace.lua", "ark_peche/sh_especes.lua", "ark_peche/sh_cannes_modeles.lua", "ark_peche/sh_badges.lua",
  "ark_peche/sh_progression.lua", "ark_peche/sh_cuisine.lua", "ark_peche/sh_cuisine_reglages.lua", "ark_peche/sh_boutique.lua",
  "ark_peche/sh_arkaia.lua"}
local clients = {"ark_peche/cl_peche.lua", "ark_peche/cl_ui.lua", "ark_peche/cl_progression.lua", "ark_peche/cl_cuisine.lua", "ark_peche/cl_glace.lua"}
local serveur = {"ark_peche/sv_peche.lua", "ark_peche/sv_progression.lua", "ark_peche/sv_cuisine.lua", "ark_peche/sv_arkaia.lua",
  "ark_peche/sv_restaurants.lua", "ark_peche/sv_boutique.lua", "ark_peche/sv_cuisine_boost.lua"}

-- les fichiers partent toujours aux clients : c'est chez eux que la veille se décide
if SERVER then
  for _, f in ipairs(partages) do AddCSLuaFile(f) end
  for _, f in ipairs(clients) do AddCSLuaFile(f) end
end

-- un modèle de l'article sert de témoin : présent = contenu monté
local TEMOIN = "models/slayn/arkaia/arkaia_peche/arkaia_peche_flotteur.mdl"
ARK_PECHE.Actif = file.Exists(TEMOIN, "GAME")
if not ARK_PECHE.Actif then
  if SERVER then print("[Pêche] contenu Workshop absent (" .. TEMOIN .. ") : pêche et cuisine en veille") end
  return
end

for _, f in ipairs(partages) do include(f) end
if CLIENT then
  for _, f in ipairs(clients) do include(f) end
else
  for _, f in ipairs(serveur) do include(f) end
end


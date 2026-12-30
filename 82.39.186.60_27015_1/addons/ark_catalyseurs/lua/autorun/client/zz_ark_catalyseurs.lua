-- oink.industries
-- lua source: addons/ark_catalyseurs/lua/autorun/client/zz_ark_catalyseurs.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────
--
-- Catalyseurs de lame et empreintes de pas (voir le pendant serveur).
-- Ordre : les objets, le moteur, les définitions (elles s'ajoutent au moteur),
-- le rendu en jeu, l'aperçu des menus.

local FICHIERS = {
    "ark_catalyseurs/sh_objets.lua",
    "ark_catalyseurs/cl_moteur.lua",
    "ark_catalyseurs/cl_liste_lames.lua",
    "ark_catalyseurs/cl_liste_v5.lua",
    "ark_catalyseurs/cl_liste_auras.lua",
    "ark_catalyseurs/cl_liste_pas.lua",
    "ark_catalyseurs/cl_lames_calees.lua",
    "ark_catalyseurs/cl_budget.lua",
    "ark_catalyseurs/cl_rendu.lua",
    "ark_catalyseurs/cl_apercu.lua",
}
for _, f in ipairs(FICHIERS) do
    local ok, err = pcall(include, f)
    if not ok then print("[ARK Catalyseurs] " .. f .. " : " .. tostring(err)) end
end


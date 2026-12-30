-- oink.industries
-- lua source: addons/ark_forces_speciales/lua/autorun/ark_forces_speciales.lua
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

-- Forces spéciales : chargement (configuration et fonctionnement dans ark_fs/sh_config.lua).
ARK_FS = ARK_FS or {}

-- sh_sorts : les techniques du sceau (SUB_JUTSU_TREE, ouvert avec « or {} » des deux côtés : l'ordre avec
-- ark_jutsu_subs n'importe pas)
local partages = { "ark_fs/sh_config.lua", "ark_fs/sh_anim.lua", "ark_fs/sh_sorts.lua" }
local clients = { "ark_fs/cl_effets.lua", "ark_fs/cl_ik.lua", "ark_fs/cl_cinematique.lua", "ark_fs/cl_sceau.lua",
    "ark_fs/cl_tablette.lua", "ark_fs/cl_traque.lua" }

for _, f in ipairs(partages) do
    if SERVER then AddCSLuaFile(f) end
    include(f)
end
for _, f in ipairs(clients) do
    if SERVER then AddCSLuaFile(f) else include(f) end
end
if SERVER then
    include("ark_fs/sv_db.lua")
    include("ark_fs/sv_fs.lua")
    include("ark_fs/sv_traque.lua")
    include("ark_fs/sv_sorts.lua")
    include("ark_fs/sv_voix.lua")   -- voix grave sous le masque (module natif eightbit, sinon sans effet)
end


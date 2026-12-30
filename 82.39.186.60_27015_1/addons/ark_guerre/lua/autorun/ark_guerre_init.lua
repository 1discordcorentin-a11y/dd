-- oink.industries
-- lua source: addons/ark_guerre/lua/autorun/ark_guerre_init.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- /GUERRE : deux groupes (Konoha contre Kiri, un village entre lui, deux
-- escouades) se defient, s'inscrivent, s'equilibrent et se battent, en
-- entrainement ou pour de vrai ; score, MVP, historique et palmares.
-- Cahier des charges : DOSSIER_DEV/GUERRE-V2-2026-11-28.md (la v1 du 30/09 :
-- DOSSIER_DEV/ENTRAINEMENT-GUERRE-2026-09-30.md).

ARK_GUERRE = ARK_GUERRE or {}

local PARTAGES = { "ark_guerre/sh_guerre.lua" }
local SERVEUR  = { "ark_guerre/sv_guerre.lua" }
local CLIENT_F = { "ark_guerre/cl_guerre.lua" }

local function Charger(path)
    -- Un fichier client ajoute en cours de session n'est pas encore telecharge
    -- chez les joueurs deja connectes : on le saute proprement (repris a la
    -- reconnexion) au lieu de casser toute la chaine.
    if CLIENT and not file.Exists(path, "LUA") then
        print("[ark_guerre] fichier client pas encore telecharge : " .. tostring(path))
        return
    end
    local ok, err = pcall(include, path)
    if not ok then
        ErrorNoHaltWithStack("[ark_guerre] echec include " .. tostring(path) .. " : " .. tostring(err))
    end
end

for _, f in ipairs(PARTAGES) do
    if SERVER then AddCSLuaFile(f) end
    Charger(f)
end

if SERVER then
    for _, f in ipairs(CLIENT_F) do AddCSLuaFile(f) end
    for _, f in ipairs(SERVEUR) do Charger(f) end
else
    for _, f in ipairs(CLIENT_F) do Charger(f) end
end


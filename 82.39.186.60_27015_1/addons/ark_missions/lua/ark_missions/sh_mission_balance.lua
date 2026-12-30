-- oink.industries
-- lua source: addons/ark_missions/lua/ark_missions/sh_mission_balance.lua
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

--
-- Applique au bureau des missions les valeurs éditées dans le panel
-- d'équilibrage. Clés lues dans ARK_EQ.Values (cf. ARK_EQ.RegisterMissions) :
--   mission_<kind>_money        → récompense Ryō
--   mission_<kind>_xp           → récompense XP
--   mission_<kind>_qty          → quantité à ramasser/déposer (recuperation_forge)
--   mission_<kind>_target       → objectif compteur (forge_craft, jutsu_train, warrior_dmg)
--   mission_<kind>_time_limit   → limite de temps par mission (0 = défaut global)
--   mission_board_reset_interval / mission_default_time_limit_sec /
--   mission_kage_ryo_percent / mission_board_complete_distance → globaux du bureau
--
-- Serveur : patche ARK_MISSIONS.Config (autorité des gains/validations) sur le
-- hook ARK_BalanceReloaded, puis broadcast un delta aux clients.
-- Client : reçoit le delta et patche son Config (affichage du menu / HUD).
-- Le garde client __newindex est posé sur la table Config racine uniquement :
-- muter Config[id].rewards.* / objectives[1].required est autorisé.

ARK_MISSIONS = ARK_MISSIONS or {}

-- Le prefixe d'une mission au panel : sa `balance_key` (forge_craft,
-- jutsu_train, warrior_dmg, colis_urgent, cargaison_perdue…), sinon son type.
-- Les trois missions compteur ont toutes le type « counter » : lire le type
-- seul cherchait `mission_counter_*`, cle que le panel ne declare pas — leurs
-- reglages n'etaient jamais appliques.
local function Prefixe(cfg)
    return "mission_" .. tostring(cfg.balance_key or cfg.mission_kind)
end

local function EstCompteur(cfg)
    return cfg.mission_kind == "counter" and cfg.counter ~= nil
end

if SERVER then include("ark_sv_blocs/ark_missions/sh_mission_balance.lua")(EstCompteur, Prefixe) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/ark_missions/sh_mission_balance.lua, plus envoyee aux joueurs

if CLIENT then
    net.Receive("ArkMissions_BalanceSync", function()
        local delta = net.ReadTable()
        if not ARK_MISSIONS.Config or type(delta) ~= "table" then return end
        for id, e in pairs(delta) do
            local cfg = ARK_MISSIONS.Config[id]
            if cfg and type(e) == "table" then
                if e.money ~= nil and cfg.rewards then cfg.rewards.money = e.money end
                if e.xp ~= nil and cfg.rewards then cfg.rewards.xp = e.xp end
                if e.required ~= nil and cfg.objectives and cfg.objectives[1] then
                    cfg.objectives[1].required = e.required
                end
            end
        end
    end)
end


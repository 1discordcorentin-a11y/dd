-- oink.industries
-- lua source: addons/ark_missions/lua/entities/ark_mission_creature/shared.lua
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

-- LE BOT D'UNE MISSION : un chat perdu aujourd'hui, un voyageur a ramener
-- demain. Le serveur le deplace (init.lua) ; il n'existe que chez son
-- proprietaire (les autres joueurs ne le recoivent pas) et ne vit que le temps
-- de la mission.

ENT.Type      = "anim"
ENT.Base      = "base_anim"
ENT.PrintName = "Créature de mission"
ENT.Author    = "Arkaïa"
ENT.Spawnable = false
ENT.AutomaticFrameAdvance = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "Espece")    -- cle de ARK_MISSIONS.ESPECES
    self:NetworkVar("Entity", 0, "Proprio")   -- le seul joueur qui la voit
    self:NetworkVar("Int", 0, "Humeur")       -- ARK_MISSIONS.HUMEUR
end


-- oink.industries
-- lua source: addons/ark_chess/lua/entities/ark_chess_table/shared.lua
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

-- Table d'échecs : entité MINCE (un redémarrage du serveur est nécessaire à chaque modification
-- d'un fichier d'entité). Toute la logique vit dans lua/ark_chess/.

ENT.Type           = "anim"
ENT.Base           = "base_anim"
ENT.PrintName      = "Table d'échecs"
ENT.Author         = "Arkaïa"
-- Pas de pose au menu Q (08/11/2026) : les tables posees a la main comptaient dans le plafond
-- du serveur et pouvaient bloquer les invocations. Le staff passe par ark_chess_spawn.
ENT.Spawnable      = false
ENT.AdminSpawnable = false
ENT.Category       = "Arkaïa - Échecs"
ENT.RenderGroup    = RENDERGROUP_OPAQUE
ENT.PhysgunDisabled = true
ENT.AdminOnly      = true      -- posable depuis le menu Q par le staff seulement (les joueurs invoquent la table)
ENT.DoNotDuplicate = true      -- ni copier-coller ni propriétés persistantes : la table est jetable

-- Variables publiques : ce que voient les spectateurs (l'information des échecs est publique)
function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "State")          -- ArkChess.STATE
    self:NetworkVar("Int", 1, "Turn")           -- 0 aucun, 1 blancs, 2 noirs
    self:NetworkVar("Int", 2, "WhiteSeat")      -- siège des blancs (1 ou 2), 0 tant que non tiré
    self:NetworkVar("Int", 3, "Result")         -- ArkChess.RESULT
    self:NetworkVar("Int", 4, "Winner")         -- 0 aucun, 1 blancs, 2 noirs
    self:NetworkVar("Int", 5, "LastFrom")
    self:NetworkVar("Int", 6, "LastTo")
    self:NetworkVar("Int", 7, "MoveCount")
    self:NetworkVar("Int", 8, "Mise")           -- mise en ryos de chaque joueur (0 = amicale), vue avant de s'asseoir
    self:NetworkVar("Float", 0, "Deadline")     -- CurTime serveur de la fin du temps
    self:NetworkVar("Float", 1, "MoveTime")
    self:NetworkVar("String", 0, "Board")       -- 64 caractères
    self:NetworkVar("String", 1, "Name1")
    self:NetworkVar("String", 2, "Name2")
    self:NetworkVar("String", 3, "GameId")
    self:NetworkVar("Bool", 0, "Check")
    self:NetworkVar("Entity", 0, "Seat1Ply")
    self:NetworkVar("Entity", 1, "Seat2Ply")
end


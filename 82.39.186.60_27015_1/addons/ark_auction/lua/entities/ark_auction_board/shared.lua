-- oink.industries
-- lua source: addons/ark_auction/lua/entities/ark_auction_board/shared.lua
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

ENT.Type            = "anim"
ENT.Base            = "base_anim"
ENT.PrintName       = "Tableau d'enchères"
ENT.Author          = "Arkaïa"
ENT.Spawnable       = true
ENT.AdminSpawnable  = true
ENT.Category        = "Arkaïa - Hôtel des ventes"
ENT.RenderGroup     = RENDERGROUP_BOTH

-- AUCUN DUPLICATEUR. Le duplicateur de GMod recopie toute la table Lua de
-- l'entite, enchere en cours comprise (objet, quantite, meneur, mise). Retirer
-- la copie rendait l'objet au vendeur et remboursait le meneur une seconde
-- fois, pour une seule enchere.
ENT.DisableDuplicator = true
ENT.DoNotDuplicate    = true

function ENT:SetupDataTables()
    -- Identité / hôte
    self:NetworkVar("String", 0, "BoardID")        -- clé persistante unique
    self:NetworkVar("String", 1, "BoardOwner")     -- char_id de l'hôte (string)
    self:NetworkVar("String", 2, "OwnerName")      -- nom affiché de l'hôte

    -- Enchère en cours
    self:NetworkVar("String", 3, "ItemID")         -- "" = aucun objet en jeu
    self:NetworkVar("String", 4, "TopBidderName")  -- meilleur enchérisseur
    self:NetworkVar("String", 5, "Title")          -- titre custom de l'hôte

    self:NetworkVar("Int", 0, "State")             -- ARK_AUCTION.STATE_*
    self:NetworkVar("Int", 1, "CurrentBid")
    self:NetworkVar("Int", 2, "MinIncrement")
    self:NetworkVar("Int", 3, "StartPrice")
    self:NetworkVar("Int", 4, "Amount")
    self:NetworkVar("Int", 5, "BidCount")
    self:NetworkVar("Int", 6, "BoardWidth")        -- largeur locale 3D2D (titre)
    self:NetworkVar("Int", 7, "TopBidderCID")      -- charId du meneur (pour "vous menez")

    self:NetworkVar("Float", 0, "EndsAt")          -- CurTime() de fin (jeu)
    self:NetworkVar("Float", 1, "ResultUntil")     -- CurTime() fin d'affichage résultat
end


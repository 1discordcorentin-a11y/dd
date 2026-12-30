-- oink.industries
-- lua source: addons/ark_inventory/lua/ark_inventory/net/sh_chest_net.lua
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

-- Gestes de deplacement en masse du menu clic droit.
--
-- POURQUOI une table partagee plutot que des nombres ecrits en dur des deux
-- cotes : le mode voyage sur le reseau. Deux litteraux qui divergent d'une
-- unite ne produisent aucune erreur — ils produisent un geste qui n'est PAS
-- celui que le joueur a clique. Une seule declaration, lue par les deux realms.
--
-- POURQUOI ces gestes n'empruntent pas ArkChest_MoveItem : ce message exige une
-- case d'arrivee choisie par le client, et « toutes les piles de cet objet » ne
-- tient de toute facon pas dans un seul couple (case de depart, case d'arrivee).
ARK_CHEST_QUICKMOVE = {
    ALL     = 1,   -- la pile entiere
    HALF    = 2,   -- moitie arrondie a l'inferieur, jamais moins de 1
    AMOUNT  = 3,   -- quantite saisie par le joueur
    ALLSAME = 4,   -- toutes les piles de CE meme objet, de ce cote vers l'autre
}

if SERVER then
    util.AddNetworkString("ArkChest_Open")
    util.AddNetworkString("ArkChest_Close")
    util.AddNetworkString("ArkChest_ForceClose")   -- S->C : le coffre n'existe plus
    util.AddNetworkString("ArkChest_MoveItem")
    util.AddNetworkString("ArkChest_Sync")
    util.AddNetworkString("ArkChest_Rename")
    util.AddNetworkString("ArkChest_TransferMoney")
    util.AddNetworkString("ArkChest_DestroyItem")
    util.AddNetworkString("ArkChest_DepositAll")
    util.AddNetworkString("ArkChest_WithdrawAll")
    util.AddNetworkString("ArkChest_SortItems")
    util.AddNetworkString("ArkChest_QuickMove")   -- C->S : le serveur choisit la case d'arrivee
    util.AddNetworkString("ArkChest_MergeStacks") -- C->S : le serveur recalcule les piles
    util.AddNetworkString("ArkChest_Activite")    -- S->C : qui vient de changer quoi (autres lecteurs)
    util.AddNetworkString("ArkChest_Refus")       -- S->C : geste refuse, et pourquoi (devance, solde)
    util.AddNetworkString("ArkChestV2_ManageStatus")
end


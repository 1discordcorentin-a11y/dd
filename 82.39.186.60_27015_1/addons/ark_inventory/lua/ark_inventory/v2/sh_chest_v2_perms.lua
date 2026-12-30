-- oink.industries
-- lua source: addons/ark_inventory/lua/ark_inventory/v2/sh_chest_v2_perms.lua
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

ArkChestsV2 = ArkChestsV2 or {}
ArkChestsV2.Perms = ArkChestsV2.Perms or {}

local P = ArkChestsV2.Perms
P.NONE          = 0
P.READ          = 1
P.TAKE          = 2
P.DEPOSIT       = 4
P.RYOS_TAKE     = 8
P.RYOS_DEPOSIT  = 16
P.MANAGE        = 32

P.FULL_USE      = P.READ + P.TAKE + P.DEPOSIT + P.RYOS_TAKE + P.RYOS_DEPOSIT
P.CO_MANAGER    = P.FULL_USE + P.MANAGE

function ArkChestsV2.HasFlag(perms, flag)
    return bit.band(perms or 0, flag) == flag
end

function ArkChestsV2.AddFlag(perms, flag)
    return bit.bor(perms or 0, flag)
end

function ArkChestsV2.RemoveFlag(perms, flag)
    return bit.band(perms or 0, bit.bnot(flag))
end

ArkChestsV2.PermLabels = {
    {flag = P.READ,         label = "Ouvrir / voir le contenu"},
    {flag = P.TAKE,         label = "Retirer des objets"},
    {flag = P.DEPOSIT,      label = "Deposer des objets"},
    {flag = P.RYOS_TAKE,    label = "Retirer des Ryos"},
    {flag = P.RYOS_DEPOSIT, label = "Deposer des Ryos"},
    {flag = P.MANAGE,       label = "Gerer le coffre"},
}

ArkChestsV2.ACTIONS = {
    OPEN          = "OPEN",
    CLOSE         = "CLOSE",
    TAKE          = "TAKE",
    DEPOSIT       = "DEPOSIT",
    DESTROY       = "DESTROY",
    RYOS_DEPOSIT  = "RYOS_DEPOSIT",
    RYOS_WITHDRAW = "RYOS_WITHDRAW",
    MEMBER_SET    = "MEMBER_SET",
    MEMBER_CLEAR  = "MEMBER_CLEAR",
    BLACKLIST     = "BLACKLIST",
    UNBLACKLIST   = "UNBLACKLIST",
    RENAME        = "RENAME",
    SNAPSHOT      = "SNAPSHOT",
    ROLLBACK      = "ROLLBACK",
    PIN_SET       = "PIN_SET",
    PIN_REMOVE    = "PIN_REMOVE",
    PIN_FAIL      = "PIN_FAIL",
    DENIED_OPEN   = "DENIED_OPEN",
    -- Cycle de vie : sans ces actions, rien de ce que fait le STAFF sur un
    -- coffre n'atterrissait dans le journal du coffre — seulement dans la
    -- console serveur, donc introuvable a posteriori.
    CREATE        = "CREATE",
    DELETE        = "DELETE",
    RELOCATE      = "RELOCATE",
    CONFIGURE     = "CONFIGURE",
    TRANSFER      = "TRANSFER",
}


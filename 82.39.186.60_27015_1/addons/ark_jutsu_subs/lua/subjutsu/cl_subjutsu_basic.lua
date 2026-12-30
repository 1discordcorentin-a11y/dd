-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/cl_subjutsu_basic.lua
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

if not CLIENT then return end

net.Receive("Ark_SubJutsuSync", function()
    local tbl = net.ReadTable()
    LocalPlayer().Ark_SubJutsus = tbl or {}

    hook.Run("OnSubJutsuUpdated")
    hook.Run("Ark_JutsusUpdated")
end)

net.Receive("Ark_SubJutsuUpdateSingle", function()
    local key = net.ReadString()
    local lvl = net.ReadUInt(8)
    local _   = net.ReadUInt(16)

    LocalPlayer().Ark_SubJutsus = LocalPlayer().Ark_SubJutsus or {}
    LocalPlayer().Ark_SubJutsus[key] = lvl

    ARK_COMBAT = ARK_COMBAT or {}
    ARK_COMBAT.LearnedJutsus = ARK_COMBAT.LearnedJutsus or {}
    ARK_COMBAT.LearnedJutsus[key] = lvl

    hook.Run("OnSubJutsuUpdated")
    hook.Run("Ark_JutsusUpdated")
end)


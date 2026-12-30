-- oink.industries
-- lua source: addons/ark_jutsu_taijutsu/lua/taijutsu/cl_taijutsu_basic.lua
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

net.Receive("Ark_TaiJutsuSync", function()
    local tbl = net.ReadTable()
    local sp = net.ReadUInt(16) or 0

    LocalPlayer().Ark_TaiJutsus = tbl or {}
    LocalPlayer():SetNWInt("CharacterSkillPoints", sp)

    -- ARK_COMBAT.LearnedJutsus doit suivre, comme le fait deja le plein-sync du
    -- kenjutsu. Sans ca, le menu de combat garde son ancienne liste : la table
    -- du joueur est juste, l'ecran ment.
    ARK_COMBAT = ARK_COMBAT or {}
    ARK_COMBAT.LearnedJutsus = ARK_COMBAT.LearnedJutsus or {}
    for key in pairs(TAIJUTSU_TREE or {}) do
        if tbl[key] then
            ARK_COMBAT.LearnedJutsus[key] = tbl[key]
        else
            ARK_COMBAT.LearnedJutsus[key] = nil   -- remplacement, pas fusion
        end
    end

    hook.Run("OnTaiJutsuUpdated")

    -- LES DEUX HOOKS, PAS UN SEUL.
    --
    -- Le menu de combat garde DEUX caches — _jutsuCacheDirty et
    -- _cachedLearnedJutsus — et c'est `Ark_JutsusUpdated` qui les vide, pas
    -- `OnTaiJutsuUpdated`. Ce plein-sync ne levait que le second : apres un
    -- reset ou une restauration, le joueur recevait les bonnes donnees et
    -- continuait de voir l'ancienne liste, sans aucun moyen de s'en apercevoir.
    --
    -- Le plein-sync du kenjutsu (Ark_KenJutsuFullSync) leve bien les deux
    -- depuis toujours : c'est le taijutsu qui etait incomplet.
    hook.Run("Ark_JutsusUpdated")
end)


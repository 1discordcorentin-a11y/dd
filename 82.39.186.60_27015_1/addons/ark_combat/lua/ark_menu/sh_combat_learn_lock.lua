-- oink.industries
-- lua source: addons/ark_combat/lua/ark_menu/sh_combat_learn_lock.lua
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
-- VERROU D'OCTROI DES KEKKEI GENKAI AU MENU DE COMBAT.
--
-- Le shift+clic superadmin apprend un jutsu en un geste. Deux règles s'y
-- ajoutent, et la seconde prime sur la première :
--
--   1. un Kekkei Genkai ne s'octroie que depuis une poignée de comptes ;
--   2. une famille ÉPIQUE ou LÉGENDAIRE ne s'octroie par PERSONNE — elle se
--      gagne au tirage. La liste blanche ne l'ouvre pas.
--
-- Fichier partagé exprès : le serveur REFUSE, le client évite d'ouvrir une
-- fenêtre qui ne mènerait à rien. Une seule règle écrite une seule fois, plutôt
-- que deux copies de la liste qui divergeront. Le serveur reste seul juge :
-- ce qui se passe côté client n'est que du confort.

ARK_COMBAT_KG_WHITELIST = {
    ["76561199051304650"] = true,
    ["76561199185980391"] = true,
    ["76561199177899776"] = true,
}

-- Ce joueur peut-il s'octroyer CE Kekkei Genkai ?
-- Rend : autorisé (bool), motif du refus (string ou nil).
--
-- À n'appeler que sur une clé dont on sait déjà que c'est un KG.
function ARK_COMBAT_CanLearnKG(ply, key)
    -- Sans la table des raretés on ne distingue pas un Deiton d'un Mokuton :
    -- on refuse plutôt que d'ouvrir la porte au hasard.
    if not ARK_KG_RARITY or not ARK_KG_JutsuVerrouille then
        return false, "Table des raretés Kekkei Genkai indisponible."
    end

    local verrouille, famille, rarete = ARK_KG_JutsuVerrouille(key)
    if verrouille then
        return false, string.format(
            "%s est un Kekkei Genkai %s : il se gagne au tirage, jamais au menu.",
            famille, string.lower(rarete))
    end

    if not IsValid(ply) then return false, "Joueur invalide." end

    local sid = ply:SteamID64()
    if not sid or not ARK_COMBAT_KG_WHITELIST[sid] then
        return false, "L'octroi de Kekkei Genkai est réservé."
    end

    return true
end


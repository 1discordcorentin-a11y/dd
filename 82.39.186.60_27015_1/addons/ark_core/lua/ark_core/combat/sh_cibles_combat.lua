-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/combat/sh_cibles_combat.lua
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

-- CIBLES DE COMBAT : UN JOUEUR, OU UN MANNEQUIN D'ENTRAINEMENT.
--
-- Beaucoup de techniques choisissent leurs victimes par `IsPlayer()` ou dans
-- `player.GetAll()`. Les mannequins (ark_mannequins, drapeau
-- `ArkMannequinCible`) doivent etre touches par elles comme un joueur : c'est
-- le SEUL endroit qui le dit, et toutes les techniques passent par lui.
--
-- Regle pour qui l'utilise : elargir le CHOIX de la victime avec ces
-- fonctions, puis garder derriere `IsPlayer()` tout ce qui n'existe que sur un
-- joueur (message reseau a la victime, ChatPrint, camera, vitesse posee a la
-- main, Freeze du joueur, inventaire...). Les degats passent par CombatDamage
-- (ARK_TryDamageSummon), les controles par ARK_CC, les ralentissements par
-- ARK_ApplySlow : le core les accepte deja pour un mannequin.
--
-- Rien ne change pour un joueur : pour lui, ces fonctions rendent exactement
-- ce que rendaient `IsPlayer()` et `player.GetAll()`.

--- `ent` est-il un mannequin d'entrainement ?
function ARK_EstMannequin(ent)
    return IsValid(ent) and not ent:IsPlayer() and ent.ArkMannequinCible == true
end

--- `ent` est-il une victime valide pour une technique « joueurs seulement » :
--- un joueur, ou un mannequin ?
function ARK_EstCibleCombat(ent)
    if not IsValid(ent) then return false end
    if ent:IsPlayer() then return true end
    return ent.ArkMannequinCible == true
end

--- A la place de `player.GetAll()` dans une acquisition de victimes : les
--- joueurs, puis les mannequins (serveur). Une table neuve a chaque appel.
function ARK_CiblesCombat()
    local out = player.GetAll()
    if SERVER and ARK_MONDES and ARK_MONDES.N ~= 0 then
        -- Un duelliste de la Reclusion du Vide n'est la cible que de son monde.
        for i = #out, 1, -1 do
            if ARK_MONDES.SepareAppelant(out[i]) then table.remove(out, i) end
        end
    end
    if SERVER and ARK_TargetableSummons then
        for e in pairs(ARK_TargetableSummons) do
            if IsValid(e) and e.ArkMannequinCible == true then out[#out + 1] = e end
        end
    end
    return out
end

-- STATUTS REFUSES : une cible qui ne peut RIEN garder sur elle (corps liquefie
-- du Hozuki, 04/12/2026). Les degats ont leur porte (CombatDamage), les
-- controles la leur (ARK_CC), la brulure la sienne (ARK_PeutBruler) ; les
-- saignements, hemorragies, marques et ralentissements n'en avaient aucune.
-- Pendant une liquefaction, ils s'empilaient donc sans un seul degat, puis
-- tombaient tous ensemble a la sortie. Les moteurs de statut demandent ici ;
-- une technique qui rend sa cible insaisissable repond `true` au hook
-- ARK_RefuserStatut(ent). Sans ecouteur, le cout est une lecture de table vide.
function ARK_StatutsRefuses(ent)
    if not SERVER or not IsValid(ent) then return false end
    return hook.Run("ARK_RefuserStatut", ent) == true
end


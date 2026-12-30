-- oink.industries
-- lua source: addons/ark_combat/lua/ark_menu/sh_combat_barre2.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Développé par Slayn
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────
--
-- UNE SEULE BARRE DE TECHNIQUES (6 décembre 2026).
--
-- Slayn : « non plus 2, mais une seule », et que la seconde reste
-- réactivable sans toucher au code si les joueurs n'aiment pas.
--
--   ark_barre2 0 (défaut) : une barre, slots 1 à 6, plus les slots
--                           médicaux (13, 14) pour qui en a.
--   ark_barre2 1          : les deux barres d'avant (slots 7 à 12 sur la
--                           touche « Changer de deck »).
--
-- Barre coupée, RIEN N'EST EFFACÉ. Les techniques posées en 7-12 restent
-- en base ; au chargement du personnage le serveur les met de côté et les
-- traite comme des slots vides. Elles reviennent donc dans le menu des
-- jutsus, libres d'être posées dans la barre 1. Une technique de côté que
-- le joueur pose ailleurs quitte sa place de côté (jamais deux fois la même
-- technique). Rallumer la barre (console serveur : ark_barre2 1) rend aux
-- joueurs ce qui est resté de côté, tout de suite et à chaque chargement.
--
-- Le serveur est seul juge : écriture de barre, sélection, lancer et
-- changement de barre refusent les slots 7-12 tant qu'elle est coupée.
-- Le client ne fait que suivre (HUD, menu, touche).

ARK_BARRE2 = ARK_BARRE2 or {}
local B = ARK_BARRE2

B.PREMIER, B.DERNIER = 7, 12

-- Archivée côté serveur seulement : le client reçoit la valeur du serveur.
local flags = SERVER and bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED) or FCVAR_REPLICATED
local cv = CreateConVar("ark_barre2", "0", flags,
    "Deuxieme barre de techniques : 0 = coupee (une seule barre), 1 = active", 0, 1)

--- La seconde barre est-elle allumée ?
if SERVER then
    function B.Active()
        return cv:GetBool()
    end
else
    -- cvars.AddChangeCallback reste muet côté client sur une convar répliquée
    -- changée par le serveur : on relit la valeur toutes les 2 s (comme
    -- ark_jit_large). La valeur gardée sert aussi au HUD, lu à chaque image.
    local actif = cv:GetBool()
    function B.Active()
        return actif
    end
    timer.Create("ArkCombat_Barre2", 2, 0, function()
        local v = cv:GetBool()
        if v == actif then return end
        actif = v
        hook.Run("ArkCombat_Barre2", v)
    end)
end

--- Slot de la seconde barre (7 à 12) ?
function B.EstSlot(slot)
    return isnumber(slot) and slot >= B.PREMIER and slot <= B.DERNIER
end

--- Slot inutilisable : il est dans la seconde barre et elle est coupée.
function B.Coupe(slot)
    return B.EstSlot(slot) and not B.Active()
end


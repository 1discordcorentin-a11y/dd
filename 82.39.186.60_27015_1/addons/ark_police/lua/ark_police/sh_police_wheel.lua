-- oink.industries
-- lua source: addons/ark_police/lua/ark_police/sh_police_wheel.lua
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

-- ============================================================================
-- ROUE D'OUTILS KEISATSU — même principe que la roue de modes staff : la
-- molette ouvre et fait défiler, le clic gauche confirme. Réservée aux
-- policiers. Elle remplace la touche unique "sortir les menottes" : un seul
-- geste donne accès à tout l'équipement de service.
-- ============================================================================

ARK_POLICE_WHEEL = ARK_POLICE_WHEEL or {}

-- Ordre = ordre d'affichage. "mains" range tout et repart en jeu normal.
ARK_POLICE_WHEEL.Modes = {
    { id = "menottes", label = "Menottes", weapon = "ark_swep_menottes" },
    { id = "calepin",  label = "Calepin",  weapon = "ark_swep_calepin" },
    { id = "mains",    label = "Mains",    weapon = nil },
}

function ARK_POLICE_WHEEL.GetMode(id)
    for _, m in ipairs(ARK_POLICE_WHEEL.Modes) do
        if m.id == id then return m end
    end
end

-- Toutes les classes gérées par la roue (pour repartir propre à chaque choix).
-- Liste construite UNE fois : la fonction est appelée dans des boucles (spawn,
-- mort, menottage) et allouait une table neuve à chaque appel. Lecture seule
-- côté appelants (ipairs uniquement) — ne jamais la modifier en place.
local ALL_WEAPONS = {}
for _, m in ipairs(ARK_POLICE_WHEEL.Modes) do
    if m.weapon then ALL_WEAPONS[#ALL_WEAPONS + 1] = m.weapon end
end

function ARK_POLICE_WHEEL.AllWeapons()
    return ALL_WEAPONS
end

-- Accès : membre de la Keisatsu EN SERVICE. L'équipement se prend au poste
-- (prise de service au bureau) — hors service, pas de roue ni d'outils.
-- Le client s'en sert pour masquer la roue, le serveur revérifie tout.
function ARK_POLICE_WHEEL.CanUse(ply)
    if not IsValid(ply) then return false end
    if not (ARK_POLICE and ARK_POLICE.IsOfficer and ARK_POLICE.IsOfficer(ply)) then return false end
    return ARK_POLICE.OnDuty(ply)
end

if SERVER then
    util.AddNetworkString("ArkPolice_Wheel_Set")
end


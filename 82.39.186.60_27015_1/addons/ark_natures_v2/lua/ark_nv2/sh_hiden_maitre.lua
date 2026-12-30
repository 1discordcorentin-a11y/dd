-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_nv2/sh_hiden_maitre.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- NATURES V2 : LES HIDEN DEMANDENT LA MAITRISE DU PASSIF (08/12/2026).
--
-- Slayn (08/12) : les Hiden restent dans l'arbre, mais on ne les apprend, ne les
-- monte et ne les lance qu'en etant MAITRE du passif de SA nature.
--
-- Le passif RP vit dans `ark_passif_grades` (base du jeu), tenu par le hub en fin
-- de suivi : une ligne par personnage et par type, `passif_type` = « nature_katon »,
-- « nature_futon »..., `passif_level` de 1 (Debutant) a 5 (Maitre).
--
-- Un Hiden = toute entree V2 des arbres marquee `hiden = true`
-- (ark_nv2/arbres/sh_<nature>.lua). Ce fichier dit QUI y a droit, des deux cotes :
--   serveur : ply.ArkNV2_Passifs, lu en base a la selection du personnage puis
--             toutes les deux minutes (sv_hiden_maitre.lua) ;
--   client  : N.PassifsLocaux, envoye par le serveur (message ARK_NV2_PassifsNature).

local N = ARK_NV2

N.HIDEN_NIVEAU_MAITRE = 5
N.PASSIF_NIVEAUX = { "Débutant", "Intermédiaire", "Avancé", "Expert", "Maître" }

--- Le type de passif RP d'une nature, tel que le hub l'ecrit (« Katon » -> « nature_katon »).
function N.TypePassifNature(nature)
    return "nature_" .. string.lower(tostring(nature or ""))
end

--- La nature d'un Hiden V2 (« Katon »...), ou nil si la cle n'est pas un Hiden.
function N.HidenNature(cle)
    local nature = N.NatureDe(cle)
    if not nature then return nil end
    local arbre = JUTSU_SKILL_TREES and JUTSU_SKILL_TREES[nature]
    local e = istable(arbre) and arbre[cle]
    if istable(e) and e.hiden == true then return nature end
    return nil
end

--- Niveau du passif de cette nature pour ce joueur (0 = inconnu ou aucun).
--- Serveur : seulement s'il a ete lu pour le personnage joue en ce moment.
function N.NiveauPassifNature(ply, nature)
    if SERVER then
        if not IsValid(ply) or not istable(ply.ArkNV2_Passifs) then return 0 end
        local cd = ply.Ark_CharacterData
        if not cd or tonumber(cd.ark_char_id) ~= ply.ArkNV2_PassifsChar then return 0 end
        return tonumber(ply.ArkNV2_Passifs[nature]) or 0
    end
    return tonumber(N.PassifsLocaux and N.PassifsLocaux[nature]) or 0
end

--- nil si rien ne manque ; sinon la nature dont la maitrise manque pour ce Hiden.
function N.HidenManque(ply, cle)
    local nature = N.HidenNature(cle)
    if not nature then return nil end
    if N.NiveauPassifNature(ply, nature) >= N.HIDEN_NIVEAU_MAITRE then return nil end
    return nature
end

--- Les passifs de ce joueur ont-ils ete lus ? (sinon « 0 » veut dire « inconnu », pas « aucun »)
local function PassifsConnus(ply)
    if CLIENT then return N.PassifsRecus == true end
    local cd = IsValid(ply) and ply.Ark_CharacterData
    return cd and istable(ply.ArkNV2_Passifs) and tonumber(cd.ark_char_id) == ply.ArkNV2_PassifsChar or false
end

--- Le texte montre partout ou la maitrise manque : ce qu'il faut, et ou en est le joueur.
--- 10/12 : un Expert Doton prenait le refus pour un bug, le texte ne disait pas son rang.
--- `ply` ne sert qu'au serveur (le client parle toujours de son propre joueur).
function N.HidenTexte(nature, ply)
    local texte = "Passif " .. tostring(nature) .. " : Maître requis"
    if not PassifsConnus(ply) then return texte end
    local rang = N.PASSIF_NIVEAUX[N.NiveauPassifNature(ply, nature)]
    return texte .. (rang and (", tu es " .. rang) or ", tu ne l'as pas")
end

if CLIENT then
    N.PassifsLocaux = N.PassifsLocaux or {}
    net.Receive("ARK_NV2_PassifsNature", function()
        local t = {}
        local n = net.ReadUInt(4)
        for _ = 1, n do
            local nature = net.ReadString()
            t[nature] = net.ReadUInt(4)
        end
        N.PassifsLocaux = t
        N.PassifsRecus = true
    end)
end


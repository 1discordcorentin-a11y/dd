-- oink.industries
-- lua source: addons/ark_craft/lua/ark_craft/cl_craft_alchimie.lua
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
--  LA VISION NOCTURNE — ET RIEN D'AUTRE
-- ============================================================================
--
--  ELLE N'APPREND RIEN AU JOUEUR. Elle eclaircit son image, comme une pupille
--  qui s'ouvre : aucun mur ne devient transparent, aucune fumee ne se leve,
--  aucune illusion ne se dissipe. Un joueur cache dans le noir reste cache — il
--  est simplement dans une nuit moins noire.
--
--  LE SERVEUR DECIDE, LE CLIENT PEINT. L'echeance vient d'une variable reseau
--  posee par le serveur, en temps de carte. Le client ne peut ni la prolonger,
--  ni se l'accorder : au pire il refuse de peindre, et il est le seul puni.
--
--  LA VALEUR VIENT DE LA CONFIGURATION PARTAGEE, comme tout le reste. Le
--  panneau d'equilibrage changera `luminosite` et l'image suivra.

if not CLIENT then return end

local A = ARK_CRAFT and ARK_CRAFT.ALCHIMIE
if not A then return end

local DEF = A.Effets.ark_potion_de_vision_nocturne
if not DEF or not DEF.nw then return end

--- La table de correction de couleur, allouee UNE fois.
---
--- `RenderScreenspaceEffects` tourne a chaque image : y construire une table
--- serait une allocation par image, ce que la regle de performance interdit.
local TABLE_COULEUR = {
    [ "$pp_colour_addr" ]       = 0,
    [ "$pp_colour_addg" ]       = 0,
    [ "$pp_colour_addb" ]       = 0,
    [ "$pp_colour_brightness" ] = 0,
    [ "$pp_colour_contrast" ]   = 1,
    [ "$pp_colour_colour" ]     = 1,
    [ "$pp_colour_mulr" ]       = 0,
    [ "$pp_colour_mulg" ]       = 0,
    [ "$pp_colour_mulb" ]       = 0,
}

-- LA LUMINOSITE EST UN MULTIPLICATEUR, pas un ajout : 1,35 veut dire « un tiers
-- de clair en plus », ce qui eclaircit les ombres sans delaver le jour.
TABLE_COULEUR["$pp_colour_contrast"] = 1 / (DEF.luminosite or 1.35)
TABLE_COULEUR["$pp_colour_brightness"] = ((DEF.luminosite or 1.35) - 1) * 0.12

--- Vrai tant que l'echeance publiee par le serveur est devant nous.
local function Active(lp)
    return IsValid(lp) and lp:GetNWFloat(DEF.nw, 0) > CurTime()
end

hook.Add("RenderScreenspaceEffects", "ARK_Alchimie_VisionNocturne", function()
    local lp = LocalPlayer()
    if not Active(lp) then return end

    DrawColorModify(TABLE_COULEUR)
end)


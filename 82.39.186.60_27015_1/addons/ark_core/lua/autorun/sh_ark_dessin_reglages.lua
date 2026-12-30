-- oink.industries
-- lua source: addons/ark_core/lua/autorun/sh_ark_dessin_reglages.lua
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
--  REGLAGES DU DESSIN DES JOUEURS EN FOULE (28/09/2026).
--
--  Quatre coupe-circuits, poses par le SERVEUR et repliques a tous les clients :
--  en cas de souci visuel, `ark_<nom> 0` dans la console du serveur les coupe
--  pour tout le monde, sans redemarrage.
--
--  FCVAR_REPLICATED SEUL, jamais FCVAR_ARCHIVE (OPTIMISATION.md §8 bis) : un
--  coupe-circuit baisse pendant un incident doit se relever au redemarrage.
--  L'etat reel est annonce dans la console du serveur au demarrage.
-- ============================================================================

if SERVER then AddCSLuaFile() end

ARK_DESSIN_REGLAGES = {
    {"ark_refraction_legere",      "Reflet de l'eau : ne pas redessiner ce que la surface coupe (cl_ark_refraction_legere.lua)"},
    {"ark_dessin_regroupe",        "Un seul hook de dessin pour les etats rares des joueurs (cl_ark_dessin_joueur.lua)"},
    {"ark_reflet_leger",           "Reflet de l'eau : les joueurs lointains n'y sont plus redessines (cl_ark_refraction_legere.lua)"},
    {"ark_contour_leger",          "Contour des pupilles : vue principale seulement, cibles hors champ sautees, cadre limite (custom_outline_cl.lua)"},
    {"ark_apparence_legere",       "Tete des personnages : champs lus en une fois a chaque dessin, cles de visage faites une fois (cl_characters_ui.lua)"},
    {"ark_armes_portees_rapide",   "Armes portees : lame au dos et miroir, sortie rapide sans arme, tables lues une fois (cl_kenjutsu_back.lua, cl_miroir.lua)"},
    {"ark_compagnons_rapide",      "Compagnons d'agrement : animal du joueur lu dans sa table, joueur sans animal saute (cl_ark_animals.lua)"},
    {"ark_dessin_rapide",          "Dessin des joueurs regroupe : conditions NW lues en ligne, joueur local lu une fois par image (cl_ark_dessin_joueur.lua)"},
    {"ark_dessin_repetitions",     "Dessin des joueurs : les hooks deja passes dans la vue ne repartent plus aux rappels du moteur (cl_ark_dessin_joueur.lua)"},
    {"ark_formes_anim_temps_reel", "Animations des transformations : une avance par image, plus une par passage de dessin"},
}

for _, r in ipairs(ARK_DESSIN_REGLAGES) do
    if not ConVarExists(r[1]) then
        CreateConVar(r[1], "1", FCVAR_REPLICATED, r[2], 0, 1)
    end
end

if SERVER then
    hook.Add("InitPostEntity", "ARK_DessinReglages_Annonce", function()
        for _, r in ipairs(ARK_DESSIN_REGLAGES) do
            local v = GetConVar(r[1]):GetString()
            MsgC(v == "1" and Color(120, 200, 120) or Color(255, 90, 90),
                string.format("[ARK Dessin] %s = %s%s\n", r[1], v,
                    v == "1" and "" or "   <-- COUPE (anormal hors incident)"))
        end
    end)
    return
end

-- ── Animations des modeles de transformation ────────────────────────────────
--
-- Les formes (golems, invocations, animaux...) dessinent leur propre modele
-- dans le PrePlayerDraw du joueur et l'animaient par FrameAdvance(FrameTime()).
-- Or ce hook tourne a CHAQUE passage de dessin du joueur (~4 par image, ~8 au
-- bord de l'eau) : l'animation avancait d'autant de pas par image, donc allait
-- 4 a 8 fois trop vite, et plus ou moins vite selon l'endroit. Ici : une seule
-- avance par modele et par image, a la vitesse reelle.
local cvTempsReel = GetConVar("ark_formes_anim_temps_reel")
local FrameNumber, FrameTime = FrameNumber, FrameTime

-- Les LISSAGES (Lerp sur FrameTime) faits dans ces memes hooks ont le meme
-- defaut : ils avancaient a chaque passage, donc d'autant plus vite. Rend vrai
-- si le lissage de (ent, cle) doit avancer maintenant : une fois par image.
local lissages = {}
function ARK_LissageCetteImage(ent, cle)
    if cvTempsReel and not cvTempsReel:GetBool() then return true end
    local t = lissages[cle]
    if not t then
        t = setmetatable({}, {__mode = "k"})
        lissages[cle] = t
    end
    local image = FrameNumber()
    if t[ent] == image then return false end
    t[ent] = image
    return true
end

function ARK_AvancerAnim(ent)
    if cvTempsReel and not cvTempsReel:GetBool() then
        ent:FrameAdvance(FrameTime())
        return
    end
    local image = FrameNumber()
    if ent._ArkAnimImage == image then return end
    ent._ArkAnimImage = image
    ent:FrameAdvance(FrameTime())
end


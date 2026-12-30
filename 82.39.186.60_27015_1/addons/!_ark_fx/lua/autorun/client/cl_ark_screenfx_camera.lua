-- oink.industries
-- lua source: addons/!_ark_fx/lua/autorun/client/cl_ark_screenfx_camera.lua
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
-- LES EFFETS D'ECRAN — LA CAMERA.
--
-- LE PROBLEME. CalcView est un hook a COURT-CIRCUIT : le premier qui renvoie
-- une vue gagne, et l'ordre d'appel des hooks n'est pas specifie. Deux systemes
-- qui posent chacun leur CalcView ne cohabitent pas — ils tirent au sort a
-- chaque frame lequel des deux existe. Notre camera de jeu en possede deja un,
-- et il est gros : 845 lignes, une vingtaine de sorties differentes. On ne peut
-- ni s'inserer dedans, ni s'ajouter a cote.
--
-- CE QU'ON FAIT. On ENVELOPPE la fonction qu'elle a enregistree. La notre
-- l'appelle, recupere la vue qu'elle a produite, y ajoute la secousse et le
-- champ de vision, et rend le tout. Il n'y a donc toujours qu'UN seul CalcView
-- en jeu, et aucune course.
--
-- Et si la camera de jeu decline (menus, editeur, selection de personnage),
-- elle ne rend rien : on fabrique alors nous-memes la vue par defaut a partir
-- des arguments recus, plus notre decalage. Sinon la secousse disparaitrait a
-- la premiere vue subjective venue.
--
-- ZERO ALLOCATION. La vue et l'angle sont crees une fois. Ce chemin tourne a
-- chaque frame, pour chaque passe de rendu.

if not CLIENT then return end

ARK_FX = ARK_FX or {}

local VUE = {}
local ANG = Angle(0, 0, 0)

local NOM_HOOK = "ArkCam_CalcView"

-- La fonction d'origine, telle qu'enregistree par la camera de jeu.
local originale
-- Notre enveloppe, pour reconnaitre notre propre travail et ne jamais
-- s'envelopper soi-meme (sinon chaque rechargement Lua ajoute une couche).
local enveloppe

local function Appliquer(vue)
    local p, y = ARK_FX.Secousse()
    local r = ARK_FX.Recul()

    if p == 0 and y == 0 and r == 0 then return vue end

    if p ~= 0 or y ~= 0 then
        local a = vue.angles
        ANG.p, ANG.y, ANG.r = a.p + p, a.y + y, a.r
        vue.angles = ANG
    end

    if r ~= 0 then
        vue.fov = (vue.fov or 90) + r
    end

    return vue
end

enveloppe = function(ply, origin, angles, fov)
    local vue = originale and originale(ply, origin, angles, fov)

    -- Mode ULTRA de /fps : vue rapprochee (cl_ultra_vue.lua). nil en temps normal.
    if vue and vue.zfar ~= ARK_VUE_LOIN then vue.zfar = ARK_VUE_LOIN end

    -- Rien a ajouter : on rend exactement ce que la camera de jeu a decide,
    -- y compris son nil. Chemin de cout nul quand aucun effet ne tourne.
    if not ARK_FX.Actif() then return vue end

    if vue then
        return Appliquer(vue)
    end

    -- La camera de jeu a decline. On reconstruit la vue par defaut pour
    -- pouvoir quand meme secouer. Uniquement pour le joueur local : personne
    -- d'autre n'a de camera.
    if ply ~= LocalPlayer() then return end

    VUE.origin = origin
    VUE.angles = angles
    VUE.fov    = fov
    VUE.drawviewer = false
    return Appliquer(VUE)
end

-- ── LA POSE DE L'ENVELOPPE ─────────────────────────────────────────────────
--
-- On ne peut pas envelopper au chargement : la camera de jeu s'enregistre dans
-- un autre addon, potentiellement apres nous. On regarde donc periodiquement.
-- Le test est de l'ordre de la microseconde, une fois par seconde.
--
-- Le re-test n'est pas de la paranoia : un lua_refresh fait re-enregistrer la
-- camera de jeu, ce qui EFFACE notre enveloppe en silence. Sans ce tour de
-- garde, la secousse cesserait de fonctionner apres le premier rechargement,
-- sans une ligne d'erreur.
-- Quelqu'un peut envelopper NOTRE enveloppe sous la meme cle (le profileur
-- ark_fps_profile le fait pendant sa mesure). La reprendre comme « originale »
-- bouclerait : enveloppe -> leur wrapper -> enveloppe -> ... stack overflow a
-- chaque image, camera de jeu perdue, et ca survit a la fin de la mesure
-- (constate le 13/09/2026). On ne reprend donc jamais une fonction qui nous
-- contient : on la laisse en place, elle nous appelle deja.
local function NousContient(f)
    if not isfunction(f) or not (debug and debug.getupvalue) then return false end
    for i = 1, 64 do
        local nom, valeur = debug.getupvalue(f, i)
        if nom == nil then return false end
        if valeur == enveloppe then return true end
    end
    return false
end

local function PoserEnveloppe()
    local t = hook.GetTable()["CalcView"]
    if not t then return end

    local courante = t[NOM_HOOK]
    if not courante then return end
    if courante == enveloppe then return end   -- deja la notre
    if NousContient(courante) then return end  -- enveloppee par un tiers : on ne boucle pas

    originale = courante
    hook.Add("CalcView", NOM_HOOK, enveloppe)
end

timer.Create("ARK_FX_Camera_Enveloppe", 1, 0, PoserEnveloppe)
PoserEnveloppe()


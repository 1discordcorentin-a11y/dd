-- oink.industries
-- lua source: addons/!_ark_fx/lua/autorun/client/cl_ark_screenfx.lua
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
-- LES EFFETS D'ECRAN — LE MOTEUR.
--
-- UN SEUL HOOK DE RENDU. C'est la regle qui tient tout le fichier, et elle
-- n'est pas une preference : l'ordre d'execution des hooks de Garry's Mod
-- n'est PAS specifie. Un effet par hook, c'est un ordre de couches tire au sort
-- a chaque frame. Ici les couches sont appelees dans un ordre ECRIT, une fois,
-- au meme endroit — c'est la seule facon d'obtenir deux fois la meme image.
--
-- ET IL N'EXISTE QUE QUAND IL SERT. Le hook est pose quand la liste d'effets
-- passe de vide a non-vide, et retire quand elle se vide. Un joueur qui ne subit
-- aucun effet ne paie donc rien du tout — pas un test, pas un appel.
--
-- UN SEUL APPEL DE COULEUR PAR FRAME. C'est le point le plus important pour la
-- performance, et le moins evident : DrawColorModify n'empile pas des reglages,
-- il PEINT. Chaque appel vaut une copie de l'ecran plus un quad plein ecran.
-- Trois effets teintes = trois copies d'ecran. Alors on ne dessine pas trois
-- fois : on COMPOSE les trois teintes en une seule table, et on peint une fois.
--
-- ZERO ALLOCATION PAR FRAME (OPTIMISATION.md §2). Les emplacements d'effets
-- sont recycles dans une reserve, la table de couleur est unique et reecrite
-- sur place, et rien dans le chemin de rendu ne cree de table, de Color ni de
-- fermeture.

if not CLIENT then return end

ARK_FX = ARK_FX or {}

-- ── LA LISTE DES EFFETS EN COURS ───────────────────────────────────────────
--
-- Tableau DENSE : on parcourt par index, jamais par pairs (qui alloue un
-- iterateur). Retrait par echange avec le dernier — l'ordre n'a pas de sens
-- ici, les effets se composent.
local actifs  = {}
local nActifs = 0

-- Reserve d'emplacements recycles. Un effet qui se termine rend sa table au
-- lieu de la laisser au ramasse-miettes.
local reserve  = {}
local nReserve = 0

-- ── LES TABLES DE TRAVAIL, CREEES UNE FOIS ─────────────────────────────────

local COULEUR = {
    ["$pp_colour_addr"]       = 0,
    ["$pp_colour_addg"]       = 0,
    ["$pp_colour_addb"]       = 0,
    ["$pp_colour_brightness"] = 0,
    ["$pp_colour_contrast"]   = 1,
    ["$pp_colour_colour"]     = 1,
    ["$pp_colour_inv"]        = 0,
    ["$pp_colour_mulr"]       = 1,
    ["$pp_colour_mulg"]       = 1,
    ["$pp_colour_mulb"]       = 1,
}

-- Ce que la frame courante doit dessiner. Reecrit sur place a chaque tour.
local cBr, cCt, cSa = 0, 1, 1
local cAr, cAg, cAb = 0, 0, 0
local cFlou, cTrainee, cHalo, cTraits = 0, 0, 0, 0
local cVr, cVg, cVb, cVa = 0, 0, 0, 0
local cSecoussePitch, cSecousseYaw, cRecul = 0, 0, 0
local cSurcouche, cSurcoucheRefr, cSurcouchePoids = nil, 0, 0

-- ── LES MATERIAUX DE SURCOUCHE ─────────────────────────────────────────────
--
-- Resolus a la PREMIERE utilisation, jamais par frame : Material() lit le
-- disque au premier appel. Et le resultat est verifie : un chemin qui n'existe
-- pas rend un materiau d'erreur, c'est-a-dire un damier rose PLEIN ECRAN. On
-- retient false pour ce cas et on ne retente jamais — mieux vaut aucune
-- surcouche qu'un damier.
local materiaux = {}

local function Materiau(chemin)
    local m = materiaux[chemin]
    if m == nil then
        m = Material(chemin)
        if not m or m:IsError() then
            ErrorNoHaltWithStack("[ARK_FX] surcouche introuvable : " .. chemin .. "\n")
            m = false
        end
        materiaux[chemin] = m
    end
    return m or nil
end

-- Locales de vitesse : ces fonctions sont appelees plusieurs fois par frame.
local CurTime, math_sin = CurTime, math.sin
local math_floor = math.floor

local MONTE = false   -- le hook de rendu est-il pose ?

-- ── LE POIDS D'UN EFFET ────────────────────────────────────────────────────
--
-- 0 quand il n'est pas la, 1 quand il est a fond. Tout le reste du moteur ne
-- lit que ce chiffre : c'est lui qui fait monter et redescendre les couches
-- ensemble, d'un seul geste.
local function Poids(a, now)
    local t = now - a.t0
    if t <= 0 then return 0 end

    local fi, ho, fo = a.fadeIn, a.hold, a.fadeOut
    local x

    if t < fi then
        x = t / fi
    elseif t < fi + ho then
        x = 1
    else
        if fo <= 0 then return 0 end
        x = 1 - (t - fi - ho) / fo
        if x <= 0 then return 0 end
    end

    local c = a.courbe
    if c == 2 then          -- DOUX : accelere puis freine (lissage cubique)
        x = x * x * (3 - 2 * x)
    elseif c == 3 then      -- COUP : deja au maximum, puis relache
        local u = 1 - x
        x = 1 - u * u * u
    end

    return x * a.force
end

-- ── LA COMPOSITION ─────────────────────────────────────────────────────────
--
-- Comment DEUX effets simultanes se melangent. Ce n'est pas arbitraire, ca suit
-- la nature de chaque grandeur :
--
--   ce qui S'AJOUTE  (luminosite, teintes addr/addg/addb) : on additionne.
--     Deux sources de lumiere eclairent plus qu'une.
--   ce qui MULTIPLIE (contraste, saturation) : on multiplie les ecarts au
--     neutre. Deux desaturations a 0.5 donnent 0.25, pas 0. C'est ce qui evite
--     qu'un cumul parte en noir et blanc total des qu'on empile deux effets.
--   ce qui SE SUBSTITUE (flou, trainee, halo, traits, voile) : le plus fort
--     gagne. Additionner deux flous ne veut rien dire, et couterait double.
local function Composer(now)
    cBr, cCt, cSa = 0, 1, 1
    cAr, cAg, cAb = 0, 0, 0
    cFlou, cTrainee, cHalo, cTraits = 0, 0, 0, 0
    cVr, cVg, cVb, cVa = 0, 0, 0, 0
    cSecoussePitch, cSecousseYaw, cRecul = 0, 0, 0
    cSurcouche, cSurcoucheRefr, cSurcouchePoids = nil, 0, 0

    local i = 1
    while i <= nActifs do
        local a = actifs[i]
        local w = Poids(a, now)

        if w <= 0 and now >= a.tFin then
            -- Termine : on rend l'emplacement a la reserve et on comble le
            -- trou avec le dernier de la liste.
            nReserve = nReserve + 1
            reserve[nReserve] = a
            actifs[i] = actifs[nActifs]
            actifs[nActifs] = nil
            nActifs = nActifs - 1
            -- on ne bouge pas i : l'element deplace n'a pas encore ete vu
        else
            if w > 0 then
                local p = a.p
                local c = p.couleur
                if c then
                    cBr = cBr + (c.brightness or 0) * w
                    cAr = cAr + (c.addr or 0) * w
                    cAg = cAg + (c.addg or 0) * w
                    cAb = cAb + (c.addb or 0) * w
                    local ct = c.contrast
                    if ct then cCt = cCt * (1 + (ct - 1) * w) end
                    local sa = c.colour
                    if sa then cSa = cSa * (1 + (sa - 1) * w) end
                end

                local v = p.flou
                if v then v = v * w if v > cFlou then cFlou = v end end
                v = p.trainee
                if v then v = v * w if v > cTrainee then cTrainee = v end end
                v = p.halo
                if v then v = v * w if v > cHalo then cHalo = v end end
                v = p.traits
                if v then v = v * w if v > cTraits then cTraits = v end end

                -- La surcouche ne se melange pas : deux matieres plaquees l'une
                -- sur l'autre ne donnent pas une troisieme matiere, elles font
                -- de la boue. La plus forte gagne, seule.
                local su = p.surcouche
                if su and w > cSurcouchePoids then
                    cSurcouchePoids = w
                    cSurcouche      = su[1]
                    cSurcoucheRefr  = (su[2] or 0) * w
                end

                local vo = p.voile
                if vo then
                    local al = vo[4] * w
                    if al > cVa then
                        cVr, cVg, cVb, cVa = vo[1], vo[2], vo[3], al
                    end
                end

                local s = p.secousse
                if s then
                    -- Deux sinusoides de periodes incommensurables : le motif ne
                    -- se repete jamais a l'oeil, et pourtant rien n'est tire au
                    -- sort — deux joueurs cote a cote tremblent pareil, et un
                    -- ralenti est reproductible.
                    local f = s.frequence
                    local o = (math_sin(now * f) * 0.7 + math_sin(now * f * 2.37) * 0.3)
                        * s.amplitude * w
                    cSecoussePitch = cSecoussePitch + o
                    -- Le lacet suit a moitie. Le ROULIS n'est jamais touche :
                    -- c'est lui qui donne la nausee.
                    cSecousseYaw = cSecousseYaw + o * 0.5
                end

                local r = p.recul
                if r then cRecul = cRecul + r * w end
            end
            i = i + 1
        end
    end
end

-- ── LE DESSIN, DANS UN ORDRE ECRIT ─────────────────────────────────────────
--
-- L'ordre ci-dessous est le sujet du fichier. Il se lit comme une chaine de
-- traitement photo : on corrige d'abord la lumiere et la couleur, puis on
-- adoucit, puis on ajoute ce qui deborde (trainee, halo), et on termine par le
-- trait, qui doit mordre sur l'image finie et pas sur l'image brute.
-- PENDANT UN QTE, RIEN NE SE DESSINE ICI.
--
-- Un QTE, c'est un joueur immobilise qui doit LIRE son ecran : le controle
-- Yamanaka, un acte medical, un duel. Le moindre effet inflige au meme moment
-- -- la boue d'un Deiton, un eblouissement, un voile -- lui cache ce qu'il doit
-- lire, et il rate un QTE qu'il ne pouvait pas voir. Le QTE l'emporte sur tout
-- ce qui passe par ici tant qu'il est ouvert ; les effets reprennent a sa
-- fermeture, la composition continue de tourner en dessous.
--
-- ARK_QTE est lu a l'execution : cet addon (prefixe !) se charge avant lui.
local function Dessiner()
    if ARK_QTE and ARK_QTE.IsActive and ARK_QTE.IsActive() then return end
    if cBr ~= 0 or cCt ~= 1 or cSa ~= 1 or cAr ~= 0 or cAg ~= 0 or cAb ~= 0 then
        COULEUR["$pp_colour_brightness"] = cBr
        COULEUR["$pp_colour_contrast"]   = cCt
        COULEUR["$pp_colour_colour"]     = cSa
        COULEUR["$pp_colour_addr"]       = cAr
        COULEUR["$pp_colour_addg"]       = cAg
        COULEUR["$pp_colour_addb"]       = cAb
        DrawColorModify(COULEUR)
    end

    -- Un contraste NEGATIF sur le masque de nettete, c'est un adoucissement.
    -- C'est le seul flou du moteur qui ne demande aucune cible de rendu.
    if cFlou > 0 then
        DrawSharpen(-cFlou * 1.8, 2)
    end

    -- Le troisieme argument est un DELAI minimal entre deux rafraichissements
    -- de l'image gardee en memoire. A zero, elle se rafraichit a chaque frame :
    -- c'est le reglage le plus cher qui existe. 0.02 suffit largement, et la
    -- trainee reste franche.
    if cTrainee > 0 then
        DrawMotionBlur(cTrainee * 0.55, 1, 0.02)
    end

    -- Le cinquieme argument n'est pas une intensite, c'est un NOMBRE DE PASSES
    -- de flou plein ecran. On a vu des reglages a trente : c'est trente flous
    -- par frame, plus cher a lui seul que tout le reste du moteur reuni.
    -- Plafonne a trois, definitivement.
    if cHalo > 0 then
        local passes = 1 + math_floor(cHalo * 2 + 0.5)
        if passes > 3 then passes = 3 end
        DrawBloom(0.62, cHalo * 1.6, 5, 5, passes, 1, 1, 1, 1)
    end

    -- ATTENTION, c'est un SEUIL, pas une intensite : plus il est BAS, plus il y
    -- a de traits. Il faut donc le faire DESCENDRE quand l'effet monte. L'ecrire
    -- a l'envers — multiplier un petit seuil par la progression — donne un
    -- resultat qui se declenche a fond au moment ou l'effet s'eteint.
    --
    -- ET LA REPONSE N'EST PAS LINEAIRE. Tout ce qui se voit vit entre 0.4 et
    -- 0.02 ; au-dessus de 0.5 il ne se passe litteralement rien. Une regle de
    -- trois etalait donc la moitie du reglage sur du vide, et « traits a 0.55 »
    -- ne dessinait rien du tout. Le cube ci-dessous ecrase le neant du haut et
    -- etale la bande utile sur toute la course.
    --
    --   traits 0.25 -> 0.40   les silhouettes se detachent
    --   traits 0.50 -> 0.13   le monde est dessine
    --   traits 0.75 -> 0.03   gravure
    --   traits 1.00 -> 0.02   chaque variation devient une arete
    if cTraits > 0 then
        local u = 1 - cTraits
        DrawSobel(0.9 * u * u * u + 0.02)
    end

    -- La surcouche : un materiau plaque sur toute l'image, qui peut la
    -- REFRACTER. C'est la seule couche qui apporte une matiere plutot qu'un
    -- reglage — de l'eau, du verre, du grain.
    if cSurcouche then
        local m = Materiau(cSurcouche)
        if m then DrawMaterialOverlay(cSurcouche, cSurcoucheRefr) end
    end
end

-- Le voile plat n'est pas un effet d'espace-ecran, c'est un aplat 2D. Il se
-- dessine par-dessus l'image finie, donc dans le HUD, et apres tout le reste.
local function DessinerVoile()
    if ARK_QTE and ARK_QTE.IsActive and ARK_QTE.IsActive() then return end
    if cVa <= 0 then return end
    surface.SetDrawColor(cVr, cVg, cVb, cVa > 255 and 255 or cVa)
    surface.DrawRect(0, 0, ScrW(), ScrH())
end

-- ── MONTAGE ET DEMONTAGE ───────────────────────────────────────────────────

local function Monter()
    if MONTE then return end
    MONTE = true

    hook.Add("RenderScreenspaceEffects", "ARK_FX_Rendu", function()
        Composer(CurTime())
        Dessiner()
    end)

    hook.Add("HUDPaint", "ARK_FX_Voile", DessinerVoile)
end

local function Demonter()
    if not MONTE then return end
    MONTE = false
    hook.Remove("RenderScreenspaceEffects", "ARK_FX_Rendu")
    hook.Remove("HUDPaint", "ARK_FX_Voile")
    cSecoussePitch, cSecousseYaw, cRecul = 0, 0, 0
    cVa = 0
end

-- ── L'API CLIENT ───────────────────────────────────────────────────────────

-- Joue un effet du catalogue.
--   nom    : cle de ARK_FX.Presets
--   force  : 0 a 1, echelle globale de l'effet (l'attenuation par la distance
--            arrive ici). Absent = 1.
--   duree  : rallonge le PLATEAU pour atteindre cette duree totale. Sert aux
--            etats qui durent (poison, sous l'eau) sans dupliquer un preset.
function ARK_FX.JouerLocal(nom, force, duree)
    local p = ARK_FX.Presets[nom]
    if not p then return end

    force = force or 1
    if force <= 0 then return end
    if force > 1 then force = 1 end

    local fi = p.fadeIn  or 0
    local fo = p.fadeOut or 0
    local ho = p.hold    or 0
    if duree and duree > 0 then
        ho = duree - fi - fo
        if ho < 0 then ho = 0 end
    end

    -- Un meme effet relance ne s'empile pas : il REPART. Sinon un poison
    -- reapplique chaque seconde finirait par saturer l'ecran en vert.
    for i = 1, nActifs do
        local a = actifs[i]
        if a.nom == nom then
            a.t0, a.force = CurTime(), force
            a.fadeIn, a.hold, a.fadeOut = fi, ho, fo
            a.tFin = a.t0 + fi + ho + fo
            return
        end
    end

    local a
    if nReserve > 0 then
        a = reserve[nReserve]
        reserve[nReserve] = nil
        nReserve = nReserve - 1
    else
        a = {}
    end

    a.nom     = nom
    a.p       = p
    a.t0      = CurTime()
    a.force   = force
    a.fadeIn  = fi
    a.hold    = ho
    a.fadeOut = fo
    a.courbe  = p.courbe or 2
    a.tFin    = a.t0 + fi + ho + fo

    nActifs = nActifs + 1
    actifs[nActifs] = a

    Monter()
end

-- Coupe un effet en cours. On ne l'efface pas d'un coup : on le fait passer
-- immediatement en descente, pour qu'il s'eteigne comme il se serait eteint
-- tout seul. Une teinte qui disparait d'un seul cadre, ca se voit.
function ARK_FX.CouperLocal(nom, immediat)
    for i = 1, nActifs do
        local a = actifs[i]
        if a.nom == nom then
            local now = CurTime()
            if immediat then
                a.tFin = now
                a.fadeOut = 0
            else
                -- On bascule en descente SANS SAUT. Attention au piege : se
                -- placer au debut de la descente remettrait le poids a 1 — donc
                -- un effet coupe en pleine montee FLASHERAIT avant de s'eteindre.
                -- On calcule ou l'on se trouve, et on entre dans la descente a
                -- la hauteur exacte ou l'on etait.
                local t = now - a.t0
                local x
                if t < a.fadeIn and a.fadeIn > 0 then
                    x = t / a.fadeIn
                elseif t < a.fadeIn + a.hold then
                    x = 1
                else
                    return   -- deja en descente : on la laisse finir
                end

                a.t0   = now - (a.fadeIn + a.hold + (1 - x) * a.fadeOut)
                a.tFin = a.t0 + a.fadeIn + a.hold + a.fadeOut
            end
            return
        end
    end
end

function ARK_FX.ToutCouper()
    for i = 1, nActifs do
        nReserve = nReserve + 1
        reserve[nReserve] = actifs[i]
        actifs[i] = nil
    end
    nActifs = 0
    Demonter()
end

-- Ce que la camera lira. Trois nombres, remis a jour par la composition.
function ARK_FX.Secousse()
    return cSecoussePitch, cSecousseYaw
end

function ARK_FX.Recul()
    return cRecul
end

function ARK_FX.Actif()
    return nActifs > 0
end

-- Ce que la frame courante dessine REELLEMENT, apres composition. C'est ce que
-- l'atelier affiche : regler un effet en lisant sa table ne suffit pas, il faut
-- voir ce que ca donne une fois melange aux autres.
function ARK_FX.Etat()
    return cBr, cCt, cSa, cFlou, cTrainee, cHalo, cTraits, cVa, cSecoussePitch, cRecul, nActifs
end

-- Le poids courant d'un effet nomme, 0 s'il ne tourne pas. Sert a la jauge de
-- l'atelier : on VOIT la montee, le plateau et la descente passer.
function ARK_FX.PoidsDe(nom)
    local now = CurTime()
    for i = 1, nActifs do
        local a = actifs[i]
        if a.nom == nom then return Poids(a, now) end
    end
    return 0
end

-- ── LE FILET ───────────────────────────────────────────────────────────────
--
-- Le moteur se demonte tout seul quand la liste se vide, mais la liste ne se
-- vide qu'en etant parcourue — donc uniquement pendant qu'on dessine. Un tour
-- lent verifie qu'on ne garde pas un hook pose pour rien, et remet l'ecran a
-- plat aux moments ou un effet n'a plus aucun sens.
timer.Create("ARK_FX_Filet", 1, 0, function()
    if MONTE and nActifs == 0 then Demonter() end
end)

hook.Add("PostCleanupMap", "ARK_FX_Nettoyage", function() ARK_FX.ToutCouper() end)

-- Mort, reapparition, changement de personnage : l'ecran repart propre. Un
-- joueur qui reapparait ne doit pas heriter du voile rouge de son cadavre.
--
-- Il n'existe AUCUN hook de reapparition cote client dans Garry's Mod : le
-- PlayerSpawn du gamemode est serveur. On ecoute donc l'evenement moteur, qui
-- lui traverse. Poser un hook client sur un nom qui n'existe pas ne leve
-- aucune erreur — ca ne se declenche simplement jamais.
gameevent.Listen("player_spawn")
hook.Add("player_spawn", "ARK_FX_Reapparition", function(data)
    local ply = Player(data.userid)
    if IsValid(ply) and ply == LocalPlayer() then ARK_FX.ToutCouper() end
end)


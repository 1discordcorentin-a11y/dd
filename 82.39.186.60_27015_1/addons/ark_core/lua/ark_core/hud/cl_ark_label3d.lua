-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/hud/cl_ark_label3d.lua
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
-- ARK_LABEL3D — etiquettes 3D du monde, point de dessin UNIQUE.
--
-- Avant ce fichier, chaque chose posee au sol refaisait son propre
-- cam.Start3D2D dans son coin : les coffres, les items, les vendeurs, chacun
-- avec sa police, son cadre, sa portee, et meme des billboards orientes a 180
-- degres les uns des autres. Tout passe maintenant par ici.
--
-- CE QUE LA BIBLIOTHEQUE APPORTE, ET QU'AUCUN APPELANT NE POURRAIT AVOIR SEUL
--
--   • UNE SEULE INVITE DE TOUCHE A L'ECRAN. Trois objets au sol donnaient
--     trois "E" et le joueur ne savait plus lequel repondait. Le badge n'est
--     dessine que sur la cible qui recevra REELLEMENT l'action, arbitree entre
--     toutes les couches inscrites (§ Focus).
--   • UN CAP DUR d'etiquettes par frame. Au-dela, l'ecran est illisible de
--     toute facon : on garde les plus proches.
--   • LE BON ORDRE DE TRI. Le texte vit dans la passe TRANSLUCIDE, comme les
--     cercles de pieds et les auras de rarete. Dessine depuis ENT:Draw (passe
--     opaque), il se triait mal contre eux.
--
-- POURQUOI UN COLLECTEUR ET PAS UN SIMPLE Draw() LIBRE
--   Decider "qui porte le E" demande de connaitre TOUS les candidats de la
--   frame avant d'en dessiner un seul. Un appelant qui dessine dans son propre
--   hook ne peut pas savoir qu'un autre addon a une meilleure cible. Les
--   appelants declarent donc leurs candidats, la bibliotheque tranche, puis
--   dessine.
--
-- PERFORMANCE (voir OPTIMISATION.md)
--   Le chemin par-frame n'alloue rien : ni Color, ni Vector, ni table. Les
--   scratchs sont des variables de fichier mutees en place. EyePos/EyeAngles
--   sont releves UNE fois par frame. La mesure de texte est memoisee par cle
--   et ne se refait qu'au changement de libelle. Le filtre de texture est
--   pousse une fois pour toute la passe, pas par etiquette.
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

ARK_LABEL3D = ARK_LABEL3D or {}

-- ─────────────────────────── reglages ───────────────────────────

-- Portee par defaut d'une etiquette. Le cap de CAP_ETIQUETTES et le cull
-- hemisphere arriere bornent le cout : ce qui compte ici, c'est de reperer un
-- objet ou un coffre d'assez loin pour aller le chercher.
local PORTEE_DEFAUT = 1400

-- Fraction de la portee sur laquelle l'etiquette monte en opacite. Une
-- apparition seche a la limite exacte "clignote" quand on marche dessus.
local FONDU_BANDE = 0.22

-- Duree de la montee temporelle, en secondes. Elle lisse l'apparition quand
-- une cible entre dans le champ sans qu'on ait bouge (objet qui vient de
-- tomber, coffre qui vient d'etre pose).
local FONDU_TEMPS = 0.12

-- Nombre maximum d'etiquettes dessinees dans une frame.
--
-- SIX NE SUFFISAIENT PAS : une salle de classe compte quarante places, et le
-- joueur debout au milieu n'en voyait etiquetees que les six plus proches — les
-- autres n'existaient pas a l'ecran, on croyait devoir les viser une par une.
-- Le cout reste borne : deux textes par etiquette, et la portee de chaque
-- couche fait le tri avant d'arriver ici.
local CAP_ETIQUETTES = 48

-- Marge verticale (unites monde) entre le point d'ancrage et la premiere ligne.
-- La carte se construit vers le HAUT depuis l'ancre : sans marge, la ligne du
-- bas se posait pile sur le sommet de l'objet et mordait dedans. Applique en
-- monde et non en repere 3D2D, pour que l'ecart reste constant quelle que soit
-- la correction d'echelle liee a la distance.
local MARGE_ANCRE = 12

-- Demi-angle de vision utile. Une etiquette derriere la nuque ne se voit pas :
-- on la rejette avant tout calcul de texte.
local DOT_ARRIERE = -0.1

-- Echelle 3D2D de base, puis bornes de la correction de distance.
--
-- La correction fait grandir l'etiquette avec l'eloignement pour lui garder une
-- taille apparente a peu pres constante. La borne haute est ce qui decide
-- jusqu'ou elle reste lisible : plafonner trop tot la fait retrecir a l'ecran
-- bien avant la limite de portee. A l'inverse, sans borne basse elle
-- deviendrait un panneau publicitaire colle au nez.
--
-- DISTANCE_REF est la distance a laquelle l'echelle vaut exactement la base.
local ECHELLE_BASE = 0.095
local ECHELLE_MIN  = 1.0
local ECHELLE_MAX  = 4.0
local DISTANCE_REF = 180

-- ─────────────────────────── couleurs ───────────────────────────

local COL_TITRE   = Color(255, 255, 255, 255)
local COL_VERBE   = Color(206, 212, 224, 255)
local COL_SOUS    = Color(146, 160, 181, 255)
local COL_ACCENT  = Color(232, 168, 72, 255)
local COL_OMBRE   = Color(0, 0, 0, 235)
local COL_BADGE   = Color(16, 18, 24, 225)

-- Scratchs de dessin. Mutees en place a chaque ligne : le chemin par-frame ne
-- doit allouer aucune Color (OPTIMISATION.md).
local sTitre  = Color(255, 255, 255, 255)
local sVerbe  = Color(206, 212, 224, 255)
local sSous   = Color(146, 160, 181, 255)
local sAccent = Color(232, 168, 72, 255)
local sOmbre  = Color(0, 0, 0, 235)
local sBadge  = Color(16, 18, 24, 225)

local function Teinte(dst, src, a)
    dst.r, dst.g, dst.b = src.r, src.g, src.b
    dst.a = (src.a or 255) * a
    return dst
end

-- ─────────────────────────── polices ────────────────────────────

-- Tailles volontairement grandes : a l'echelle 3D2D employee ici, une police
-- de 16 rendrait un texte d'un pixel de haut, tout en aliasing.
surface.CreateFont("ArkLabel3D_Titre", {
    font = "Chinese Rocks Rg", size = 46, weight = 600,
    antialias = true, extended = true,
})
surface.CreateFont("ArkLabel3D_Verbe", {
    font = "Chinese Rocks Rg", size = 34, weight = 500,
    antialias = true, extended = true,
})
surface.CreateFont("ArkLabel3D_Sous", {
    font = "Chinese Rocks Rg", size = 32, weight = 500,
    antialias = true, extended = true,
})
surface.CreateFont("ArkLabel3D_Touche", {
    font = "Chinese Rocks Rg", size = 40, weight = 800,
    antialias = true, extended = true,
})

-- ──────────────────── etat releve une fois par frame ────────────────────

local frameNo   = -1
local eyePos    = Vector(0, 0, 0)
local eyeFwd    = Vector(1, 0, 0)
local angBill   = Angle(0, 0, 90)

local function MajFrame()
    local n = FrameNumber()
    if n == frameNo then return end
    frameNo = n

    local p = EyePos()
    eyePos.x, eyePos.y, eyePos.z = p.x, p.y, p.z

    local f = EyeVector()
    eyeFwd.x, eyeFwd.y, eyeFwd.z = f.x, f.y, f.z

    -- Billboard COMPLET : lacet ET tangage. On part de EyeAngles() GLOBAL et
    -- non de LocalPlayer():EyeAngles() — c'est le seul qui reste juste en
    -- camera libre staff et pendant une cinematique.
    --
    -- SEUL LE LACET SUIVAIT, ET C'EST CE QUI RENDAIT LES ETIQUETTES BASSES
    -- ILLISIBLES. Une plaque verticale regardee d'en haut n'est plus qu'un
    -- trait : debout a cote d'une place assise (une ancre au ras du banc), on
    -- la regarde a 60 degres sous l'horizon et on ne voyait « PLACE ASSISE »
    -- qu'en se baissant ou en la prenant de cote. La plaque fait maintenant
    -- face a la camera quelle que soit son inclinaison. A tangage nul, c'est
    -- exactement l'ancien repere (0, lacet - 90, 90) — verifie par calcul sur
    -- les trois axes.
    local ea = EyeAngles()
    angBill:Set(ea)
    angBill:RotateAroundAxis(angBill:Forward(), 90)
    angBill:RotateAroundAxis(angBill:Right(), 90)
end

-- ───────────────────── cache de mesure de texte ─────────────────────

-- Memoise par cle d'appelant. surface.GetTextSize sans SetFont prealable rend
-- la mesure de la DERNIERE police bindee : les deux vont toujours ensemble.
local mesures = {}

local function Mesure(cle, texte, police)
    local m = mesures[cle]
    if not m then
        m = {}
        mesures[cle] = m
    end
    if m.texte ~= texte or m.police ~= police then
        surface.SetFont(police)
        local w, h = surface.GetTextSize(texte)
        m.texte, m.police, m.w, m.h = texte, police, w, h
    end
    return m.w, m.h
end

-- Etat de fondu par cle. Purge paresseuse : une cle qui n'a pas ete vue depuis
-- 5 s disparait, sinon la table grossirait a chaque objet croise de la partie.
local fondus = {}
local prochainePurge = 0

local function Fondu(cle, cible, dt)
    local f = fondus[cle]
    if not f then
        f = { v = 0, vu = 0 }
        fondus[cle] = f
    end
    f.vu = CurTime()

    local pas = dt / FONDU_TEMPS
    if f.v < cible then
        f.v = math.min(cible, f.v + pas)
    elseif f.v > cible then
        f.v = math.max(cible, f.v - pas)
    end
    return f.v
end

local function PurgerFondus()
    local t = CurTime()
    if t < prochainePurge then return end
    prochainePurge = t + 5

    for cle, f in pairs(fondus) do
        if t - f.vu > 5 then
            fondus[cle] = nil
            mesures[cle] = nil
        end
    end
end

-- ───────────────────────── cull partage ─────────────────────────

-- Rend bCull, iDist. La distance est renvoyee pour que l'appelant la passe
-- ensuite sans la recalculer : c'est une racine carree par candidat par frame.
--
-- N'utilise volontairement PAS ARK_CosmeticCulled : ce helper rend true
-- inconditionnellement en mode graphique bas, ce qui ferait disparaitre les
-- invites d'interaction. Une invite est du gameplay, pas un cosmetique.
function ARK_LABEL3D.Culled(vPos, iPortee)
    MajFrame()

    local dx = vPos.x - eyePos.x
    local dy = vPos.y - eyePos.y
    local dz = vPos.z - eyePos.z
    local d2 = dx * dx + dy * dy + dz * dz

    local portee = iPortee or PORTEE_DEFAUT
    if d2 > portee * portee then return true, nil end

    -- Hemisphere arriere : rejet avant toute mesure de texte.
    if (dx * eyeFwd.x + dy * eyeFwd.y + dz * eyeFwd.z) < DOT_ARRIERE * math.sqrt(d2) then
        return true, nil
    end

    return false, math.sqrt(d2)
end

-- ──────────────────────── registre des couches ────────────────────────

-- Une couche = un fournisseur de candidats (les items au sol, les coffres...).
-- collecte(add, lp) : l'appelant appelle add(...) pour chaque candidat visible.
--
-- Le registre vit sur ARK_LABEL3D, PAS dans une locale du fichier.
--
-- Ses inscrivants (coffres, objets au sol) ne s'inscrivent qu'UNE fois, à leur
-- propre chargement. Avec une locale, recharger ce fichier à chaud en créait
-- une neuve et vide dont se refermait le nouveau hook de rendu : plus aucun
-- candidat, donc plus de nom, plus de rareté, plus de badge « E » — vécu en
-- prod le 16/08. Porté par la table globale, le registre survit au
-- rechargement et les inscriptions restent valables.
ARK_LABEL3D._couches = ARK_LABEL3D._couches or {}
local couches = ARK_LABEL3D._couches

--- Inscrit (ou remplace) une couche de candidats.
--  sId      : identifiant stable de la couche
--  iPrio    : depart les egalites du badge de touche ; petit = prioritaire
--  fnCollecte : function(add, lp)
function ARK_LABEL3D.Register(sId, iPrio, fnCollecte)
    if not isstring(sId) or not isfunction(fnCollecte) then return end

    for i = 1, #couches do
        if couches[i].id == sId then
            couches[i].prio = tonumber(iPrio) or 100
            couches[i].collecte = fnCollecte
            return
        end
    end

    couches[#couches + 1] = {
        id = sId,
        prio = tonumber(iPrio) or 100,
        collecte = fnCollecte,
    }
end

function ARK_LABEL3D.Unregister(sId)
    for i = #couches, 1, -1 do
        if couches[i].id == sId then table.remove(couches, i) end
    end
end

-- ───────────────────── collecte et arbitrage ─────────────────────

-- Liste de la frame. Reutilisee en place (jamais recreee) : on remet juste le
-- compteur a zero et on ecrase les slots.
local cands = {}
local nCands = 0

-- Slot d'un candidat. Les tables sont creees UNE fois puis reutilisees.
local function SlotCand(i)
    local c = cands[i]
    if not c then
        c = {}
        cands[i] = c
    end
    return c
end

-- Insertion triee par distance sur CAP_ETIQUETTES slots. Pas de table.sort :
-- au-dela de quelques elements il alloue, et on ne garde que 6 entrees.
local function Ajouter(x, y, z, dist, prio, opts)
    if nCands >= CAP_ETIQUETTES and dist >= cands[nCands].d then return end

    local pos = math.min(nCands + 1, CAP_ETIQUETTES)
    while pos > 1 and cands[pos - 1].d > dist do
        local a, b = SlotCand(pos), SlotCand(pos - 1)
        -- `dot` voyage avec le reste : le decalage d'insertion recopiait tout
        -- sauf lui, et un slot decale gardait le cosinus d'un candidat d'une
        -- autre image — ou rien du tout, d'ou « compare number with nil ».
        a.x, a.y, a.z, a.d, a.prio, a.o, a.dot = b.x, b.y, b.z, b.d, b.prio, b.o, b.dot
        pos = pos - 1
    end

    local c = SlotCand(pos)
    c.x, c.y, c.z, c.d, c.prio, c.o = x, y, z, dist, prio, opts

    -- A quel point on le VISE : le cosinus entre le regard et la direction du
    -- candidat. C'est ce qui decide du badge de touche (voir l'arbitrage).
    c.dot = dist > 0
        and ((x - eyePos.x) * eyeFwd.x + (y - eyePos.y) * eyeFwd.y + (z - eyePos.z) * eyeFwd.z) / dist
        or 1

    if nCands < CAP_ETIQUETTES then nCands = nCands + 1 end
end

-- ──────────────────────────── dessin ────────────────────────────

local function DessinerLigne(texte, police, y, col, a)
    draw.SimpleText(texte, police, 2, y + 2, Teinte(sOmbre, COL_OMBRE, a),
        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(texte, police, 0, y, col,
        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

-- Dessine une etiquette deja arbitree. Repere local : origine au point
-- d'ancrage, la carte se construit vers le HAUT (y negatif).
local function Dessiner(c, bFocus)
    local o = c.o
    local a = c.a
    if a <= 0.01 then return end

    local accent = o.accent or o.colSous or COL_ACCENT
    local y = 0

    -- Sous-titre en bas (rarete, reference, etat).
    if o.sous and o.sous ~= "" then
        DessinerLigne(o.sous, "ArkLabel3D_Sous", y,
            Teinte(sSous, o.colSous or COL_SOUS, a), a)
        y = y - 34
    end

    -- Titre.
    if o.titre and o.titre ~= "" then
        DessinerLigne(o.titre, "ArkLabel3D_Titre", y,
            Teinte(sTitre, COL_TITRE, a), a)
        y = y - 44
    end

    -- Verbe puis badge de touche : uniquement sur la cible qui repondra.
    if bFocus and o.touche and o.touche ~= "" then
        if o.verbe and o.verbe ~= "" then
            DessinerLigne(o.verbe, "ArkLabel3D_Verbe", y,
                Teinte(sVerbe, COL_VERBE, a), a)
            y = y - 36
        end

        local tw, th = Mesure(o.id, o.touche, "ArkLabel3D_Touche")
        local bw = math.max(tw + 22, th + 14)
        local bh = th + 8

        draw.RoundedBox(6, -bw * 0.5, y - bh * 0.5, bw, bh, Teinte(sBadge, COL_BADGE, a))
        surface.SetDrawColor(Teinte(sAccent, accent, a * 0.9))
        surface.DrawOutlinedRect(-bw * 0.5, y - bh * 0.5, bw, bh, 2)

        draw.SimpleText(o.touche, "ArkLabel3D_Touche", 0, y,
            Teinte(sTitre, COL_TITRE, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

-- ───────────────────────────── passe ─────────────────────────────

local dernierTemps = 0

-- 18/12 : un seul rappel pour toutes les couches, au lieu d'une fermeture neuve par couche et par image. La priorite
-- de la couche en cours passe par prioCourante : chaque collecteur appelle le rappel pendant son propre appel, jamais
-- apres (ark_img_cl, vendeurs, classes d'entites : verifie le 18/12).
local prioCourante = 100
local function Recevoir(vPos, iDist, tOpts)
    if not tOpts or not iDist then return end
    Ajouter(vPos.x, vPos.y, vPos.z, iDist, prioCourante, tOpts)
end

hook.Add("PostDrawTranslucentRenderables", "ARK_Label3D", function(bDepth, bSky)
    if ArkCam and ArkCam.Propre then return end   -- mode propre de l'outil de tournage (ark_tournage)
    if bDepth or bSky then return end
    if #couches == 0 then return end

    -- Une passe de contour redessine la scene : dessiner le texte dedans le
    -- doublerait et le ferait baver.
    if ARK_OutlinePass then return end

    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    MajFrame()

    local t = CurTime()
    local dt = math.min(t - dernierTemps, 0.25)
    dernierTemps = t

    nCands = 0
    for i = 1, #couches do
        local cc = couches[i]
        prioCourante = cc.prio
        cc.collecte(Recevoir, lp)
    end

    if nCands == 0 then
        PurgerFondus()
        return
    end

    -- Arbitrage du badge : parmi les candidats qui DEMANDENT une touche, le
    -- plus prioritaire, puis CELUI QU'ON VISE.
    --
    -- C'ETAIT LE PLUS PROCHE, ET CA TROMPAIT. Entre deux places assises, le
    -- badge « E » allait a celle derriere soi, la plus proche, pendant qu'on
    -- regardait l'autre : on lisait « PLACE ASSISE » sans le E, et on croyait
    -- la place hors de portee. Le badge suit maintenant le regard — c'est de
    -- toute facon ce que E fera, puisque l'appui se resout par visee.
    local focus, focusPrio, focusDot = nil, math.huge, -2
    for i = 1, nCands do
        local c = cands[i]
        local dot = c.dot or -2
        if c.o.touche and (c.prio < focusPrio
            or (c.prio == focusPrio and dot > focusDot)) then
            focus, focusPrio, focusDot = i, c.prio, dot
        end
    end

    render.PushFilterMin(TEXFILTER.ANISOTROPIC)
    render.PushFilterMag(TEXFILTER.ANISOTROPIC)

    for i = 1, nCands do
        local c = cands[i]
        local o = c.o

        local portee = o.portee or PORTEE_DEFAUT
        local bande = portee * FONDU_BANDE
        local cible = math.Clamp((portee - c.d) / bande, 0, 1) * (o.alpha or 1)
        c.a = Fondu(o.id, cible, dt)

        if c.a > 0.01 then
            -- Correction d'echelle : le texte garde une taille apparente a peu
            -- pres stable au lieu de fondre avec la distance, mais bornee pour
            -- ne pas devenir un panneau colle au nez.
            local ech = ECHELLE_BASE * math.Clamp(c.d / DISTANCE_REF, ECHELLE_MIN, ECHELLE_MAX)

            ARK_LABEL3D._pos = ARK_LABEL3D._pos or Vector(0, 0, 0)
            local p = ARK_LABEL3D._pos
            p.x, p.y, p.z = c.x, c.y, c.z + MARGE_ANCRE

            cam.Start3D2D(p, angBill, ech)
                Dessiner(c, i == focus)
            cam.End3D2D()
        end
    end

    render.PopFilterMag()
    render.PopFilterMin()

    PurgerFondus()
end)

-- ──────────────── aide : couche a partir d'une classe d'entite ────────────────

-- Beaucoup d'interactables sont des entites posees sur la carte. Les balayer
-- par frame serait absurde : on tient un ensemble actif rafraichi a 5 Hz, et
-- seule cette liste courte est testee par frame (patron impose par
-- OPTIMISATION.md, meme recette que les autres FX du projet).
--
-- UN BALAYAGE PAR GROUPE DE MINUTEURS (09/12/2026, FPS).
--
-- Chaque classe tenait son minuteur de 0,2 s et son propre ents.FindInSphere.
-- Les classes du jeu s'inscrivent presque toutes dans la meme image
-- (InitPostEntity) : leurs minuteurs partent ensemble, une quinzaine de
-- balayages d'un coup, cinq fois par seconde.
--
-- Les minuteurs ne bougent pas : chaque classe garde le sien, donc ses
-- instants. Les classes inscrites dans la meme image forment un groupe ; le
-- premier minuteur du groupe qui part dans une image fait UN balayage au plus
-- grand rayon du groupe, et chaque classe y garde ses entites par le test du
-- moteur pour FindInSphere : boite monde de l'entite, grossie de 1 comme dans
-- la partition spatiale, contre la sphere de SA portee. Une classe inscrite a
-- part (ou un minuteur qui partirait seul) balaie pour son groupe, jamais
-- au-dela. Preuve hors jeu (image dessinee identique) : labo fps_menus,
-- outils/test_label3d_lot.py ; verification en jeu : sonde hk_3d2d.
--
-- Coupe-circuit serveur : ark_hud_etiquettes_lot 0 -> balayage par classe
-- comme avant (sh_ark_hud_reglages.lua).
ARK_LABEL3D._lot = ARK_LABEL3D._lot or { parClasse = {}, groupes = {} }
local lot = ARK_LABEL3D._lot
local UN = Vector(1, 1, 1)

local cvLot
local function LotActif()
    cvLot = cvLot or GetConVar("ark_hud_etiquettes_lot")
    return (cvLot == nil or cvLot:GetBool()) and util.IsBoxIntersectingSphere ~= nil
end

local function RayonMax(g)
    local r = 0
    for _, k in pairs(g.classes) do
        if k.rayon > r then r = k.rayon end
    end
    g.rmax = r
end

-- Le balayage du groupe pour cette image, range par classe dans k.lot / k.nlot.
local function BalayerGroupe(g, centre)
    local classes, rmax = g.classes, g.rmax
    for _, k in pairs(classes) do k.nlot = 0 end
    for _, e in ipairs(ents.FindInSphere(centre, rmax)) do
        local k = classes[e:GetClass()]
        if k then
            local garder = k.rayon >= rmax
            if not garder then
                local mins, maxs = e:WorldSpaceAABB()
                mins:Sub(UN)
                maxs:Add(UN)
                garder = util.IsBoxIntersectingSphere(mins, maxs, centre, k.rayon)
            end
            if garder then
                k.nlot = k.nlot + 1
                k.lot[k.nlot] = e
            end
        end
    end
end

-- Range la classe dans le groupe des inscriptions de cette image (la quitte
-- d'un ancien groupe si elle se reinscrit).
local function Grouper(sClasse, rayon)
    local ancien = lot.parClasse[sClasse]
    if ancien then
        local g0 = ancien.groupe
        g0.classes[sClasse] = nil
        if next(g0.classes) == nil then
            lot.groupes[g0.cle] = nil
        else
            RayonMax(g0)
        end
    end

    local cle = FrameNumber()
    local g = lot.groupes[cle]
    if not g then
        g = { cle = cle, classes = {}, rmax = 0, image = -1 }
        lot.groupes[cle] = g
    end
    local k = { rayon = rayon, lot = {}, nlot = 0, groupe = g }
    g.classes[sClasse] = k
    lot.parClasse[sClasse] = k
    RayonMax(g)
    g.image = -1    -- le prochain appel du groupe rebalaie avec ce rayon
    return k
end

-- fnRemplir(ent, tOpts) : remplit tOpts et rend true si l'etiquette doit
-- s'afficher. La table est FOURNIE et reutilisee : ne jamais en creer une.
function ARK_LABEL3D.RegisterEntityClass(sClasse, iPrio, iPortee, fnRemplir)
    local actifs = {}
    local opts = {}
    local minuteur = "ARK_Label3D_Set_" .. sClasse
    local rayon = (iPortee or PORTEE_DEFAUT) + 250
    local k = Grouper(sClasse, rayon)

    -- Scratch du point d'ancrage, mutee en place : le chemin est par-frame.
    local sommet = Vector(0, 0, 0)

    local function Rafraichir()
        local lp = LocalPlayer()
        if not IsValid(lp) then return end

        local n = 0
        if LotActif() then
            local g = k.groupe
            local img = FrameNumber()
            if g.image ~= img then
                g.image = img
                BalayerGroupe(g, lp:GetPos())
            end
            local src = k.lot
            n = k.nlot
            for i = 1, n do actifs[i] = src[i] end
        else
            for _, e in ipairs(ents.FindInSphere(lp:GetPos(), rayon)) do
                if e:GetClass() == sClasse then
                    n = n + 1
                    actifs[n] = e
                end
            end
        end
        for i = #actifs, n + 1, -1 do actifs[i] = nil end
    end

    timer.Remove(minuteur)
    timer.Create(minuteur, 0.2, 0, Rafraichir)
    Rafraichir()

    ARK_LABEL3D.Register("ent:" .. sClasse, iPrio, function(add)
        for i = 1, #actifs do
            local e = actifs[i]
            if IsValid(e) then
                local pos = e:GetPos()
                local cull, dist = ARK_LABEL3D.Culled(pos, iPortee)
                if not cull then
                    local o = opts[i]
                    if not o then
                        o = {}
                        opts[i] = o
                    end
                    o.id = "ent:" .. e:EntIndex()
                    o.portee = iPortee
                    o.titre, o.sous, o.colSous, o.touche, o.verbe, o.accent = nil, nil, nil, nil, nil, nil

                    if fnRemplir(e, o) then
                        -- SOMMET DU CENTRE de la boite, pas OBBMaxs().
                        --
                        -- OBBMaxs() est un COIN : le prendre tel quel posait
                        -- l'etiquette sur l'angle avant-droit de l'objet, et non
                        -- au-dessus de lui. Visible sur les coffres, qui sont
                        -- larges et bas — un objet fin ne trahissait presque pas
                        -- le decalage.
                        --
                        -- LocalToWorld et non un simple +Z monde : l'entite peut
                        -- etre tournee, et le sommet doit suivre sa rotation.
                        local mins, maxs = e:OBBMins(), e:OBBMaxs()
                        sommet.x = (mins.x + maxs.x) * 0.5
                        sommet.y = (mins.y + maxs.y) * 0.5
                        sommet.z = maxs.z
                        add(e:LocalToWorld(sommet), dist, o)
                    end
                end
            end
        end
    end)
end


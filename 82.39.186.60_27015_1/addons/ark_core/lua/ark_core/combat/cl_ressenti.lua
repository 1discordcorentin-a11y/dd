-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/combat/cl_ressenti.lua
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
-- LE RESSENTI DU COMBAT.
--
-- Ce qu'on sent d'un coup, en plus du chiffre :
--   - le coup PORTE allume un marqueur en X au reticule, avec un clic ; il
--     vire a l'or sur un critique et au rouge sur un coup de grace ;
--   - le coup RECU rougit les bords de l'ecran, et la rougeur S'ACCUMULE sous
--     une rafale avant de se retirer ; l'image se serre et tremble un instant ;
--   - sous un quart des PV, la couleur s'en va et les bords battent ;
--   - a terre (KO), on entend son coeur ; les allies voient une icone au-dessus
--     de sa tete, avec la distance, a travers les murs ;
--   - ce qui est refuse se voit : slot en recharge, chakra manquant, dash en
--     recharge (arcs autour du reticule).
--
-- Les declencheurs sont les messages deja recus : chiffres de degats
-- (cl_damage.lua), indicateur directionnel (ark_indicator), annonce de kill
-- (cl_kill_hud.lua), et l'etat KO deja diffuse. Aucun message reseau de plus.
--
-- Les effets d'image passent par ARK_FX (presets coup_recu, touche...) : un
-- seul passage de couleur par frame pour tout le serveur. Ce fichier ne
-- dessine lui-meme que le marqueur et la vignette, dans un seul HUDPaint qui
-- ne fait rien tant qu'il n'y a rien a montrer, plus les reperes KO.
--
-- Quatre reglages joueur, actifs par defaut : ark_ressenti_marqueur,
-- ark_ressenti_son, ark_ressenti_ecran, ark_ressenti_reperes.

if SERVER then return end

ARK_RESSENTI = ARK_RESSENTI or {}
local R = ARK_RESSENTI

local cvMarqueur = CreateClientConVar("ark_ressenti_marqueur", "1", true, false, "Marqueur de touche au reticule", 0, 1)
local cvSon      = CreateClientConVar("ark_ressenti_son", "1", true, false, "Sons du combat (touche, coup de grace, battement au KO)", 0, 1)
local cvEcran    = CreateClientConVar("ark_ressenti_ecran", "1", true, false, "Effets d'ecran des coups (couleur, secousse, vignette)", 0, 1)
local cvReperes  = CreateClientConVar("ark_ressenti_reperes", "1", true, false, "Icone au-dessus des allies a terre", 0, 1)

local RealTime, ScrW, ScrH = RealTime, ScrW, ScrH
local mexp, mmin = math.exp, math.min

-- ── LES SONS ───────────────────────────────────────────────────────────────
--
-- Livres par l'item Workshop des sons. Tant qu'il n'est pas republie, le
-- fichier manque : on le constate une fois et on se tait, plutot qu'une
-- erreur a chaque coup.
local SND_TOUCHE   = "slayn/arkaia/arkaia_combat/arkaia_touche.wav"
local SND_CRITIQUE = "slayn/arkaia/arkaia_combat/arkaia_touche_critique.wav"
local SND_GRACE    = "slayn/arkaia/arkaia_combat/arkaia_coup_de_grace.wav"

local sonPresent = {}
local dernierSon = 0

local function SonPresent(chemin)
    local ok = sonPresent[chemin]
    if ok == nil then
        ok = file.Exists("sound/" .. chemin, "GAME")
        sonPresent[chemin] = ok
    end
    return ok
end

local function Son(chemin, volume, hauteur)
    if not cvSon:GetBool() then return end
    -- Un sort de zone touche cinq cibles dans la meme frame : un seul clic.
    local now = RealTime()
    if now - dernierSon < 0.05 then return end
    if not SonPresent(chemin) then return end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    dernierSon = now
    ply:EmitSound(chemin, 0, hauteur or 100, volume, CHAN_STATIC)
end

-- ── LE MARQUEUR DE TOUCHE ──────────────────────────────────────────────────
--
-- Quatre traits en X autour du centre. Il « claque » : il nait 40 % plus
-- grand, revient a sa taille en un tiers de sa vie, puis se retire en
-- retrecissant. Chaque coup le relance depuis le debut.
local TOUCHE, CRITIQUE, GRACE = 1, 2, 3

local mT0, mType = -1, 0
local M_DUREE       = 0.30
local M_DUREE_GRACE = 0.50

local COL_TRAIT = Color(255, 255, 255, 255)
local COL_HALO  = Color(255, 255, 255, 255)
local TEINTES = {
    [TOUCHE]   = { 255, 255, 255 },
    [CRITIQUE] = { 255, 196, 64 },
    [GRACE]    = { 255, 51, 51 },
}

-- Polygones reutilises : quatre traits, quatre sommets chacun.
local traits = {}
for i = 1, 4 do
    traits[i] = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
end
-- Diagonales unitaires, dans l'ordre haut-droite, bas-droite, bas-gauche, haut-gauche.
local DIAG = 0.70710678
local DX = { DIAG, DIAG, -DIAG, -DIAG }
local DY = { -DIAG, DIAG, DIAG, -DIAG }

-- Un trait de « interieur » a « exterieur » le long d'une diagonale, d'epaisseur e.
-- Sommets dans le sens horaire a l'ecran : surface.DrawPoly ecarte l'autre sens.
local function Trait(poly, cx, cy, ux, uy, interieur, exterieur, e)
    local px, py = -uy * e * 0.5, ux * e * 0.5
    local ax, ay = cx + ux * interieur, cy + uy * interieur
    local bx, by = cx + ux * exterieur, cy + uy * exterieur
    poly[1].x, poly[1].y = ax - px, ay - py
    poly[2].x, poly[2].y = bx - px, by - py
    poly[3].x, poly[3].y = bx + px, by + py
    poly[4].x, poly[4].y = ax + px, ay + py
end

local function DessinerX(cx, cy, interieur, exterieur, e)
    for i = 1, 4 do
        local p = traits[i]
        Trait(p, cx, cy, DX[i], DY[i], interieur, exterieur, e)
        surface.DrawPoly(p)
    end
end

local function DessinerMarqueur(now)
    local duree = mType == GRACE and M_DUREE_GRACE or M_DUREE
    local k = (now - mT0) / duree
    if k >= 1 then
        mT0 = -1
        return false
    end

    -- Taille : 1.4 -> 1 sur le premier tiers, puis 1 -> 0.8.
    local echelle
    if k < 0.3 then
        local u = k / 0.3
        echelle = 1.4 - 0.4 * (1 - (1 - u) * (1 - u))
    else
        echelle = 1 - 0.2 * (k - 0.3) / 0.7
    end
    -- Opacite : pleine puis retrait qui freine.
    local a = 1 - k
    a = a * a * (3 - 2 * a)
    if mType == GRACE then echelle = echelle * 1.25 end

    local vh = ScrH() / 100
    local cx, cy = ScrW() * 0.5, ScrH() * 0.5
    local interieur = 0.35 * vh * echelle
    local exterieur = 1.35 * vh * echelle
    local e = math.max(2, 0.22 * vh)

    draw.NoTexture()
    local t = TEINTES[mType] or TEINTES[TOUCHE]

    -- Dessous : un trait large et sombre qui decoupe le X sur un fond clair ;
    -- pour le coup de grace, une lueur rouge a la place.
    if mType == GRACE then
        COL_HALO.r, COL_HALO.g, COL_HALO.b, COL_HALO.a = 255, 50, 50, 90 * a
        surface.SetDrawColor(COL_HALO)
        DessinerX(cx, cy, interieur - e, exterieur + e, e * 3)
    else
        COL_HALO.r, COL_HALO.g, COL_HALO.b, COL_HALO.a = 0, 0, 0, 130 * a
        surface.SetDrawColor(COL_HALO)
        DessinerX(cx, cy, interieur - 1, exterieur + 1, e + 2)
    end

    COL_TRAIT.r, COL_TRAIT.g, COL_TRAIT.b, COL_TRAIT.a = t[1], t[2], t[3], 255 * a
    surface.SetDrawColor(COL_TRAIT)
    DessinerX(cx, cy, interieur, exterieur, e)
    return true
end

-- ── LA VIGNETTE ────────────────────────────────────────────────────────────
--
-- Deux couches qui s'additionnent :
--   l'ECLAT    : 0.3 d'un coup, retombe en 0.15 s. C'est le « ouch ».
--   la TRACE   : chaque coup ajoute son poids (selon la part des PV qu'il
--                emporte) ; elle tient 0.4 s apres le dernier coup puis se
--                retire en 2 s. Une rafale fait donc monter le rouge, un coup
--                isole le fait a peine paraitre.
-- Sous un quart des PV, un battement double s'y ajoute.
local VIGNETTE = "slayn/arkaia/arkaia_combat/arkaia_vignette.png"
local matVignette, vignettePresente
local matGaucheBord, matDroitBord

local V_TENUE, V_RETRAIT = 0.40, 2.0
local V_ECLAT, V_ECLAT_DUREE = 0.30, 0.15
local vTrace, vDernier, vEclatT0 = 0, -100, -100
local COL_VIGNETTE = Color(160, 0, 0, 0)

local function Trace(now)
    if vTrace <= 0 then return 0 end
    local passe = now - vDernier - V_TENUE
    if passe <= 0 then return vTrace end
    local v = vTrace * (1 - passe / V_RETRAIT)
    if v <= 0 then
        vTrace = 0
        return 0
    end
    return v
end

-- PV bas : etat lu 4 fois par seconde, jamais par frame.
local basPV = false
local graveArmeA = -1
local SEUIL_ENTREE, SEUIL_SORTIE = 0.25, 0.30

-- Battement double, ~70 par minute.
local function Battement(now)
    local ph = (now * 1.15) % 1
    local d1 = ph / 0.07
    local d2 = (ph - 0.22) / 0.07
    return mexp(-d1 * d1) + 0.6 * mexp(-d2 * d2)
end

local function DessinerVignette(now)
    local v = Trace(now)
    local ec = now - vEclatT0
    if ec < V_ECLAT_DUREE then v = v + V_ECLAT * (1 - ec / V_ECLAT_DUREE) end
    if basPV then
        local b = 0.18 + 0.22 * Battement(now)
        if b > v then v = b end
    end
    if v <= 0 then return false end
    if v > 1 then v = 1 end

    if vignettePresente == nil then
        vignettePresente = file.Exists("materials/" .. VIGNETTE, "GAME")
        if vignettePresente then
            matVignette = Material(VIGNETTE, "smooth")
        else
            matGaucheBord = Material("vgui/gradient-l")
            matDroitBord  = Material("vgui/gradient-r")
        end
    end

    COL_VIGNETTE.a = 255 * 0.7 * v
    surface.SetDrawColor(COL_VIGNETTE)
    local w, h = ScrW(), ScrH()
    if vignettePresente then
        surface.SetMaterial(matVignette)
        surface.DrawTexturedRect(0, 0, w, h)
    else
        -- En attendant la texture : deux bords degrades du jeu de base.
        surface.SetMaterial(matGaucheBord)
        surface.DrawTexturedRect(0, 0, w * 0.22, h)
        surface.SetMaterial(matDroitBord)
        surface.DrawTexturedRect(w * 0.78, 0, w * 0.22, h)
    end
    return true
end

-- ── LE HOOK ────────────────────────────────────────────────────────────────
--
-- `actif` est leve par les evenements et rabaisse ici quand plus rien ne se
-- dessine : hors combat, le hook s'arrete a sa premiere ligne.
local actif = false

-- ── LES DASHS, AUTOUR DU RETICULE ──────────────────────────────────────────
--
-- Trois arcs, a la place de leur direction : a gauche le dash gauche, a droite
-- le dash droit, en bas le dash arriere. Chacun se remplit pendant sa recharge
-- et s'efface une fois les trois prets. Tenter un dash en recharge le fait
-- trembler en rouge : avant, l'appui ne faisait rien du tout.
-- Index 1 gauche, 2 droite, 3 arriere : ceux de cl_dash.lua.
local D_ANGLE = { math.pi, 0, math.pi / 2 }     -- ecran, y vers le bas
local D_OUVERTURE = math.rad(54)
local D_SEG = 9
local D_REFUS = 0.45
local D_APRES = 0.9                              -- reste affiche apres le dernier pret

local dPret, dTotal, dRefus = { 0, 0, 0 }, { 10, 10, 10 }, { -100, -100, -100 }
local dVuJusqua = -100

-- Quadrilateres reutilises : piste et remplissage, D_SEG par arc.
local dQuads = {}
for i = 1, D_SEG * 2 do
    dQuads[i] = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
end
local COL_D_PISTE = Color(0, 0, 0, 120)
local COL_D_PLEIN = Color(255, 255, 255, 220)

local msin2, mcos2 = math.sin, math.cos

-- Un morceau d'anneau de a0 a a1, sens horaire a l'ecran (DrawPoly ecarte l'autre).
local function Morceau(q, cx, cy, ri, re, a0, a1)
    local c0, s0, c1, s1 = mcos2(a0), msin2(a0), mcos2(a1), msin2(a1)
    q[1].x, q[1].y = cx + c0 * re, cy + s0 * re
    q[2].x, q[2].y = cx + c1 * re, cy + s1 * re
    q[3].x, q[3].y = cx + c1 * ri, cy + s1 * ri
    q[4].x, q[4].y = cx + c0 * ri, cy + s0 * ri
    surface.DrawPoly(q)
end

-- Rend deux choses : dessine, et « encore quelque chose a montrer » (une
-- recharge en cours hors mode combat doit reapparaitre en y revenant).
local function DessinerDashs(now, rt)
    local recharge = false
    for d = 1, 3 do
        if dPret[d] > now or rt - dRefus[d] < D_REFUS then recharge = true end
    end
    if recharge then dVuJusqua = rt + D_APRES end
    local fondu = (dVuJusqua - rt) / 0.35
    if fondu <= 0 then return false, false end
    if not _G.ARK_COMBAT_MODE_ACTIVE then return false, true end
    if fondu > 1 then fondu = 1 end

    local vh = ScrH() / 100
    local cx, cy = ScrW() * 0.5, ScrH() * 0.5
    draw.NoTexture()

    for d = 1, 3 do
        local k = (rt - dRefus[d]) / D_REFUS
        local refus = (k >= 0 and k < 1) and (1 - k) or 0
        -- Le refus pousse l'arc vers l'exterieur et le fait vibrer.
        local r = 2.6 * vh * (1 + 0.18 * refus) + msin2(k * 40) * 0.25 * vh * refus
        local ep = math.max(2, 0.32 * vh)
        local ri, re = r - ep * 0.5, r + ep * 0.5
        local a0 = D_ANGLE[d] - D_OUVERTURE * 0.5
        local pas = D_OUVERTURE / D_SEG

        local reste = dPret[d] - now
        local frac = 1
        if reste > 0 then frac = 1 - reste / math.max(0.01, dTotal[d]) end
        if frac < 0 then frac = 0 end

        COL_D_PISTE.a = 120 * fondu
        surface.SetDrawColor(COL_D_PISTE)
        for s = 1, D_SEG do
            Morceau(dQuads[s], cx, cy, ri - 1, re + 1, a0 + (s - 1) * pas, a0 + s * pas)
        end

        if frac > 0 then
            if refus > 0 then
                COL_D_PLEIN.r, COL_D_PLEIN.g, COL_D_PLEIN.b = 255, 255 - 200 * refus, 255 - 200 * refus
            elseif reste > 0 then
                COL_D_PLEIN.r, COL_D_PLEIN.g, COL_D_PLEIN.b = 235, 235, 240
            else
                COL_D_PLEIN.r, COL_D_PLEIN.g, COL_D_PLEIN.b = 150, 220, 255
            end
            COL_D_PLEIN.a = 230 * fondu
            surface.SetDrawColor(COL_D_PLEIN)
            -- Le remplissage part du milieu de l'arc et s'ecarte des deux cotes.
            local demi = D_OUVERTURE * 0.5 * frac
            local m = D_ANGLE[d]
            local n = math.max(1, math.ceil(D_SEG * frac))
            local p2 = demi * 2 / n
            for s = 1, n do
                Morceau(dQuads[D_SEG + s], cx, cy, ri, re, m - demi + (s - 1) * p2, m - demi + s * p2)
            end
        elseif refus > 0 then
            -- Arc vide refuse : la piste elle-meme rougit.
            COL_D_PLEIN.r, COL_D_PLEIN.g, COL_D_PLEIN.b, COL_D_PLEIN.a = 255, 60, 60, 200 * refus * fondu
            surface.SetDrawColor(COL_D_PLEIN)
            for s = 1, D_SEG do
                Morceau(dQuads[D_SEG + s], cx, cy, ri, re, a0 + (s - 1) * pas, a0 + s * pas)
            end
        end
    end
    return true, true
end

hook.Add("HUDPaint", "ARK_Ressenti_HUD", function()
    if not actif then return end
    if _G.ARK_CINEMA_ACTIVE then return end
    -- Un QTE se lit : rien d'inflige ne passe par-dessus.
    if ARK_QTE and ARK_QTE.IsActive and ARK_QTE.IsActive() then return end

    local now = RealTime()
    local vu = DessinerVignette(now)
    if mT0 >= 0 and DessinerMarqueur(now) then vu = true end
    local dashVus, dashAttente = DessinerDashs(CurTime(), now)
    if dashVus then vu = true end
    if not vu and not basPV and not dashAttente then actif = false end
end)

-- ── LES DECLENCHEURS ───────────────────────────────────────────────────────

local function Marquer(genre)
    if not cvMarqueur:GetBool() then return end
    local now = RealTime()
    -- Le coup de grace reste a l'ecran : un chiffre de degats qui arrive juste
    -- apres ne le rabaisse pas en simple touche.
    if mT0 >= 0 and mType == GRACE and genre ~= GRACE and now - mT0 < M_DUREE_GRACE * 0.6 then
        return
    end
    mT0, mType = now, genre
    actif = true
end

local function Ecran()
    return cvEcran:GetBool() and ARK_FX and ARK_FX.JouerLocal and not _G.ARK_CINEMA_ACTIVE
end

--- Coup porte a autrui (pas un tick de brulure, pas sur soi).
function R.Touche(critique)
    if critique then
        Marquer(CRITIQUE)
        Son(SND_CRITIQUE, 0.55, 100)
        if Ecran() then ARK_FX.JouerLocal("touche_critique", 1) end
    else
        Marquer(TOUCHE)
        Son(SND_TOUCHE, 0.45, 96 + (math.floor(RealTime() * 37) % 9))
        if Ecran() then ARK_FX.JouerLocal("touche", 0.8) end
    end
end

--- Coup recu. frac = part des PV max emportee (0..1) ; direct = pas un tick.
function R.Recu(frac, direct)
    if not cvEcran:GetBool() or _G.ARK_CINEMA_ACTIVE then return end
    frac = tonumber(frac) or 0
    if frac <= 0 then return end

    local now = RealTime()
    local poids = frac * 4
    if poids < 0.08 then poids = 0.08 elseif poids > 0.6 then poids = 0.6 end
    if not direct then poids = poids * 0.5 end
    vTrace = mmin(1, Trace(now) + poids)
    vDernier = now
    if direct then vEclatT0 = now end
    actif = true

    if direct and Ecran() then
        if frac >= 0.08 then
            ARK_FX.JouerLocal("coup_recu_lourd", mmin(1, 0.55 + frac * 3))
        else
            ARK_FX.JouerLocal("coup_recu", mmin(1, 0.45 + frac * 8))
        end
    end
end

--- Le joueur local vient d'achever quelqu'un.
function R.CoupDeGrace()
    Marquer(GRACE)
    -- Le clic du dernier coup vient de partir : le coup de grace passe outre.
    dernierSon = 0
    Son(SND_GRACE, 0.7, 100)
    if Ecran() then ARK_FX.JouerLocal("coup_de_grace", 1) end
end

-- ── LES REFUS ──────────────────────────────────────────────────────────────
--
-- Ce que le joueur demande et n'obtient pas se VOIT : le slot en recharge
-- tremble en rouge, la barre de chakra clignote, l'arc du dash refuse vibre.
-- Un « tok » sourd, bref, l'accompagne.
local SND_REFUS = "slayn/arkaia/arkaia_combat/arkaia_refus.wav"
local REFUS_CHAKRA = 1   -- 2 = slot en recharge (sv_chakra.lua)

local function SonRefus()
    Son(SND_REFUS, 0.4, 100)
end

--- Un dash vient de partir : son arc se vide et se remplit pendant la recharge.
function R.Dash(dir, pretA, total)
    if not dPret[dir] then return end
    dPret[dir], dTotal[dir] = pretA, math.max(0.1, total or 10)
    actif = true
end

--- Dash tente pendant sa recharge.
function R.RefusDash(dir)
    if not dRefus[dir] then return end
    dRefus[dir] = RealTime()
    actif = true
    SonRefus()
end

--- Refus signale par le serveur : chakra manquant ou slot en recharge.
function R.Refus(motif, slot)
    if motif == REFUS_CHAKRA and ARK_HUD_JAUGES and ARK_HUD_JAUGES.Refuser then
        ARK_HUD_JAUGES.Refuser("chakra")
    end
    if (not slot or slot <= 0) and motif == REFUS_CHAKRA then
        slot = ARK_COMBAT and ARK_COMBAT.SelectedSlot or 0
    end
    if slot and slot > 0 and ARK_COMBAT and ARK_COMBAT.RefuserSlot then
        ARK_COMBAT.RefuserSlot(slot)
    end
    SonRefus()
end

net.Receive("ARK_Refus", function()
    local motif = net.ReadUInt(2)
    local slot = net.ReadUInt(4)
    R.Refus(motif, slot)
end)

-- ── PV BAS ─────────────────────────────────────────────────────────────────

local function PoserGrave(on)
    if not ARK_FX then return end
    if on then
        if ARK_FX.JouerLocal then ARK_FX.JouerLocal("blessure_grave", 1, 86400) end
        graveArmeA = RealTime()
    else
        if ARK_FX.CouperLocal then ARK_FX.CouperLocal("blessure_grave") end
        graveArmeA = -1
    end
end

local function EtatPV()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return false end
    -- Le KO a ses propres effets ; on ne les double pas.
    if ply:GetNWBool("Ark_KO", false) then return false end
    if ply:GetNWInt("CharacterId", 0) <= 0 then return false end
    local maxPV = ply:GetNWInt("Ark_MaxHP", 0)
    if maxPV <= 0 then return false end
    local pv = ARK_GetHP and ARK_GetHP(ply) or ply:Health()
    local f = pv / maxPV
    if basPV then return f < SEUIL_SORTIE end
    return f < SEUIL_ENTREE
end

timer.Create("ARK_Ressenti_PV", 0.25, 0, function()
    local bas = cvEcran:GetBool() and not _G.ARK_CINEMA_ACTIVE and EtatPV()
    if bas ~= basPV then
        basPV = bas
        if bas then actif = true end
        PoserGrave(bas)
    elseif bas and graveArmeA >= 0 and RealTime() - graveArmeA > 2
        and ARK_FX and ARK_FX.PoidsDe and ARK_FX.PoidsDe("blessure_grave") <= 0 then
        -- Une reapparition ou un nettoyage a tout coupe sous nos pieds : on repose.
        PoserGrave(true)
    end
end)

-- Reglage coupe en cours de partie : on n'attend pas le prochain tour.
cvars.AddChangeCallback("ark_ressenti_ecran", function(_, _, nouveau)
    if tonumber(nouveau) == 0 then
        vTrace, vEclatT0 = 0, -100
        if basPV then basPV = false PoserGrave(false) end
    end
end, "ARK_Ressenti")

-- ── LE KO ──────────────────────────────────────────────────────────────────
--
-- Pour celui qui est a terre : un battement de coeur sourd, une fois par
-- seconde. Pour ses allies (meme village, ou meme escouade) : une icone
-- au-dessus de sa tete, a travers les murs jusqu'a 2 000 unites, qui bat au
-- meme rythme et dit a quelle distance il est. Jamais pour un ennemi.
--
-- RIEN NE TOURNE QU'IL FAUDRAIT ARRETER. Le battement est un son court rejoue
-- coup apres coup tant que l'ETAT le demande : vivant, KO, personnage charge.
-- Le jour ou l'etat tombe — releve, soigne, mort, reapparition, changement de
-- personnage, deconnexion, reconnexion — le coup suivant ne part pas et le coup
-- en cours est coupe net. Aucun message d'arret a recevoir, donc aucun a perdre.
-- Les reperes suivent la meme regle : ils se relisent 5 fois par seconde.

local SND_BATTEMENT     = "slayn/arkaia/arkaia_combat/arkaia_battement.wav"
local BATTEMENT_PERIODE = 1.05   -- s, un peu moins de 60 par minute : on faiblit
local prochainBattement = 0
local battementEnCours  = false

local function EnKO(ply)
    return IsValid(ply) and ply:Alive() and ply:GetNWBool("Ark_KO", false)
        and ply:GetNWInt("CharacterId", 0) > 0
end

local function CouperBattement(ply)
    battementEnCours, prochainBattement = false, 0
    if IsValid(ply) then ply:StopSound(SND_BATTEMENT) end
end

timer.Create("ARK_Ressenti_Battement", 0.05, 0, function()
    local ply = LocalPlayer()
    if not (cvSon:GetBool() and EnKO(ply)) then
        if battementEnCours then CouperBattement(ply) end
        return
    end
    local now = RealTime()
    if now < prochainBattement then return end
    -- Un coeur n'est pas un metronome : quelques centiemes d'ecart d'un coup a l'autre.
    prochainBattement = now + BATTEMENT_PERIODE + (math.random() - 0.5) * 0.08
    battementEnCours = true
    if SonPresent(SND_BATTEMENT) then
        ply:EmitSound(SND_BATTEMENT, 0, 100, 0.55, CHAN_STATIC)
    end
end)

cvars.AddChangeCallback("ark_ressenti_son", function(_, _, nouveau)
    if tonumber(nouveau) == 0 and battementEnCours then CouperBattement(LocalPlayer()) end
end, "ARK_Ressenti_Battement")

-- Les reperes ------------------------------------------------------------------

local REPERE          = "slayn/arkaia/arkaia_combat/arkaia_ko.png"
local REPERE_MAX      = 2000      -- unites : au-dela, plus rien
local REPERE_FONDU    = 1500      -- entre les deux, il s'efface
local UNITE_EN_METRES = 0.01905
local koAllies = {}               -- [joueur] = true, tenu par le balayage

local function EstAllie(lp, p)
    -- Meme village. Sans village ou deserteur, on ne forme pas un camp.
    local f = lp:GetNWString("CharacterFaction", "")
    if f ~= "" and f ~= "nukenin" and f ~= "Nukenin"
        and p:GetNWString("CharacterFaction", "") == f then
        return true
    end
    -- Meme escouade, quel que soit le village.
    local sq = _G.SquadMembers
    if istable(sq) and sq[1] then
        local sid = p.ArkSID64
        if not sid then sid = p:SteamID64() if sid ~= "0" then p.ArkSID64 = sid end end   -- un "0" (joueur pas encore authentifie) n'est pas garde : on relit au prochain appel
        for i = 1, #sq do
            local m = sq[i]
            if m.ply == p or m.steamid == sid then return true end
        end
    end
    return false
end

local function RepereVisible(p)
    local lp = LocalPlayer()
    if not IsValid(lp) or p == lp then return false end
    if not p:Alive() or not p:GetNWBool("Ark_KO", false) then return false end
    -- Invisible (technique, camouflage) : l'icone le trahirait.
    if p:GetNoDraw() or p:GetColor().a < 20 then return false end
    return EstAllie(lp, p)
end

if ARK_FxScan and ARK_FxScan.RegisterCustom then
    ARK_FxScan.RegisterCustom(RepereVisible, koAllies)
else
    timer.Create("ARK_Ressenti_Reperes", 0.2, 0, function()
        for _, p in ipairs(player.GetAll()) do
            if IsValid(p) then koAllies[p] = RepereVisible(p) or nil end
        end
    end)
end

-- Tete : l'os est cherche une fois par modele (jamais par image), faux s'il
-- n'existe pas. A defaut, le haut de la boite du joueur.
local osTete = {}
local function PositionTete(p)
    local mdl = p:GetModel()
    local idx = osTete[mdl]
    if idx == nil then
        idx = p:LookupBone("ValveBiped.Bip01_Head1") or false
        osTete[mdl] = idx
    end
    if idx then
        local pos = p:GetBonePosition(idx)
        if pos then return pos end
    end
    local pos = p:GetPos()
    pos.z = pos.z + 64
    return pos
end

local function CreerPoliceRepere()
    surface.CreateFont("ARK_Ressenti_Repere", {
        font = "Poppins SemiBold", size = math.max(12, math.floor(15 * ScrH() / 1080)),
        weight = 600, antialias = true, extended = true,
    })
end
CreerPoliceRepere()
hook.Add("OnScreenSizeChanged", "ARK_Ressenti_Repere", CreerPoliceRepere)

local txtMetres = {}
local matRepere, reperePresent
local COL_REPERE        = Color(255, 255, 255, 255)
local COL_REPERE_TXT    = Color(255, 255, 255, 235)
local COL_REPERE_OMBRE  = Color(0, 0, 0, 200)
local COL_REPERE_DISQUE = Color(16, 16, 20, 235)
local COL_REPERE_ANNEAU = Color(214, 48, 49, 255)

-- Repli tant que l'item Workshop n'est pas republie : pastille sombre cerclee
-- de rouge, dessinee a la main.
local cercle = {}
for i = 1, 32 do cercle[i] = { x = 0, y = 0 } end
local function Disque(cx, cy, r)
    for i = 1, 32 do
        local a = (i - 1) / 32 * math.pi * 2
        cercle[i].x, cercle[i].y = cx + math.cos(a) * r, cy + math.sin(a) * r
    end
    surface.DrawPoly(cercle)
end

hook.Add("HUDPaint", "ARK_Ressenti_KO", function()
    if not next(koAllies) then return end
    if _G.ARK_CINEMA_ACTIVE or not cvReperes:GetBool() then return end

    if reperePresent == nil then
        reperePresent = file.Exists("materials/" .. REPERE, "GAME")
        if reperePresent then matRepere = Material(REPERE, "smooth mips") end
    end

    local eye = EyePos()
    local now = RealTime()
    local echelle = ScrH() / 1080
    -- Meme pouls que le battement : un coup franc, un second plus faible.
    local pouls = Battement(now / (BATTEMENT_PERIODE * 1.15))
    local flotte = math.sin(now * 2) * 3 * echelle

    for p in pairs(koAllies) do
        if not IsValid(p) then
            koAllies[p] = nil
        elseif not p:IsDormant() then
            local tete = PositionTete(p)
            local dist = eye:Distance(tete)
            if dist < REPERE_MAX then
                tete.z = tete.z + 14
                local ecran = tete:ToScreen()
                if ecran.visible then
                    local alpha = 1
                    if dist > REPERE_FONDU then alpha = (REPERE_MAX - dist) / (REPERE_MAX - REPERE_FONDU) end

                    local k = (dist - 250) / 1500
                    if k < 0 then k = 0 elseif k > 1 then k = 1 end
                    local taille = (54 - 24 * k) * echelle * (1 + 0.07 * pouls)

                    -- L'icone et sa distance tiennent AU-DESSUS du point d'ancrage :
                    -- la legende ne mord jamais sur la tete.
                    local legende = 22 * echelle
                    local cx = ecran.x
                    local cy = ecran.y - legende - taille * 0.5 + flotte

                    if reperePresent then
                        COL_REPERE.a = 255 * alpha
                        surface.SetMaterial(matRepere)
                        surface.SetDrawColor(COL_REPERE)
                        surface.DrawTexturedRect(cx - taille * 0.5, cy - taille * 0.5, taille, taille)
                    else
                        draw.NoTexture()
                        COL_REPERE_ANNEAU.a = 255 * alpha
                        surface.SetDrawColor(COL_REPERE_ANNEAU)
                        Disque(cx, cy, taille * 0.40)
                        COL_REPERE_DISQUE.a = 235 * alpha
                        surface.SetDrawColor(COL_REPERE_DISQUE)
                        Disque(cx, cy, taille * 0.34)
                    end

                    local m = math.floor(dist * UNITE_EN_METRES + 0.5)
                    local t = txtMetres[m]
                    if not t then
                        t = m .. " m"
                        txtMetres[m] = t
                    end
                    local ty = cy + taille * 0.46 + 1
                    COL_REPERE_OMBRE.a = 200 * alpha
                    COL_REPERE_TXT.a = 235 * alpha
                    draw.SimpleText(t, "ARK_Ressenti_Repere", cx + 1, ty + 1, COL_REPERE_OMBRE, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
                    draw.SimpleText(t, "ARK_Ressenti_Repere", cx, ty, COL_REPERE_TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
                end
            end
        end
    end
end)


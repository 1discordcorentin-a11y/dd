-- oink.industries
-- lua source: addons/ark_battle/lua/ark_battle/cl_hud.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- L'ÉCRAN DE JEU, façon arène : le score sur deux plaques biseautées en haut, mon niveau au-dessus du bloc joueur,
-- une ligne qui saute quand j'élimine, et un bandeau qui traverse l'écran quand je monte d'un niveau. Aucune lueur.
-- Les textes et leurs places sont préparés quand ils changent, jamais dans le dessin. N'existe que pour un
-- participant (accroché et décroché par cl_commun.lua).

if not CLIENT then return end

local BN = ARK_BATTLE
local C, PH, EVT, COL = BN.C, BN.PHASE, BN.EVT, BN.COULEUR
local function S(v) return ARK_UI.S(v) end

local T = {}            -- ce qui est prêt à dessiner
local remplis = { 0, 0, xp = 0 }
local AC = { fin = 0, dur = 1, pret = true, sec = -1 }      -- ma carte active (case à droite de la barre de niveau)

local function Taille(police, texte) surface.SetFont(police) return surface.GetTextSize(texte) end

-- une matrice et deux vecteurs réutilisés : grossir un texte sans rien créer à chaque image
local M, VT, VE = Matrix(), Vector(0, 0, 0), Vector(1, 1, 1)
function BN.Zoom(cx, cy, s)
    M:Identity()
    VT.x, VT.y = cx, cy
    M:Translate(VT)
    VE.x, VE.y = s, s
    M:Scale(VE)
    cam.PushModelMatrix(M)
    render.PushFilterMag(TEXFILTER.ANISOTROPIC)
    render.PushFilterMin(TEXFILTER.ANISOTROPIC)
end
function BN.FinZoom()
    render.PopFilterMin()
    render.PopFilterMag()
    cam.PopModelMatrix()
end
local Zoom, FinZoom = BN.Zoom, BN.FinZoom

-- 18/12/2026, Slayn : « le niveau en bas à gauche, il rentre un peu dans l'HUD ». Mon niveau se range au-dessus du bloc
-- joueur du HUD du serveur et prend ses matières : le pinceau de la barre de chakra (en noir, comme sa piste), le trait
-- or de la barre de mission, la police pinceau. Ses places se calculent avec les formules du HUD (cl_hud_figma.lua).
local MAT_BANDE = Material("ark_hud_v3/ark_hud_food_bar.png", "smooth noclamp")
local MAT_TRAIT = Material("ark_hud_v3/ark_hud_mission_bar_fill.png", "smooth noclamp")
local BANDE_OK = not MAT_BANDE:IsError() and not MAT_TRAIT:IsError()
local BANDE, TRAIT = Color(0, 0, 0, 235), Color(232, 221, 255, 255)        -- le trait (255,194,0) teinté vers l'or du jeu
local PISTE, ECLAT = Color(255, 255, 255, 46), Color(255, 255, 255, 255)

local pinceaux = {}
--- La police pinceau du HUD (Chinese Rocks), `px` déjà à l'échelle de l'écran.
local function Pinceau(px)
    local t = math.max(9, math.floor(px + 0.5))
    local nom = "ArkBattle_Pinceau" .. t
    if not pinceaux[nom] then
        surface.CreateFont(nom, { font = "Chinese Rocks Rg", size = t, weight = 500, antialias = true, extended = true })
        pinceaux[nom] = true
    end
    return nom
end

--- L'échelle du bloc joueur du HUD : min(ScrW/1920, ScrH/1080) × ark_hud_scale (0,75 à 1,35, 1,25 par défaut).
local function EchelleHUD()
    local cv = GetConVar("ark_hud_scale")
    return math.min(ScrW() / 1920, ScrH() / 1080) * math.Clamp(cv and cv:GetFloat() or 1.25, 0.75, 1.35)
end

--- Prépare les textes. `tout` : les places aussi (début, changement d'écran, objectif connu).
function BN.TextesHUD(tout)
    if not ARK_UI then return end
    if tout or not T.fScore then
        T.fScore, T.fLab, T.fTemps = BN.Police("n", 32, true), BN.Police("g", 14, true), BN.Police("n", 20, true)
        -- mon niveau : au-dessus du haut du cadre du portrait (876 sur 1080 dans le HUD, 24 de vide compris), et de
        -- l'ancien HUD (837 sur 1080) s'il est montré ; chiffre à la taille de celui du badge du HUD (17,6)
        local k = EchelleHUD()
        local haut = math.min(ScrH() - (1080 - 876) * k, ScrH() - 243 * ScrH() / 1080)
        T.fNiv, T.fNivLab, T.fXp = Pinceau(17.6 * k), Pinceau(12.5 * k), Pinceau(12.5 * k)
        T.xpX, T.xpY, T.xpW, T.hBande = math.floor(24 * k), math.floor(haut - 6 * k), math.floor(216 * k), math.floor(36 * k)
        -- la case de la carte active : à droite de la barre, même bas, même bande ; sa vignette au-dessus de la bande
        T.actT, T.actPad, T.actEcart = math.floor(52 * k), math.floor(10 * k), math.floor(12 * k)
        T.fActK, T.fActS = BN.Police("n", 10 * k * 1080 / ScrH()), BN.Police("n", 14 * k * 1080 / ScrH(), true)
        AC.k, AC.sec = nil, -1
        T.fGain, T.fPetit, T.fAnnonce = BN.Police("n", 30, true), BN.Police("t", 15, true), BN.Police("g", 15, true)
        T.fBande, T.fBandeLab, T.fZone = BN.Police("n", 104, true), BN.Police("g", 16, true), BN.Police("n", 22, true)
        T.cx, T.y, T.h, T.chrono = math.floor(ScrW() / 2), S(56), S(46), S(86)
        T.lab = BN.Espace("NIVEAU", T.fNivLab, 0)
        local _, hs = Taille(T.fScore, "8")
        local _, ht = Taille(T.fTemps, "8")
        T.hS, T.hT = hs, ht
        -- des plaques de largeur fixe : le score grandit sans rien pousser
        local wMax = Taille(T.fScore, string.rep("8", math.max(3, #tostring(C.objectif))))
        for i = 1, 2 do
            local t = T[i] or {}
            T[i] = t
            t.lab = BN.Espace(BN.Majuscules(BN.VILLAGES[i]), T.fLab, 0)
            t.w = S(22) * 2 + t.lab.w + S(12) + wMax
        end
        T[1].x = T.cx - T.chrono / 2 - S(4) - T[1].w
        T[2].x = T.cx + T.chrono / 2 + S(4)
    end
    for i = 1, 2 do
        local t = T[i]
        t.score, t.mien = tostring(C.score[i]), C.camp == i
        t.ws = Taille(T.fScore, t.score)
    end
    local m = C.moi
    T.niv, T.xp = tostring(m.niv), m.xp .. " / " .. m.cout
    T.wNiv, T.hNiv = Taille(T.fNiv, T.niv)
    T.wXp, T.hXp = Taille(T.fXp, T.xp)
    -- en sous-nombre : ce que le jeu ajoute, au-dessus du niveau (une ligne, refaite seulement quand elle change)
    local su = m.sursaut or 0
    if su ~= T.suVu then
        T.suVu = su
        T.sursaut = su > 0 and BN.Espace("SOUS-NOMBRE  +" .. su .. " %", T.fNivLab, S(1)) or nil
    end
end

hook.Add("OnScreenSizeChanged", "ARK_Battle_Ecran", function() T.fScore = nil BN.TextesHUD(true) end)
cvars.AddChangeCallback("ark_hud_scale", function() T.fScore = nil end, "ARK_Battle_Niveau")      -- le HUD grandit : on suit

-- ── Les plaques du score et mon niveau (servent aussi à l'introduction) ──────

--- Les deux plaques et le temps au milieu. `P` : les places et les textes (T, ou ceux de l'introduction).
function BN.DessinerPlaques(P, temps, wTemps, partA, partB)
    local y, h, bis, pad, ep = P.y, P.h, S(14), S(22), S(3)
    for i = 1, 2 do
        local t = P[i]
        local x, w = t.x, t.w
        local col = t.mien and COL.texte or COL.autre
        local ys, yl = y + (h - ep - P.hS) / 2, y + (h - ep - t.lab.h) / 2
        if i == 1 then
            BN.Trapeze(x, y, w, h, bis, 0, 0, 0, COL.plaque)
            BN.Ecrire(t.lab, x + pad, yl, col)
            BN.Texte(t.score, P.fScore, x + w - pad - t.ws, ys, col)
        else
            BN.Trapeze(x, y, w, h, 0, 0, 0, bis, COL.plaque)
            BN.Texte(t.score, P.fScore, x + pad, ys, col)
            BN.Ecrire(t.lab, x + w - pad - t.lab.w, yl, col)
        end
        -- le bas de la plaque : l'avancée vers l'objectif, depuis le milieu
        local lb = i == 1 and w or w - bis
        BN.Rect(x, y + h - ep, lb, ep, COL.piste)
        local plein = math.floor(lb * (i == 1 and partA or partB))
        BN.Rect(i == 1 and x + lb - plein or x, y + h - ep, plein, ep, t.mien and COL.mien or COL.sien)
    end
    BN.Rect(P.cx - P.chrono / 2, y, P.chrono, h, COL.plaqueFort)
    if temps then BN.Texte(temps, P.fTemps, P.cx - wTemps / 2, y + (h - P.hT) / 2, COL.doux) end
end

local NIV = Color(232, 238, 246, 255)

--- Mon niveau, comme une barre du HUD : la bande noire au pinceau, le mot, le chiffre et l'XP dessus, et le trait or
--- qui avance au bas de la bande. `yb` : le bas de la bande. `pop` : secondes depuis le dernier niveau gagné (le chiffre
--- saute, le trait s'éclaire). `P.hBande` manque pour l'introduction : la bande suit alors son chiffre.
function BN.DessinerXP(P, x, yb, w, part, pop)
    local h = P.hBande or 2 * P.hNiv + S(4)
    local y = yb - h
    -- le plein du pinceau va de 16 % à 85 % de sa hauteur : le texte et le trait s'y tiennent
    local px, hs = math.floor(h * 0.45), math.max(2, math.floor(h * 0.13))
    local ys = yb - math.floor(h * 0.2) - hs
    local cy = math.floor((y + h * 0.17 + ys) / 2)
    if BANDE_OK then
        surface.SetMaterial(MAT_BANDE)
        surface.SetDrawColor(BANDE.r, BANDE.g, BANDE.b, BANDE.a)
        surface.DrawTexturedRect(x, y, w, h)
    else
        BN.Trapeze(x, y, w, h, 0, S(12), 0, 0, COL.plaque)
    end
    if P.sursaut then BN.Ecrire(P.sursaut, x + px, y - S(4) - P.sursaut.h, COL.glace) end
    BN.Ecrire(P.lab, x + px, cy - P.lab.h / 2, COL.doux)
    local nx = x + px + P.lab.w + math.floor(h * 0.2)
    if pop and pop < 0.45 then
        local q = pop / 0.45
        local s = q < 0.4 and 1 + 0.7 * q / 0.4 or 1.7 - 0.7 * (q - 0.4) / 0.6
        local d = q < 0.4 and q / 0.4 or 1 - (q - 0.4) / 0.6
        NIV.r, NIV.g, NIV.b = Lerp(d, COL.texte.r, COL.or_.r), Lerp(d, COL.texte.g, COL.or_.g), Lerp(d, COL.texte.b, COL.or_.b)
        Zoom(nx + P.wNiv / 2, cy, s)
        BN.Texte(P.niv, P.fNiv, -P.wNiv / 2, -P.hNiv / 2, NIV)
        FinZoom()
    else
        BN.Texte(P.niv, P.fNiv, nx, cy - P.hNiv / 2, COL.texte)
    end
    BN.Texte(P.xp, P.fXp, x + w - px - P.wXp, cy - P.hXp / 2, COL.doux)
    -- le trait : coupé à l'avancée, jamais écrasé
    local tx, tw = x + px, w - 2 * px
    local f = (pop and pop < 0.3) and 1 or math.Clamp(part, 0, 1)
    local lw = math.floor(tw * f)
    if BANDE_OK then
        surface.SetMaterial(MAT_TRAIT)
        surface.SetDrawColor(PISTE.r, PISTE.g, PISTE.b, PISTE.a)
        surface.DrawTexturedRect(tx, ys, tw, hs)
        if lw > 0 then
            local c = (pop and pop < 0.3) and ECLAT or TRAIT
            surface.SetDrawColor(c.r, c.g, c.b, c.a)
            surface.DrawTexturedRectUV(tx, ys, lw, hs, 0, 0, lw / tw, 1)
        end
    else
        BN.Rect(tx, ys, tw, hs, COL.piste)
        if lw > 0 then BN.Rect(tx, ys, lw, hs, (pop and pop < 0.3) and COL.blanc or COL.or_) end
    end
end

-- ── Ce qui vient d'arriver ──────────────────────────────────────────────────

local gain                        -- ma ligne : +100, Élimination · Nom
local annonces = {}               -- pour tous : une à la fois
local horsZone, mot = 0, nil
local B                           -- le bandeau du niveau gagné

local function Ligne(police, texte, col) return { texte, police, col, Taille(police, texte) } end

--- Une ligne « +100 · Élimination · Nom », mesurée une fois. `plus` peut manquer.
function BN.PreparerGain(plus, txt)
    if not T.fGain then BN.TextesHUD(true) end
    local g = { plus = plus, txt = txt, fGain = T.fGain, fPetit = T.fPetit }
    if plus then g.wp, g.hp = Taille(T.fGain, plus) end
    g.wt, g.ht = Taille(T.fPetit, txt)
    g.w, g.h = S(18) * 2 + g.wt + (plus and g.wp + S(12) or 0), S(46)
    return g
end

local function Gain(xp, quoi, nom)
    local now = RealTime()
    if gain and gain.quoi == quoi and now - gain.t < 0.4 then xp = xp + gain.xp end
    local g = BN.PreparerGain(xp > 0 and ("+" .. math.floor(xp + 0.5)) or nil, quoi .. " · " .. nom)
    g.t, g.xp, g.quoi = now, xp, quoi
    gain = g
end

--- `police` peut manquer ; une touche en caractère (↑) demande Chakra Petch.
local function Annoncer(texte, col, police)
    if not T.fAnnonce then BN.TextesHUD(true) end
    if #annonces >= 3 then table.remove(annonces, 2) end
    annonces[#annonces + 1] = { l = Ligne(police or T.fAnnonce, texte, col or COL.texte) }
end
BN.Annoncer = Annoncer

-- 18/12/2026, Slayn : « beaucoup qui disent que leur click-molette ne fonctionne pas […] il faudrait que ça le marque à
-- l'écran ». Chaque appui de la touche active répond ici, en grand et 1,5 s, sous les annonces : pas de carte, recharge,
-- carte utilisée ou raison du refus (cl_offre.lua). Une seule ligne : un nouvel appui remplace la précédente.
local carteMsg
--- `texte` est construit à l'appui, jamais à chaque image.
function BN.AnnoncerCarte(texte, col)
    if not T.fZone then BN.TextesHUD(true) end
    if not T.fZone then return end
    carteMsg = { l = Ligne(T.fZone, texte, col or COL.texte), t = RealTime() }
end

function BN.Evenement(type, nom, n)
    if not BN.JeJoue() then return end
    if type == EVT.ELIMINATION then Gain(n, "Élimination", nom) BN.Son("elimination")
    elseif type == EVT.AIDE then Gain(n, "Aide", nom)
    elseif type == EVT.ELIMINE then
        Gain(0, "Tombé face à " .. nom, "niveau " .. math.floor(n))
    elseif type == EVT.SERIE then Annoncer(nom .. " enchaîne " .. math.floor(n) .. " éliminations")
    elseif type == EVT.SERIE_FINIE then Annoncer("La série de " .. nom .. " s'arrête à " .. math.floor(n))
    elseif type == EVT.LEGENDAIRE or type == EVT.EVENEMENT then
        local c = BN.Cartes[n]
        if c then Annoncer(nom .. (type == EVT.LEGENDAIRE and " prend " or " déclenche ") .. c.nom) BN.Son("legendaire", 0.7) end
    elseif type == EVT.TETE then Annoncer("Ta cible : " .. nom, COL.or_)
    elseif type == EVT.ANNONCE then Annoncer(nom, COL.or_) BN.Son("elimination")
    elseif type == EVT.HORS_ZONE then
        if n > 0 and horsZone == 0 then BN.Son("alerte") end
        horsZone = n
    end
end

--- Le départ du combat.
function BN.DebutCombat()
    Annoncer("Premier village à " .. C.objectif .. " éliminations")
    BN.Son("depart")
end

--- Un niveau gagné : le bandeau traverse l'écran, le chiffre de mon niveau saute.
function BN.NiveauGagne()
    if not T.fBande then BN.TextesHUD(true) end
    local m = C.moi
    B = { t = RealTime(), niv = tostring(m.niv) }
    B.wN, B.hN = Taille(T.fBande, B.niv)
    B.lab1 = BN.Espace("NIVEAU", T.fBandeLab, S(7))
    B.lab2 = m.attente > 0 and BN.Espace("CHOISIS", T.fBandeLab, S(7)) or nil
    T.popNiv = RealTime()
end
function BN.BandeEnCours() return B ~= nil and RealTime() - B.t < 1.2 end

-- ── Les alliés et les ennemis signalés ──────────────────────────────────────

local allies, allieT = {}, 0
local HAUT = Vector(0, 0, 84)

local function Marque(p, col)
    local e = p:GetPos()
    e:Add(HAUT)
    e = e:ToScreen()
    if not e.visible then return end
    local t = S(3)
    surface.SetDrawColor(col.r, col.g, col.b, 255)
    surface.DrawRect(e.x - t * 2, e.y, t * 4, t)
    surface.DrawRect(e.x - t, e.y + t, t * 2, t)
end

local function Marques(now)
    local moi = LocalPlayer()
    if RealTime() > allieT then              -- les huit alliés les plus proches, recherchés deux fois par seconde
        allieT = RealTime() + 0.5
        for i = #allies, 1, -1 do allies[i] = nil end
        local de = moi:GetPos()
        for _, p in ipairs(player.GetAll()) do
            if p ~= moi and p:GetNWInt("ArkBattleCamp", 0) == C.camp and not p:IsDormant() and not p:GetNWBool("Ark_ConvoiTombe", false) then
                local d = p:GetPos():DistToSqr(de)
                if d < 1800 * 1800 then allies[#allies + 1] = { p, d } end
            end
        end
        table.sort(allies, function(a, b) return a[2] < b[2] end)
        for i = #allies, 9, -1 do allies[i] = nil end
    end
    for _, a in ipairs(allies) do if IsValid(a[1]) then Marque(a[1], COL.glace) end end
    for i, fin in pairs(C.reveles) do
        local p = now < fin and Entity(i) or nil
        if not p then C.reveles[i] = nil
        elseif IsValid(p) and p:IsPlayer() and not p:IsDormant() then Marque(p, COL.danger) end
    end
end

-- ── Le dessin ───────────────────────────────────────────────────────────────

local PLAQUE = Color(9, 12, 18, 0)
local A_OR, A_TEXTE, A_DOUX = Color(232, 168, 72, 255), Color(232, 238, 246, 255), Color(200, 210, 223, 255)
local A_LIGNE = Color(255, 255, 255, 255)

local function Alpha(scratch, col, a)
    scratch.r, scratch.g, scratch.b, scratch.a = col.r, col.g, col.b, col.a * a
    return scratch
end

--- La ligne d'un gain, centrée sur (cx, cy), `t` secondes après son arrivée : elle saute, reste, s'efface.
function BN.DessinerGain(g, cx, cy, t, duree)
    duree = duree or 1.6
    local a = math.min(1, t / 0.2, (duree - t) / 0.35)
    if a <= 0 then return end
    local s = t < 0.21 and 0.7 + 0.42 * t / 0.21 or t < 0.35 and 1.12 - 0.12 * (t - 0.21) / 0.14 or 1
    Zoom(cx, cy, s)
    PLAQUE.a = 190 * a
    BN.Trapeze(-g.w / 2, -g.h / 2, g.w, g.h, S(12), 0, 0, S(12), PLAQUE)
    local x = -g.w / 2 + S(18)
    if g.plus then
        BN.Texte(g.plus, g.fGain, x, -g.hp / 2, Alpha(A_OR, COL.or_, a))
        x = x + g.wp + S(12)
    end
    BN.Texte(g.txt, g.fPetit, x, -g.ht / 2, Alpha(A_TEXTE, COL.texte, a))
    FinZoom()
end

--- Le bandeau du niveau : il entre par la gauche, reste, sort par la droite (1,25 s).
local function Bande(rt)
    local t = rt - B.t
    if t > 1.25 then B = nil return end
    local W, y, h = ScrW(), S(372), S(132)
    local p, g, d, a = t / 1.25, 0, W, 1
    if p < 0.14 then d = W * p / 0.14
    elseif p > 0.78 then
        local q = (p - 0.78) / 0.22
        g, a = W * q, 1 - 0.4 * q
    end
    render.SetScissorRect(g, y, d, y + h, true)
    -- le fond se fond sur les côtés : vingt-quatre bandes de chaque côté
    local n = 24
    local pas = math.ceil(W * 0.22 / n)
    for i = 1, n do
        surface.SetDrawColor(9, 12, 18, 209 * a * (i - 0.5) / n)
        surface.DrawRect((i - 1) * pas, y, pas, h)
        surface.DrawRect(W - i * pas, y, pas, h)
    end
    surface.SetDrawColor(9, 12, 18, 209 * a)
    surface.DrawRect(n * pas, y, W - 2 * n * pas, h)
    local or_ = Alpha(A_LIGNE, COL.or_, a)
    BN.Rect(0, y, W, S(2), or_)
    BN.Rect(0, y + h - S(2), W, S(2), or_)
    -- NIVEAU 7 CHOISIS : le chiffre frappe
    local ecart = S(26)
    local total = B.lab1.w + ecart + B.wN + (B.lab2 and ecart + B.lab2.w or 0)
    local x, cy = W / 2 - total / 2, y + h / 2
    local doux = Alpha(A_DOUX, COL.doux, a)
    BN.Ecrire(B.lab1, x, cy - B.lab1.h / 2, doux)
    x = x + B.lab1.w + ecart
    local f = math.Clamp((t - 0.17) / 0.4, 0, 1)
    if f > 0 then
        Zoom(x + B.wN / 2, cy, 1.9 - 0.9 * ARK_UI.EaseOut(f))
        BN.Texte(B.niv, T.fBande, -B.wN / 2, -B.hN / 2, Alpha(A_TEXTE, COL.blanc, a * f))
        FinZoom()
    end
    x = x + B.wN + ecart
    if B.lab2 then BN.Ecrire(B.lab2, x, cy - B.lab2.h / 2, doux) end
    render.SetScissorRect(0, 0, 0, 0, false)
end

-- ── Ma carte active ─────────────────────────────────────────────────────────
-- 18/12/2026, Slayn : « il y a des cartes, je comprends pas comment les utiliser […] il faut trouver un moyen de les
-- activer ». À droite de ma barre de niveau : la vignette de la carte, sa touche sur la bande au pinceau, et le trait
-- de la recharge qui se vide. En recharge : grisée, les secondes dessus ; prête : nette, un éclair et un son court.
-- La fin de recharge est déjà dans ma fiche (NET.MOI, m.touche) : rien de plus sur le réseau.
local GRIS, VOILE, RESTE = Color(9, 12, 18, 175), Color(255, 255, 255, 0), Color(200, 210, 223, 150)

--- La carte en carré : un liseré de sa rareté, puis le haut de son image (comme l'icône du TAB).
local function Icone(c, x, y, t)
    local rar = BN.RARE[c.r] or BN.RARE[1]
    local b = math.max(1, math.floor(t / 14))
    surface.SetDrawColor(rar.r, rar.g, rar.b, 255)
    surface.DrawRect(x, y, t, t)
    local img = BN.Image("c/" .. c.id)
    if img then
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(img)
        surface.DrawTexturedRectUV(x + b, y + b, t - b * 2, t - b * 2, 0.1, 0.03, 0.9, 0.563)
    end
end

local function Active(c, now, rt)
    -- la touche, relue une fois par seconde au plus : elle peut changer dans le menu des touches
    if not AC.k or rt > (AC.toucheT or 0) then
        AC.toucheT = rt + 1
        local k = BN.ToucheAction and BN.ToucheAction() or "CLIC MOLETTE"
        if k ~= AC.k then AC.k, AC.lab = k, BN.Espace(k, T.fActK, 0) end
    end
    if AC.c ~= c then AC.c, AC.pret, AC.flash = c, true, nil end           -- une carte neuve arrive prête, sans éclair
    local m = C.moi
    if m.touche ~= AC.fin then AC.fin, AC.dur = m.touche, math.max(0.5, m.touche - now) end
    local reste = AC.fin - now
    local pret = reste <= 0
    if pret and not AC.pret then AC.flash = rt BN.Son("active_prete") end
    AC.pret = pret
    local h, t, pad = T.hBande, T.actT, T.actPad
    local w = math.max(t + 2 * pad, AC.lab.w + 2 * pad)
    local x, yb = T.xpX + T.xpW + T.actEcart, T.xpY
    local y = yb - h
    -- la bande au pinceau, comme la barre de niveau ; le plein va de 16 % à 85 % de sa hauteur
    local hs = math.max(2, math.floor(h * 0.13))
    local ys = yb - math.floor(h * 0.2) - hs
    local cy = math.floor((y + h * 0.17 + ys) / 2)
    if BANDE_OK then
        surface.SetMaterial(MAT_BANDE)
        surface.SetDrawColor(BANDE.r, BANDE.g, BANDE.b, BANDE.a)
        surface.DrawTexturedRect(x, y, w, h)
    else
        BN.Trapeze(x, y, w, h, 0, S(12), 0, 0, COL.plaque)
    end
    BN.Ecrire(AC.lab, x + math.floor((w - AC.lab.w) / 2), cy - AC.lab.h / 2, pret and COL.or_ or COL.doux)
    -- le trait : plein et or quand elle est prête ; en recharge, ce qui reste se vide
    local tx, tw = x + pad, w - 2 * pad
    local lw = pret and tw or math.floor(tw * math.Clamp(reste / AC.dur, 0, 1))
    if BANDE_OK then
        surface.SetMaterial(MAT_TRAIT)
        surface.SetDrawColor(PISTE.r, PISTE.g, PISTE.b, PISTE.a)
        surface.DrawTexturedRect(tx, ys, tw, hs)
        if lw > 0 then
            local col = pret and TRAIT or RESTE
            surface.SetDrawColor(col.r, col.g, col.b, col.a)
            surface.DrawTexturedRectUV(tx, ys, lw, hs, 0, 0, lw / tw, 1)
        end
    else
        BN.Rect(tx, ys, tw, hs, COL.piste)
        if lw > 0 then BN.Rect(tx, ys, lw, hs, pret and COL.or_ or RESTE) end
    end
    -- la vignette, posée sur la bande
    local xv, yv = x + math.floor((w - t) / 2), y + math.floor(h * 0.16) - t
    Icone(c, xv, yv, t)
    if not pret then
        BN.Rect(xv, yv, t, t, GRIS)
        local sec = math.ceil(reste)
        if sec ~= AC.sec then AC.sec, AC.secTxt = sec, tostring(sec) AC.wS, AC.hS = Taille(T.fActS, AC.secTxt) end
        BN.Texte(AC.secTxt, T.fActS, xv + (t - AC.wS) / 2, yv + (t - AC.hS) / 2, COL.texte)
    elseif AC.flash then
        local q = (rt - AC.flash) / 0.35
        if q >= 1 then AC.flash = nil
        else
            VOILE.a = 190 * (1 - q)
            BN.Rect(xv, yv, t, t, VOILE)
        end
    end
end

local secVue, temps, wTemps

function BN.DessinerHUD()
    if not T.fScore then BN.TextesHUD(true) end
    local now, rt, dt = CurTime(), RealTime(), RealFrameTime()
    if C.phase == PH.COMBAT then
        -- le score et le temps
        local sec = math.max(0, math.floor(C.fin - now))
        if sec ~= secVue then
            secVue, temps = sec, string.format("%d:%02d", math.floor(sec / 60), sec % 60)
            wTemps = Taille(T.fTemps, temps)
        end
        for i = 1, 2 do
            local voulu = math.min(1, C.score[i] / math.max(1, C.objectif))
            remplis[i] = remplis[i] + (voulu - remplis[i]) * math.min(1, dt * 6)
        end
        BN.DessinerPlaques(T, temps, wTemps, remplis[1], remplis[2])
        Marques(now)

        -- mon niveau
        local part = C.moi.xp / C.moi.cout
        remplis.xp = part < remplis.xp and part or remplis.xp + (part - remplis.xp) * math.min(1, dt * 8)
        BN.DessinerXP(T, T.xpX, T.xpY, T.xpW, remplis.xp, T.popNiv and rt - T.popNiv)
        -- ma carte active, à droite de la barre
        local ca = BN.MaCarteActive and BN.MaCarteActive()
        if ca then Active(ca, now, rt) end
    end

    -- ma ligne : elle saute, puis s'efface
    local sous = T.y + T.h
    if gain then
        local t = rt - gain.t
        if t > 1.6 then gain = nil
        else
            local cy = math.max(S(120), T.y + T.h + S(18)) + gain.h / 2
            BN.DessinerGain(gain, T.cx, cy, t)
            sous = cy + gain.h / 2
        end
    end
    -- l'annonce du moment
    local an = annonces[1]
    if an then
        an.t = an.t or rt
        local t = rt - an.t
        if t > 3 then table.remove(annonces, 1)
        else
            local a = math.min(1, t * 6, (3 - t) * 4)
            local l = an.l
            local y, w, h = math.max(S(176), sous + S(8)), l[4] + S(36), l[5] + S(12)
            PLAQUE.a = 190 * a
            BN.Trapeze(T.cx - w / 2, y, w, h, S(10), 0, 0, S(10), PLAQUE)
            BN.Texte(l[1], l[2], T.cx - l[4] / 2, y + S(6), Alpha(A_DOUX, l[3], a))
        end
    end
    -- la réponse à la touche de la carte active : même plaque, en grand, entre les annonces et « Reviens dans la zone »
    if carteMsg then
        local t = rt - carteMsg.t
        if t > 1.5 then carteMsg = nil
        else
            local a = math.min(1, t * 8, (1.5 - t) * 4)
            local l = carteMsg.l
            local w, h, y, bis = l[4] + S(44), S(48), S(236), S(14)
            PLAQUE.a = 230 * a
            BN.Trapeze(T.cx - w / 2, y, w, h, bis, 0, 0, bis, PLAQUE)
            BN.Texte(l[1], l[2], T.cx - l[4] / 2, y + (h - l[5]) / 2, Alpha(A_TEXTE, l[3], a))
        end
    end
    -- hors de la zone
    if horsZone > 0 then
        if now > horsZone + 1 then horsZone = 0
        else
            local s = math.max(0, math.ceil(horsZone - now))
            if not mot or mot.s ~= s then mot = { s = s, l = Ligne(T.fZone, (C.pays and "Reviens au pays neutre · sortie dans " or "Reviens dans la zone · ") .. s .. " s", COL.alerte) } end
            local l = mot.l
            local w, h, y, bis = l[4] + S(44), S(48), S(300), S(14)
            BN.Trapeze(T.cx - w / 2, y, w, h, bis, 0, 0, bis, COL.plaqueFort)
            BN.Rect(T.cx - w / 2, y + h - S(3), w - bis, S(3), COL.alerte)
            BN.Texte(l[1], l[2], T.cx - l[4] / 2, y + (h - S(3) - l[5]) / 2, COL.alerte)
        end
    end

    if BN.DessinerOffre then BN.DessinerOffre(now, rt) end
    if B then Bande(rt) end
    if BN.DessinerIntro then BN.DessinerIntro(now, rt, dt) end
    if BN.DessinerFin then BN.DessinerFin(now, rt) end
end

-- ── L'annonce : seul écran montré à ceux qui ne jouent pas ──────────────────

local AN = {}
function BN.DessinerAnnonce()
    local fTitre, fTxt, fNb = BN.Police("g", 15), BN.Police("t", 13), BN.Police("n", 20)
    local s = math.max(0, math.ceil(C.fin - CurTime()))
    local cle = s .. "_" .. C.inscrits[1] .. "_" .. C.inscrits[2] .. "_" .. C.camp
    if AN.cle ~= cle then
        AN.cle = cle
        AN.titre = BN.Espace(BN.Majuscules(BN.NOM), fTitre, 0)
        AN.temps = string.format("%d:%02d", math.floor(s / 60), s % 60)
        AN.camps = BN.VILLAGES[1] .. " " .. C.inscrits[1] .. "  ·  " .. BN.VILLAGES[2] .. " " .. C.inscrits[2]
        -- plus de touche pour rejoindre (F4 retirée le 18/12) : on entre en marchant dans le pays neutre
        AN.action = BN.Espace(C.camp > 0 and "INSCRIT · DÉPART BIENTÔT" or C.pays and "ENTRE DANS LE PAYS NEUTRE"
            or ("REJOINDRE : " .. BN.COMMANDE), fTitre, 0)
        AN.wT = Taille(fNb, AN.temps)
    end
    local w, h, b = S(330), S(98), S(18)
    local x, y = ScrW() - w - S(24), S(210)
    BN.Trapeze(x, y, w, h, S(16), 0, 0, 0, COL.plaque)
    BN.Rect(x, y + h - S(3), w, S(3), C.camp == 0 and COL.or_ or COL.sien)
    BN.Ecrire(AN.titre, x + b + S(4), y + S(14), COL.texte)
    BN.Texte(AN.temps, fNb, x + w - b - AN.wT, y + S(10), COL.texte)
    BN.Texte(AN.camps, fTxt, x + b, y + S(38), COL.doux)
    BN.Ecrire(AN.action, x + b, y + S(66), C.camp == 0 and COL.or_ or COL.texte)
end


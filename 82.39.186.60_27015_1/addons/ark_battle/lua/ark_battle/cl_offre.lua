-- oink.industries
-- lua source: addons/ark_battle/lua/ark_battle/cl_offre.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- LE CHOIX : trois cartes en bas au milieu, sans arrêter le combat. ← et → déplacent le cadre doré, Entrée prend la
-- carte, ↓ change les trois ; le clic marche aussi quand le curseur est déjà là (menu C). Elles jaillissent du bas l'une
-- après l'autre, un reflet passe sur les rares et au-dessus ; la carte prise monte et file vers le niveau, les deux
-- autres tombent.
--
-- 18/12/2026, Slayn : « tous les binds que tu as mis, genre F1, F2, F3 […] c'est tous des binds qu'on a déjà […] On
-- devrait plus faire avec les flèches ». Les flèches et Entrée se lisent en direct, sans bind à régler ; ce qu'elles
-- portent dans le jeu est retenu le temps du choix, pas plus (« Les flèches », en bas).
--
-- Le serveur décide : la touche n'envoie que le numéro de l'offre et 1, 2 ou 3.

if not CLIENT then return end

local BN = ARK_BATTLE
local C, ACT, COL, PH = BN.C, BN.ACT, BN.COULEUR, BN.PHASE
local function S(v) return ARK_UI.S(v) end

local ENTREE, DECALAGE = 0.42, 0.08
local planche = 0               -- deux planches en alternance : l'ancienne offre finit son mouvement
local sortie                    -- l'offre qui s'en va
-- au-dessus des cartes, d'un seul trait (Chakra Petch porte les flèches, Poppins non)
local AIDE = "← → choisir · Entrée valider"
local AIDE_RELANCE = AIDE .. " · ↓ changer les trois"

--- « ← → ou Q D choisir · Entrée valider » : les touches du déplacement du joueur aussi (lues dans ses réglages).
function BN.AideFleches(court)
    local g, d = BN.ToucheBind("+moveleft"), BN.ToucheBind("+moveright")
    local fl = (g and d) and ("← → ou " .. g .. " " .. d) or "← →"
    local en = "Entrée"
    if court then return fl, en end
    return fl .. " choisir · " .. en .. " valider"
end

-- 18/12/2026, Slayn : « les cartes […] pas assez grand on a du mal a lire, et elle doivent apparaitre un peu plus haut
-- que sur la barre des jutsu ». Plus larges (le texte suit la largeur : 236 = x 1,24), et le bas des cartes finit à
-- y = 890 en 1080p : la barre du temps reste au-dessus de « Vitesse » (vers 920) et de la barre des jutsus (960). À 236 px, l'image de la carte (256 px de large)
-- s'affiche presque à sa taille : la plus nette possible tant que les images ne sont pas refaites en plus grand.
local LARGEUR, BAS = 236, 190

--- Les trois cartes : largeur, hauteur, écart, et le coin haut gauche de la première.
local function Geometrie()
    local w, ecart = S(LARGEUR), S(22)
    local h = math.floor(w * 1.5)
    local total = w * 3 + ecart * 2
    return math.floor(ScrW() / 2 - total / 2), ScrH() - S(BAS) - h, w, h, ecart, total
end

local function Peindre(o)
    planche = planche % 2 + 1
    local liste = {}
    for i, c in ipairs(o.cartes) do liste[i] = { c } end
    o.pl = BN.Planche("offre" .. planche, liste, S(LARGEUR))
end

local function Titres(o)
    local m = C.moi
    o.fS, o.fI = BN.Police("n", 16, true), BN.Police("g", 13, true)
    -- les touches : ↓ seulement quand une carte Relance le permet
    o.aide = BN.Espace(BN.AideFleches() .. (m.relances > 0 and string.sub(AIDE_RELANCE, #AIDE + 1) or ""), BN.Police("n", 15, true), 0)
    -- une ligne seulement s'il y a quelque chose à savoir
    o.info = m.attente > 1 and BN.Espace(BN.Majuscules("Encore " .. (m.attente - 1) .. (m.attente > 2 and " cartes" or " carte")), o.fI, 0) or nil
    o.niv, o.attente, o.relances = m.niv, m.attente, m.relances
    -- une carte active : l'étiquette sur la carte, et sa phrase (touche, effet, recharge du panel) au-dessus des touches
    o.etiq, o.phrases, o.phrase1 = {}, {}, nil
    local k = BN.ToucheAction()
    for i, c in ipairs(o.cartes) do
        if c.t then
            o.etiq[i] = BN.Espace("ACTIVE · " .. k, BN.Police("n", 12), 0)
            local p = (string.gsub((BN.PhraseCatalogue or BN.Phrase)(c.id) or c.txt or "", "^Touche%s*:%s*", ""))
            p = (string.gsub(p, "^[Cc]lic molette%s*:%s*", ""))      -- les textes le disent déjà : la touche réelle le remplace
            p = (string.gsub(p, "%.%s*$", ""))
            o.phrases[i] = BN.Espace(k .. " : " .. p .. " (" .. string.gsub(tostring(BN.V(c.id, "b")), "%.", ",") .. " s de recharge)", BN.Police("n", 13, true), 0)
            o.phrase1 = o.phrase1 or o.phrases[i]
        end
    end
end

function BN.OuvrirOffre(num, fin, cartes)
    if #cartes == 0 then return end
    if C.offre then sortie = C.offre sortie.depart = sortie.depart or RealTime() end
    -- juste après un niveau gagné, les cartes attendent que le bandeau soit passé
    local retard = BN.BandeEnCours and BN.BandeEnCours() and 0.55 or 0
    local o = { num = num, fin = fin, duree = math.max(1, fin - CurTime()), cartes = cartes, t = RealTime() + retard,
        sel = math.ceil(#cartes / 2) }                -- le cadre doré part de la carte du milieu
    Peindre(o)
    Titres(o)
    C.offre = o
    local rmax = 1
    for _, c in ipairs(cartes) do rmax = math.max(rmax, c.r) end
    BN.Son(rmax >= 4 and "offre_or" or rmax == 3 and "offre_epique" or "offre")
    if BN.BrancherFleches then BN.BrancherFleches() end
end

--- Prendre la carte i. Une demi-seconde de sûreté : on n'a pas pu viser une carte qui n'était pas encore là.
function BN.AppuiCarte(i)
    if BN.AppuiIntro and BN.AppuiIntro(i) then return end
    local o = C.offre
    if not o or o.choix or not o.cartes[i] or RealTime() - o.t < 0.5 then return end
    o.choix, o.tChoix = i, RealTime()
    BN.Envoyer(ACT.CHOISIR, o.num, i)
end

--- Le serveur confirme (ou a choisi à ma place) : la carte `num` est à moi.
function BN.OffrePrise(num)
    local o = C.offre
    if not o then return end
    for i, c in ipairs(o.cartes) do if c.num == num then o.choix = i end end
    o.depart = RealTime()
    sortie, C.offre = o, nil
    BN.Son("prise")
    -- une carte active prise : une ligne, une fois, avec sa touche
    local c = o.choix and o.cartes[o.choix]
    if c and c.t and BN.Annoncer then
        BN.Annoncer("Carte active : " .. BN.ToucheAction() .. " pour l'utiliser", COL.or_, BN.Police("n", 15, true))
    end
end

--- ↓ : changer les trois cartes (carte Relance).
function BN.Relancer()
    local o = C.offre
    if not o or o.choix or C.moi.relances <= 0 or RealTime() - o.t < 0.5 or not BN.JeJoue() then return end
    BN.Envoyer(ACT.RELANCER, o.num)
end

-- ── Le dessin ───────────────────────────────────────────────────────────────

--- Une arrivée qui dépasse un peu puis se pose.
local function Rebond(t)
    local u = t - 1
    return 1 + 2.70158 * u * u * u + 1.70158 * u * u
end
BN.Rebond = Rebond

local PLAQUE = Color(9, 12, 18, 230)
local REFLET = Color(255, 255, 255, 0)
local BANDES = { { 0.12, 24 }, { 0.07, 30 }, { 0.03, 34 } }      -- demi-largeur (part de la carte), opacité
local TEXTE_AIDE = Color(232, 238, 246, 255)
local ETIQ, ETIQ_TXT = Color(232, 168, 72, 255), Color(9, 12, 18, 255)        -- l'or du jeu, le texte sombre dessus
local TEXTE_ACTIVE = Color(232, 168, 72, 255)

--- Le reflet qui traverse une carte rare ou mieux, juste après son arrivée (0,55 s).
local function Reflet(x, y, w, h, coin, p)
    local cx = x + w / 2 + (p * 2.4 - 1.2) * w
    local pente = h * 0.27                        -- penché d'environ 15 degrés
    render.SetScissorRect(x, y + coin, x + w, y + h - coin, true)
    for _, bande in ipairs(BANDES) do
        local demi = w * bande[1]
        REFLET.a = bande[2]
        local t = BN.Sommets(4)
        t[1].x, t[1].y = cx - demi + pente / 2, y
        t[2].x, t[2].y = cx + demi + pente / 2, y
        t[3].x, t[3].y = cx + demi - pente / 2, y + h
        t[4].x, t[4].y = cx - demi - pente / 2, y + h
        draw.NoTexture()
        surface.SetDrawColor(REFLET.r, REFLET.g, REFLET.b, REFLET.a)
        surface.DrawPoly(t)
    end
    render.SetScissorRect(0, 0, 0, 0, false)
end

--- Trois cartes posées : entrée, cadre doré, choix. Sert au jeu et à l'introduction.
-- `o` : { pl, cartes, t, sel, choix, tChoix } ; x0, y0 : le coin haut gauche de la première.
function BN.DessinerMain(o, x0, y0, w, h, ecart, rt)
    -- 18/12/2026, erreur chez Slayn (cl_offre.lua:151, `t` nil depuis l'introduction) : une main sans heure part maintenant
    if not o.t then o.t = rt end
    if o.choix and not o.tChoix then o.tChoix = rt end
    local coin = math.floor(24 * w / 190 + 0.5)
    local vise = o.choix or o.sel
    for i = 1, #o.cartes do
        local e = math.Clamp((rt - o.t - DECALAGE * (i - 1)) / ENTREE, 0, 1)
        if e > 0 then
            local r = Rebond(e)
            local s = 0.9 + 0.1 * r
            local x, y = x0 + (i - 1) * (w + ecart), y0 + (1 - r) * S(110)
            local a = math.min(1, e * 3)
            if o.choix then
                local u = math.min(1, (rt - o.tChoix) / 0.18)
                if o.choix == i then
                    s, y = s + 0.04 * u, y - S(18) * u
                else a = a * (1 - 0.55 * u) end
            end
            local sw, sh = w * s, h * s
            local sx, sy = x + (w - sw) / 2, y + (h - sh) / 2
            -- visée, puis prise : un cadre doré autour, à plat
            if vise == i then
                local b = S(3)
                surface.SetDrawColor(COL.or_.r, COL.or_.g, COL.or_.b, 255 * a)
                BN.Pans(sx - b, sy - b, sw + b * 2, sh + b * 2, coin * s + b)
            end
            BN.DessinerCase(o.pl, i, x + w / 2, sy, s, 255 * a)
            -- carte active : une étiquette dorée à cheval sur le haut de la carte
            local et = o.etiq and o.etiq[i]
            if et then
                local ew, eh = et.w + S(16), et.h + S(4)
                local ex, ey = math.floor(sx + sw / 2 - ew / 2), math.floor(sy - eh / 2)
                ETIQ.a = 255 * a
                BN.Trapeze(ex, ey, ew, eh, S(5), 0, 0, S(5), ETIQ)
                ETIQ_TXT.a = 255 * a
                BN.Ecrire(et, ex + S(8), ey + S(2), ETIQ_TXT)
            end
            local c = o.cartes[i]
            local p = (rt - o.t - DECALAGE * (i - 1) - 0.35) / 0.55
            if c.r >= 2 and p > 0 and p < 1 and not o.choix then Reflet(sx, sy, sw, sh, coin * s, p) end
        end
    end
end

local function Sortie(o, rt)
    local t = (rt - o.depart) / 0.42
    if t >= 1 then sortie = nil return end
    local x0, y0, w, h, ecart = Geometrie()
    local cx, cy = S(46) + S(160), ScrH() - S(250)        -- vers mon niveau, au-dessus du bloc joueur
    for i = 1, #o.cartes do
        local x, y = x0 + (i - 1) * (w + ecart) + w / 2, y0
        if i == o.choix then
            local monte = math.min(1, t / 0.3)
            local file = math.max(0, (t - 0.3) / 0.7)
            file = file * file
            local e = 1.04 + 0.04 * monte - 0.95 * file
            x = x + (cx - x) * file
            y = y - S(18) - S(10) * monte + (cy - y) * file
            BN.DessinerCase(o.pl, i, x, y, math.max(0.08, e), 255 * (1 - math.max(0, file - 0.7) / 0.3))
        else
            BN.DessinerCase(o.pl, i, x, y + S(60) * t * t, 1, 120 * math.max(0, 1 - t * 1.8))
        end
    end
end

local vueSec, texteSec, wSec
local PISTE, OR = Color(9, 12, 18, 150), Color(0, 0, 0, 255)

function BN.DessinerOffre(now, rt)
    if sortie then Sortie(sortie, rt) end
    local o = C.offre
    if not o then return end
    if now > o.fin + 3 then C.offre = nil return end              -- le serveur n'a rien dit : on n'affiche pas une offre morte
    if o.niv ~= C.moi.niv or o.attente ~= C.moi.attente or o.relances ~= C.moi.relances then Titres(o) end
    local x0, y0, w, h, ecart, total = Geometrie()
    BN.DessinerMain(o, x0, y0, w, h, ecart, rt)
    if o.choix or rt < o.t then return end
    -- les touches, au-dessus des cartes, sur une plaque sombre ; ce qu'il faut savoir, au-dessus encore
    local e, ap = o.aide, math.Clamp((rt - o.t) / 0.3, 0, 1)
    local pw, ph = e.w + S(32), e.h + S(8)
    local px, py = math.floor(x0 + total / 2 - pw / 2), y0 - S(14) - ph
    PLAQUE.a = 230 * ap
    BN.Trapeze(px, py, pw, ph, S(8), 0, 0, S(8), PLAQUE)
    TEXTE_AIDE.a = 255 * ap
    BN.Ecrire(e, px + S(16), py + S(4), TEXTE_AIDE)
    -- la carte active visée (sinon la première de l'offre) : sa touche, son effet, sa recharge, sur la même plaque
    local pa = o.phrases and (o.phrases[o.sel] or o.phrase1)
    if pa then
        local aw, ah = pa.w + S(32), pa.h + S(8)
        py = py - S(6) - ah
        BN.Trapeze(math.floor(x0 + total / 2 - aw / 2), py, aw, ah, S(8), 0, 0, S(8), PLAQUE)
        TEXTE_ACTIVE.a = 255 * ap
        BN.Ecrire(pa, math.floor(x0 + total / 2 - pa.w / 2), py + S(4), TEXTE_ACTIVE)
    end
    if o.info then BN.Ecrire(o.info, x0 + total / 2 - o.info.w / 2, py - S(8) - o.info.h, COL.doux) end
    -- le temps : une barre dorée qui se vide, et les secondes
    local s = math.max(0, math.ceil(o.fin - now))
    if s ~= vueSec then
        vueSec, texteSec = s, tostring(s)
        surface.SetFont(o.fS)
        wSec = surface.GetTextSize(texteSec)
    end
    local yb = y0 + h + S(12)                   -- sous les cartes, au-dessus de la barre des jutsus
    local lb = total - S(46)
    BN.Rect(x0, yb, lb, S(4), PISTE)
    local col = s <= 5 and COL.alerte or COL.or_
    OR.r, OR.g, OR.b = col.r, col.g, col.b
    BN.Rect(x0, yb, math.floor(lb * math.Clamp((o.fin - now) / o.duree, 0, 1)), S(4), OR)
    surface.SetFont(o.fS)
    local _, hs = surface.GetTextSize(texteSec)
    BN.Texte(texteSec, o.fS, x0 + total - wSec, yb + S(2) - hs / 2, s <= 5 and COL.alerte or COL.texte)
end

-- un changement d'écran, ou un retour dans le jeu, peut vider les textures : on repeint
local function Repeindre()
    sortie = nil
    if C.offre then Peindre(C.offre) Titres(C.offre) end
end
hook.Add("OnScreenSizeChanged", "ARK_Battle_Offre", Repeindre)
local focus = true
timer.Create("ARK_Battle_Focus", 0.5, 0, function()
    local f = system.HasFocus()
    if f and not focus then Repeindre() if BN.IntroRepeindre then BN.IntroRepeindre() end end
    focus = f
end)

-- ── Les flèches ─────────────────────────────────────────────────────────────
--
-- Lues en direct (input.IsKeyDown, un appui = une action), seulement pendant un choix ou l'introduction : le Think et
-- le PlayerBindPress ci-dessous n'existent qu'à ce moment-là et s'ôtent d'eux-mêmes ensuite. Pendant ce temps, ce que
-- le jeu met sur ces touches (+left, +right, +back, +forward, invprev, invnext…) ne part pas : la vue ne tourne pas.

local CLES = { KEY_LEFT, KEY_RIGHT, KEY_DOWN, KEY_UP, KEY_ENTER, KEY_PAD_ENTER }
local PRISE = {}                -- [touche] = vrai
for _, k in ipairs(CLES) do PRISE[k] = true end
-- 18/12, Slayn : « il y a certains joueurs qui n'ont pas les flèches. Fait en sorte qu'ils peuvent aussi modifier avec le
-- déplacement ». Les touches du déplacement (lues dans les réglages du joueur) font comme ← →.
-- Jamais bloquées : il continue de bouger. Pas « reculer » pour ↓ : marcher en arrière changerait les trois cartes.
-- Plus « utiliser » (E) pour valider : Slayn, 22:09, « On ne peut pas appuyer sur E […] enlève ce truc ». E n'est jamais
-- lu ni pris par l'offre ; on valide par Entrée ou par un clic.
local AUSSI = { ["+moveleft"] = KEY_LEFT, ["+moveright"] = KEY_RIGHT }
local autres = {}               -- [touche du joueur] = la flèche qu'elle remplace, relu à chaque ouverture
local bas = {}                  -- [touche] = enfoncée à l'image d'avant
local binds = {}                -- [bind du jeu] = vrai : ce que portent nos touches, relu à chaque ouverture
local souris, survol = true, nil
local branche = false

local function Actif()
    local o = C.offre
    return (BN.IntroOuverte and BN.IntroOuverte()) or (o ~= nil and not o.choix)
end

local function Couper()
    branche = false
    hook.Remove("Think", "ARK_Battle_Fleches")
    hook.Remove("PlayerBindPress", "ARK_Battle_Fleches")
end

--- La main est ailleurs (chat, console, champ de saisie) : tout compte comme enfoncé, il faudra relâcher d'abord.
local function Retenir()
    for i = 1, #CLES do bas[CLES[i]] = true end
    for c in pairs(autres) do bas[c] = true end
    souris = true
end

--- Le nom court de la touche du joueur pour un bind (« Q », « D », « E »), ou nil.
function BN.ToucheBind(bind)
    local n = input.LookupBinding and input.LookupBinding(bind)
    return n and n ~= "" and string.upper(n) or nil
end

local function Appui(k)
    if BN.IntroOuverte and BN.IntroOuverte() then
        if BN.FlecheIntro then BN.FlecheIntro(k) end
        return
    end
    local o = C.offre
    if not o or o.choix then return end
    if k == KEY_LEFT then o.sel = math.max(1, o.sel - 1)
    elseif k == KEY_RIGHT then o.sel = math.min(#o.cartes, o.sel + 1)
    elseif k == KEY_ENTER or k == KEY_PAD_ENTER then BN.AppuiCarte(o.sel)
    elseif k == KEY_DOWN then BN.Relancer() end
end

--- Le clic, seulement si le curseur est déjà là (menu C tenu) : on ne le force jamais pendant le combat. Survoler une
--- carte la vise, cliquer la prend. Pas à travers un menu posé par-dessus.
local function Souris(o)
    local avant = souris
    souris = input.IsMouseDown(MOUSE_LEFT)
    if not vgui.CursorVisible() then survol = nil return end
    local p = vgui.GetHoveredPanel()
    if IsValid(p) and p ~= vgui.GetWorldPanel() and not p:IsWorldClicker() then survol = nil return end
    local mx, my = input.GetCursorPos()
    local x0, y0, w, h, ecart = Geometrie()
    local i
    if my >= y0 and my <= y0 + h and mx >= x0 then
        local j = math.floor((mx - x0) / (w + ecart)) + 1
        if j <= #o.cartes and mx - x0 - (j - 1) * (w + ecart) <= w then i = j end
    end
    if i ~= survol then
        survol = i
        if i then o.sel = i end
    end
    if i and souris and not avant then BN.AppuiCarte(i) end
end

local function Lire()
    if not Actif() then Couper() return end
    local lp, f = LocalPlayer(), vgui.GetKeyboardFocus()
    if not system.HasFocus() or gui.IsGameUIVisible() or gui.IsConsoleVisible() or (IsValid(lp) and lp:IsTyping())
        or (IsValid(f) and (f:GetClassName() == "TextEntry" or isfunction(f.SetUpdateOnType))) then
        Retenir()
        return
    end
    for i = 1, #CLES do
        local k = CLES[i]
        local d = input.IsKeyDown(k)
        local avant = bas[k]
        bas[k] = d
        if d and not avant then Appui(k) end
    end
    for c, k in pairs(autres) do
        local d = input.IsButtonDown(c)
        local avant = bas[c]
        bas[c] = d
        if d and not avant then Appui(k) end
    end
    local o = C.offre
    if o and not o.choix and not (BN.IntroOuverte and BN.IntroOuverte()) then Souris(o) end
end

--- Les binds du jeu portés par nos touches ne partent pas tant qu'un choix ou l'introduction est ouvert.
local function Bloquer(_, bind, _, code)
    if not Actif() then return end
    if code then
        if PRISE[code] then return true end
        return
    end
    -- client sans le code de la touche : le bind d'une de nos touches, quand l'une d'elles est enfoncée
    if bind and binds[string.lower(bind)] then
        for i = 1, #CLES do if input.IsKeyDown(CLES[i]) then return true end end
    end
end

--- Offre ou introduction ouverte : on écoute les flèches. Une touche déjà tenue doit être relâchée d'abord.
function BN.BrancherFleches()
    if branche then return end
    branche = true
    for c in pairs(autres) do autres[c] = nil end
    for bind, k in pairs(AUSSI) do
        local n = input.LookupBinding and input.LookupBinding(bind)
        local c = n and n ~= "" and input.GetKeyCode(n)
        if c and c > 0 and not PRISE[c] then autres[c] = k end
    end
    Retenir()
    survol = nil
    for b in pairs(binds) do binds[b] = nil end
    if input.LookupKeyBinding then
        for i = 1, #CLES do
            local b = input.LookupKeyBinding(CLES[i])
            if b and b ~= "" then binds[string.lower(b)] = true end
        end
    end
    hook.Add("Think", "ARK_Battle_Fleches", Lire)
    hook.Add("PlayerBindPress", "ARK_Battle_Fleches", Bloquer)
end

-- ── Les touches du serveur ──────────────────────────────────────────────────

-- 18/12/2026, Slayn : « de base, pour l'utiliser, c'est click molette ». Le ping d'escouade a aussi la molette
-- (escouade_ping, mouse3) : son crochet ARK_Escouade_MoletteCourtePrise nous laisse le clic COURT pendant la partie,
-- la molette TENUE 0,35 s garde le ping. Le gestionnaire des touches ne fait rien de battle_action (pas de func) :
-- l'appui est lu ici, un seul chemin.
local MOLETTE_COURT = 0.35

local carteVue, active = nil, nil
--- Ma carte active (à touche), ou nil. Recherchée seulement quand la liste de mes cartes change.
function BN.MaCarteActive()
    if C.cartes ~= carteVue then
        carteVue, active = C.cartes, nil
        for _, e in ipairs(C.cartes or {}) do if e[1] and e[1].t then active = e[1] break end end
    end
    return active
end

-- le nom court de chaque touche : les flèches en caractère (Chakra Petch seule les porte), la souris en mots
local NOMS_TOUCHE = { uparrow = "↑", downarrow = "↓", leftarrow = "←", rightarrow = "→", mouse1 = "CLIC GAUCHE",
    mouse2 = "CLIC DROIT", mouse3 = "CLIC MOLETTE", mouse4 = "SOURIS 4", mouse5 = "SOURIS 5" }
-- la même touche dans la phrase d'une carte, en Poppins (sans flèches) : « Clic droit : … », « Touche F : … »
local MOTS_TOUCHE = { uparrow = "Flèche haut", downarrow = "Flèche bas", leftarrow = "Flèche gauche",
    rightarrow = "Flèche droite", mouse1 = "Clic gauche", mouse2 = "Clic droit", mouse3 = "Clic molette",
    mouse4 = "Souris 4", mouse5 = "Souris 5" }

--- Le nom de la touche réglée pour la carte active, en minuscules (« mouse3 » par défaut, "" si le joueur l'a ôtée).
local function CleAction()
    return string.lower(tostring(Ark_GetKeyForAction and Ark_GetKeyForAction("battle_action") or "mouse3"))
end

--- Son code de bouton (MOUSE_MIDDLE par défaut), ou nil sans touche.
local function CodeAction()
    if Ark_GetKeyCodeForAction then return Ark_GetKeyCodeForAction("battle_action") end
    return MOUSE_MIDDLE
end

--- La touche de ma carte active, à afficher (« CLIC MOLETTE » par défaut). Police Chakra Petch.
function BN.ToucheAction()
    local k = CleAction()
    if k == "" then return "AUCUNE TOUCHE" end
    return NOMS_TOUCHE[k] or string.upper(k)
end

--- La phrase d'une carte à l'écran (la carte, le TAB) : son « Clic molette » devient la touche réglée par le joueur.
--- La phrase du catalogue reste dans BN.PhraseCatalogue (sh_cartes.lua). Lue à la peinture des cartes, pas par image.
BN.PhraseCatalogue = BN.PhraseCatalogue or BN.Phrase
function BN.Phrase(id)
    local p = BN.PhraseCatalogue(id)
    local k = CleAction()
    if k == "mouse3" then return p end
    return (string.gsub(p, "^[Cc]lic molette", MOTS_TOUCHE[k] or (k == "" and "Sans touche" or ("Touche " .. string.upper(k)))))
end

--- Utiliser ma carte active. Le serveur décide ; un refus revient en une ligne (sv_reseau.lua, BN.Toucher).
function BN.AppuiAction()
    if not BN.JeJoue() or not BN.MaCarteActive() then return end
    BN.Envoyer(ACT.TOUCHE)
end

-- 18/12/2026, Slayn : « Il y en a beaucoup qui disent que leur click-molette ne fonctionne pas d'activation […] il
-- faudrait que ça le marque à l'écran ». Chaque appui répond en grand (BN.AnnoncerCarte, cl_hud.lua) : pas de carte
-- active (le ping d'escouade part quand même), ou la recharge qui reste, sans rien envoyer ; sinon on envoie et on
-- attend la réponse 1 s : la recharge qui repart (NET.MOI, C.moi.touche change) = carte utilisée, une ligne de refus
-- (NET.EVT, BN.RefusCarte) = sa raison. Rien dans la seconde : rien de plus.
local reponse                   -- l'appui parti : { fin, touche (C.moi.touche à l'appui), texte }

local function Dire(texte, col) if BN.AnnoncerCarte then BN.AnnoncerCarte(texte, col) end end

local function Appuyer()
    local c = BN.MaCarteActive()
    if not c then Dire("Pas de carte active", COL.doux) return end
    local reste = (C.moi.touche or 0) - CurTime()
    if reste > 0 then Dire(c.nom .. " : encore " .. math.ceil(reste) .. " s", COL.texte) return end
    reponse = { fin = RealTime() + 1, touche = C.moi.touche, texte = "Carte utilisée : " .. c.nom }
    BN.AppuiAction()
end

--- Une ligne de refus du serveur (cl_commun.lua, NET.EVT). Si elle répond à mon appui, elle s'affiche en grand et
--- rend vrai : elle ne va pas aussi dans le chat.
function BN.RefusCarte(texte)
    if not reponse or RealTime() > reponse.fin or not BN.AnnoncerCarte then return false end
    reponse = nil
    BN.AnnoncerCarte(texte, COL.alerte)
    return true
end

-- Enketsu porté, en mode combat : son clic court de molette change d'enfant (cl_inkuton_enfants.lua) ; la carte se tait
local function Enketsu(lp) return lp:GetNWBool("ArkEnfants_Porteur", false) and lp:GetNWBool("InCombatMode", false) end

local tenue, depuis = false, nil
--- L'appui de la touche active, carte ou pas : au front montant, ou au relâché d'un clic court quand c'est la molette.
local function LireAction()
    if not BN.JeJoue() or C.phase ~= PH.COMBAT then tenue, depuis, reponse = false, nil, nil return end
    if reponse then
        if C.moi.touche ~= reponse.touche then
            Dire(reponse.texte, COL.or_)
            reponse = nil
        elseif RealTime() > reponse.fin then reponse = nil end
    end
    local code = CodeAction()
    local enfonce = code ~= nil and input.IsButtonDown(code)
    local lp = LocalPlayer()
    local o = C.offre
    local libre = IsValid(lp) and not vgui.CursorVisible() and not gui.IsGameUIVisible() and not gui.IsConsoleVisible()
        and not lp:IsTyping() and not (BN.IntroOuverte and BN.IntroOuverte())
        -- pendant un choix de cartes, seulement une touche que le choix ne lit pas (la molette oui ; ← → Entrée Q D E non)
        and not (o and not o.choix and code ~= nil and (PRISE[code] or autres[code]))
        and not (code == MOUSE_MIDDLE and Enketsu(lp))
    if code == MOUSE_MIDDLE then
        if enfonce then depuis = depuis or RealTime()
        elseif depuis then
            local court = RealTime() - depuis < MOLETTE_COURT
            depuis = nil
            if court and libre then Appuyer() end
        end
        return
    end
    if enfonce and not tenue and libre then Appuyer() end
    tenue = enfonce
end
hook.Add("Think", "ARK_Battle_Action", LireAction)

-- pendant la partie, avec une carte active sur la molette, son clic court est à la carte (le ping attend la molette
-- tenue). La carte sur une autre touche : la molette rend tout de suite son clic court au ping.
hook.Add("ARK_Escouade_MoletteCourtePrise", "ARK_Battle", function()
    if BN.JeJoue() and BN.MaCarteActive() and CodeAction() == MOUSE_MIDDLE then return true end
end)

-- 18/12/2026, Slayn : « Fais en sorte qu'on puisse changer sa touche clic molette là. Et tu la mets dans le menu
-- binds. » Toujours dans le menu des touches (plus de `visible`) : réglable avant la partie, pas seulement pendant.
BN.TOUCHES = {
    { id = "battle_action", name = BN.NOM .. " : utiliser ma carte active", default = "mouse3" },
}
-- F1, F2, F3 puis F4 (la page, retirée le 18/12 : les cartes sont dans le TAB)
local ANCIENNES = { battle_carte_1 = true, battle_carte_2 = true, battle_carte_3 = true, battle_page = true }

--- Ajoute nos touches à la liste du serveur (ark_keybindings), une seule fois. Les cartes, elles, n'y sont plus.
local function Declarer()
    if ARK_KEYBINDINGS_PRISES then ARK_KEYBINDINGS_PRISES.battle = nil end
    local K = ARK_KEYBINDINGS
    if not K or not K.Binds then return end
    for i = #K.Binds, 1, -1 do if ANCIENNES[K.Binds[i].id] then table.remove(K.Binds, i) end end
    -- une entrée déjà là est remplacée : une ancienne déclaration (avec `visible`) ne reste pas après un rechargement
    local place = {}
    for i, b in ipairs(K.Binds) do place[b.id] = i end
    for _, b in ipairs(BN.TOUCHES) do K.Binds[place[b.id] or (#K.Binds + 1)] = b end
    if K.RebuildKeyCache then K.RebuildKeyCache() end
end
hook.Add("InitPostEntity", "ARK_Battle_Touches", Declarer)
Declarer()

-- Une seule fois par joueur : une touche enregistrée aux anciens défauts (v, flèche du haut) passe au clic molette.
-- Un autre choix fait à la main reste. Lancée après la lecture des touches du joueur (cl_keybinds.lua, timer.Simple(0)).
local function Migrer()
    if cookie.GetNumber("ark_battle_touche_v3", 0) == 1 then return end
    if not Ark_PlayerKeybinds or not Ark_SaveKeyForAction then return end
    local k = string.lower(tostring(Ark_PlayerKeybinds.battle_action or ""))
    if k == "v" or k == "uparrow" then
        Ark_SaveKeyForAction("battle_action", "mouse3")
        if ARK_KEYBINDINGS and ARK_KEYBINDINGS.RebuildKeyCache then ARK_KEYBINDINGS.RebuildKeyCache() end
    end
    cookie.Set("ark_battle_touche_v3", 1)
end
hook.Add("InitPostEntity", "ARK_Battle_ToucheMolette", function() timer.Simple(3, Migrer) end)


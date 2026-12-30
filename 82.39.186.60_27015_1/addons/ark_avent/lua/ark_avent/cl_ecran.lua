-- oink.industries
-- lua source: addons/ark_avent/lua/ark_avent/cl_ecran.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

--  L'écran du calendrier : page plein écran (jeu flouté + voile de nuit), givre
--  aux coins, boules de Noël suspendues, neige qui tombe, en-tête commun, puis la
--  vue du calendrier choisi (portes ou sapin). Un seul panneau : tout est dessiné
--  dans son Paint, les clics sont testés sur des rectangles calculés à l'ouverture.
--  Aucune allocation par image : couleurs de travail réutilisées, neige en tableaux.

local A = ARK_AVENT
local S = A.S
A.Vues = A.Vues or {}

local sc = { Color(0, 0, 0), Color(0, 0, 0), Color(0, 0, 0) }
local function C(r, g, b, a, k)
    local c = sc[k or 1]
    c.r, c.g, c.b, c.a = r, g, b, a or 255
    return c
end
A.C = C

-- ── Neige (tableaux plats, pas de table par flocon) ─────────────
local N = 150
local fx, fy, ft, fv, fp, fa = {}, {}, {}, {}, {}, {}
local function SemerNeige(w, h)
    local r = 1234
    local function rnd() r = (r * 16807) % 2147483647 return r / 2147483647 end
    for i = 1, N do
        fx[i], fy[i] = rnd() * w, rnd() * h
        ft[i] = S(3) + rnd() * S(7)
        fv[i] = S(22) + rnd() * S(46) * (ft[i] / S(8))
        fp[i] = rnd() * 6.28
        fa[i] = 70 + rnd() * 150
    end
end

local function PeindreNeige(w, h, dt, t)
    surface.SetMaterial(A.M("flocon"))
    for i = 1, N do
        fy[i] = fy[i] + fv[i] * dt
        local x = fx[i] + math.sin(t * 0.7 + fp[i]) * S(14)
        if fy[i] > h + 10 then fy[i] = -10 fx[i] = (fx[i] + w * 0.37) % w end
        surface.SetDrawColor(255, 255, 255, fa[i])
        surface.DrawTexturedRect(x, fy[i], ft[i], ft[i])
    end
end

-- ── Boules suspendues (décor) ────────────────────────────────────
local DECO = {
    { 46, 74, "rouge", 88, -1 }, { 108, 22, "or", 58, -1 },          -- depuis le bord gauche
    { 102, 26, "vert", 62, 1 }, { 42, 92, "rouge", 84, 1 },          -- depuis le bord droit
}
local DECO_VIP = { "nuit", "or", "argent", "or" }

local function PeindreDeco(w, t, vip)
    for i, d in ipairs(DECO) do
        local ax = d[5] < 0 and S(d[1]) or (w - S(d[1]))
        local fil, larg = S(d[2]), S(d[4])
        local a = math.sin(t * 0.9 + i * 1.7) * 0.06
        local bx, by = ax + math.sin(a) * fil, math.cos(a) * fil
        surface.SetDrawColor(242, 194, 90, 170)
        surface.DrawLine(ax, 0, bx, by)
        -- texture carrée (512, accroche en haut) dessinée carrée : la boule garde ses proportions,
        -- centre dans le prolongement du fil (le haut de la boule regarde l'accroche)
        local m = A.M("boule_" .. (vip and DECO_VIP[i] or d[3]))
        local cote = larg * 1.15
        surface.SetMaterial(m)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRectRotated(bx + math.sin(a) * cote * 0.49, by + math.cos(a) * cote * 0.49, cote, cote, math.deg(a))
    end
end

-- ── Givre aux coins ──────────────────────────────────────────────
local function PeindreGivre(w, h)
    local g = S(420)
    surface.SetMaterial(A.M("givre_coin"))
    surface.SetDrawColor(255, 255, 255, 200)
    surface.DrawTexturedRectUV(0, 0, g, g, 0, 0, 1, 1)
    surface.DrawTexturedRectUV(w - g, 0, g, g, 1, 0, 0, 1)
    surface.SetDrawColor(255, 255, 255, 140)
    surface.DrawTexturedRectUV(0, h - g, g, g, 0, 1, 1, 0)
    surface.DrawTexturedRectUV(w - g, h - g, g, g, 1, 1, 0, 0)
end

-- ── En-tête commun ───────────────────────────────────────────────
local MOIS = "décembre"

local function TexteDuJour()
    local e = A.Etat
    if not e then return "" end
    if e.auj < 1 then return "Le calendrier ouvre le 1er décembre" end
    if e.auj > A.FERMETURE then return "Le calendrier est fermé, à l'an prochain !" end
    local j = math.min(e.auj, 31)
    local nomJour = string.gsub(A.JourSemaine(j), "^%l", string.upper)   -- une seule valeur (gsub en rend deux)
    return string.format("%s %d %s", nomJour, j, MOIS)
end

local function Rect(x, y, w, h) return { x = x, y = y, w = w, h = h } end
local function Dans(r, x, y) return r and x >= r.x and y >= r.y and x <= r.x + r.w and y <= r.y + r.h end
A.Dans = Dans

local function PeindreEntete(f, w, h)
    local UI = ARK_UI
    local e = A.Etat
    local x0 = f.X0
    draw.SimpleText("ARKAÏA  ·  DÉCEMBRE 2026", UI.F("Tiny"), x0, S(58), C(168, 220, 255, 255, 2))
    draw.SimpleText("Calendrier de l'Avent", "ArkAvent_Titre", x0 + S(3), S(83), C(0, 0, 0, 120))
    draw.SimpleText("Calendrier de l'Avent", "ArkAvent_Titre", x0, S(80), C(243, 248, 255))
    draw.SimpleText(f.SousTitre or "", UI.F("Body"), x0, S(160), C(184, 203, 224))

    if not e then return end
    -- insigne VIP : ses deux avantages, dits une fois
    if e.vipActif then
        local r = f.Insigne
        UI.Draw(r.h / 2, r.x, r.y, r.w, r.h, C(244, 207, 112, 34))
        UI.Out(r.h / 2, r.x, r.y, r.w, r.h, C(244, 207, 112, 140), 1)
        surface.SetMaterial(A.M("vip" .. math.Clamp(e.vip, 1, 3)))
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRect(r.x + S(10), r.y + r.h / 2 - S(28), S(28), S(56))
        draw.SimpleText("VIP · SANS ATTENTE · TU CHOISIS TON CADEAU", UI.F("Tiny"), r.x + S(46), r.y + r.h / 2, C(244, 207, 112), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    -- compteurs
    local cal = e.cal[A.CLASSIQUE]
    local xr = f.X1
    draw.SimpleText("/ 24", "ArkAvent_ChiffreP", xr, S(166), C(184, 203, 224), TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
    surface.SetFont("ArkAvent_ChiffreP")
    local w24 = surface.GetTextSize("/ 24")
    draw.SimpleText(f.TexteNb or "", "ArkAvent_Chiffre", xr - w24, S(168), C(243, 248, 255), TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
    draw.SimpleText("cases ouvertes", UI.F("Tiny"), xr, S(172), C(184, 203, 224), TEXT_ALIGN_RIGHT)
    local xm = xr - S(200)
    draw.SimpleText("min", "ArkAvent_ChiffreP", xm, S(166), C(184, 203, 224), TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
    surface.SetFont("ArkAvent_ChiffreP")
    local wm = surface.GetTextSize("min")
    draw.SimpleText(f.TexteMin or "", "ArkAvent_Chiffre", xm - wm, S(168), C(243, 248, 255), TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
    draw.SimpleText(f.TexteTemps or "", UI.F("Tiny"), xm, S(172), f.Pret and C(142, 230, 173) or C(184, 203, 224), TEXT_ALIGN_RIGHT)
end

--- Textes de l'en-tête, préparés une fois par seconde (jamais dans le Paint).
local function PreparerEntete(f)
    local e = A.Etat
    f.SousTitre = TexteDuJour() .. "  ·  ta case du jour t'attend"
    if not e then return end
    local cal = e.cal[A.CLASSIQUE]
    f.TexteNb = tostring(cal.nbOuvertes) .. " "
    f.TexteMin = tostring(math.floor(A.Secondes() / 60)) .. " "
    f.Pret = e.vipActif or A.Secondes() >= A.SEUIL_JOUR
    f.TexteTemps = e.vipActif and "jouées aujourd'hui · VIP, pas d'attente"
        or (f.Pret and "jouées aujourd'hui · case prête" or string.format("jouées aujourd'hui · encore %d min", A.MinutesRestantes("temps")))
    f.ProchaineEntete = A.T() + 1
end
A.PreparerEntete = PreparerEntete

local function PeindrePied(f, w, h)
    local UI = ARK_UI
    local y = h - S(44)
    local items = f.Pied
    for _, it in ipairs(items) do
        if it.cap then
            UI.Draw(S(6), it.cx, y - S(2), it.cw, S(24), C(255, 255, 255, 22))
            UI.Out(S(6), it.cx, y - S(2), it.cw, S(24), C(255, 255, 255, 60), 1)
            draw.SimpleText(it.cap, UI.F("Tiny"), it.cx + it.cw / 2, y + S(10), C(243, 248, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        draw.SimpleText(it.texte, UI.F("Small"), it.tx, y, C(184, 203, 224))
    end
end

local function PeindreMessage(f, w, h)
    local m = f.Message
    if not m then return end
    local t = A.T() - m.debut
    if t > 3.2 then f.Message = nil return end
    local UI = ARK_UI
    local k = math.min(1, t / 0.2) * math.min(1, (3.2 - t) / 0.4)
    surface.SetFont(UI.F("Body"))
    local tw = surface.GetTextSize(m.texte)
    local bw, bh = tw + S(48), S(52)
    local x, y = w / 2 - bw / 2, h - S(118)
    UI.Draw(bh / 2, x, y, bw, bh, C(14, 20, 34, 235 * k))
    UI.Out(bh / 2, x, y, bw, bh, C(168, 220, 255, 120 * k), 1)
    draw.SimpleText(m.texte, UI.F("Body"), w / 2, y + bh / 2, C(243, 248, 255, 255 * k), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function A.Message(f, texte)
    if not IsValid(f) then return end
    f.Message = { texte = texte, debut = A.T() }
end

-- ── Ouverture / fermeture ────────────────────────────────────────

function A.FermerEcran()
    if IsValid(A.Ecran) then
        surface.PlaySound(A.SONS.fermer)
        A.Ecran:Remove()
    end
    A.Ecran = nil
end

function A.OuvrirEcran()
    local UI = ARK_UI
    if not UI or not A.Etat then return end
    if IsValid(A.Ecran) then A.Ecran:MoveToFront() return end

    local f = vgui.Create("EditablePanel")
    A.Ecran = f
    f:SetSize(ScrW(), ScrH())
    f:SetPos(0, 0)
    f:MakePopup()
    f:SetKeyboardInputEnabled(false)
    f.Born = A.T()
    local w, h = ScrW(), ScrH()
    f.CW = math.min(w - S(120), S(1620))
    f.X0 = math.floor((w - f.CW) / 2)
    f.X1 = f.X0 + f.CW
    SemerNeige(w, h)
    f.Insigne = Rect(f.X1 - S(470), S(54), S(470), S(46))

    -- pied : raccourcis (le VIP n'a pas de condition de temps)
    local UIf = UI.F("Small")
    local vip = A.Etat.vipActif
    local liste = {
        { cap = "CLIC", texte = "ouvrir" },
        { texte = "Nouvelle case chaque jour à 18 h" },
        { texte = vip and "VIP : pas d'attente, tu choisis ton cadeau" or "Case du jour : 30 min de jeu" },
        { texte = vip and "Rattrapage : 1 case en retard par jour" or "Rattrapage : 1 case en retard par jour, après 1 h de jeu" },
        { cap = "ÉCHAP", texte = "fermer", fermer = true },
    }
    local total, morceaux = 0, {}
    for i, it in ipairs(liste) do
        surface.SetFont(UI.F("Tiny"))
        local cw = it.cap and (surface.GetTextSize(it.cap) + S(16)) or 0
        surface.SetFont(UIf)
        local tw = surface.GetTextSize(it.texte)
        morceaux[i] = { cap = it.cap, texte = it.texte, cw = cw, tw = tw, fermer = it.fermer }
        total = total + cw + (it.cap and S(8) or 0) + tw + (i < #liste and S(34) or 0)
    end
    local x = w / 2 - total / 2
    for _, m in ipairs(morceaux) do
        if m.cap then m.cx = x x = x + m.cw + S(8) end
        m.tx = x
        x = x + m.tw + S(34)
        if m.fermer then f.ZoneFermer = Rect(m.cx or m.tx, h - S(50), (m.tx + m.tw) - (m.cx or m.tx), S(34)) end
    end
    f.Pied = morceaux

    function f:Rafraichir()
        local vue = A.Vues[A.CLASSIQUE]
        if vue and vue.Layout then vue.Layout(self) end
        A.PreparerEntete(self)
    end
    f:Rafraichir()

    local dernier = A.T()
    f.Paint = function(self, pw, ph)
        local maintenant = A.T()
        local dt = math.min(0.05, maintenant - dernier)
        dernier = maintenant
        local t = maintenant
        local k = math.Clamp((maintenant - self.Born) / 0.3, 0, 1)
        if maintenant > (self.ProchaineEntete or 0) then A.PreparerEntete(self) end

        UI.Blur(0, 0, pw, ph)
        surface.SetDrawColor(8, 16, 32, 185 * k)
        surface.DrawRect(0, 0, pw, ph)
        PeindreGivre(pw, ph)

        local vue = A.Vues[A.CLASSIQUE]
        if vue then vue.Paint(self, pw, ph, t, dt) end
        PeindreEntete(self, pw, ph)
        PeindrePied(self, pw, ph)
        PeindreDeco(pw, t, false)
        PeindreMessage(self, pw, ph)
        if self.Tirage and A.PeindreTirage then A.PeindreTirage(self, pw, ph, t, dt) end
        PeindreNeige(pw, ph, dt, t)
    end

    f.OnMousePressed = function(self, code)
        if code ~= MOUSE_LEFT then return end
        local mx, my = self:CursorPos()
        if self.Tirage then
            if A.ClicTirage then A.ClicTirage(self, mx, my) end
            return
        end
        if Dans(self.ZoneFermer, mx, my) then A.FermerEcran() return end
        local vue = A.Vues[A.CLASSIQUE]
        if vue and vue.Clic then vue.Clic(self, mx, my) end
    end

    f.Think = function(self)
        if gui.IsGameUIVisible() then gui.HideGameUI() end
    end

    UI.PrendreEchap(f, function()
        if IsValid(f) and f.Tirage then
            -- pendant l'ouverture, ÉCHAP passe directement au résultat puis ferme
            f.Tirage = nil
            if A.Demander then A.Demander() end
            UI.PrendreEchap(f, function() A.FermerEcran() end)
            return
        end
        A.FermerEcran()
    end)
    surface.PlaySound(A.SONS.ouvrir)
end


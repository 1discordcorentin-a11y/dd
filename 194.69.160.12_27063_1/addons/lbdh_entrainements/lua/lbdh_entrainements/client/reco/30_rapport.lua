-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/lbdh_entrainements/client/reco/30_rapport.lua
-- client/reco/30_rapport.lua : rapport d'observation du repérage. S'ouvre quand le serveur annonce une cible repérée
-- (reco.repere) ; se rouvre par [E] sur le poste ou la commande lbdh_entr_reco_rapport. À gauche, la carte du
-- secteur (cases de la carte M vues du serveur, ta position, la ligne de visée au niveau 1) : un clic choisit la
-- case. À droite : case, distance estimée, ce que tu vois, l'aide du niveau. Le serveur juge ; rien n'est cru ici.
local E = LBDH_ENTR
local K = E.UI
local R = E.Reco
local UI = Limule.UI
local A = E.A
local S = UI.S

R.Cl = R.Cl or { phase = 0, rapports = {}, ordre = {} }
local Cl = R.Cl
Cl.rapports = Cl.rapports or {}
Cl.ordre = Cl.ordre or {}

local RAYON_M = 470   -- m : la carte montre les cases à cette distance de toi (portée des cibles + marge)

local function uniteLong() return K.T(Cl.unite and "lbdh_entr.reco.unite.yd" or "lbdh_entr.reco.unite.m") end

function Cl.PremierRapport() return Cl.ordre[1] end

local function retirer(n)
    Cl.rapports[n] = nil
    for i, x in ipairs(Cl.ordre) do
        if x == n then table.remove(Cl.ordre, i) break end
    end
end

-- === Carte du secteur ==========================================================

local CARTE = {}

function CARTE:Init()
    self:SetMouseInputEnabled(true)
    self:SetCursor("hand")
end

function CARTE:SetDonnees(d)
    self.d = d
    local c0, r0 = R.IndexCase(d.maCase)
    if not c0 then c0, r0 = math.floor(d.cols / 2), math.floor(d.rows / 2) end
    self.c0, self.r0 = c0, r0
    local rad = math.Clamp(math.ceil(RAYON_M / math.max(d.caseM, 1)) + 1, 3, 40)
    self.cMin, self.cMax = math.max(0, c0 - rad), math.min(d.cols - 1, c0 + rad)
    self.rMin, self.rMax = math.max(0, r0 - rad), math.min(d.rows - 1, r0 + rad)
    self:InvalidateLayout()
end

function CARTE:PerformLayout(w, h)
    if not self.d then return end
    local L = S(26)
    local nC, nR = self.cMax - self.cMin + 1, self.rMax - self.rMin + 1
    local n = math.max(nC, nR, 1)
    local cell = math.max(4, math.floor((math.min(w, h) - L - S(14)) / n))
    self.cell = cell
    self.gw, self.gh = nC * cell, nR * cell
    self.gx = L + math.floor((w - L - S(14) - self.gw) / 2) + S(4)
    self.gy = L + math.floor((h - L - S(14) - self.gh) / 2) + S(4)
end

-- Case sous la souris (libellé, c, r) ou nil.
function CARTE:CaseSous(x, y)
    if not self.cell then return nil end
    local c = math.floor((x - self.gx) / self.cell)
    local r = math.floor((y - self.gy) / self.cell)
    if x < self.gx or y < self.gy or c < 0 or r < 0 then return nil end
    c, r = c + self.cMin, r + self.rMin
    if c > self.cMax or r > self.rMax then return nil end
    return R.LabelCase(c, r), c, r
end

function CARTE:OnMousePressed(code)
    if code ~= MOUSE_LEFT then return end
    local lab = self:CaseSous(self:CursorPos())
    if not lab then return end
    K.Son("choix")
    if self.OnPick then self:OnPick(lab) end
end

local function rect(x, y, w, h, col)
    surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
    surface.DrawRect(x, y, w, h)
end

function CARTE:Paint(w, h)
    local d = self.d
    if not d or not self.cell then return true end
    local C = UI.Colors
    K.Carte(0, 0, w, h)
    local cell, gx, gy = self.cell, self.gx, self.gy
    local nC, nR = self.cMax - self.cMin + 1, self.rMax - self.rMin + 1

    -- cases remarquables : la tienne, celle choisie, celle survolée
    local function remplir(c, r, col)
        if c < self.cMin or c > self.cMax or r < self.rMin or r > self.rMax then return end
        rect(gx + (c - self.cMin) * cell + 1, gy + (r - self.rMin) * cell + 1, cell - 1, cell - 1, col)
    end
    remplir(self.c0, self.r0, UI.Mix(C.Surface1, C.Accent, 0.14))
    local mx, my = self:CursorPos()
    local survol, sc, sr = nil, nil, nil
    if self:IsHovered() then survol, sc, sr = self:CaseSous(mx, my) end
    if survol then remplir(sc, sr, C.Surface3) end
    local selC, selR = R.IndexCase(self.sel or "")
    if selC then remplir(selC, selR, UI.Mix(C.Surface1, C.Accent, 0.32)) end

    -- carroyage : un trait fin par case, plus marqué toutes les 5 cases
    local fin, fort = UI.Alpha(C.Line, 150), C.Line2 or C.Line
    for i = 0, nC do
        rect(gx + i * cell, gy, 1, self.gh + 1, ((self.cMin + i) % 5 == 0) and fort or fin)
    end
    for j = 0, nR do
        rect(gx, gy + j * cell, self.gw + 1, 1, ((self.rMin + j) % 5 == 0) and fort or fin)
    end
    if selC and selC >= self.cMin and selC <= self.cMax and selR >= self.rMin and selR <= self.rMax then
        local x, y = gx + (selC - self.cMin) * cell, gy + (selR - self.rMin) * cell
        local a = C.Accent
        rect(x, y, cell + 1, 2, a) rect(x, y + cell - 1, cell + 1, 2, a)
        rect(x, y, 2, cell + 1, a) rect(x + cell - 1, y, 2, cell + 1, a)
    end

    -- lettres en haut, chiffres à gauche (un sur deux si les cases sont petites)
    local f = K.Font(15, 600)
    local pas = cell >= S(17) and 1 or (cell >= S(9) and 2 or 4)
    for c = self.cMin, self.cMax do
        if (c - self.cMin) % pas == 0 or c == self.c0 then
            local on = c == self.c0 or c == selC
            draw.SimpleText(R.LettreColonne(c), f, gx + (c - self.cMin + 0.5) * cell, gy - S(13), on and C.Accent or C.Text3, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    for r = self.rMin, self.rMax do
        if (r - self.rMin) % pas == 0 or r == self.r0 then
            local on = r == self.r0 or r == selR
            draw.SimpleText(tostring(r + 1), f, gx - S(8), gy + (r - self.rMin + 0.5) * cell, on and C.Accent or C.Text3, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end

    -- toi, et la ligne de visée (pointillés) au niveau 1
    local px = gx + (self.c0 - self.cMin + d.fx / 255) * cell
    local py = gy + (self.r0 - self.rMin + d.fy / 255) * cell
    if d.ligne and d.azimut then
        local az = math.rad(d.azimut / 10)
        local dx, dy = math.sin(az), -math.cos(az)
        local col = UI.Alpha(C.Accent, 210)
        local pasL = S(8)
        for t = S(14), (nC + nR) * cell, pasL do
            local x, y = px + dx * t, py + dy * t
            if x < gx or y < gy or x > gx + self.gw or y > gy + self.gh then break end
            UI.Dot(x, y, S(4), col)
        end
    end
    UI.Dot(px, py, S(18), C.Bg)
    UI.Dot(px, py, S(12), C.Accent)

    -- nord et échelle
    UI.DrawIcon("arrow-up", w - S(22), S(22), 16, C.Text2, "bold")
    K.TexteMid(Limule.L("lbdh_entr.reco.rapport.nord"), 15, 700, w - S(22), S(40), C.Text2, TEXT_ALIGN_CENTER)
    local metres = Cl.unite and 100 * R.M_PAR_YD or 100
    local barre = math.Round(metres / math.max(d.caseM, 1) * cell)
    if barre >= S(20) and barre < self.gw then
        local bx, by = gx + S(8), gy + self.gh - S(14)
        UI.Pill(bx, by, barre, S(4), C.Text2)
        K.Texte("100 " .. uniteLong(), 15, 700, bx + barre + S(8), by - S(9), C.Text2)
    end

    -- case survolée : étiquette près du curseur
    if survol then
        local fe = K.Font(15, 700)
        local tw = UI.TextW(survol, fe) + S(16)
        local ex, ey = math.min(mx + S(14), w - tw - S(4)), math.max(my - S(30), S(4))
        UI.Pill(ex, ey, tw, S(24), C.Surface3)
        UI.TextMid(survol, fe, ex + tw / 2, ey + S(12), C.Text, TEXT_ALIGN_CENTER)
    end
    return true
end

vgui.Register("LBDH_ENTR_RecoCarte", CARTE, "Panel")

-- === Fenêtre =====================================================================

local function titreSection(parent, cle, marge)
    local p = vgui.Create("Panel", parent)
    p:Dock(TOP)
    p:SetTall(S(26))
    p:DockMargin(0, marge or S(14), 0, 0)
    p.Paint = function() K.Texte(Limule.L(cle), 15, 700, 0, S(2), UI.Colors.Text3) end
    return p
end

-- Champ de saisie aux coins lissés, police saine.
local function champ(parent, px)
    local e = vgui.Create("LimuleUIEntry", parent)
    e.entry:SetFont(K.Font(px or 25, 700))
    e.Paint = function(s, w, h)
        local C = UI.Colors
        local foc = s.entry:HasFocus()
        K.Cadre(0, 0, w, h, S(8), C.Surface2, s.error and C.Bad or (foc and C.Accent or C.Line))
    end
    return e
end

function R.FermerRapport()
    if IsValid(Cl.fen) then Cl.fen:Fermer(true) end
    Cl.fen = nil
end

function R.OuvrirRapport(n)
    n = n or Cl.ordre[1]
    local d = n and Cl.rapports[n]
    if not d then
        Limule.Notify(nil, { "lbdh_entr.reco.rapport.aucun" }, Limule.NOTIFY.INFO)
        return
    end
    d.saisie = d.saisie or { case = "", distance = nil, nature = nil }
    local sa = d.saisie
    local lo, hi = R.Config.DistanceSaisie[1], R.Config.DistanceSaisie[2]

    local f = K.Fenetre({
        titre = Limule.L("lbdh_entr.reco.rapport.titre"),
        -- le décompte des cibles repérées est dans le compteur du bandeau (à jour) : pas ici, où il serait périmé
        sousTitre = Limule.L("lbdh_entr.reco.rapport.sous", { n = d.n }),
        icone = "clipboard-text", largeur = 1100, hauteur = 700,
    })
    Cl.fen = f
    f.recoN = n
    local corps = f:Corps()

    -- carte à gauche (carrée)
    local carte = vgui.Create("LBDH_ENTR_RecoCarte", corps)
    carte:Dock(LEFT)
    carte:DockMargin(0, 0, S(22), 0)
    carte:SetWide(math.min(corps:GetTall(), math.floor(corps:GetWide() * 0.56)))
    carte:SetDonnees(d)
    carte.sel = R.NormaliserCase(sa.case)

    local col = vgui.Create("Panel", corps)
    col:Dock(FILL)

    -- rapports en attente (s'il y en a plusieurs) : un bouton par cible
    if #Cl.ordre > 1 then
        titreSection(col, "lbdh_entr.reco.rapport.en_attente", 0)
        local rang = vgui.Create("Panel", col)
        rang:Dock(TOP)
        rang:SetTall(S(34))
        local x = 0
        for _, m in ipairs(Cl.ordre) do
            local b = K.Bouton(rang, Limule.L("lbdh_entr.reco.rapport.cible", { n = m }), function()
                if m == n then return end
                f:Fermer(true)
                R.OuvrirRapport(m)
            end, { variant = m == n and "primary" or "secondary", petit = true, icone = "crosshair-simple" })
            b:SetPos(x, 0)
            x = x + b:GetWide() + S(8)
        end
    end

    local valider   -- défini plus bas

    -- case
    titreSection(col, "lbdh_entr.reco.rapport.case", #Cl.ordre > 1 and S(14) or 0)
    local eCase = champ(col)
    eCase:Dock(TOP)
    eCase:SetTall(S(48))
    eCase:SetPlaceholder("H12")
    eCase:SetValue(sa.case)
    eCase.OnChange = function(_, v)
        sa.case = v
        carte.sel = R.NormaliserCase(v)
        valider()
    end
    carte.OnPick = function(_, lab)
        sa.case = lab
        carte.sel = lab
        eCase:SetValue(lab)
        valider()
    end
    local aideCase = vgui.Create("Panel", col)
    aideCase:Dock(TOP)
    aideCase:SetTall(S(26))
    aideCase.Paint = function(_, w) K.Texte(Limule.L("lbdh_entr.reco.rapport.case_aide"), 15, 500, 0, S(6), UI.Colors.Text3) end

    -- distance : [−] champ [+] unité
    titreSection(col, "lbdh_entr.reco.rapport.distance")
    local rangD = vgui.Create("Panel", col)
    rangD:Dock(TOP)
    rangD:SetTall(S(48))
    local eDist = champ(rangD)
    eDist:SetNumeric(true)
    eDist:SetPlaceholder("250")
    if sa.distance then eDist:SetValue(sa.distance) end
    local function pousser(delta)
        local v = math.Clamp((tonumber(eDist:GetValue()) or 0) + delta, lo, hi)
        sa.distance = v
        eDist:SetValue(v)
        K.Son(delta > 0 and "plus" or "moins")
        valider()
    end
    local bMoins = K.Bouton(rangD, "", function() pousser(-10) end, { variant = "secondary", icone = "minus" })
    local bPlus = K.Bouton(rangD, "", function() pousser(10) end, { variant = "secondary", icone = "plus" })
    bMoins.noClickSound, bPlus.noClickSound = true, true
    eDist.OnChange = function(_, v)
        sa.distance = tonumber(v)
        valider()
    end
    rangD.PerformLayout = function(_, w, h)
        local bw = h
        bMoins:SetSize(bw, h)
        bMoins:SetPos(0, 0)
        eDist:SetPos(bw + S(8), 0)
        eDist:SetSize(math.min(S(170), w - bw * 2 - S(80)), h)
        bPlus:SetSize(bw, h)
        bPlus:SetPos(bw + S(16) + eDist:GetWide(), 0)
    end
    rangD.Paint = function(_, w, h)
        K.TexteMid(uniteLong(), 25, 700, bPlus:GetX() + bPlus:GetWide() + S(14), h / 2, UI.Colors.Text2)
    end

    -- ce que tu vois
    titreSection(col, "lbdh_entr.reco.nature.titre")
    local rangN = vgui.Create("Panel", col)
    rangN:Dock(TOP)
    rangN:SetTall(S(82))
    local cartes = {}
    for i, nat in ipairs(R.Natures) do
        local c = vgui.Create(R.ClasseChoix, rangN)
        c.sel = sa.nature == i
        c.PaintContenu = function(_, w, h)
            local C = UI.Colors
            local on = sa.nature == i
            UI.DrawIcon(nat.icone, w / 2, S(28), 24, on and C.Accent or C.Text2, "bold")
            K.TexteMid(K.T(nat.nom), 19, 600, w / 2, h - S(22), on and C.Text or C.Text2, TEXT_ALIGN_CENTER)
        end
        c.LimuleTip = K.T(nat.desc)
        c.OnChoisi = function()
            sa.nature = i
            for k, x in ipairs(cartes) do x.sel = k == i end
            valider()
        end
        cartes[i] = c
    end
    rangN.PerformLayout = function(_, w, h)
        local gap = S(10)
        local cw = math.floor((w - gap * 2) / 3)
        for i, c in ipairs(cartes) do
            c:SetPos((i - 1) * (cw + gap), 0)
            c:SetSize(i == 3 and (w - 2 * (cw + gap)) or cw, h)
        end
    end

    -- pied : erreur éventuelle, Plus tard, Transmettre
    local pied = vgui.Create("Panel", col)
    pied:Dock(BOTTOM)
    pied:SetTall(S(44))
    pied:DockMargin(0, S(10), 0, 0)
    local envoyer = K.Bouton(pied, Limule.L("lbdh_entr.reco.rapport.envoyer"), function(b)
        local cas = R.NormaliserCase(sa.case)
        local dist = tonumber(sa.distance)
        if not cas or not dist or not sa.nature then return end
        b:SetBusy(true)
        d.envoye = true
        A.Net.SendToServer("reco.rapport", { n = d.n, case = cas, distance = math.Clamp(math.floor(dist), lo, hi), nature = sa.nature })
    end, { variant = "primary", icone = "paper-plane-tilt" })
    local tard = K.Bouton(pied, Limule.L("lbdh_entr.reco.rapport.plus_tard"), function() f:Fermer() end, { variant = "ghost" })
    pied.PerformLayout = function(_, w, h)
        envoyer:SetPos(w - envoyer:GetWide(), h - envoyer:GetTall())
        tard:SetPos(w - envoyer:GetWide() - S(10) - tard:GetWide(), h - tard:GetTall())
    end

    -- aide du niveau (remplit l'espace restant)
    local aide = vgui.Create("Panel", col)
    aide:Dock(FILL)
    aide:DockMargin(0, S(14), 0, 0)
    local lignes = {}
    lignes[#lignes + 1] = { "map-pin", Limule.L("lbdh_entr.reco.rapport.ta_case", { c = d.maCase ~= "" and d.maCase or "?" }) }
    if d.azimut then lignes[#lignes + 1] = { "compass", Limule.L("lbdh_entr.reco.rapport.azimut", { a = math.floor(d.azimut / 10 + 0.5) % 360 }) } end
    lignes[#lignes + 1] = { "grid-four", Limule.L("lbdh_entr.reco.rapport.echelle", { m = d.caseM }) }
    lignes[#lignes + 1] = { "ruler", Limule.L("lbdh_entr.reco.rapport.etalon") }
    aide.Paint = function(_, w, h)
        local C = UI.Colors
        K.Texte(Limule.L("lbdh_entr.reco.rapport.aide"), 15, 700, 0, 0, C.Text3)
        K.Carte(0, S(26), w, h - S(26))
        local y = S(26) + S(14)
        local fnt = K.Font(19, 500)
        local lh = UI.LineH(fnt)
        local basMax = h - (pied.erreur and S(40) or S(8))
        for _, l in ipairs(lignes) do
            if y + lh > basMax then break end
            UI.DrawIcon(l[1], S(26), y + lh / 2, 18, C.Accent, "bold")
            local px = l[1] == "ruler" and 15 or 19
            y = y + K.Paragraphe(l[2], px, 500, S(46), y, w - S(62), l[1] == "ruler" and C.Text2 or C.Text) + S(8)
        end
        if pied.erreur then
            K.Paragraphe(pied.erreur, 15, 600, S(16), h - S(30), w - S(32), C.Bad)
        end
    end

    valider = function()
        local erreur
        local cas = R.NormaliserCase(sa.case)
        local c, r = R.IndexCase(cas or "")
        local caseOk = cas ~= nil and c < d.cols and r < d.rows
        eCase:SetError(sa.case ~= "" and not caseOk)
        if sa.case ~= "" and not caseOk then erreur = Limule.L("lbdh_entr.reco.rapport.case_invalide") end
        local dist = tonumber(sa.distance)
        local distOk = dist ~= nil and dist >= lo and dist <= hi
        eDist:SetError(sa.distance ~= nil and not distOk)
        if not erreur and sa.distance ~= nil and not distOk then
            erreur = Limule.L("lbdh_entr.reco.rapport.dist_invalide", { a = lo, b = hi, u = uniteLong() })
        end
        pied.erreur = erreur
        envoyer:SetEnabled(caseOk and distOk and sa.nature ~= nil and not d.envoye)
    end
    valider()
    if sa.case == "" then eCase:Focus() end
    return f
end

concommand.Add("lbdh_entr_reco_rapport", function() R.OuvrirRapport() end)

-- === Réseau ======================================================================

A.Net.Receive("reco.repere", function(d)
    Cl.rapports[d.n] = d
    local deja = false
    for _, x in ipairs(Cl.ordre) do if x == d.n then deja = true end end
    if not deja then Cl.ordre[#Cl.ordre + 1] = d.n end
    K.Son("indice")
    -- une autre fenêtre de rapport ouverte : on la refait pour montrer la nouvelle cible en attente, saisie gardée
    local courant = IsValid(Cl.fen) and not Cl.fen.closing and Cl.fen
    if courant then
        local n = courant.recoN
        courant:Fermer(true)
        R.OuvrirRapport(n)
    else
        R.OuvrirRapport(d.n)
    end
end)

A.Net.Receive("reco.resultat", function(d)
    local enCours = IsValid(Cl.fen) and not Cl.fen.closing
    retirer(d.n)
    Limule.Notify.Show(d.texte, (d.qc == 0 and d.qd == 0 and d.qn) and Limule.NOTIFY.SUCCESS or Limule.NOTIFY.INFO, 6, "lbdh_entr_reco_rapport")
    K.Son(d.pts >= 20 and "succes" or "choix")
    if enCours then
        Cl.fen:Fermer(true)
        if Cl.ordre[1] then R.OuvrirRapport(Cl.ordre[1]) end
    end
end)


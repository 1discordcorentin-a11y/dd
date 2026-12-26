-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/lbdh_entrainements/client/soins/25_fiche.lua
-- client/soins/25_fiche.lua : la fiche papier du blessé (W.D., M.D. Form 52b côté US, Verwundetenzettel côté
-- allemand, avec ses bandes rouges selon la décision). Lignes Nom / Unité / Morphine / Garrot / Sérum (remplies par
-- le serveur quand le médecin reporte ses soins), diagnostic libre (enregistré 1,5 s après la dernière frappe et à la
-- fermeture de l'écran), décision en quatre choix, « Reporter les soins » et « Signer et faire partir » (confirmation).
local E = LBDH_ENTR
local B = E.Soins
local K = E.UI
local UI = Limule.UI
local S = UI.S
local P = B.CL
local A = E.A

local DELAI_DIAG = 1.5   -- s sans frappe avant d'enregistrer le diagnostic

function P.EnvoyerFiche(op)
    local V = P.V
    if not V or not IsValid(V.lit) then return end
    local diag = IsValid(V.diagEntry) and V.diagEntry:GetValue() or V.diag or ""
    V.diag = diag
    V.diagModifie = nil
    A.Net.SendToServer("soins.fiche", { lit = V.lit, op = op, dispo = V.dispoChoisie or 0, diag = E.CoupeOctets(diag, 400) })
end

-- Bouton papier : primaire = encre pleine, sinon papier foncé bordé.
local function peindreBoutonPapier(s, w, h)
    local hov = UI.Anim(s, "h", (s:IsHovered() and s:IsEnabled()) and 1 or 0, 18)
    if s.primaire then
        K.Cadre(0, 0, w, h, S(8), UI.LerpColor(UI.PC(s, "bg"), hov, P.ENCRE, Color(70, 60, 42)))
        K.TexteMid(s.label, 15, 700, w / 2, h / 2, P.PAPIER, TEXT_ALIGN_CENTER)
    else
        K.Cadre(0, 0, w, h, S(8), UI.LerpColor(UI.PC(s, "bg"), hov, P.PAPIER2, P.PAPIER3), P.FILET)
        K.TexteMid(s.label, 15, 700, w / 2, h / 2, P.ENCRE, TEXT_ALIGN_CENTER)
    end
    return true
end

local function boutonPapier(parent, texte, primaire, fn)
    local b = vgui.Create("LimuleUIButton", parent)
    b.LabelFont = function() return K.Font(15, 700) end
    b:SetLabel(texte)
    b.primaire = primaire
    b.Paint = peindreBoutonPapier
    b.DoClick = fn
    return b
end

-- Choix de décision (pastille ronde + libellé replié).
local function peindreChoix(s, w, h)
    local V = P.V
    local sel = V and V.dispoChoisie == s.i
    local hov = UI.Anim(s, "h", (s:IsHovered() and s:IsEnabled()) and 1 or 0, 18)
    if sel then
        K.Cadre(0, 0, w, h, S(8), P.PAPIER2, P.FILET)
    elseif hov > 0.01 then
        K.Cadre(0, 0, w, h, S(8), UI.LerpColor(UI.PC(s, "bg"), hov, P.PAPIER, P.PAPIER2))
    end
    local font = K.Font(15, sel and 700 or 500)
    local lh = UI.LineH(font)
    local cx, cy = S(16), S(6) + lh / 2
    UI.Dot(cx, cy, S(16), P.ENCRE2)
    UI.Dot(cx, cy, S(12), sel and P.PAPIER2 or P.PAPIER)
    if sel then UI.Dot(cx, cy, S(8), P.ENCRE) end
    for i, l in ipairs(s.lignes or {}) do
        draw.SimpleText(l, font, S(32), S(6) + (i - 1) * lh, P.ENCRE)
    end
    return true
end

local FICHE = {}

function FICHE:Init()
    local V = P.V
    self.lignesFiche = {
        { "ui.f_nom", function() return V.nom end },
        { "ui.f_unite", function() return V.unite end },
        { "ui.f_morph", function() return V.etat and V.etat.fiche.morph or "" end },
        { "ui.f_garrot", function() return V.etat and V.etat.fiche.garrot or "" end },
        { B.CampCle(V.faction, "serum"), function() return V.etat and V.etat.fiche.serum or "" end, true },
    }

    local en = vgui.Create("LimuleUIEntry", self)
    en:SetMultiline(true, 3)
    en.entry:SetFont(K.Font(15, 500))
    en:SetPlaceholder(P.L("ui.f_diag_aide"))
    en:SetValue(V.diag or "")
    en.Paint = function(s, w, h)
        local focus = UI.Anim(s, "f", s.entry:HasFocus() and 1 or 0, 18)
        K.Cadre(0, 0, w, h, S(6), Color(240, 233, 214), UI.LerpColor(UI.PC(s, "b"), focus, P.FILET, P.ENCRE2))
    end
    en.PaintText = function(s, ent)
        local hl = Color(180, 140, 60, 110)
        if ent:GetValue() == "" and s.placeholder and not ent:HasFocus() then
            ent:SetText(s.placeholder)
            ent:DrawTextEntryText(P.ENCRE2, hl, P.ENCRE2)
            ent:SetText("")
            return
        end
        ent:DrawTextEntryText(P.ENCRE, hl, P.ENCRE)
    end
    en.OnChange = function() if P.V then P.V.diagModifie = CurTime() end end
    self.diag = en
    V.diagEntry = en

    self.choix = {}
    for i = 1, B.NbDispo do
        local b = vgui.Create("LimuleUIButton", self)
        b.i = i
        b.noClickSound = true
        b.Paint = peindreChoix
        b.DoClick = function()
            local VV = P.V
            if not VV or VV.dispoChoisie == i then return end
            VV.dispoChoisie = i
            K.Son("choix")
            P.EnvoyerFiche(2)
        end
        self.choix[i] = b
    end

    self.reporter = boutonPapier(self, P.L("ui.f_reporter"), false, function() P.EnvoyerFiche(1) end)
    self.signer = boutonPapier(self, P.L("ui.f_signer"), true, function() self:Signer() end)
end

function FICHE:Signer()
    local V = P.V
    if not V or not V.etat or V.etat.fiche.fin then return end
    if (V.dispoChoisie or 0) == 0 then
        K.Son("refus")
        UI.Play(self, "flash", 1.2)
        return
    end
    -- le diagnostic tapé part avec la décision
    if V.diagModifie then P.EnvoyerFiche(0) end
    UI.Confirm({
        kind = "warn",
        title = B.Cle("ui.signer_titre"),
        text = { B.Cle("ui.signer_texte"), { dispo = K.T(B.DispoCle(V.faction, V.dispoChoisie)) } },
        note = not V.etat.fiche.ecrit and B.Cle("ui.signer_note") or nil,
        noteIcon = "warning",
        confirm = B.Cle("ui.signer_ok"),
        width = 460,
        onConfirm = function() P.EnvoyerFiche(3) end,
    })
end

function FICHE:Think()
    local V = P.V
    if not V then return end
    if V.diagModifie and CurTime() - V.diagModifie > DELAI_DIAG then P.EnvoyerFiche(0) end
    local e = V.etat
    local libre = e ~= nil and not e.fiche.fin
    if self._libre ~= libre then
        self._libre = libre
        self.reporter:SetEnabled(libre)
        self.signer:SetEnabled(libre)
        for _, b in ipairs(self.choix) do b:SetEnabled(libre) end
        self.diag.entry:SetEditable(libre)
    end
    local lib = P.L((e and e.fiche.fin) and "ui.f_signee" or "ui.f_signer")
    if self.signer.label ~= lib then self.signer.label = lib end
end

function FICHE:PerformLayout(w)
    local V = P.V
    if not V then return end
    local g = S(V.faction == "german" and 28 or 18)
    local d = g
    local cw = w - g - d
    local y = S(16)

    local fTitre = K.Font(15, 700)
    self.titreLignes = UI.Wrap(K.T(B.CampCle(V.faction, "fiche")), fTitre, cw)
    self.yTitre = y
    y = y + #self.titreLignes * UI.LineH(fTitre) + S(10)

    self.yLignes, self.hLigne = y, S(28)
    y = y + #self.lignesFiche * self.hLigne + S(14)

    self.yDiag = y
    y = y + UI.LineH(K.Font(15, 700)) + S(6)
    self.diag:SetPos(g, y)
    self.diag:SetSize(cw, S(26 * 3 + 16))
    y = y + self.diag:GetTall() + S(14)

    self.yDecision = y
    y = y + UI.LineH(K.Font(15, 700)) + S(6)
    self.yChoix = y
    for i, b in ipairs(self.choix) do
        local font = K.Font(15, 700)
        b.lignes = UI.Wrap(K.T(B.DispoCle(V.faction, i)), font, cw - S(40))
        local h = math.max(S(32), #b.lignes * UI.LineH(font) + S(12))
        b:SetPos(g, y)
        b:SetSize(cw, h)
        y = y + h + S(4)
    end
    self.hChoix = y - self.yChoix
    y = y + S(12)

    local bw = math.floor((cw - S(10)) / 2)
    self.reporter:SetPos(g, y)
    self.reporter:SetSize(bw, S(38))
    self.signer:SetPos(g + bw + S(10), y)
    self.signer:SetSize(cw - bw - S(10), S(38))
    y = y + S(38) + S(18)

    if self:GetTall() ~= y then
        self:SetTall(y)
        UI.Bubble(self)
    end
end

function FICHE:Paint(w, h)
    local V = P.V
    if not V then return end
    K.Cadre(0, 0, w, h, S(10), P.PAPIER, P.FILET)
    local german = V.faction == "german"
    local g = S(german and 28 or 18)
    local d = S(german and 28 or 18)

    -- Verwundetenzettel : une bande rouge à gauche si « transportfähig », une seconde à droite si « nicht ».
    if german then
        local dispo = V.dispoChoisie or 0
        if dispo >= 3 then UI.RoundRect(S(8), S(10), S(9), h - S(20), S(4), P.BANDE) end
        if dispo >= 4 then UI.RoundRect(w - S(17), S(10), S(9), h - S(20), S(4), P.BANDE) end
    end

    local fTitre = K.Font(15, 700)
    local lhT = UI.LineH(fTitre)
    for i, l in ipairs(self.titreLignes or {}) do
        draw.SimpleText(l, fTitre, g, (self.yTitre or 0) + (i - 1) * lhT, P.ENCRE)
    end

    local fLib, fVal = K.Font(15, 500), K.Font(15, 700)
    for i, l in ipairs(self.lignesFiche) do
        local y = (self.yLignes or 0) + (i - 1) * self.hLigne
        local lib = l[3] and K.T(l[1]) or P.L(l[1])
        local val = l[2]()
        local cy = y + self.hLigne / 2
        K.TexteMid(lib, 15, 500, g, cy, P.ENCRE2)
        local lw = UI.TextW(lib, fLib) + S(12)
        UI.TextMidFit(self, val ~= "" and val or "—", fVal, w - d, cy, w - d - g - lw, P.ENCRE, TEXT_ALIGN_RIGHT)
        surface.SetDrawColor(P.FILET.r, P.FILET.g, P.FILET.b, 150)
        surface.DrawRect(g, y + self.hLigne - 1, w - g - d, 1)
    end

    K.Texte(P.L("ui.f_diag"), 15, 700, g, self.yDiag or 0, P.ENCRE2)
    K.Texte(P.L("ui.f_decision"), 15, 700, g, self.yDecision or 0, P.ENCRE2)

    -- « Signer » sans décision : le bloc des décisions clignote en rouge
    if UI.Playing(self, "flash") then
        local t = UI.Progress(self, "flash", UI.Ease.linear)
        local a = math.abs(math.sin(t * math.pi * 3)) * (1 - t)
        local col = Color(P.BANDE.r, P.BANDE.g, P.BANDE.b, 255 * a)
        local y0 = (self.yChoix or 0) - S(4)
        UI.RoundRect(g - S(6), y0, w - g - d + S(12), (self.hChoix or 0) + S(4), S(10), col)
        UI.RoundRect(g - S(4), y0 + S(2), w - g - d + S(8), (self.hChoix or 0), S(8), P.PAPIER)
    end
end

-- Les choix de décision et les boutons sont dessinés par-dessus le clignotement (ce sont des enfants).
vgui.Register("LBDH_ENTR_SoinsFiche", FICHE, "EditablePanel")


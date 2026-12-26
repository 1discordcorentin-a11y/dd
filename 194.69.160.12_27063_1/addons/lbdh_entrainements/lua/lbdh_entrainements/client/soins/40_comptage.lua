-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/lbdh_entrainements/client/soins/40_comptage.lua
-- client/soins/40_comptage.lua : comptage de 15 s du pouls (disque qui bat) ou de la respiration (souffle qui monte
-- et descend), par-dessus l'écran du médecin. Minuteur en anneau ; à la fin, le médecin tape ce qu'il a compté
-- (Entrée ou « Valider »). Le serveur refuse une réponse avant 14 s et calcule lui-même la valeur par minute.
local E = LBDH_ENTR
local B = E.Soins
local K = E.UI
local UI = Limule.UI
local S = UI.S
local P = B.CL
local A = E.A

local DUREE = 15
local CARTE_W, CARTE_H = 600, 470

local COMPTE = {}

function COMPTE:Setup(V, pouls, bpm)
    self.V, self.pouls = V, pouls
    self.debut = CurTime()
    self.periode = 60 / math.max(1, bpm)
    self.prochain = self.debut
    self:SetMouseInputEnabled(true)
    self:SetKeyboardInputEnabled(true)
    UI.Play(self, "open", 0.18)
    K.Son("ouvrir")
end

function COMPTE:Carte(w, h)
    local cw, ch = math.min(S(CARTE_W), w - S(40)), math.min(S(CARTE_H), h - S(40))
    return math.Round((w - cw) / 2), math.Round((h - ch) / 2), cw, ch
end

function COMPTE:PerformLayout(w, h)
    local parent = self:GetParent()
    if IsValid(parent) and (parent:GetWide() ~= w or parent:GetTall() ~= h) then self:SetSize(parent:GetSize()) end
    if not IsValid(self.nombre) then return end
    local x, y, cw, ch = self:Carte(self:GetSize())
    local bw = self.valider:GetWide()
    local nw = S(150)
    local total = nw + S(12) + bw
    local bx = x + math.Round((cw - total) / 2)
    local by = y + ch - S(36) - S(44)
    self.nombre:SetPos(bx, by)
    self.nombre:SetSize(nw, S(44))
    self.valider:SetPos(bx + nw + S(12), by + math.Round((S(44) - self.valider:GetTall()) / 2))
end

-- Champ du nombre compté : LimuleUIEntry numérique, police saine et cadre lissé du kit (le champ de la lib est
-- dessiné en draw.RoundedBox à petit rayon).
function COMPTE:Saisie()
    if IsValid(self.nombre) then return end
    local n = vgui.Create("LimuleUIEntry", self)
    n:SetNumeric(true)
    n.entry:SetFont(K.Font(25, 700))
    n.Paint = function(s, w, h)
        local C = UI.Colors
        local f = UI.Anim(s, "f", s.entry:HasFocus() and 1 or 0, 18)
        K.Cadre(0, 0, w, h, S(8), C.Surface2, UI.LerpColor(UI.PC(s, "b"), f, C.Line2, C.Accent))
    end
    n.OnEnter = function() self:Valider() end
    self.nombre = n
    self.valider = K.Bouton(self, P.L("ui.c_valider"), function() self:Valider() end, { variant = "primary", icone = "check" })
    self:InvalidateLayout(true)
    timer.Simple(0, function() if IsValid(n) then n:Focus() end end)
    K.Son("indice")
end

function COMPTE:Valider()
    if self.envoye then return end
    local V = self.V
    if not V or not IsValid(V.lit) or not IsValid(self.nombre) then return end
    local n = math.Clamp(math.floor(tonumber(self.nombre:GetValue()) or 0), 0, 255)
    self.envoye = true
    A.Net.SendToServer("soins.compte", { lit = V.lit, n = n })
    self:Remove()
end

function COMPTE:Think()
    local t = CurTime() - self.debut
    if t < DUREE and CurTime() >= self.prochain then
        self.prochain = self.prochain + self.periode
        local lp = LocalPlayer()
        if self.pouls and IsValid(lp) then lp:EmitSound("buttons/blip1.wav", 40, 55, 0.25) end
    end
    if t >= DUREE then self:Saisie() end
    -- le serveur abandonne un comptage sans réponse au bout de 40 s
    if t > 40 then self:Remove() end
end

function COMPTE:Paint(w, h)
    local C = UI.Colors
    local a = UI.Progress(self, "open", UI.Ease.out)
    K.Cadre(0, 0, w, h, S(10), UI.Alpha(C.Bg, math.Round(238 * a)))
    local x, y, cw, ch = self:Carte(w, h)
    K.Carte(x, y, cw, ch, C.Surface1, C.Line2)

    local cx = x + cw / 2
    K.Texte(P.L(self.pouls and "ui.c_titre_pouls" or "ui.c_titre_fr"), 25, 700, cx, y + S(26), C.Text, TEXT_ALIGN_CENTER)
    local consigne = P.L(self.pouls and "ui.c_consigne_pouls" or "ui.c_consigne_fr")
    local font = K.Font(15, 500)
    local lh = UI.LineH(font)
    for i, l in ipairs(UI.Wrap(consigne, font, cw - S(60))) do
        draw.SimpleText(l, font, cx, y + S(66) + (i - 1) * lh, C.Text2, TEXT_ALIGN_CENTER)
    end

    local t = CurTime() - self.debut
    local cy = y + S(236)
    if t < DUREE then
        local reste = DUREE - t
        K.Anneau(cx, cy, S(96), S(6), reste / DUREE, C.Accent, a)
        local phase = (t % self.periode) / self.periode
        if self.pouls then
            local k = phase < 0.16 and (1 - phase / 0.16) or 0
            local r = S(58) * (1 + 0.14 * k)
            UI.Dot(cx, cy, r * 2, UI.Mix(C.Surface2, C.Bad, 0.35 + 0.6 * k))
            UI.DrawIcon("heartbeat", cx, cy, 34, UI.Mix(C.Bad, C.Text, 0.7 * k + 0.3), "bold")
        else
            local amp = math.sin(phase * math.pi)
            local ph = S(44) + S(54) * amp
            UI.Pill(cx - S(70), cy - ph / 2, S(140), ph, UI.Mix(C.Surface2, C.Info, 0.25 + 0.45 * amp))
            UI.DrawIcon("wind", cx, cy, 30, C.Text, "bold")
        end
        K.Texte(math.ceil(reste) .. " s", 25, 700, cx, cy + S(112), C.Text, TEXT_ALIGN_CENTER)
    else
        UI.DrawIcon(self.pouls and "heartbeat" or "wind", cx, cy - S(30), 40, C.Text3)
        K.Texte(P.L("ui.c_saisie"), 19, 600, cx, cy + S(24), C.Text, TEXT_ALIGN_CENTER)
    end
end

vgui.Register("LBDH_ENTR_SoinsComptage", COMPTE, "EditablePanel")

function P.Comptage(V, pouls, bpm)
    if not V or not IsValid(V.fen) then return end
    if IsValid(V.comptage) then V.comptage:Remove() end
    local boite = V.fen.boite
    local o = vgui.Create("LBDH_ENTR_SoinsComptage", boite)
    o:SetPos(0, 0)
    o:SetSize(boite:GetSize())
    o:MoveToFront()
    o:Setup(V, pouls, bpm)
    V.comptage = o
end

A.Net.Receive("soins.compter", function(d)
    local V = P.V
    if not V or V.lit ~= d.lit or not IsValid(V.fen) then return end
    P.Comptage(V, d.pouls, d.bpm)
end)


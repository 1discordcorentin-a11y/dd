-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/lbdh_entrainements/client/soins/10_style.lua
-- client/soins/10_style.lua : briques d'écran du poste de secours, au-dessus du kit LBDH_ENTR.UI (K) et de
-- Limule.UI. Carte titrée (pile verticale à hauteur automatique, ou contenu docké), texte replié à hauteur
-- automatique, rangée de boutons à retour à la ligne (la lib n'en a pas), couleurs du papier de la fiche.
-- Couleurs du thème lues AU DESSIN (l'or LBDH arrive après le chargement) ; polices par K.Font (tailles saines).
local E = LBDH_ENTR
local B = E.Soins
local K = E.UI
local UI = Limule.UI
local S = UI.S

B.CL = B.CL or {}
local P = B.CL

-- Fiche papier (52b / Verwundetenzettel) : couleurs fixes, c'est du papier, pas le thème.
P.PAPIER = Color(233, 224, 200)
P.PAPIER2 = Color(222, 210, 180)
P.PAPIER3 = Color(208, 194, 160)
P.ENCRE = Color(42, 36, 24)
P.ENCRE2 = Color(104, 92, 68)
P.FILET = Color(176, 160, 124)
P.BANDE = Color(180, 50, 45)

-- Texte traduit d'une clé du jeu (sans le préfixe) ou d'une spécification complète.
function P.L(k, vars) return Limule.L(B.Cle(k), vars) end
function P.T(spec) return K.T(spec) end

-- Nombre court, virgule décimale en français (0,5).
function P.Nombre(x)
    local lang = Limule.I18n and Limule.I18n.Current and Limule.I18n.Current() or "fr"
    return B.Nombre(x, lang)
end

-- Couleur d'une blessure : plaie (Bad), brûlure (Warn), gelure (Info).
function P.CouleurType(Ty)
    local C = UI.Colors
    if Ty and Ty.brulure then return C.Warn end
    if Ty and Ty.gelure then return C.Info end
    return C.Bad
end

-- Couleur du thème par nom (lue au dessin), ou couleur directe.
local function couleur(c)
    if isstring(c) then return UI.Colors[c] or UI.Colors.Text end
    return c or UI.Colors.Text
end
P.Couleur = couleur

-- === Texte replié à hauteur automatique ===============================================
-- t:SetTexte(chaîne) ; t.px / t.poids / t.couleur (nom du thème ou Color) ; t.icone (Phosphor, à gauche).
local TEXTE = {}

function TEXTE:Init()
    self.texte, self.px, self.poids, self.couleur = "", 19, 500, "Text"
    self:SetMouseInputEnabled(false)
    self:SetTall(S(20))
end

function TEXTE:SetTexte(t)
    t = tostring(t or "")
    if t == self.texte then return end
    self.texte, self._w = t, nil
    self:InvalidateLayout(true)
end

function TEXTE:Retrait() return self.icone and (S(self.px) + S(8)) or 0 end

function TEXTE:PerformLayout(w)
    local font = K.Font(self.px, self.poids)
    if self._w == w and self._font == font then return end
    self._w, self._font = w, font
    self.lignes = UI.Wrap(self.texte, font, math.max(w - self:Retrait(), S(20)))
    local h = math.max(#self.lignes, 1) * UI.LineH(font)
    if self:GetTall() ~= h then self:SetTall(h) UI.Bubble(self) end
end

function TEXTE:Paint(w, h)
    if not self.lignes then return end
    local font, lh = self._font, UI.LineH(self._font)
    local col = couleur(self.couleur)
    local x = self:Retrait()
    if self.icone then UI.DrawIcon(self.icone, S(self.px) / 2, lh / 2, self.px, couleur(self.couleurIcone or self.couleur)) end
    for i, l in ipairs(self.lignes) do draw.SimpleText(l, font, x, (i - 1) * lh, col) end
end

vgui.Register("LBDH_ENTR_SoinsTexte", TEXTE, "Panel")

function P.Texte(parent, px, poids, coul)
    local t = vgui.Create("LBDH_ENTR_SoinsTexte", parent)
    t.px, t.poids, t.couleur = px or 19, poids or 500, coul or "Text"
    return t
end

-- === Pile : enfants empilés de haut en bas, hauteur = contenu ============================
-- p.marges = { g, h, d, b } (px 1080p), p.ecart (px 1080p). Les enfants visibles prennent toute la largeur
-- (sauf enfant.largeurPropre = true) ; leur hauteur est calculée tout de suite (InvalidateLayout(true)).
local function empiler(self, w)
    local m = self.marges or { 0, 0, 0, 0 }
    local g, d = S(m[1]), S(m[3])
    local y = S(m[2])
    local ecart = S(self.ecart or 10)
    local premier = true
    for _, c in ipairs(self:GetChildren()) do
        if c:IsVisible() and not c.horsPile then
            if not premier then y = y + ecart + S(c.ecartAvant or 0) end
            premier = false
            if not c.largeurPropre then c:SetWide(w - g - d) end
            c:SetPos(g, y)
            c:InvalidateLayout(true)
            y = y + c:GetTall()
        end
    end
    local h = y + S(m[4])
    if not self.hauteurFixe and self:GetTall() ~= h then self:SetTall(h) UI.Bubble(self) end
end
P.Empiler = empiler

local PILE = {}
function PILE:Init() self.marges, self.ecart = { 0, 0, 0, 0 }, 8 end
function PILE:PerformLayout(w) empiler(self, w) end
function PILE:Paint() end
vgui.Register("LBDH_ENTR_SoinsPile", PILE, "Panel")

function P.Pile(parent, ecart)
    local p = vgui.Create("LBDH_ENTR_SoinsPile", parent)
    p.ecart = ecart or 8
    return p
end

-- === Carte titrée ======================================================================
-- carte.titre = fonction -> texte (CAPITALES écrites dans les textes), carte.icone, carte.pile = true (pile à hauteur
-- automatique) ou false (enfants dockés par l'appelant, DockPadding sous l'en-tête). carte.droite = panneau placé
-- dans l'en-tête à droite (bouton, pastille).
local CARTE = {}
local ENTETE = 46   -- px 1080p

function CARTE:Init()
    self.pile = true
    self.marges = { 16, ENTETE, 16, 16 }
    self.ecart = 10
    self:DockPadding(S(16), S(ENTETE), S(16), S(16))
end

function CARTE:PerformLayout(w, h)
    if IsValid(self.droite) then
        self.droite.horsPile = true
        self.droite:SetPos(w - S(12) - self.droite:GetWide(), math.Round((S(ENTETE) - self.droite:GetTall()) / 2) + S(2))
    end
    if self.pile then empiler(self, w) end
end

function CARTE:Paint(w, h)
    local C = UI.Colors
    K.Carte(0, 0, w, h)
    local x = S(16)
    local cy = S(ENTETE) / 2 + S(2)
    if self.icone then
        UI.DrawIcon(self.icone, x + S(9), cy, 18, C.Accent, "bold")
        x = x + S(28)
    end
    local titre = isfunction(self.titre) and self.titre() or self.titre or ""
    K.TexteMid(titre, 15, 700, x, cy, C.Text2)
end

vgui.Register("LBDH_ENTR_SoinsCarte", CARTE, "EditablePanel")

function P.Carte(parent, titre, icone, pile)
    local c = vgui.Create("LBDH_ENTR_SoinsCarte", parent)
    c.titre, c.icone = titre, icone
    if pile == false then c.pile = false end
    return c
end

-- === Rangée de boutons à retour à la ligne ================================================
local FLUX = {}

function FLUX:Init() self.ecartX, self.ecartY = 8, 8 end

function FLUX:PerformLayout(w)
    local gx, gy = S(self.ecartX), S(self.ecartY)
    local x, y, lh = 0, 0, 0
    for _, c in ipairs(self:GetChildren()) do
        if c:IsVisible() then
            local cw, ch = c:GetWide(), c:GetTall()
            if x > 0 and x + cw > w then
                x, y, lh = 0, y + lh + gy, 0
            end
            c:SetPos(x, y)
            x = x + cw + gx
            lh = math.max(lh, ch)
        end
    end
    local h = lh > 0 and (y + lh) or 0
    if self:GetTall() ~= h then self:SetTall(h) UI.Bubble(self) end
end

function FLUX:Paint() end

vgui.Register("LBDH_ENTR_SoinsFlux", FLUX, "Panel")

function P.Flux(parent) return vgui.Create("LBDH_ENTR_SoinsFlux", parent) end

-- Intertitre de groupe (CAPITALES, gris, 15 px) : la hauteur d'une ligne.
function P.Intertitre(parent, fnTexte)
    local t = P.Texte(parent, 15, 700, "Text3")
    t.Think = function(s) s:SetTexte(fnTexte()) end
    t:SetTexte(fnTexte())
    return t
end

-- Pastille d'en-tête (heure du blessé, zone choisie) : icône + texte, largeur selon le texte.
local PASTILLE = {}
function PASTILLE:Init() self:SetTall(S(30)) self.texte = "" end
function PASTILLE:Think()
    local t = self.fn and self.fn() or ""
    if t ~= self.texte then
        self.texte = t
        local w = UI.TextW(t, K.Font(self.px or 19, 700)) + S(24) + (self.icone and S(26) or 0)
        self:SetWide(t == "" and 0 or w)
        if IsValid(self:GetParent()) then self:GetParent():InvalidateLayout() end
    end
end
function PASTILLE:Paint(w, h)
    if self.texte == "" then return end
    local C = UI.Colors
    local fond = self.accent and UI.Mix(C.Surface2, C.Accent, 0.18) or C.Surface2
    UI.Pill(0, 0, w, h, fond)
    local x = S(12)
    local col = self.accent and C.AccentText or C.Text
    if self.icone then
        UI.DrawIcon(self.icone, x + S(9), h / 2, 16, self.accent and C.Accent or C.Text2, "bold")
        x = x + S(26)
    end
    K.TexteMid(self.texte, self.px or 19, 700, x, h / 2, col)
end
vgui.Register("LBDH_ENTR_SoinsPastille", PASTILLE, "Panel")

function P.Pastille(parent, fn, icone, accent, px)
    local p = vgui.Create("LBDH_ENTR_SoinsPastille", parent)
    p.fn, p.icone, p.accent, p.px = fn, icone, accent, px
    p:Think()
    return p
end


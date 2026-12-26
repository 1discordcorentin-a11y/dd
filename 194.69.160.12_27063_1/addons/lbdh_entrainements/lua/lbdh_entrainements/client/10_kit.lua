-- oink.industries
-- lua source: addons/lbdh_entrainements/lua/lbdh_entrainements/client/10_kit.lua
-- client/10_kit.lua : kit de dessin des entraînements (LBDH_ENTR.UI) au-dessus de Limule.UI, sans rien changer à
-- la lib : boutons, barre, anneau, carte, texte, sons. Couleurs lues AU DESSIN (l'or LBDH arrive après nous) ;
-- formes anticrénelées (UI.RoundRect, UI.Pill, UI.Ring) ; positions et tailles en px ÉCRAN (passer par UI.S).
local K = LBDH_ENTR.UI
local UI = Limule.UI
local S = UI.S

K.Rayon = function() return S(10) end

-- === Sons =====================================================================
-- Noms français -> catalogue de la lib (ui/cl_sound.lua). Respecte les préférences du joueur (limule_ui_sounds...).
local SONS = {
    clic = "click", succes = "success", echec = "error", alerte = "warn", ouvrir = "open", fermer = "close",
    refus = "refused", choix = "pick", indice = "hint", plus = "step_up", moins = "step_down",
}
function K.Son(nom, hauteur)
    return UI.Sound(SONS[nom] or nom, hauteur)
end

-- === Formes ===================================================================

-- Boîte aux coins ronds lissés, bord fin d'1 px (fond opaque conseillé : le bord est dessiné dessous).
function K.Cadre(x, y, w, h, r, fond, bord)
    r = r or S(10)
    if bord then
        UI.RoundRect(x, y, w, h, r, bord)
        UI.RoundRect(x + 1, y + 1, w - 2, h - 2, math.max(r - 1, 0), fond)
    else
        UI.RoundRect(x, y, w, h, r, fond)
    end
end

-- Carte(x, y, w, h [, fond, bord]) : fond de carte arrondi (Surface1) + contour fin (Line).
function K.Carte(x, y, w, h, fond, bord)
    local C = UI.Colors
    K.Cadre(x, y, w, h, S(10), fond or C.Surface1, bord or C.Line)
end

-- Barre(x, y, w, h, frac, couleur) : piste Surface3 + remplissage en pilules (frac 0..1).
function K.Barre(x, y, w, h, frac, couleur)
    local C = UI.Colors
    frac = math.Clamp(tonumber(frac) or 0, 0, 1)
    UI.Pill(x, y, w, h, C.Surface3)
    if frac > 0.003 then UI.Pill(x, y, math.max(h, math.Round(w * frac)), h, couleur or C.Accent) end
end

-- Anneau(cx, cy, r, epaisseur, frac, couleur [, alpha 0..1]) : anneau de progression, sens horaire depuis le haut.
-- couleur absente : Accent, puis Bad sous 25 % (minuteur). alpha absent : opacité courante du dessin (fondus).
local segs = { { nil, 0 }, { nil, 0 } }
function K.Anneau(cx, cy, r, epaisseur, frac, couleur, alpha)
    local C = UI.Colors
    frac = math.Clamp(tonumber(frac) or 0, 0, 1)
    segs[1][1], segs[1][2] = couleur or (frac > 0.25 and C.Accent or C.Bad), frac
    segs[2][1], segs[2][2] = C.Surface3, 1 - frac
    if frac <= 0 then segs[1][2], segs[2][2] = 0, 1 end
    alpha = alpha or (surface.GetAlphaMultiplier and surface.GetAlphaMultiplier()) or 1
    UI.Ring(cx, cy, r, epaisseur, segs, alpha)
end

-- === Texte ====================================================================

-- Texte(texte, px, poids, x, y, couleur, ax, ay) : px FINAUX à 1080p (police saine). Renvoie w, h.
function K.Texte(texte, px, poids, x, y, couleur, ax, ay)
    return draw.SimpleText(texte or "", K.Font(px, poids), x, y, couleur or UI.Colors.Text,
        ax or TEXT_ALIGN_LEFT, ay or TEXT_ALIGN_TOP)
end

-- TexteMid : centré à l'œil sur cy (Manrope pose bas dans sa ligne, UI.TextMid).
function K.TexteMid(texte, px, poids, x, cy, couleur, ax)
    return UI.TextMid(texte or "", K.Font(px, poids), x, cy, couleur or UI.Colors.Text, ax)
end

-- Paragraphe replié à maxW : renvoie la hauteur dessinée. dessiner = false : mesure seulement.
function K.Paragraphe(texte, px, poids, x, y, maxW, couleur, dessiner)
    local font = K.Font(px, poids)
    local lignes = UI.Wrap(texte or "", font, maxW)
    local lh = UI.LineH(font)
    if dessiner ~= false then
        local col = couleur or UI.Colors.Text
        for i, l in ipairs(lignes) do draw.SimpleText(l, font, x, y + (i - 1) * lh, col) end
    end
    return #lignes * lh
end

-- Texte traduit côté client : chaîne, clé, { clé, vars } ou { fr = , en = }.
function K.T(x) return LBDH_ENTR.Texte(x) end

-- Durée lisible (s -> « 2 min 05 s »).
function K.Duree(s)
    s = math.max(0, math.floor(tonumber(s) or 0))
    if s >= 60 then
        return Limule.L("lbdh_entr.temps.min", { m = math.floor(s / 60), s = string.format("%02d", s % 60) })
    end
    return Limule.L("lbdh_entr.temps.s", { s = s })
end

-- === Bouton ===================================================================
-- Bouton(parent, texte, onClick, { variant = "primary"|"ghost"|"danger"|"secondary", icone, petit })
-- Sur LimuleUIButton (sons, grisé, SetBusy de la lib) ; seuls la police (saine) et le dessin (coins lissés S(8),
-- couleurs lues au dessin, variante « danger ») sont remplacés sur l'instance.
local VARIANTES = {
    primary = function(C) return C.Accent, C.AccentHover, C.OnAccent, C.OnAccent end,
    secondary = function(C) return C.Surface3, C.Hover, C.Text, C.Text end,
    ghost = function(C) return UI.Alpha(C.Surface2, 0), C.Surface2, C.Text2, C.Text end,
    danger = function(C) return UI.Mix(C.Surface2, C.Bad, 0.22), C.Bad, C.Bad, C.OnBad or C.Text end,
}

local function peindreBouton(self, w, h)
    local C = UI.Colors
    local v = VARIANTES[self.variant] or VARIANTES.secondary
    local base, survol, fg, fgSurvol = v(C)
    local hov = UI.Anim(self, "h", (self:IsHovered() and self:IsEnabled()) and 1 or 0, 18)
    local bas = UI.Anim(self, "d", self:IsDown() and 1 or 0, 30)
    local fond = UI.LerpColor(UI.PC(self, "bg"), hov * (1 - bas * 0.5), base, survol)
    if (fond.a or 255) > 0 then UI.RoundRect(0, 0, w, h, S(8), fond) end

    local col = UI.LerpColor(UI.PC(self, "fg"), hov, fg, fgSurvol)
    if self.busy then col = C.Text3 end
    local font = self:LabelFont()
    local label = self.busy and self.busyLabel or self.label
    local tw = label ~= "" and UI.TextW(label, font) or 0
    local iw = self.icon and S(16) or 0
    local gap = (self.icon and label ~= "") and S(8) or 0
    local x = math.Round((w - tw - iw - gap) / 2)
    local cy = h / 2 + (bas > 0.5 and 1 or 0)
    if self.icon then
        local style = self.variant == "primary" and "bold" or "regular"
        if self.busy then
            UI.DrawIconRotated(self, self.icon, x + iw / 2, cy, 16, col, style, (RealTime() * 360) % 360)
        else
            UI.DrawIcon(self.icon, x + iw / 2, cy, 16, col, style)
        end
        x = x + iw + gap
    end
    if tw > 0 then UI.TextMid(label, font, x, cy, col) end
    return true
end

function K.Bouton(parent, texte, onClick, opts)
    opts = opts or {}
    local b = vgui.Create("LimuleUIButton", parent)
    local petit = opts.petit == true
    b.LabelFont = function() return K.Font(petit and 15 or 19, 600) end   -- avant SetLabel (SizeToFit la mesure)
    b.Paint = peindreBouton
    if petit then b:SetSmall(true) end
    b:SetVariant(opts.variant or "secondary")
    if opts.icone then b:SetIcon(opts.icone) end
    b:SetLabel(texte or "")
    if onClick then b.DoClick = function(s) onClick(s) end end
    return b
end


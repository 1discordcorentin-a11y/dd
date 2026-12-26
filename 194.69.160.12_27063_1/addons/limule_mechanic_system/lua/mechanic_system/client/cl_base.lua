-- oink.industries
-- lua source: addons/limule_mechanic_system/lua/mechanic_system/client/cl_base.lua
-- LBDH : socle client du système de mécanique (LimuleLib v3).
-- M.K() rend le kit des entraînements (LBDH_ENTR.UI : fenêtre, police saine, boutons, anneau...) s'il est chargé
-- AU MOMENT DE SERVIR, sinon un repli équivalent écrit ici sur Limule.UI (même règles : police Manrope saine,
-- coins S(10) lissés, couleurs lues au dessin). Plus aucune fonction de LimuleLib v2.
-- Dessins propres aux mini-jeux : fil épais lissé (disques de la texture ronde de la lib) et aiguille.
local M = LimuleMechanic
local UI = Limule.UI
local S = UI.S

-- Texte traduit : clé seule, ou clé + variables.
function M.T(cle, vars) return Limule.L(cle, vars) end

-- Sons d'outil gardés de la branche test (bruits métalliques au lieu des bips HL2), à la réussite / au raté d'un
-- geste ; les clics d'interface passent par les sons de la lib (K.Son).
M.SON_OK = "physics/metal/metal_solid_impact_soft1.wav"
M.SON_RATE = "physics/metal/metal_box_impact_soft2.wav"
function M.SonOutil(ok)
    surface.PlaySound(ok and M.SON_OK or M.SON_RATE)
end

-- === Repli du kit (sans lbdh_entrainements) ======================================
local R = M.KitRepli or {}
M.KitRepli = R

local function pxSain(px, w)
    if px == 18 then return 19 end
    if (px == 16 or px == 17) and w < 700 then return 15 end
    if px == 22 and w == 500 then return 21 end
    return px
end
local polices = {}
function R.Font(px, poids)
    local w = 400
    for _, g in ipairs({ 400, 500, 600, 700 }) do
        if math.abs(g - (poids or 500)) < math.abs(w - (poids or 500)) then w = g end
    end
    local final = pxSain(math.max(8, math.Round(S(px))), w)
    local nom = "LBDH_MECA." .. w .. "@" .. final
    if not polices[nom] then
        surface.CreateFont(nom, {
            font = (UI.Families and UI.Families.text and UI.Families.text[w]) or "Manrope",
            size = final, weight = w, extended = true, antialias = true,
        })
        polices[nom] = true
    end
    return nom
end

function R.Cadre(x, y, w, h, r, fond, bord)
    r = r or S(10)
    if bord then
        UI.RoundRect(x, y, w, h, r, bord)
        UI.RoundRect(x + 1, y + 1, w - 2, h - 2, math.max(r - 1, 0), fond)
    else
        UI.RoundRect(x, y, w, h, r, fond)
    end
end
function R.Carte(x, y, w, h, fond, bord)
    R.Cadre(x, y, w, h, S(10), fond or UI.Colors.Surface1, bord or UI.Colors.Line)
end
function R.Barre(x, y, w, h, frac, couleur)
    local C = UI.Colors
    frac = math.Clamp(tonumber(frac) or 0, 0, 1)
    UI.Pill(x, y, w, h, C.Surface3)
    if frac > 0.003 then UI.Pill(x, y, math.max(h, math.Round(w * frac)), h, couleur or C.Accent) end
end
local segs = { { nil, 0 }, { nil, 0 } }
function R.Anneau(cx, cy, r, ep, frac, couleur, alpha)
    local C = UI.Colors
    frac = math.Clamp(tonumber(frac) or 0, 0, 1)
    segs[1][1], segs[1][2] = couleur or (frac > 0.25 and C.Accent or C.Bad), frac
    segs[2][1], segs[2][2] = C.Surface3, 1 - frac
    if frac <= 0 then segs[1][2], segs[2][2] = 0, 1 end
    UI.Ring(cx, cy, r, ep, segs, alpha or (surface.GetAlphaMultiplier and surface.GetAlphaMultiplier()) or 1)
end
function R.Texte(t, px, poids, x, y, col, ax, ay)
    return draw.SimpleText(t or "", R.Font(px, poids), x, y, col or UI.Colors.Text, ax or TEXT_ALIGN_LEFT, ay or TEXT_ALIGN_TOP)
end
function R.TexteMid(t, px, poids, x, cy, col, ax)
    return UI.TextMid(t or "", R.Font(px, poids), x, cy, col or UI.Colors.Text, ax)
end
function R.Paragraphe(t, px, poids, x, y, maxW, col, dessiner)
    local font = R.Font(px, poids)
    local lignes = UI.Wrap(t or "", font, maxW)
    local lh = UI.LineH(font)
    if dessiner ~= false then
        for i, l in ipairs(lignes) do draw.SimpleText(l, font, x, y + (i - 1) * lh, col or UI.Colors.Text) end
    end
    return #lignes * lh
end
local SONS = { clic = "click", succes = "success", echec = "error", alerte = "warn", ouvrir = "open", fermer = "close",
    refus = "refused", choix = "pick", indice = "hint" }
function R.Son(nom, hauteur) return UI.Sound(SONS[nom] or nom, hauteur) end
function R.T(x) return isstring(x) and Limule.L(x) or tostring(x or "") end

function R.Bouton(parent, texte, onClick, opts)
    opts = opts or {}
    local b = vgui.Create("LimuleUIButton", parent)
    b.LabelFont = function() return R.Font(opts.petit and 15 or 19, 600) end
    if opts.petit then b:SetSmall(true) end
    local v = opts.variant
    b:SetVariant((v == "primary" or v == "ghost") and v or "secondary")
    if opts.icone then b:SetIcon(opts.icone) end
    b:SetLabel(texte or "")
    if onClick then b.DoClick = function(s) onClick(s) end end
    return b
end

-- Fenêtre de repli : voile, boîte centrée aux coins lissés, en-tête (icône, titre, sous-titre, croix), Échap.
local FEN = {}
function FEN:Init()
    self.limuleRoot = true
    self.opts = {}
    self:SetSize(ScrW(), ScrH())
    self:MakePopup()
    self:SetKeyboardInputEnabled(true)
    self.boite = vgui.Create("EditablePanel", self)
    self.boite.Paint = function(_, w, h) self:PaintBoite(w, h) end
    self.fermer = vgui.Create("LimuleUIIconButton", self.boite)
    self.fermer:SetIcon("x", 18)
    self.fermer:SetSize(S(34), S(34))
    self.fermer.DoClick = function() self:Fermer() end
    self.corps = vgui.Create("EditablePanel", self.boite)
end
function FEN:Corps() return self.corps end
function FEN:SetTitre(t, st) self.opts.titre = t if st ~= nil then self.opts.sousTitre = st end end
function FEN:PerformLayout(w, h)
    local bw = math.min(S(self.opts.largeur or 720), w - S(48))
    local bh = math.min(S(self.opts.hauteur or 560), h - S(48))
    self.boite:SetSize(bw, bh)
    self.boite:SetPos(math.Round((w - bw) / 2), math.Round((h - bh) / 2))
    self.fermer:SetPos(bw - S(18) - self.fermer:GetWide(), math.Round((S(76) - self.fermer:GetTall()) / 2))
    self.corps:SetPos(S(24), S(76))
    self.corps:SetSize(bw - S(48), bh - S(76) - S(24))
end
function FEN:Paint(w, h)
    local v = UI.Colors.Veil
    surface.SetDrawColor(v.r, v.g, v.b, v.a)
    surface.DrawRect(0, 0, w, h)
end
function FEN:PaintBoite(w, h)
    local C, o = UI.Colors, self.opts
    R.Cadre(0, 0, w, h, S(10), C.Bg, C.Line)
    local x, cy = S(24), S(38)
    if o.icone then
        UI.RoundRect(x, cy - S(20), S(40), S(40), S(10), UI.Mix(C.Surface2, C.Accent, 0.14))
        UI.DrawIcon(o.icone, x + S(20), cy, 20, C.Accent, "bold")
        x = x + S(54)
    end
    local maxW = w - x - S(70)
    if o.sousTitre and o.sousTitre ~= "" then
        UI.DrawFit(self.boite, o.titre or "", R.Font(25, 700), x, cy - S(13), maxW, C.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        UI.DrawFit(self.boite, o.sousTitre, R.Font(15, 500), x, cy + S(13), maxW, C.Text3, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    else
        UI.DrawFit(self.boite, o.titre or "", R.Font(25, 700), x, cy, maxW, C.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    surface.SetDrawColor(C.Line.r, C.Line.g, C.Line.b, C.Line.a or 255)
    surface.DrawRect(S(24), S(66), w - S(48), 1)
end
function FEN:OnKeyCodePressed(code) if code == KEY_ESCAPE then self:Fermer() end end
function FEN:Think()
    local lp = LocalPlayer()
    if IsValid(lp) and not lp:Alive() then self:Fermer() end
end
function FEN:Fermer()
    if self.closing then return end
    self.closing = true
    if self.opts.onClose then Limule.Try("lbdh_mecano onClose", self.opts.onClose, self) end
    UI.Sound("close")
    self:Remove()
end
function FEN:OnRemove() if R.Ouverte == self then R.Ouverte = nil end end
vgui.Register("LBDH_MECA_Fenetre", FEN, "EditablePanel")

function R.Fenetre(opts)
    if IsValid(R.Ouverte) then R.Ouverte:Fermer() end
    local f = vgui.Create("LBDH_MECA_Fenetre")
    f.opts = opts or {}
    f:InvalidateLayout(true)
    R.Ouverte = f
    UI.Sound("open")
    return f
end

hook.Add("OnPauseMenuShow", "lbdh_mecano_fenetre", function()
    if IsValid(UI.Dialog) then return end
    if IsValid(R.Ouverte) and not R.Ouverte.closing then
        R.Ouverte:Fermer()
        return false
    end
end)

-- Kit à utiliser maintenant : celui des entraînements s'il est complet, sinon le repli.
function M.K()
    local K = LBDH_ENTR and LBDH_ENTR.UI
    if K and K.Fenetre and K.Font and K.Bouton and K.Anneau and K.Carte and K.Barre and K.Son then return K end
    return R
end

-- === Dessins des mini-jeux ======================================================
-- Texture ronde lissée livrée avec la lib (materials/limule/circle.png) : sert de « tampon » pour un fil épais
-- aux bords doux, et étirée en ellipse pour une aiguille (pas de trait crénelé surface.DrawLine).
local DISQUE = Material("limule/circle.png", "smooth mips")
M.DisqueOk = DISQUE and not DISQUE:IsError()

-- Fil droit d'épaisseur ep (px écran) entre deux points, couleur opaque.
function M.Trait(x1, y1, x2, y2, ep, col)
    local dx, dy = x2 - x1, y2 - y1
    local len = math.sqrt(dx * dx + dy * dy)
    local n = math.max(1, math.ceil(len / math.max(1, ep * 0.4)))
    local r = ep / 2
    surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
    if M.DisqueOk then
        surface.SetMaterial(DISQUE)
        for i = 0, n do
            local t = i / n
            surface.DrawTexturedRect(x1 + dx * t - r, y1 + dy * t - r, ep, ep)
        end
    else
        draw.NoTexture()
        for i = 0, n do
            local t = i / n
            surface.DrawRect(x1 + dx * t - r, y1 + dy * t - r, ep, ep)
        end
    end
end

-- Câble qui pend un peu (courbe de Bézier cubique), de (x1, y1) à (x2, y2).
local PTS = 20
function M.Cable(x1, y1, x2, y2, ep, col, mou)
    local dx = x2 - x1
    mou = mou or math.abs(dx) * 0.12
    local c1x, c1y = x1 + dx * 0.4, y1 + mou
    local c2x, c2y = x2 - dx * 0.4, y2 + mou
    local px, py = x1, y1
    for i = 1, PTS do
        local t = i / PTS
        local u = 1 - t
        local x = u * u * u * x1 + 3 * u * u * t * c1x + 3 * u * t * t * c2x + t * t * t * x2
        local y = u * u * u * y1 + 3 * u * u * t * c1y + 3 * u * t * t * c2y + t * t * t * y2
        M.Trait(px, py, x, y, ep, col)
        px, py = x, y
    end
end

-- Aiguille : ellipse étirée de (cx, cy) vers l'angle ang (degrés, 0 = haut, sens horaire), longueur len.
function M.Aiguille2D(cx, cy, ang, len, ep, col)
    local rad = math.rad(ang)
    local mx, my = cx + math.sin(rad) * len / 2, cy - math.cos(rad) * len / 2
    surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
    if M.DisqueOk then
        surface.SetMaterial(DISQUE)
        surface.DrawTexturedRectRotated(mx, my, len, ep, 90 - ang)
    else
        draw.NoTexture()
        surface.DrawTexturedRectRotated(mx, my, len, ep, 90 - ang)
    end
end

-- Touche dessinée (« Clic gauche », « E ») : renvoie la largeur.
function M.Touche(texte, x, cy, px)
    local K, C = M.K(), UI.Colors
    px = px or 15
    local font = K.Font(px, 700)
    local w = UI.TextW(texte, font) + S(14)
    local h = S(px + 11)
    K.Cadre(x, cy - h / 2, w, h, S(6), C.Surface3, C.Line2)
    UI.TextMid(texte, font, x + w / 2, cy, C.Text, TEXT_ALIGN_CENTER)
    return w
end

-- Nom lisible d'une commande (« +attack » -> « Clic gauche »).
function M.NomTouche(commande, repliCle)
    local b = input.LookupBinding(commande)
    if not b then return M.T(repliCle) end
    b = string.upper(b)
    if b == "MOUSE1" then return M.T("lbdh_mecano.hud.clic_g") end
    if b == "MOUSE2" then return M.T("lbdh_mecano.hud.clic_d") end
    return b
end


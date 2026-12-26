-- oink.industries
-- lua source: addons/lbdh_menu_c/lua/lbdh_menu_c/cl_vgui.lua
--[[ Menu C : panneaux propres au menu (tuiles, lignes, liens, bulle, bascule des modes, carte du joueur).

     Refait le 10/11 avec les composants de LimuleLib v3. Ce que la lib fournit tel quel est pris tel quel, dans
     cl_menu.lua : cadres LimuleUISurface, zone qui défile LimuleUIScroll, grille LimuleUIGrid, actions rapides et
     bascule des modes en LimuleUIButton. Ce fichier ne garde que ce que la lib n'a pas :
       - la tuile (icône au-dessus du libellé) et le lien rond : des LimuleUIIconButton dont le dessin est repris ;
       - la ligne de liste (icône et libellé alignés à gauche) : un LimuleUIButton dont le dessin est repris ;
       - la gélule des liens, la bulle à deux lignes, la carte du joueur : dessinées par UI.RoundRect, UI.Pill,
         UI.DrawIcon et UI.TextMid.
     Polices UI.Font aux tailles sûres (13, 14), icônes en 14 ou 18, couleurs lues dans UI.Colors au dessin
     (l'or de lbdh_limule3 arrive après le chargement). Le son du clic vient des boutons de la lib.
     Aucun panneau ne s'appelle ContextMenu / DMenuOption / GModBase (liste d'improved_admin_system). ]]

local M = LBDH_MenuC

local function S(v) return Limule.UI.S(v) end

--[[ Rangée des tuiles, posée dans le cadre de la barre : un filet isole « Réglages » des raccourcis de jeu ]]

local RANGEE = {}
function RANGEE:Paint(w, h)
    local P = M.P
    local t = P and P.tuileVolet
    if IsValid(t) and P.tuiles[1] ~= t then
        local x = t:GetX() - math.ceil(S(M.Config.Tuile.gap) / 2) - 1
        M.Filet(x, (t._by or t:GetY()) + S(10), 1, t:GetTall() - S(20))
    end
    return true
end
vgui.Register("LBDH_MenuC_Rangee", RANGEE, "Panel")

--[[ Colonne de liens : gélule qui porte les ronds, filet entre deux groupes ]]

local COLONNE = {}
function COLONNE:Paint(w, h)
    local UI, C = Limule.UI, Limule.UI.Colors
    -- gélule debout : boîte bordée de la lib, rayon d'une demi-largeur (UI.Pill ne sait faire que des pilules couchées)
    UI.Box(0, 0, w, h, C.Surface1, C.Line, math.floor(w / 2))
    local P = M.P
    for _, y in ipairs(P and P.sepsLiens or {}) do M.Filet(S(12), y, w - S(24), 1) end
    return true
end
vgui.Register("LBDH_MenuC_Colonne", COLONNE, "Panel")

--[[ Tuile 88x64 (M.Config.Tuile) posée sur la barre : rien au repos, fond doré au survol
     (« Réglages » reste dorée tant que son volet est ouvert). Bouton icône de la lib, libellé dessous. ]]

local TUILE = {}
function TUILE:Setup(def)
    self.def = def
    self:SetIcon(def.ico or "puzzle-piece", 18)
    self.noClickSound = def.volet and true or nil -- la tuile du volet joue son ouverture / sa fermeture (cl_menu.lua)
    return self
end
function TUILE:OnCursorEntered() M.Son("hover") end
function TUILE:DoClick()
    if self.def then M.Appeler(self.def.action) end
end
function TUILE:Paint(w, h)
    local UI, C, d = Limule.UI, Limule.UI.Colors, self.def
    if not d then return true end
    local actif = d.volet and M.VoletOuvert and M.VoletOuvert()
    local hov = UI.Anim(self, "h", (actif or self:IsHovered()) and 1 or 0, 18)
    if hov > 0.004 then
        UI.RoundRect(0, 0, w, h, S(6), UI.LerpColor(UI.PC(self, "bg"), hov, C.Surface1, M.Hov()))
    end
    local col = UI.LerpColor(UI.PC(self, "fg"), hov, C.Text2, C.Accent)
    -- Survol : l'icône monte de 2 px et un trait or s'ouvre depuis le centre, sous le libellé.
    -- Appui : icône et libellé descendent d'un pixel, comme les boutons de la lib.
    local appui = self:IsDown() and 1 or 0
    local cy = math.Round(h / 2 - S(9) - S(2) * hov) + appui
    if hov > 0.004 then
        local lw = math.Round((w - S(32)) * hov)
        UI.Pill(math.Round(w / 2 - lw / 2), h - S(5), lw, math.max(2, S(2)), UI.Alpha(C.Accent, 255 * hov))
    end
    UI.DrawIcon(d.ico or "puzzle-piece", w / 2, cy, 18, col)
    UI.TextMidFit(self, d.label or "", UI.Font(13, 600), w / 2, h / 2 + S(16) + appui, w - S(6), col, TEXT_ALIGN_CENTER)
    if d.volet then UI.DrawIcon(actif and "caret-up" or "caret-down", w - S(11), S(11), 14, col) end
    return true
end
vgui.Register("LBDH_MenuC_Tuile", TUILE, "LimuleUIIconButton")

--[[ Filet entre deux sections du panneau du bas ]]

local SEP = {}
function SEP:Init() self:SetMouseInputEnabled(false) end
function SEP:Paint(w, h)
    M.Filet(S(6), math.floor(h / 2), w - S(12), 1)
    return true
end
vgui.Register("LBDH_MenuC_Sep", SEP, "Panel")

--[[ Survol commun aux lignes : fond doré opaque et barre or 3 px à gauche ]]

-- base : fond au repos (nil = rien, Surface1 du parent)
local function FondSurvol(pnl, w, h, hov, danger, base)
    local UI, C = Limule.UI, Limule.UI.Colors
    if hov <= 0.004 then
        if base then UI.RoundRect(0, 0, w, h, S(6), base) end
        return
    end
    UI.RoundRect(0, 0, w, h, S(6), UI.LerpColor(UI.PC(pnl, "bg"), hov, base or C.Surface1, danger and M.HovBad() or M.Hov()))
    UI.RoundRect(0, S(8), math.max(2, S(3)), h - S(16), S(2), UI.Alpha(danger and C.Bad or C.Accent, 255 * hov))
end
M.FondSurvol = FondSurvol

--[[ Ligne de liste : 36 px, icône 18, libellé 14 à gauche, chevron à droite pour une section repliable.
     Bouton de la lib (libellé, icône, son du clic, grisé) dont le contenu est aligné à gauche. ]]

local LIGNE = {}
function LIGNE:Setup(def)
    self.def = def
    self:SetIcon(def.ico or "dot")
    self:SetLabel(def.label or "")
    self.noClickSound = def.sansSon and true or nil -- la section repliable joue son propre son
    return self
end
function LIGNE:OnCursorEntered() M.Son("hover") end
function LIGNE:DoClick()
    if self.def then M.Appeler(self.def.Func) end
end
function LIGNE:Paint(w, h)
    local UI, C, d = Limule.UI, Limule.UI.Colors, self.def
    if not d then return true end
    local hov = UI.Anim(self, "h", self:IsHovered() and 1 or 0, 18)
    FondSurvol(self, w, h, hov)
    local txt = UI.LerpColor(UI.PC(self, "fg"), hov, C.Text, C.AccentHover)
    local ico = UI.LerpColor(UI.PC(self, "ic"), hov, C.Text2, C.Accent)
    local cy = h / 2 + (self:IsDown() and 1 or 0) -- appui : le contenu descend d'un pixel, comme les boutons de la lib
    UI.DrawIcon(d.ico or "dot", S(20), cy, 18, ico)
    local xt = S(42)
    local reserve = 0
    if d.chevron ~= nil then
        UI.DrawIcon(d.chevron() and "caret-up" or "caret-down", w - S(17), cy, 14, ico)
        reserve = S(22)
    end
    UI.TextMidFit(self, d.label or "", UI.Font(14, 600), xt, cy, w - xt - S(10) - reserve, txt)
    return true
end
vgui.Register("LBDH_MenuC_Ligne", LIGNE, "LimuleUIButton")

--[[ Lien : bouton rond 40 px (bouton icône de la lib), bulle au survol, badge de camp ]]

-- Logos ronds des liens (image de la config), chargés une fois ; nil si le fichier n'est pas arrivé chez le joueur.
local logos = {}
local function Logo(chemin)
    if not chemin then return nil end
    local m = logos[chemin]
    if m == nil then
        m = Material(chemin, "smooth mips")
        if not m or m:IsError() then m = false end
        logos[chemin] = m
    end
    return m or nil
end

local ROND = {}
function ROND:Setup(def)
    self.def = def
    self:SetIcon(def.ico or "link", 18, def.style)
    return self
end
function ROND:OnCursorEntered()
    M.Son("hover")
    if self.def and M.MontrerBulle then M.MontrerBulle(self, self.def.titre, self.def.sous) end
end
function ROND:OnCursorExited()
    if M.CacherBulle then M.CacherBulle(self) end
end
function ROND:DoClick()
    if self.def and isstring(self.def.url) and self.def.url ~= "" then gui.OpenURL(self.def.url) end
end
function ROND:Paint(w, h)
    local UI, C, d = Limule.UI, Limule.UI.Colors, self.def
    if not d then return true end
    local hov = UI.Anim(self, "h", self:IsHovered() and 1 or 0, 18)
    -- Appui : le logo se resserre d'un pixel dans son filet, l'icône descend d'un pixel (boutons de la lib).
    local appui = self:IsDown() and 1 or 0
    local logo = Logo(d.image)
    if logo then
        -- Le logo en couleur remplit le rond ; un filet de 2 px, or au survol, le détache du jeu.
        UI.Pill(0, 0, w, h, UI.LerpColor(UI.PC(self, "li"), hov, C.Line, C.Accent))
        local i = S(2) + appui
        surface.SetMaterial(logo)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRect(i, i, w - i * 2, h - i * 2)
        draw.NoTexture()
        return true
    end
    if d.fond then
        -- Rond de couleur (config fond / teinte), même filet or au survol que les logos.
        UI.Pill(0, 0, w, h, UI.LerpColor(UI.PC(self, "li"), hov, C.Line, C.Accent))
        local i = S(2)
        UI.Pill(i, i, w - i * 2, h - i * 2, d.fond)
        UI.DrawIcon(d.ico or "link", w / 2, h / 2 + appui, 18, d.teinte or C.Text, d.style or "fill")
        return true
    end
    -- Logo pas arrivé chez le joueur : icône de la lib, et le camp en pastille.
    M.PiluleFilet(0, 0, w, h, UI.LerpColor(UI.PC(self, "bg"), hov, C.Surface1, M.Hov()),
        UI.LerpColor(UI.PC(self, "li"), hov, C.Line, UI.Mix(C.Line, C.Accent, 0.5)))
    UI.DrawIcon(d.ico or "link", w / 2, h / 2 + appui, 18, UI.LerpColor(UI.PC(self, "ic"), hov, C.Text2, C.Accent))
    if d.badge then
        local f = UI.Font(13, 700)
        local bw, bh = UI.TextW(d.badge, f) + S(8), S(18)
        local bx, by = w - bw + S(4), h - bh + S(4)
        M.PiluleFilet(bx, by, bw, bh, C.Surface3, C.Line2)
        UI.TextMid(d.badge, f, bx + bw / 2, by + bh / 2, C.Text, TEXT_ALIGN_CENTER)
    end
    return true
end
vgui.Register("LBDH_MenuC_Rond", ROND, "LimuleUIIconButton")

--[[ Bulle : titre et sous-titre, posée à côté du lien ou au-dessus de l'action (l'info-bulle de la lib n'a
     qu'une ligne et se pose dessous : elle couvrirait le lien suivant). Ne capte pas la souris. ]]

local BULLE = {}
function BULLE:Init()
    self:SetMouseInputEnabled(false)
    self.titre, self.sous = "", ""
end
function BULLE:Setup(titre, sous)
    self.titre, self.sous = titre or "", sous or ""
    local UI = Limule.UI
    local w = math.max(UI.TextW(self.titre, UI.Font(14, 600)), self.sous ~= "" and UI.TextW(self.sous, UI.Font(13, 500)) or 0)
    self:SetSize(w + S(12) * 2, self.sous ~= "" and S(50) or S(32))
end
function BULLE:Paint(w, h)
    local UI, C = Limule.UI, Limule.UI.Colors
    UI.Box(0, 0, w, h, C.Surface2, C.Line2)
    if self.sous ~= "" then
        UI.TextMid(self.titre, UI.Font(14, 600), S(12), S(16), C.Text)
        UI.TextMid(self.sous, UI.Font(13, 500), S(12), S(35), C.Text3)
    else
        UI.TextMid(self.titre, UI.Font(14, 600), S(12), h / 2, C.Text)
    end
    return true
end
vgui.Register("LBDH_MenuC_Bulle", BULLE, "Panel")

--[[ Bascule Mode RP / Mode admin : deux boutons de la lib côte à côte dans un cadre, celui du mode en cours
     en variante « secondary », l'autre en « ghost ». L'état est relu à chaque image (il vient du serveur). ]]

local MODES = {}
function MODES:Init()
    self.boutons = {}
    for i, d in ipairs({ { "user", "Mode RP", false }, { "shield-check", "Mode admin", true } }) do
        local b = vgui.Create("LimuleUIButton", self)
        b:SetIcon(d[1])
        b:SetLabel(d[2])
        b.versAdmin = d[3]
        b.noClickSound = true -- son de bascule, joué ici
        b.DoClick = function()
            if d[3] == M.EnModeAdmin() then return end
            M.Son(d[3] and "toggle_on" or "toggle_off")
            M.Basculer(self.staff, d[3])
        end
        self.boutons[i] = b
    end
end
function MODES:Setup(staff)
    self.staff = staff
    return self
end
function MODES:PerformLayout(w, h)
    local pad = S(3)
    local x0, y0, w0, h0 = S(4), S(2), w - S(8), S(36)
    local cw = math.floor((w0 - pad * 3) / 2)
    for i, b in ipairs(self.boutons) do
        b:SetPos(x0 + pad + (i - 1) * (cw + pad), y0 + pad)
        b:SetSize(cw, h0 - pad * 2)
    end
end
function MODES:Think()
    local admin = M.EnModeAdmin()
    for _, b in ipairs(self.boutons) do
        b:SetVariant(b.versAdmin == admin and "secondary" or "ghost")
    end
end
function MODES:Paint(w, h)
    local UI, C = Limule.UI, Limule.UI.Colors
    UI.Box(S(4), S(2), w - S(8), S(36), C.Bg, C.Line)
    return true
end
vgui.Register("LBDH_MenuC_Modes", MODES, "Panel")

--[[ Carte du joueur : portrait (tête cadrée), nom, solde, poste en pastille, régiment ]]

M.HauteurCarte = 88  -- px à 1080p : portrait 56 et 16 de marge
local PORTRAIT, MARGE = 56, 16

--[[ Coins du modèle masqués : le portrait garde des coins ronds et son filet. Le modèle 3D est dessiné par le
     moteur dans un carré ; chaque coin est recouvert par la couleur du cadre puis par deux quarts de disque (filet,
     fond du portrait) tirés de la texture de cercle de la lib, celle dont UI.RoundRect tire ses coins.
     Dépendance à connaître : « limule/circle.png » est un fichier de la lib, pas une fonction de son API. Si une
     mise à jour le renomme, le portrait redevient carré, sans erreur (test IsError ci-dessous) : à revoir alors. ]]
local CERCLE = Material("limule/circle.png", "smooth mips")
local MONO = { mono = true } -- option de UI.Font pour le solde (une seule table, pas une par image)
local function MasqueCoins(pnl, w, h)
    if CERCLE:IsError() then return end
    local C = Limule.UI.Colors
    local r = S(10) - 1
    if r < 2 then return end
    local fond = C.Surface2
    local coins = pnl._coins
    if not coins or pnl._coinsW ~= w or pnl._coinsR ~= r then
        coins = {
            { 0, 0, 0, 0, 0.5, 0.5, -1, -1 },
            { w - r, 0, 0.5, 0, 1, 0.5, 0, -1 },
            { 0, h - r, 0, 0.5, 0.5, 1, -1, 0 },
            { w - r, h - r, 0.5, 0.5, 1, 1, 0, 0 },
        }
        pnl._coins, pnl._coinsW, pnl._coinsR = coins, w, r
    end
    for _, c in ipairs(coins) do
        draw.NoTexture()
        surface.SetDrawColor(C.Surface1.r, C.Surface1.g, C.Surface1.b, 255)
        surface.DrawRect(c[1], c[2], r, r)
        surface.SetMaterial(CERCLE)
        surface.SetDrawColor(C.Line.r, C.Line.g, C.Line.b, 255)
        surface.DrawTexturedRectUV(c[1] + c[7], c[2] + c[8], r + 1, r + 1, c[3], c[4], c[5], c[6])
        surface.SetDrawColor(fond.r, fond.g, fond.b, 255)
        surface.DrawTexturedRectUV(c[1], c[2], r, r, c[3], c[4], c[5], c[6])
    end
    draw.NoTexture()
end

local CARTE = {}
function CARTE:Init()
    self.d = {}
    local mp = vgui.Create("DModelPanel", self)
    mp:SetMouseInputEnabled(false)
    mp:SetFOV(38)
    mp.LayoutEntity = function(s, ent)
        if s.os then
            local pos = ent:GetBonePosition(s.os)
            if pos then
                s:SetLookAt(pos)
                s:SetCamPos(pos + Vector(20, 0, 0.5))
            end
        end
    end
    mp.PaintOver = MasqueCoins
    self.mp = mp
end
function CARTE:PerformLayout(w, h)
    local t = S(PORTRAIT)
    self.mp:SetPos(S(MARGE) + 1, S(MARGE) + 1)
    self.mp:SetSize(t - 2, t - 2)
end
-- À l'ouverture : textes et modèle (seulement s'il a changé).
function CARTE:Maj(d)
    d = d or {}
    self.d = d
    local poste = d.poste or d.role
    self.poste = isstring(poste) and poste ~= "" and M.SansSymbole(poste) or nil
    local ply = LocalPlayer()
    local mdl = ply:GetModel()
    local mp = self.mp
    if mdl ~= self.mdl then
        self.mdl = mdl
        mp:SetModel(mdl)
        mp.os = nil
        local ent = mp.Entity
        if IsValid(ent) then
            local seq = ent:LookupSequence("idle_all_01")
            if seq and seq >= 0 then ent:ResetSequence(seq) end
            mp.os = ent:LookupBone("ValveBiped.Bip01_Head1")
            if not mp.os then
                mp:SetLookAt(Vector(0, 0, 62))
                mp:SetCamPos(Vector(28, 0, 62))
            end
        end
    end
    local ent = mp.Entity
    if IsValid(ent) then
        ent:SetSkin(ply:GetSkin())
        for i = 0, ply:GetNumBodyGroups() - 1 do ent:SetBodygroup(i, ply:GetBodygroup(i)) end
        -- GetPlayerColor n'existe que si la classe de joueur déclare PlayerColor
        local col = isfunction(ply.GetPlayerColor) and ply:GetPlayerColor() or nil
        if isvector(col) then ent.GetPlayerColor = function() return col end end
    end
end
function CARTE:Paint(w, h)
    local UI, C, d = Limule.UI, Limule.UI.Colors, self.d
    local t, px, py = S(PORTRAIT), S(MARGE), S(MARGE)
    UI.RoundRect(px, py, t, t, S(10), C.Line)
    UI.RoundRect(px + 1, py + 1, t - 2, t - 2, S(10) - 1, C.Surface2)

    -- Ligne 1 : nom, solde à droite (chiffre à chasse fixe + unité). Ligne 2 : poste en pastille or, régiment en gris.
    local xr, y1, y2 = w - S(MARGE), py + S(16), py + S(41)
    local xt = px + t + S(14)
    local payW = 0
    if d.solde then
        local fv, fu = UI.Font(13, 500, MONO), UI.Font(13, 600)
        local uw = d.unite and d.unite ~= "" and (UI.TextW(d.unite, fu) + S(5)) or 0
        if uw > 0 then UI.TextMid(d.unite, fu, xr, y1, C.Text3, TEXT_ALIGN_RIGHT) end
        UI.TextMid(d.solde, fv, xr - uw, y1, C.Text, TEXT_ALIGN_RIGHT)
        payW = UI.TextW(d.solde, fv) + uw
    end
    UI.TextMidFit(self, d.nom or "", UI.Font(14, 700), xt, y1, xr - xt - (payW > 0 and payW + S(12) or 0), C.Text)

    local x2 = xt
    if self.poste then
        -- pastille : fond teinté opaque (UI.Mix), texte or ; elle ne prend jamais plus des deux tiers de la ligne
        local fp = UI.Font(13, 600)
        local texte = UI.Ellipsis(self.poste, fp, math.floor((xr - xt) * 0.66) - S(16))
        local pw, ph = UI.TextW(texte, fp) + S(16), S(22)
        UI.RoundRect(xt, math.Round(y2 - ph / 2), pw, ph, S(6), UI.Mix(C.Surface1, C.Accent, 0.14))
        UI.TextMid(texte, fp, xt + pw / 2, y2, C.Accent, TEXT_ALIGN_CENTER)
        x2 = xt + pw + S(8)
    end
    if d.regiment and xr - x2 > S(24) then
        UI.TextMidFit(self, d.regiment, UI.Font(13, 500), x2, y2, xr - x2, C.Text3)
    end
    return true
end
vgui.Register("LBDH_MenuC_Carte", CARTE, "Panel")


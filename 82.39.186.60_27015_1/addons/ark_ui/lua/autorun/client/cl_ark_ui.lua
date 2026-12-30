-- oink.industries
-- lua source: addons/ark_ui/lua/autorun/client/cl_ark_ui.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- ============================================================================
--  ARK_UI — SYSTÈME DE DESIGN ARKAÏA (client)
--
--  Un seul endroit pour l'apparence de TOUTE l'interface du serveur : jetons
--  (couleurs, espacements, rayons, typo) + composants prêts à l'emploi.
--  Un addon n'écrit plus de `draw.RoundedBox` à la main : il assemble.
--
--      local UI = ARK_UI
--      local f  = UI.Frame{ title = "DIRECTION DE L'HOPITAL", sub = "Konoha",
--                           w = 980, h = 660, accent = UI.CYAN }
--      local tabs = UI.Tabs(f.Body, { "VUE", "PERSONNEL" }, function(i) ... end)
--      UI.Stat(f.Body, "REVENUS", "8 520 ryos", UI.GOLD)
--      UI.Button(f.Body, "APPLIQUER", { style = "primary", onClick = fn })
--
--  Principes tenus :
--   · rendu RNDX (coins ronds vrais + ombres douces), jamais de bord dur ;
--   · tout est animé (survol, appui, ouverture) avec une horloge locale ;
--   · zéro allocation par frame — couleurs scratch, aucune table dans Paint ;
--   · échelle unique : dessiné pour 1080p, tout suit la hauteur d'écran ;
--   · le clavier n'est pris QUE par les champs de saisie (on parle en jeu).
--
--  Voir UI_AVANCEE.md pour la recette détaillée.
-- ============================================================================

if not CLIENT then return end

local RNDX = include("rndx.lua")

ARK_UI = ARK_UI or {}
local UI = ARK_UI

UI.RNDX   = RNDX
UI.Draw   = RNDX.Draw
UI.Out    = RNDX.DrawOutlined
UI.Shadow = RNDX.DrawShadows
UI.Blur   = RNDX.DrawBlur
UI.NO_TL, UI.NO_TR, UI.NO_BL, UI.NO_BR = RNDX.NO_TL, RNDX.NO_TR, RNDX.NO_BL, RNDX.NO_BR

-- ----------------------------------------------------------------------------
-- 1. Jetons — l'échelle, les couleurs, les rayons
-- ----------------------------------------------------------------------------

-- tout est dessiné pour 1080p et suit la hauteur d'écran
function UI.S(v) return math.max(1, math.floor(v * (ScrH() / 1080))) end
local S = UI.S

-- rythme d'espacement : on ne pose JAMAIS une marge au hasard
UI.SP = { xs = 4, sm = 8, md = 14, lg = 22, xl = 34 }
-- rayons
UI.R  = { sm = 6, md = 10, lg = 16, xl = 22, pill = 999 }

-- fond
UI.BG        = Color(9, 12, 18)          -- voile plein écran
UI.SURFACE   = Color(19, 24, 33)         -- fenêtre
UI.SURFACE_2 = Color(26, 33, 45)         -- carte posée sur la fenêtre
UI.SURFACE_3 = Color(34, 43, 58)         -- carte survolée
UI.INPUT     = Color(13, 17, 24)
UI.BORDER    = Color(44, 55, 74)
UI.BORDER_2  = Color(60, 75, 99)

-- texte
UI.TEXT      = Color(232, 238, 246)
UI.MUTED     = Color(146, 160, 181)
UI.DIM       = Color(97, 110, 131)

-- accents (l'identité du serveur = l'or ; chaque système peut prendre le sien)
UI.GOLD      = Color(232, 168, 72)
UI.CYAN      = Color(64, 196, 208)
UI.VIOLET    = Color(150, 120, 235)
UI.SUCCESS   = Color(76, 189, 118)
UI.DANGER    = Color(226, 84, 84)
UI.WARN      = Color(236, 176, 70)
UI.INFO      = Color(86, 152, 230)
UI.WHITE     = Color(255, 255, 255)
UI.BLACK     = Color(0, 0, 0)

UI.ACCENT    = UI.GOLD   -- accent par défaut

-- ombres : trois profondeurs, jamais autre chose
UI.SHADOW    = Color(0, 0, 0, 230)

-- couleurs scratch (aucune allocation dans un Paint)
local sc1, sc2, sc3 = Color(0, 0, 0), Color(0, 0, 0), Color(0, 0, 0)
local function C(sc, col, a)
    sc.r, sc.g, sc.b, sc.a = col.r, col.g, col.b, a or col.a
    return sc
end
UI.C = function(col, a) return C(sc1, col, a) end

-- mélange sans allouer (survols animés)
local function Mix(sc, a, b, t)
    t = math.Clamp(t, 0, 1)
    sc.r = a.r + (b.r - a.r) * t
    sc.g = a.g + (b.g - a.g) * t
    sc.b = a.b + (b.b - a.b) * t
    sc.a = (a.a or 255) + ((b.a or 255) - (a.a or 255)) * t
    return sc
end
UI.Mix = function(a, b, t) return Mix(sc2, a, b, t) end

function UI.EaseOut(t) local u = 1 - t return 1 - u * u * u end
function UI.EaseOutBack(t)
    local c1, c3 = 1.70158, 2.70158
    local u = t - 1
    return 1 + c3 * u * u * u + c1 * u * u
end

-- approche encadrée : sert à TOUTES les animations de survol
function UI.Approach(cur, target, dt, speed)
    return cur + (target - cur) * math.Clamp(dt * (speed or 12), 0, 1)
end

-- ----------------------------------------------------------------------------
-- 2. Typographie
-- ----------------------------------------------------------------------------

UI.Fonts = {
    Display = { "Chinese Rocks Rg",  42 },  -- titre de fenêtre
    H1      = { "Chinese Rocks Rg",  30 },  -- titre de section / de dialogue
    H2      = { "Chinese Rocks Rg",  22 },  -- onglets, boutons
    Body    = { "Poppins",           21 },  -- texte courant
    BodyB   = { "Poppins",           21 },  -- (semi-bold)
    Lead    = { "Poppins",           30 },  -- phrase mise en avant (motif d'un avertissement)
    Small   = { "Poppins",           17 },  -- légendes
    Tiny    = { "Poppins",           15 },  -- surtitres
    Num     = { "Chakra Petch",      32 },  -- chiffres mis en avant
    NumBig  = { "Chakra Petch",      48 },
}

local function BuildFonts()
    for name, def in pairs(UI.Fonts) do
        surface.CreateFont("ArkUI_" .. name, {
            font = def[1], size = S(def[2]),
            weight = (name == "BodyB" or name == "H2") and 700 or 500,
            antialias = true, extended = true,
        })
    end
end
BuildFonts()
hook.Add("OnScreenSizeChanged", "ARK_UI_Fonts", BuildFonts)

function UI.F(name) return "ArkUI_" .. name end

-- texte tronqué proprement (jamais de débordement hors carte)
function UI.Clip(text, font, maxW)
    surface.SetFont(font)
    local w = surface.GetTextSize(text)
    if w <= maxW then return text end
    local out = text
    while #out > 1 do
        out = string.sub(out, 1, #out - 1)
        surface.SetFont(font)
        if surface.GetTextSize(out .. "...") <= maxW then return out .. "..." end
    end
    return text
end

-- ----------------------------------------------------------------------------
-- 3. Primitives de dessin
-- ----------------------------------------------------------------------------

-- carte : ombre douce + fond + liseré. LA brique de base.
function UI.Panel(x, y, w, h, col, radius, border)
    radius = radius or UI.R.lg
    UI.Shadow(S(radius), x, y, w, h, C(sc3, UI.SHADOW, 190), S(26), S(34))
    UI.Draw(S(radius), x, y, w, h, col or UI.SURFACE)
    if border ~= false then
        UI.Out(S(radius), x, y, w, h, border or UI.BORDER, 1)
    end
end

-- liseré d'accent à gauche d'une carte (identité visuelle des tuiles)
function UI.AccentBar(x, y, h, col, radius)
    UI.Draw(S(radius or UI.R.sm), x, y, S(3), h, col)
end

-- séparateur
function UI.Sep(x, y, w, alpha)
    UI.Draw(0, x, y, w, 1, C(sc3, UI.BORDER, alpha or 140))
end

-- pastille (statut, rôle, étiquette)
function UI.Pill(x, y, text, col, font)
    font = font or UI.F("Tiny")
    surface.SetFont(font)
    local tw, th = surface.GetTextSize(text)
    local pw, ph = tw + S(18), th + S(8)
    UI.Draw(S(UI.R.pill), x, y, pw, ph, C(sc3, col, 42))
    draw.SimpleText(text, font, x + pw * 0.5, y + ph * 0.5, col,
        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    return pw, ph
end

-- ----------------------------------------------------------------------------
-- 3 bis. ÉCHAP
-- ----------------------------------------------------------------------------
--
--  ÉCHAP FERME LA FENÊTRE DU DESSUS, ET N'OUVRE RIEN D'AUTRE.
--
--  Il faut DEUX portes, et aucune des deux ne suffit seule :
--
--    · `OnPauseMenuShow` — quand le moteur nous laisse voir l'appui ;
--    · `ARK_EscapeCapture` — le crochet maison que le menu échap du serveur
--      interroge AVANT de s'ouvrir. `ark_escape_menu` s'enregistre avant nous
--      (ordre alphabétique) et renvoie `false` sur TOUS ses chemins : sans cette
--      demande explicite, la chaîne s'arrête chez lui et ÉCHAP n'ouvre que son
--      menu — par-dessus la fenêtre qu'on voulait fermer.
--
--  C'EST CE QUI MANQUAIT ICI, ET ÇA MANQUAIT DONC PARTOUT. Les fenêtres se
--  contentaient de SURVEILLER `gui.IsGameUIVisible()` dans leur `Think` pour
--  rattraper le menu après coup : c'est une course contre le moteur, que le
--  moteur gagne. Le joueur voyait son menu ÉCHAP s'ouvrir par-dessus son écran.
--  Le motif correct est celui d'`ark_qte` et de l'opération médicale ; il vit
--  maintenant ici, donc tout écran de la charte en hérite sans rien écrire.
--
--  La surveillance du `Think` est CONSERVÉE en filet — vieux build, ou autre
--  addon qui coupe la chaîne avant nous — mais elle ne devrait plus jamais
--  servir.

--- La pile des panneaux qui prennent ÉCHAP, du plus ancien au plus récent.
---
--- Une PILE et pas un simple « panneau courant » : un dialogue de confirmation
--- s'ouvre par-dessus une fenêtre, et ÉCHAP doit annuler le dialogue d'abord,
--- puis fermer la fenêtre au second appui. Avec une seule référence, le premier
--- ÉCHAP fermait les deux — ou pire, le mauvais des deux.
UI.PileEchap = UI.PileEchap or {}

--- Inscrit un panneau. `fermer` est appelée avec le panneau en argument.
function UI.PrendreEchap(p, fermer)
    if not IsValid(p) or not isfunction(fermer) then return end

    -- On balaie les morts À L'INSCRIPTION. Un panneau fermé au bouton ou par du
    -- code reste dans la pile : lui imposer un `OnRemove` de plus, ce serait
    -- ajouter un crochet à CHAQUE fenêtre du serveur pour un ménage qui coûte
    -- une boucle sur trois entrées, une fois par ouverture d'écran.
    for i = #UI.PileEchap, 1, -1 do
        if not IsValid(UI.PileEchap[i].p) then table.remove(UI.PileEchap, i) end
    end

    UI.PileEchap[#UI.PileEchap + 1] = { p = p, fermer = fermer }
end

local function EchapUI()
    -- ARK_MENU GARDE SES ÉCRANS. Le grand menu (inventaire, boutique, escouade,
    -- CRÉATION DE PERSONNAGE) a déjà son chemin de fermeture : le bind
    -- `cancelselect`, qui respecte son drapeau `Locked`.
    --
    -- ET C'EST UN GARDE-FOU, PAS UNE POLITESSE. `ARK_MENU_PreventPause`
    -- interroge `ARK_EscapeCapture` AVANT de regarder `ARK_MENU.Current` : sans
    -- cette ligne, la pile fermerait un écran verrouillé — et un joueur
    -- sortirait de la création de personnage d'un coup d'ÉCHAP.
    if ARK_MENU and IsValid(ARK_MENU.Current) then return end

    for i = #UI.PileEchap, 1, -1 do
        local e = UI.PileEchap[i]
        table.remove(UI.PileEchap, i)
        if IsValid(e.p) then
            e.fermer(e.p)
            return true
        end
    end
end

hook.Add("ARK_EscapeCapture", "ARK_UI_Echap", EchapUI)
hook.Add("OnPauseMenuShow", "ARK_UI_Echap", function()
    if EchapUI() then return false end
end)

-- ----------------------------------------------------------------------------
-- 4. Composants
-- ----------------------------------------------------------------------------

--- Fenêtre : ombre, entête, fermeture, animation d'ouverture, ESC.
--  opts : title, sub, w, h, accent, noClose, onClose, dim (voile 0..255)
--  retourne le panel ; `.Body` est la zone de contenu (déjà marginée).
function UI.Frame(opts)
    opts = opts or {}
    local accent = opts.accent or UI.ACCENT
    local w, h = S(opts.w or 900), S(opts.h or 600)

    local f = vgui.Create("EditablePanel")
    f:SetSize(w, h)
    f:Center()
    f:MakePopup()
    f:SetKeyboardInputEnabled(false) -- rendu au jeu : on continue de parler
    f.Accent = accent
    f.Born = SysTime()
    f.CloseHover = 0

    local headerH = S(opts.sub and 88 or 72)
    f.HeaderH = headerH

    -- voile plein écran. Dessiné DANS le Paint de la fenêtre en désactivant le
    -- clipping : un panel enfant plus grand que son parent serait rogné, et un
    -- panel séparé se battrait pour l'ordre d'affichage.
    f.DimAlpha = (opts.dim ~= false) and (opts.dim or 190) or 0

    function f:Anim()
        return UI.EaseOut(math.Clamp((SysTime() - self.Born) / 0.26, 0, 1))
    end

    function f:Paint(pw, ph)
        local k = self:Anim()
        -- l'ouverture monte de quelques pixels : ça suffit à faire vivant
        local off = (1 - k) * S(18)
        local a = 255 * k

        if self.DimAlpha > 0 then
            local sx, sy = self:LocalToScreen(0, 0)
            surface.DisableClipping(true)
            surface.SetDrawColor(C(sc3, UI.BG, self.DimAlpha * k))
            surface.DrawRect(-sx, -sy, ScrW(), ScrH())
            surface.DisableClipping(false)
        end

        UI.Shadow(S(UI.R.xl), 0, off, pw, ph, C(sc3, UI.SHADOW, 235 * k), S(40), S(56))
        UI.Draw(S(UI.R.xl), 0, off, pw, ph, C(sc1, UI.SURFACE, a))
        UI.Out(S(UI.R.xl), 0, off, pw, ph, C(sc2, UI.BORDER, a), 1)

        -- entête : dégradé d'accent très léger + filet
        UI.Draw(S(UI.R.xl), 0, off, pw, headerH, C(sc3, accent, 20 * k),
            UI.NO_BL + UI.NO_BR)
        UI.Draw(0, S(UI.R.xl), off + headerH - 1, pw - S(UI.R.xl) * 2, 1,
            C(sc2, UI.BORDER, a))
        -- accent vertical à gauche du titre
        UI.Draw(S(UI.R.sm), S(UI.SP.lg), off + S(20), S(3), headerH - S(40),
            C(sc3, accent, a))

        draw.SimpleText(opts.title or "", UI.F("Display"),
            S(UI.SP.lg) + S(16), off + (opts.sub and S(20) or headerH * 0.5 - S(16)),
            C(sc1, UI.TEXT, a), TEXT_ALIGN_LEFT, opts.sub and TEXT_ALIGN_TOP or TEXT_ALIGN_TOP)
        if opts.sub then
            draw.SimpleText(opts.sub, UI.F("Small"), S(UI.SP.lg) + S(17), off + S(56),
                C(sc2, UI.MUTED, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end

        -- croix de fermeture
        if not opts.noClose then
            local cs = S(34)
            local cx, cy = pw - cs - S(UI.SP.md), off + S(UI.SP.md)
            local mx, my = self:CursorPos()
            local hov = mx >= cx and mx <= cx + cs and my >= cy and my <= cy + cs
            self.CloseHover = UI.Approach(self.CloseHover, hov and 1 or 0, FrameTime(), 14)
            UI.Draw(S(UI.R.sm), cx, cy, cs, cs,
                Mix(sc3, UI.SURFACE_2, UI.DANGER, self.CloseHover))
            draw.SimpleText("✕", UI.F("Body"), cx + cs * 0.5, cy + cs * 0.5,
                Mix(sc1, UI.MUTED, UI.WHITE, self.CloseHover),
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            self.CloseRect = self.CloseRect or {}
            self.CloseRect[1], self.CloseRect[2] = cx, cy
            self.CloseRect[3], self.CloseRect[4] = cs, cs
        end
    end

    function f:Close()
        if opts.onClose then opts.onClose() end
        self:Remove()
    end

    -- ÉCHAP ferme cette fenêtre, et n'ouvre pas le menu (voir §3 bis).
    UI.PrendreEchap(f, f.Close)

    function f:OnMousePressed(mc)
        if mc ~= MOUSE_LEFT then return end
        local r = self.CloseRect
        if r then
            local mx, my = self:CursorPos()
            if mx >= r[1] and mx <= r[1] + r[3] and my >= r[2] and my <= r[2] + r[4] then
                surface.PlaySound("ui/buttonclickrelease.wav")
                self:Close()
            end
        end
    end

    function f:Think()
        -- ECHAP : le moteur ne route pas la touche jusqu'au VGUI, on surveille
        -- donc l'interface de jeu — mais SEULEMENT une fois qu'on l'a vue
        -- fermee au moins une image.
        --
        -- Sans ce verrou, une fenetre ouverte depuis la CONSOLE se referme
        -- aussitot : la console EST l'interface de jeu, elle est encore
        -- visible au premier Think. On voyait la fenetre apparaitre une
        -- fraction de seconde puis disparaitre. Meme piege, meme correctif que
        -- les minijeux medicaux (cl_medical_minigames).
        if gui.IsGameUIVisible() then
            gui.HideGameUI()
            if self.UIArmee then self:Close() end
            return
        end
        self.UIArmee = true
    end

    -- zone de contenu, déjà en retrait
    local body = vgui.Create("EditablePanel", f)
    body:SetPos(S(UI.SP.lg), headerH + S(UI.SP.md))
    body:SetSize(w - S(UI.SP.lg) * 2, h - headerH - S(UI.SP.md) * 2)
    body.Paint = nil
    f.Body = body

    surface.PlaySound("ui/buttonclick.wav")
    return f
end

--- Bouton — styles : primary, ghost (défaut), danger, success, accent
--  choisi = function() -> bool : bouton d'un choix parmi plusieurs, plein quand c'est le sien.
function UI.Button(parent, text, o)
    o = o or {}
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b:SetTall(S(o.h or 44))
    if o.w then b:SetWide(S(o.w)) end
    b.Hover = 0
    b.Press = 0
    b.Label = text
    b.Style = o.style or "ghost"
    b.AccentCol = o.color or (parent.Accent or UI.ACCENT)
    b.Enabled = o.enabled ~= false

    function b:SetEnabled2(v) self.Enabled = v end

    b.Paint = function(self, w, h)
        local dt = FrameTime()
        self.Hover = UI.Approach(self.Hover, (self:IsHovered() and self.Enabled) and 1 or 0, dt, 14)
        self.Press = UI.Approach(self.Press, (self:IsDown() and self.Enabled) and 1 or 0, dt, 22)

        local st, acc = self.Style, self.AccentCol
        local base, txt
        if not self.Enabled then
            base, txt = UI.SURFACE_2, UI.DIM
        elseif st == "primary" or st == "accent" or (o.choisi and o.choisi()) then
            base, txt = acc, UI.BLACK
        elseif st == "danger" then
            base, txt = UI.DANGER, UI.WHITE
        elseif st == "success" then
            base, txt = UI.SUCCESS, UI.WHITE
        else
            base, txt = UI.SURFACE_2, UI.TEXT
        end

        -- appui : la carte s'enfonce de 1 px, le survol l'éclaircit
        local off = self.Press * S(2)
        if self.Enabled and (st == "primary" or st == "accent" or st == "danger" or st == "success") then
            UI.Shadow(S(UI.R.md), 0, off, w, h - off, C(sc3, base, 70 * (1 - self.Press)), S(16), S(20))
        end
        UI.Draw(S(UI.R.md), 0, off, w, h - off,
            Mix(sc1, base, UI.WHITE, self.Hover * (st == "ghost" and 0.10 or 0.14)))
        if st == "ghost" then
            UI.Out(S(UI.R.md), 0, off, w, h - off,
                Mix(sc2, UI.BORDER, acc, self.Hover), 1)
        end
        draw.SimpleText(self.Label, UI.F("H2"), w * 0.5, off + (h - off) * 0.5,
            C(sc3, txt, self.Enabled and 255 or 140), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    b.DoClick = function(self)
        if not self.Enabled then
            surface.PlaySound("common/wpn_denyselect.wav")
            return
        end
        surface.PlaySound("ui/buttonclickrelease.wav")
        if o.onClick then o.onClick(self) end
    end
    return b
end

--- Onglets (barre pilule avec indicateur glissant)
function UI.Tabs(parent, names, onChange)
    local t = vgui.Create("EditablePanel", parent)
    t:SetTall(S(44))
    t:Dock(TOP)
    t:DockMargin(0, 0, 0, S(UI.SP.md))
    t.Index = 1
    t.Slide = 0
    t.Rects = {}
    local accent = parent.Accent or UI.ACCENT

    t.Paint = function(self, w, h)
        local dt = FrameTime()
        local mx, my = self:CursorPos()
        local x = 0
        local target = 0
        for i, name in ipairs(names) do
            surface.SetFont(UI.F("H2"))
            local tw = surface.GetTextSize(name)
            local bw = tw + S(34)
            self.Rects[i] = self.Rects[i] or {}
            local r = self.Rects[i]
            r[1], r[2], r[3], r[4] = x, 0, bw, h
            if i == self.Index then target = x end

            local active = i == self.Index
            local hov = mx >= x and mx <= x + bw and my >= 0 and my <= h
            if not active then
                draw.SimpleText(name, UI.F("H2"), x + bw * 0.5, h * 0.5,
                    Mix(sc1, UI.MUTED, UI.TEXT, hov and 1 or 0),
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            x = x + bw + S(UI.SP.sm)
        end

        -- indicateur : il GLISSE vers l'onglet actif
        self.Slide = UI.Approach(self.Slide, target, dt, 16)
        local cur = self.Rects[self.Index]
        if cur then
            UI.Draw(S(UI.R.md), self.Slide, 0, cur[3], h, C(sc3, accent, 255))
            draw.SimpleText(names[self.Index], UI.F("H2"),
                self.Slide + cur[3] * 0.5, h * 0.5, UI.BLACK,
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    t.OnMousePressed = function(self, mc)
        if mc ~= MOUSE_LEFT then return end
        local mx, my = self:CursorPos()
        for i, r in ipairs(self.Rects) do
            if mx >= r[1] and mx <= r[1] + r[3] and my >= r[2] and my <= r[2] + r[4] then
                if self.Index ~= i then
                    self.Index = i
                    surface.PlaySound("ui/buttonclickrelease.wav")
                    if onChange then onChange(i, names[i]) end
                end
                return
            end
        end
    end
    return t
end

--- Carte (surface posée sur la fenêtre)
function UI.Card(parent, o)
    o = o or {}
    local c = vgui.Create("DPanel", parent)
    c:SetTall(S(o.h or 90))
    c.Accent = o.accent
    c.Paint = function(self, w, h)
        UI.Draw(S(UI.R.lg), 0, 0, w, h, UI.SURFACE_2)
        UI.Out(S(UI.R.lg), 0, 0, w, h, UI.BORDER, 1)
        if self.Accent then UI.AccentBar(0, 0, h, self.Accent) end
        if self.PaintInner then self:PaintInner(w, h) end
    end
    return c
end

--- Tuile de statistique (surtitre + grande valeur)
function UI.Stat(parent, label, value, col)
    local c = UI.Card(parent, { h = 104, accent = col })
    c.Label, c.Value, c.Col = label, value, col or UI.ACCENT
    c.PaintInner = function(self, w, h)
        draw.SimpleText(self.Label, UI.F("Tiny"), S(UI.SP.lg), S(UI.SP.md),
            UI.MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(self.Value, UI.F("Num"), S(UI.SP.lg), h - S(UI.SP.md),
            self.Col, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    end
    return c
end

--- Ligne de liste (survol animé, contenu dessiné par l'appelant)
function UI.Row(parent, o)
    o = o or {}
    local r = vgui.Create("DButton", parent)
    r:SetText("")
    r:SetTall(S(o.h or 58))
    r:Dock(TOP)
    r:DockMargin(0, 0, S(UI.SP.sm), S(UI.SP.sm))
    r.Hover = 0
    r.Accent = o.accent
    r.Paint = function(self, w, h)
        self.Hover = UI.Approach(self.Hover, self:IsHovered() and 1 or 0, FrameTime(), 14)
        UI.Draw(S(UI.R.md), 0, 0, w, h, Mix(sc1, UI.SURFACE_2, UI.SURFACE_3, self.Hover))
        if self.Accent then UI.AccentBar(0, 0, h, self.Accent) end
        if self.Hover > 0.02 then
            UI.Out(S(UI.R.md), 0, 0, w, h,
                Mix(sc2, UI.BORDER, self.Accent or (parent.Accent or UI.ACCENT), self.Hover), 1)
        end
        if self.PaintInner then self:PaintInner(w, h) end
    end
    if not o.clickable then r:SetCursor("arrow") end
    return r
end

--- Champ de saisie (le clavier n'est pris QUE tant qu'il a le focus)
function UI.Input(parent, placeholder, o)
    o = o or {}
    local host = o.host or parent
    local e = vgui.Create("DTextEntry", parent)
    e:SetTall(S(o.h or 42))
    e:SetFont(UI.F("Body"))
    e:SetPlaceholderText(placeholder or "")
    e:SetDrawLanguageID(false)
    if o.numeric then e:SetNumeric(true) end
    e.Focus = 0
    local accent = o.color or (parent.Accent or UI.ACCENT)
    e.Paint = function(self, w, h)
        self.Focus = UI.Approach(self.Focus, self:HasFocus() and 1 or 0, FrameTime(), 14)
        UI.Draw(S(UI.R.md), 0, 0, w, h, UI.INPUT)
        UI.Out(S(UI.R.md), 0, 0, w, h, Mix(sc1, UI.BORDER, accent, self.Focus), 1)
        self:DrawTextEntryText(UI.TEXT, C(sc2, accent, 120), UI.TEXT)
    end
    -- le jeu récupère le clavier dès qu'on quitte le champ
    e.OnGetFocus = function()
        if IsValid(host) then host:SetKeyboardInputEnabled(true) end
    end
    e.OnLoseFocus = function()
        if IsValid(host) then host:SetKeyboardInputEnabled(false) end
    end
    if o.onEnter then e.OnEnter = function(self) o.onEnter(self:GetValue(), self) end end
    return e
end

--- Interrupteur animé
function UI.Toggle(parent, state, onChange)
    local t = vgui.Create("DButton", parent)
    t:SetText("")
    t:SetSize(S(58), S(30))
    t.State = state and true or false
    t.Anim = t.State and 1 or 0
    local accent = parent.Accent or UI.ACCENT
    t.Paint = function(self, w, h)
        self.Anim = UI.Approach(self.Anim, self.State and 1 or 0, FrameTime(), 16)
        UI.Draw(S(UI.R.pill), 0, 0, w, h, Mix(sc1, UI.INPUT, accent, self.Anim))
        UI.Out(S(UI.R.pill), 0, 0, w, h, Mix(sc2, UI.BORDER, accent, self.Anim), 1)
        local kn = h - S(8)
        RNDX.DrawCircle(S(4) + kn * 0.5 + (w - kn - S(8)) * self.Anim, h * 0.5, kn * 0.5,
            Mix(sc3, UI.MUTED, UI.WHITE, self.Anim))
    end
    t.DoClick = function(self)
        self.State = not self.State
        surface.PlaySound("ui/buttonclickrelease.wav")
        if onChange then onChange(self.State) end
    end
    return t
end

--- Curseur : libellé à gauche, valeur à droite, piste dessous. Glisser, cliquer ou molette.
--  o : get() -> valeur, set(v), min, max, pas, format(v) -> texte, actif() -> bool (grisé sinon)
--  La valeur est RELUE à chaque image : elle suit un changement fait ailleurs.
function UI.Slider(parent, label, o)
    local s = vgui.Create("EditablePanel", parent)
    s:SetTall(S(56))
    s:SetCursor("hand")
    local accent = o.color or (parent.Accent or UI.ACCENT)
    local pas = o.pas or 1
    local etendue = math.max(o.max - o.min, pas * 0.01)

    function s:Actif() return not o.actif or o.actif() end

    local function Poser(v)
        v = math.Clamp(o.min + math.Round((v - o.min) / pas) * pas, o.min, o.max)
        if math.abs(v - o.get()) > pas * 0.01 then o.set(v) end
    end

    function s:Suivre(x)
        local r = S(9)
        Poser(o.min + math.Clamp((x - r) / (self:GetWide() - r * 2), 0, 1) * etendue)
    end

    s.Paint = function(self, w, h)
        local actif, v = self:Actif(), o.get()
        if v ~= self.Valeur then
            self.Valeur, self.Texte = v, o.format and o.format(v) or tostring(v)
        end
        local f = math.Clamp((v - o.min) / etendue, 0, 1)
        self.Anim = UI.Approach(self.Anim or f, f, FrameTime(), 24)

        draw.SimpleText(label, UI.F("Body"), 0, 0, actif and UI.TEXT or UI.DIM, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(self.Texte, UI.F("Body"), w, 0, actif and accent or UI.DIM, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

        local r, e = S(9), S(6)
        local y, x = h - r - S(4), r + (w - r * 2) * self.Anim
        UI.Draw(S(UI.R.pill), 0, y - e * 0.5, w, e, UI.INPUT)
        UI.Draw(S(UI.R.pill), 0, y - e * 0.5, x, e, actif and accent or UI.BORDER)
        RNDX.DrawCircle(x, y, r * 2, actif and UI.TEXT or UI.DIM)     -- il prend un DIAMETRE
    end

    s.OnMousePressed = function(self, mc)
        if mc ~= MOUSE_LEFT or not self:Actif() then return end
        self.Tire = true
        self:MouseCapture(true)
        self:Suivre(self:CursorPos())
    end
    s.OnCursorMoved = function(self, x)
        if self.Tire then self:Suivre(x) end
    end
    s.OnMouseReleased = function(self)
        self.Tire = false
        self:MouseCapture(false)
    end
    s.OnMouseWheeled = function(self, d)
        if self:Actif() then Poser(o.get() + d * pas) end
        return true
    end
    return s
end

--- Zone défilante au style maison (barre fine, grip d'accent)
function UI.Scroll(parent)
    local s = vgui.Create("DScrollPanel", parent)
    local bar = s:GetVBar()
    bar:SetWide(S(6))
    bar:SetHideButtons(true)
    bar.Paint = function() end
    bar.btnUp.Paint, bar.btnDown.Paint = function() end, function() end
    local accent = parent.Accent or UI.ACCENT
    bar.btnGrip.Paint = function(self, w, h)
        UI.Draw(S(UI.R.pill), 0, 0, w, h,
            C(sc1, accent, self.Depressed and 220 or (self:IsHovered() and 190 or 120)))
    end
    return s
end

--- État vide (jamais une zone blanche sans explication)
function UI.Empty(parent, text, sub)
    local e = vgui.Create("DPanel", parent)
    e:Dock(FILL)
    e.Paint = function(_, w, h)
        draw.SimpleText(text, UI.F("H1"), w * 0.5, h * 0.5 - S(12),
            UI.DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        if sub then
            draw.SimpleText(sub, UI.F("Small"), w * 0.5, h * 0.5 + S(18),
                C(sc1, UI.DIM, 180), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    return e
end

-- ----------------------------------------------------------------------------
-- 5. DIALOGUES — le style minimal
--
--  Volontairement PAS une UI.Frame : pas de bandeau, pas de croix, pas de
--  filet. Une carte qui respire, un titre, une phrase, deux boutons de même
--  largeur. La hauteur SUIT le texte : plus jamais de bloc à moitié vide.
--  ÉCHAP ou un clic à côté = annuler.
-- ----------------------------------------------------------------------------

-- découpe un texte en lignes qui tiennent dans `maxW` (mots entiers)
function UI.Wrap(text, font, maxW)
    surface.SetFont(font)
    local out, line = {}, ""
    for word in string.gmatch(text or "", "%S+") do
        local try = line == "" and word or (line .. " " .. word)
        if surface.GetTextSize(try) <= maxW then
            line = try
        else
            if line ~= "" then out[#out + 1] = line end
            line = word
        end
    end
    if line ~= "" then out[#out + 1] = line end
    return out
end

--- opts : title, text, accent, danger, w, buttons = { {label, style, onClick}, ... }
--  extra(dialog, y) : ajoute du contenu entre le texte et les boutons,
--                     doit renvoyer la hauteur consommée.
function UI.Dialog(opts)
    opts = opts or {}
    local accent = opts.accent or (opts.danger and UI.DANGER or UI.ACCENT)
    local w = S(opts.w or 460)
    local padX, padTop = S(30), S(28)

    -- hauteur calculée à partir du contenu réel
    local lines = UI.Wrap(opts.text or "", UI.F("Body"), w - padX * 2)
    surface.SetFont(UI.F("Body"))
    local _, lineH = surface.GetTextSize("A")
    lineH = lineH + S(5)

    local titleH   = opts.title and S(38) or 0
    local textH    = #lines * lineH
    local extraH   = S(opts.extraH or 0)
    local btnH     = S(46)
    local h = padTop + titleH + (textH > 0 and (S(10) + textH) or 0)
        + (extraH > 0 and (S(18) + extraH) or 0) + S(26) + btnH + S(22)

    local d = vgui.Create("EditablePanel")
    d:SetSize(w, h)
    d:Center()
    d:MakePopup()
    d:SetKeyboardInputEnabled(false)
    d.Accent = accent
    d.Born = SysTime()

    function d:Cancel()
        if self.Closed then return end
        self.Closed = true
        if opts.onCancel then opts.onCancel() end
        self:Remove()
    end

    -- ÉCHAP annule ce dialogue AVANT de toucher à la fenêtre qui l'a ouvert :
    -- il est inscrit après elle, et la pile se dépile par le haut (voir §3 bis).
    UI.PrendreEchap(d, d.Cancel)

    function d:Paint(pw, ph)
        local k = UI.EaseOut(math.Clamp((SysTime() - self.Born) / 0.20, 0, 1))
        local off = (1 - k) * S(10)

        -- la carte : ombre large et douce, pas de bordure dure
        UI.Shadow(S(UI.R.xl), 0, off, pw, ph, C(sc3, UI.SHADOW, 225 * k), S(44), S(60))
        UI.Draw(S(UI.R.xl), 0, off, pw, ph, C(sc1, UI.SURFACE_2, 255 * k))

        -- unique signe de couleur : un trait fin en haut, centré
        UI.Draw(S(UI.R.pill), pw * 0.5 - S(26), off + S(14), S(52), S(3),
            C(sc2, accent, 200 * k))

        local y = off + padTop
        if opts.title then
            draw.SimpleText(opts.title, UI.F("H1"), pw * 0.5, y,
                C(sc1, opts.danger and accent or UI.TEXT, 255 * k),
                TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            y = y + titleH
        end
        if #lines > 0 then
            y = y + S(10)
            for i = 1, #lines do
                draw.SimpleText(lines[i], UI.F("Body"), pw * 0.5, y + (i - 1) * lineH,
                    C(sc2, UI.MUTED, 235 * k), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            end
        end
    end

    function d:Think()
        -- Meme verrou que UI.Frame : la console EST l'interface de jeu, un
        -- dialogue ouvert depuis elle se fermerait a sa premiere image. On
        -- attend de l'avoir vue fermee avant d'armer l'annulation par ECHAP.
        if gui.IsGameUIVisible() then
            gui.HideGameUI()
            if self.UIArmee then self:Cancel() end
            return
        end
        self.UIArmee = true
    end

    -- Fond plein écran : il porte le voile ET reçoit les clics « à côté ».
    -- Un panel SÉPARÉ (pas un enfant) : un enfant plus grand que son parent
    -- serait rogné, et dessiner hors limites ne capte aucun clic.
    local back = vgui.Create("EditablePanel")
    back:SetSize(ScrW(), ScrH())
    back:SetPos(0, 0)
    back:MakePopup()
    back:SetKeyboardInputEnabled(false)
    back:SetZPos(-1)
    back.Paint = function(_, bw2, bh2)
        local k = math.Clamp((SysTime() - d.Born) / 0.20, 0, 1)
        surface.SetDrawColor(C(sc3, UI.BG, 165 * k))
        surface.DrawRect(0, 0, bw2, bh2)
    end
    back.OnMousePressed = function()
        if IsValid(d) then d:Cancel() end
    end
    d.Back = back
    d:MoveToFront()

    d.OnRemove = function()
        if IsValid(back) then back:Remove() end
    end

    -- zone libre (champ de saisie des invites) placée avant les boutons
    d.ExtraY = padTop + titleH + (#lines > 0 and (S(10) + textH) or 0) + S(18)
    d.PadX = padX

    -- boutons : même largeur, collés en bas, pleine largeur utile
    local bar = vgui.Create("EditablePanel", d)
    bar:SetPos(padX, h - btnH - S(22))
    bar:SetSize(w - padX * 2, btnH)
    bar.Accent = accent
    d.Bar = bar

    local list = opts.buttons or {}
    local gap = S(10)
    local bw = (w - padX * 2 - gap * (#list - 1)) / math.max(1, #list)
    for i, b in ipairs(list) do
        local btn = UI.Button(bar, b.label, {
            style = b.style or "ghost",
            color = b.color or accent,
            h = 46,
            -- Grise : le clic est refuse (son de refus) et le dialogue reste
            -- ouvert. Sert a la devise qu'on ne peut pas payer (ARK_GEMS.Demander).
            enabled = b.enabled,
            onClick = function()
                if d.Closed then return end
                d.Closed = true
                if b.onClick then b.onClick(d) end
                if IsValid(d) then d:Remove() end
            end,
        })
        btn:SetPos((i - 1) * (bw + gap), 0)
        btn:SetSize(bw, btnH)
    end

    surface.PlaySound("ui/buttonclick.wav")
    return d
end

--- Confirmation : deux choix, rien d'autre.
function UI.Confirm(opts)
    opts = opts or {}
    return UI.Dialog{
        title = opts.title or "CONFIRMATION",
        text = opts.text,
        danger = opts.danger,
        accent = opts.accent,
        w = opts.w,
        onCancel = opts.onCancel,
        buttons = {
            { label = opts.cancel or "ANNULER", style = "ghost",
              onClick = opts.onCancel },
            { label = opts.confirm or "CONFIRMER",
              style = opts.danger and "danger" or "primary",
              onClick = opts.onConfirm },
        },
    }
end

--- Saisie : le champ prend la place du vide.
function UI.Prompt(opts)
    opts = opts or {}
    local entry
    local d = UI.Dialog{
        title = opts.title or "SAISIE",
        text = opts.text,
        accent = opts.accent,
        w = opts.w or 480,
        extraH = 46,
        onCancel = opts.onCancel,
        buttons = {
            { label = opts.cancel or "ANNULER", style = "ghost",
              onClick = opts.onCancel },
            { label = opts.confirm or "VALIDER", style = "primary",
              onClick = function()
                  if opts.onConfirm and IsValid(entry) then
                      opts.onConfirm(entry:GetValue())
                  end
              end },
        },
    }

    entry = UI.Input(d, opts.placeholder, { numeric = opts.numeric, host = d, h = 46 })
    entry:SetPos(d.PadX, d.ExtraY)
    entry:SetSize(d:GetWide() - d.PadX * 2, S(46))
    entry:SetValue(opts.default or "")
    entry:SetUpdateOnType(false)
    entry.OnEnter = function(self)
        if d.Closed then return end
        d.Closed = true
        if opts.onConfirm then opts.onConfirm(self:GetValue()) end
        if IsValid(d) then d:Remove() end
    end

    timer.Simple(0.05, function()
        if IsValid(entry) then
            d:SetKeyboardInputEnabled(true)
            entry:RequestFocus()
        end
    end)
    return d
end

--- Message : un seul bouton.
function UI.Alert(opts)
    opts = opts or {}
    return UI.Dialog{
        title = opts.title or "INFORMATION",
        text = opts.text,
        accent = opts.accent,
        w = opts.w,
        onCancel = opts.onClose,
        buttons = {
            { label = opts.button or "COMPRIS", style = "primary",
              onClick = opts.onClose },
        },
    }
end


-- oink.industries
-- lua source: addons/ark_tickets_v2/lua/ark_ticketsv2/cl_ticketsv2_ui.lua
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

-- Tickets V2 — design system client partage (theme, fonts, composants animes).
-- Utilise par cl_ticketsv2_player.lua et cl_ticketsv2_staff.lua.

if not CLIENT then return end

ARK_TICKETS2 = ARK_TICKETS2 or {}
ARK_TICKETS2.UI = ARK_TICKETS2.UI or {}
local UI = ARK_TICKETS2.UI

-- ── Palette ──────────────────────────────────────────────────────────────────
-- Palette de la charte ARK_UI (CLAUDE.md §26) : mêmes rôles, tons du serveur.
UI.Col = {
    bg      = Color(19, 24, 33),
    header  = Color(26, 33, 45),
    card    = Color(26, 33, 45),
    cardH   = Color(34, 43, 58),
    field   = Color(13, 17, 24),
    fieldH  = Color(26, 33, 45),
    stroke  = Color(44, 55, 74),
    ink     = Color(232, 238, 246),
    ink2    = Color(196, 206, 222),
    muted   = Color(146, 160, 181),
    accent  = Color(232, 168, 72),
    accentH = Color(244, 190, 112),
    good    = Color(76, 189, 118),
    goodH   = Color(112, 210, 148),
    warn    = Color(236, 176, 70),
    warnH   = Color(246, 200, 118),
    bad     = Color(226, 84, 84),
    badH    = Color(240, 122, 122),
    white   = Color(245, 247, 252),
    -- texte posé SUR l'accent : l'or veut de l'encre sombre, pas du blanc
    onAccent = Color(20, 17, 11),
}

-- ── Mise a l'echelle de l'ecran ──────────────────────────────────────────────
--
-- Toute cette interface etait en pixels FIXES : fenetre 972x648, polices de 11 a
-- 28. Sur un ecran 1440p ou 4K, la fenetre occupait donc un timbre-poste au
-- milieu et le texte devenait illisible.
--
-- Regle du projet (CLAUDE.md §26) : la police suit l'echelle de SA mise en page.
-- Grossir les polices seules aurait fait DEBORDER des boites restees figees, et
-- draw.SimpleText coupe le texte au lieu de le retrecir. On met donc tout a la
-- meme echelle : polices, tailles de fenetre, hauteurs de lignes et marges.
--
-- Reference 1080p : S(15) rend 15 sur un ecran 1080p, 20 en 1440p, 30 en 4K.
function UI.S(v)
    -- Zero reste zero : une marge nulle mise a l'echelle avec un plancher a 1
    -- rendrait un pixel parasite, et ces pixels s'additionnent le long d'une
    -- pile de Dock. Le plancher ne sert qu'aux valeurs non nulles, pour qu'une
    -- bordure de 1 ne disparaisse pas sur un petit ecran.
    if v == 0 then return 0 end
    local r = v * (ScrH() / 1080)
    if r < 0 then return math.min(-1, math.ceil(r)) end
    return math.max(1, math.floor(r))
end

local S = UI.S

-- ── Fonts (creees une seule fois) ────────────────────────────────────────────
function UI.MakeFonts()
    -- Les polices sont recreees si la resolution change : leur taille depend de
    -- ScrH(), une valeur figee au premier chargement serait fausse apres un
    -- changement de resolution ou un passage en fenetre.
    local h = ScrH()
    if UI._fonts == h then return end
    UI._fonts = h

    local F = "Poppins"
    surface.CreateFont("ARK_T2_Title", { font = "Chinese Rocks Rg", size = S(30), weight = 500, antialias = true, extended = true })
    surface.CreateFont("ARK_T2_H",     { font = F, size = S(21), weight = 700, antialias = true })
    surface.CreateFont("ARK_T2_TxtB",  { font = F, size = S(17), weight = 700, antialias = true })
    surface.CreateFont("ARK_T2_Txt",   { font = F, size = S(17), weight = 500, antialias = true })
    surface.CreateFont("ARK_T2_Small", { font = F, size = S(15), weight = 500, antialias = true })
    surface.CreateFont("ARK_T2_Mini",  { font = F, size = S(13), weight = 700, antialias = true })

    -- PANEL STAFF (03/11/2026, Slayn : « tout est ultra petit, on ne voit presque
    -- rien ») : un ecran de lecture dense, lu longtemps. Ses polices sont un quart
    -- plus grandes et sa fenetre suit (cl_ticketsv2_staff.lua, option `grand` des
    -- composants). Le panel joueur garde les siennes.
    surface.CreateFont("ARK_T2S_Title", { font = "Chinese Rocks Rg", size = S(36), weight = 500, antialias = true, extended = true })
    surface.CreateFont("ARK_T2S_H",     { font = F, size = S(26), weight = 700, antialias = true })
    surface.CreateFont("ARK_T2S_TxtB",  { font = F, size = S(21), weight = 700, antialias = true })
    surface.CreateFont("ARK_T2S_Txt",   { font = F, size = S(21), weight = 500, antialias = true })
    surface.CreateFont("ARK_T2S_Small", { font = F, size = S(19), weight = 500, antialias = true })
    surface.CreateFont("ARK_T2S_Mini",  { font = F, size = S(16), weight = 700, antialias = true })
end

-- ── Helpers ──────────────────────────────────────────────────────────────────
local function clamp255(v) return math.Clamp(math.floor(v), 0, 255) end
-- Quatre couleurs de travail tournantes au lieu d'une Color neuve par appel (appelee
-- dans les Paint, a chaque image). Chaque appelant s'en sert tout de suite, comme
-- argument de dessin : ne jamais garder le resultat d'une image a l'autre.
local lerpTour, lerpN = { Color(0, 0, 0), Color(0, 0, 0), Color(0, 0, 0), Color(0, 0, 0) }, 0
function UI.Lerp(t, a, b)
    lerpN = lerpN % 4 + 1
    local c = lerpTour[lerpN]
    c.r, c.g, c.b, c.a = clamp255(Lerp(t, a.r, b.r)), clamp255(Lerp(t, a.g, b.g)),
        clamp255(Lerp(t, a.b, b.b)), clamp255(Lerp(t, a.a or 255, b.a or 255))
    return c
end

-- Anim smoothing frame-rate independant.
local function anim(cur, target, speed)
    return Lerp(math.Clamp(FrameTime() * (speed or 12), 0, 1), cur, target)
end
UI.Anim = anim

-- Largeur de texte cachee par label (labels statiques, finis) : evite un
-- surface.GetTextSize par carte par frame.
--
-- La cle inclut la hauteur d'ecran : la police depend de ScrH(), une largeur
-- mesuree avant un changement de resolution serait fausse et la pastille
-- rognerait son propre texte.
local _pillW = {}
UI.PillCacheKey = 0

-- Couleurs d'une pastille, creees une fois par statut (zero allocation par
-- image dans un Paint, OPTIMISATION.md §2).
local _pillCol = {}
local function PillCouleurs(status)
    local c = _pillCol[status]
    if c then return c[1], c[2] end
    local raw = ARK_TICKETS2.Config.StatusColor[status]
    local col = raw and Color(raw[1], raw[2], raw[3]) or UI.Col.muted
    _pillCol[status] = { col, Color(col.r, col.g, col.b, 46) }
    return col, _pillCol[status][2]
end

-- Badge de statut (dessine dans un Paint). Retourne la largeur dessinee.
-- `grand` : version du panel staff (police et pastille plus grandes).
function UI.StatusPill(status, x, y, alignRight, grand)
    local C = ARK_TICKETS2.Config
    local col, fond = PillCouleurs(status)
    local label = C.StatusLabel[status] or status
    local font = grand and "ARK_T2S_Mini" or "ARK_T2_Mini"

    local h = ScrH()
    if UI.PillCacheKey ~= h then
        _pillW = {}
        UI.PillCacheKey = h
    end

    local cle = grand and ("G" .. label) or label
    local tw = _pillW[cle]
    if not tw then
        surface.SetFont(font)
        tw = surface.GetTextSize(label)
        _pillW[cle] = tw
    end

    -- Le remplissage et la hauteur suivent l'echelle, sinon la pastille gardait
    -- 19 pixels de haut pendant que son texte en prenait 26 sur un grand ecran.
    local pad = grand and S(12) or S(10)
    local ph  = grand and S(26) or S(19)
    local w = tw + pad * 2
    local px = alignRight and (x - w) or x
    draw.RoundedBox(S(9), px, y, w, ph, fond)
    draw.SimpleText(label, font, px + pad, y + ph / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    return w
end

-- ── Bouton anime ─────────────────────────────────────────────────────────────
UI.BtnStyle = {
    primary = { bg = UI.Col.accent, hover = UI.Col.accentH, ink = UI.Col.onAccent, font = "ARK_T2_TxtB", fontG = "ARK_T2S_TxtB" },
    success = { bg = UI.Col.good,   hover = UI.Col.goodH,   ink = UI.Col.white, font = "ARK_T2_TxtB", fontG = "ARK_T2S_TxtB" },
    warn    = { bg = UI.Col.warn,   hover = UI.Col.warnH,   ink = Color(30,26,16), font = "ARK_T2_TxtB", fontG = "ARK_T2S_TxtB" },
    danger  = { bg = UI.Col.bad,    hover = UI.Col.badH,    ink = UI.Col.white, font = "ARK_T2_TxtB", fontG = "ARK_T2S_TxtB" },
    ghost   = { bg = UI.Col.field,  hover = UI.Col.cardH,   ink = UI.Col.ink2,  font = "ARK_T2_Txt", fontG = "ARK_T2S_Txt" },
}

-- `grand` : version du panel staff (police plus grande).
function UI.Button(parent, text, style, onClick, grand)
    local b = parent:Add("DButton")
    b:SetText("")
    b._h, b._p = 0, 0
    b._label, b._style = text, style or "primary"
    b.SetLabel = function(_, t) b._label = t end
    b.Paint = function(s, w, h)
        local st = UI.BtnStyle[s._style] or UI.BtnStyle.primary
        s._h = anim(s._h, (s:IsHovered() and not s:GetDisabled()) and 1 or 0, 14)
        s._p = anim(s._p, s:IsDown() and 1 or 0, 18)
        local col = UI.Lerp(s._h, st.bg, st.hover)
        if s:GetDisabled() then col = Color(col.r * 0.5, col.g * 0.5, col.b * 0.5) end
        local lift = s._h * 2 * (1 - s._p)
        draw.RoundedBox(9, 0, lift, w, h - lift, col)
        draw.SimpleText(s._label, (grand and st.fontG) or st.font or "ARK_T2_Txt", w / 2, h / 2 + lift * 0.5,
            st.ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    b.DoClick = function() if onClick then onClick(b) end end
    return b
end

-- ── Onglets segmentes (indicateur glissant) ──────────────────────────────────
function UI.SegTabs(parent, items, grand)
    -- onglets serres (4 sur la largeur de la liste) : la police du texte courant
    local font = grand and "ARK_T2S_Small" or "ARK_T2_TxtB"
    local bar = parent:Add("DPanel")
    bar.buttons, bar.active, bar.indX = {}, 1, 0
    bar.Paint = function(s, w, h)
        draw.RoundedBox(10, 0, 0, w, h, UI.Col.field)
        local n = #s.buttons
        if n > 0 then
            local tw = w / n
            s.indX = anim(s.indX, (s.active - 1) * tw, 16)
            draw.RoundedBox(8, s.indX + 4, 4, tw - 8, h - 8, UI.Col.accent)
        end
    end
    for i, it in ipairs(items) do
        local b = bar:Add("DButton")
        b:SetText("")
        b.Paint = function(_, w, h)
            local act = bar.active == i
            draw.SimpleText(it.label, font, w / 2, h / 2,
                act and UI.Col.onAccent or UI.Col.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        b.DoClick = function() bar.active = i if it.cb then it.cb() end end
        bar.buttons[i] = b
    end
    bar.PerformLayout = function(s, w, h)
        local n = #s.buttons if n == 0 then return end
        local tw = w / n
        for i, b in ipairs(s.buttons) do b:SetPos((i - 1) * tw, 0) b:SetSize(tw, h) end
    end
    return bar
end

-- ── Grande carte de categorie (page joueur) ──────────────────────────────────
function UI.CategoryCard(parent, cat, onClick)
    local cc = cat.color or { 96, 152, 255 }
    local accent = Color(cc[1], cc[2], cc[3])
    local icon = cat.icon and Material(cat.icon, "smooth")
    local b = parent:Add("DButton")
    b:SetText("") b:Dock(TOP) b:DockMargin(S(0), S(0), S(0), S(10)) b:SetTall(S(66))
    b._h = 0
    b.Paint = function(s, w, h)
        s._h = anim(s._h, s:IsHovered() and 1 or 0, 12)
        draw.RoundedBox(12, 0, 0, w, h, UI.Lerp(s._h, UI.Col.card, UI.Col.cardH))
        draw.RoundedBoxEx(12, 0, 0, 4 + s._h * 2, h, accent, true, false, true, false)
        -- pastille icone
        local sq, sx = 42, 18 + s._h * 3
        local sy = (h - sq) / 2
        draw.RoundedBox(10, sx, sy, sq, sq, Color(accent.r, accent.g, accent.b, 42))
        if icon then
            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(icon)
            surface.DrawTexturedRect(sx + (sq - 16) / 2, sy + (sq - 16) / 2, 16, 16)
        end
        local tx = sx + sq + 16
        draw.SimpleText(cat.label, "ARK_T2_H", tx, h / 2 - 11, UI.Col.ink)
        draw.SimpleText("Cliquer pour remplir", "ARK_T2_Small", tx, h / 2 + 9, UI.Col.muted)
        draw.SimpleText(">", "ARK_T2_H", w - 18 - s._h * 5, h / 2,
            UI.Lerp(s._h, UI.Col.muted, accent), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    b.DoClick = function() if onClick then onClick(cat) end end
    return b
end

-- ── Champ de formulaire style (focus anime + compteur) ───────────────────────
function UI.Field(parent, field)
    local lbl = parent:Add("DLabel")
    lbl:Dock(TOP) lbl:DockMargin(S(2), S(12), S(0), S(5))
    lbl:SetText(field.label .. (field.required and "  *" or ""))
    lbl:SetFont("ARK_T2_TxtB") lbl:SetTextColor(field.required and UI.Col.ink or UI.Col.ink2)

    if field.help then
        local hp = parent:Add("DLabel")
        hp:Dock(TOP) hp:DockMargin(S(2), S(0), S(0), S(5))
        hp:SetText(field.help) hp:SetFont("ARK_T2_Small") hp:SetTextColor(UI.Col.muted)
    end

    local input
    if field.type == "choice" then
        -- Bouton + DermaMenu maison (pas DComboBox : celui-ci dessine SON texte
        -- interne EN PLUS de notre Paint -> texte double/superpose).
        input = parent:Add("DButton")
        input:SetText("") input:Dock(TOP) input:SetTall(S(36))
        input.chosen = nil
        input._f = 0
        input.GetVal = function() return input.chosen or "" end
        input.Paint = function(s, w, h)
            s._f = anim(s._f, (s:IsHovered() or s._open) and 1 or 0, 12)
            draw.RoundedBox(8, 0, 0, w, h, UI.Lerp(s._f, UI.Col.field, UI.Col.fieldH))
            local txt = s.chosen or (field.placeholder or "Choisir...")
            draw.SimpleText(txt, "ARK_T2_Txt", 12, h / 2, s.chosen and UI.Col.ink or UI.Col.muted, 0, 1)
            draw.SimpleText("v", "ARK_T2_Small", w - 16, h / 2, UI.Col.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            local uw = w * s._f
            surface.SetDrawColor(UI.Col.accent)
            surface.DrawRect((w - uw) / 2, h - 2, uw, 2)
        end
        input.DoClick = function(s)
            local m = DermaMenu()
            m:SetMinimumWidth(s:GetWide())
            for _, opt in ipairs(field.options or {}) do
                m:AddOption(opt, function() s.chosen = opt end)
            end
            s._open = true
            m.OnRemove = function() s._open = false end
            local x, y = s:LocalToScreen(0, s:GetTall())
            m:Open(x, y)
        end
    else
        local multiline = field.type == "textarea"
        input = parent:Add("DTextEntry")
        input:Dock(TOP) input:SetTall(multiline and S(84) or S(36))
        input:SetMultiline(multiline)
        input:SetFont("ARK_T2_Txt") input:SetTextColor(UI.Col.ink)
        input:SetCursorColor(UI.Col.accent)
        if field.placeholder then input:SetPlaceholderText(field.placeholder) end
        input.GetVal = function() return input:GetValue() or "" end
        input._f = 0
        input.Paint = function(s, w, h)
            s._f = anim(s._f, s:HasFocus() and 1 or 0, 12)
            draw.RoundedBox(8, 0, 0, w, h, UI.Lerp(s._f, UI.Col.field, UI.Col.fieldH))
            s:DrawTextEntryText(UI.Col.ink, UI.Col.accent, UI.Col.ink)
            if field.max then
                draw.SimpleText(#(s:GetValue() or "") .. "/" .. field.max, "ARK_T2_Mini",
                    w - 8, h - 4, UI.Col.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
            end
            local uw = w * s._f
            surface.SetDrawColor(UI.Col.accent)
            surface.DrawRect((w - uw) / 2, h - 2, uw, 2)
        end
        if field.max then
            input.OnChange = function(s)
                local v = s:GetValue()
                if #v > field.max then s:SetText(string.sub(v, 1, field.max)) s:SetCaretPos(field.max) end
            end
        end
    end
    return input
end

-- ── Fenetre stylee (header + close + intro animee) ───────────────────────────
-- `grand` : version du panel staff (en-tete plus haut, titre plus grand).
-- Toute la geometrie de l'en-tete passe par S() : elle etait en pixels fixes
-- pendant que les polices suivaient l'ecran (titre rogne hors du 1080p).
function UI.Frame(title, subtitle, w, h, grand)
    UI.MakeFonts()
    local hdr = grand and S(80) or S(64)
    local fTitle = grand and "ARK_T2S_Title" or "ARK_T2_Title"
    local fSub = grand and "ARK_T2S_Small" or "ARK_T2_Small"
    local fMini = grand and "ARK_T2S_Mini" or "ARK_T2_Mini"
    local fr = vgui.Create("DFrame")
    fr:SetSize(w, h) fr:Center()
    fr:MakePopup() fr:SetTitle("") fr:ShowCloseButton(false)
    fr:SetSizable(false)
    fr.lblTitle = title
    fr.lblSub = subtitle
    fr.live = false
    fr.Paint = function(s, ww, hh)
        draw.RoundedBox(16, 0, 0, ww, hh, UI.Col.bg)
        draw.RoundedBoxEx(16, 0, 0, ww, hdr, UI.Col.header, true, true, false, false)
        surface.SetDrawColor(UI.Col.accent)
        surface.DrawRect(0, hdr - 1, ww, 2)
        if s.lblSub then
            -- proportions d'origine (17 et 41 sur un en-tete de 64)
            draw.SimpleText(s.lblTitle, fTitle, S(24), math.floor(hdr * 17 / 64), UI.Col.ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText(s.lblSub, fSub, S(24), math.floor(hdr * 41 / 64), UI.Col.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        else
            draw.SimpleText(s.lblTitle, fTitle, S(24), hdr / 2, UI.Col.ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        -- pastille "live" (auto-refresh)
        if s.live then
            local a = 120 + math.sin(CurTime() * 4) * 100
            surface.SetDrawColor(UI.Col.good.r, UI.Col.good.g, UI.Col.good.b, math.Clamp(a, 40, 255))
            draw.NoTexture()
            local d = S(8)
            surface.DrawRect(ww - S(130), hdr / 2 - d / 2, d, d)
            draw.SimpleText("live", fMini, ww - S(116), hdr / 2, UI.Col.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end
    local close = fr:Add("DButton")
    local cs = grand and S(38) or S(30)
    close:SetText("") close:SetSize(cs, cs)
    close._h = 0
    close.Paint = function(s, ww, hh)
        s._h = anim(s._h, s:IsHovered() and 1 or 0, 14)
        draw.RoundedBox(8, 0, 0, ww, hh, UI.Lerp(s._h, UI.Col.field, UI.Col.bad))
        draw.SimpleText("X", grand and "ARK_T2S_TxtB" or "ARK_T2_TxtB", ww / 2, hh / 2,
            UI.Lerp(s._h, UI.Col.muted, UI.Col.white), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    close.DoClick = function() fr:Close() end
    fr.PerformLayout = function(_, ww) close:SetPos(ww - cs - S(14), (hdr - cs) / 2) end

    -- Intro animee : fade + leger glissement vers le haut.
    local cx, cy = fr:GetPos()
    fr:SetAlpha(0)
    fr:SetPos(cx, cy + S(22))
    fr:AlphaTo(255, 0.16, 0)
    fr:MoveTo(cx, cy, 0.22, 0, 0.35)

    local body = fr:Add("DPanel")
    body:Dock(FILL) body:DockMargin(S(20), hdr + S(10), S(20), S(18))
    body.Paint = function() end
    return fr, body
end

-- ── Toasts (pop-up haut-gauche, style notifications) ─────────────────────────
UI._toasts = UI._toasts or {}
local function relayoutToasts()
    local y = 96
    for _, t in ipairs(UI._toasts) do
        if IsValid(t) then t._ty = y y = y + t:GetTall() + 8 end
    end
end

-- Affiche une pop-up glissante en haut a gauche, auto-disparition apres ~9s.
function UI.Toast(title, sub, color)
    UI.MakeFonts()
    local w, h = 336, 62
    local p = vgui.Create("DPanel")
    p:SetSize(w, h)
    p:SetMouseInputEnabled(false)
    p._x, p._ty = -w - 12, 96
    p:SetPos(p._x, p._ty)
    UI._toasts[#UI._toasts + 1] = p
    relayoutToasts()
    local accent = color or UI.Col.accent
    p.Paint = function(_, ww, hh)
        draw.RoundedBox(10, 0, 0, ww, hh, UI.Col.header)
        draw.RoundedBoxEx(10, 0, 0, 4, hh, accent, true, false, true, false)
        draw.SimpleText(title or "", "ARK_T2_TxtB", 16, 12, UI.Col.ink)
        draw.SimpleText(sub or "", "ARK_T2_Small", 16, 34, UI.Col.muted)
        draw.SimpleText("Tickets Arkaia", "ARK_T2_Mini", ww - 12, hh - 8, accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
    end
    p.Think = function(s)
        s._x = Lerp(math.Clamp(FrameTime() * 10, 0, 1), s._x, 12)
        s:SetPos(math.floor(s._x), s._ty or 96)
    end
    timer.Simple(9, function()
        table.RemoveByValue(UI._toasts, p)
        if IsValid(p) then p:Remove() end
        relayoutToasts()
    end)
    return p
end

-- Empeche les keybinds de se declencher pendant qu'on ecrit dans un champ de
-- nos menus tickets (sinon appuyer sur une touche liee, ex "N", ouvre son menu).
local function inTicketFrame(p)
    while IsValid(p) do
        if p == ARK_TICKETS2._playerFrame or p == ARK_TICKETS2._staffFrame then return true end
        p = p:GetParent()
    end
    return false
end
hook.Add("PlayerBindPress", "ARK_T2_TypingGuard", function()
    local focus = vgui.GetKeyboardFocus()
    if not IsValid(focus) then return end
    -- Frame seule focus (aucun champ clique) -> laisser les binds (deplacement).
    if focus == ARK_TICKETS2._playerFrame or focus == ARK_TICKETS2._staffFrame then return end
    if inTicketFrame(focus) then return true end -- un champ de saisie est actif -> bloque
end)

-- Scrollbar discrete pour un DScrollPanel.
function UI.SkinScroll(scroll)
    local bar = scroll:GetVBar()
    if not IsValid(bar) then return end
    bar:SetWide(S(6)) bar:SetHideButtons(true)
    bar.Paint = function() end
    bar.btnUp.Paint = function() end
    bar.btnDown.Paint = function() end
    bar.btnGrip.Paint = function(_, w, h) draw.RoundedBox(3, 1, 0, w - 2, h, UI.Col.stroke) end
end


-- oink.industries
-- lua source: addons/lbdh_f4/lua/lbdh_f4/client/68_job_rows.lua
--[[ Menu F4 · lignes de postes « pattes d'épaule, sans boîtes » (piste A de F4-GRADES-EBAUCHES.html, choisie le 29/11).

     Plus de bloc autour des lignes : de simples lignes posées sur la photo du régiment, séparées par un filet blanc à
     7 %. À gauche, l'insigne du poste en grand (patte d'épaule ~28 px de haut, insigne carré ~36 px) dans une zone de
     84 px, dans ses couleurs, avec une ombre portée simple ; le nom en 15 px gras, l'effectif ou la raison du verrou
     dessous ; à droite « Actuel », « Complet » ou le cadenas.
     Poste choisi : filet de l'accent de 3 px à gauche et dégradé de l'accent qui s'efface vers la droite (pas de cadre
     plein) ; poste actuel non choisi : la même marque, plus légère ; survol : fond blanc très léger.

     LBDH_F4Row remplace LimuleUIListRow (dont la marque du choix est un cadre plein opaque) dans l'écran des postes, avec
     les mêmes méthodes que celles que l'écran appelle : SetLabel, SetSub, SetPill, SetLocked, SetValue, SetImage,
     SetIcon, SetSelected, IsSelected, IsLocked. La lib n'est pas touchée.

     F4.SelectRow(hote, row, { animate = false }) : choix qui glisse d'une ligne à l'autre (même principe que
     UI.SelectRow de la lib) ; chaque ligne dessine le morceau de la marque qui passe sur elle, les titres de groupe
     aussi (F4.RowGroupLabel), pour que la marque ne disparaisse pas entre deux groupes.
     F4.RowGroupLabel(parent, texte, premier) : titre de groupe en petites capitales espacées, couleur de l'accent,
     suivi d'un filet de l'accent qui s'efface vers la droite. ]]--

local F4 = LBDH.F4
local UI = Limule.UI
local S = function(v) return UI.S(v) end

-- Tailles en px 1080p (ébauche A : .a-row, .a-row .slot, .ins, .ins.sq, .a-lab).
local ROW_H, SLOT_W, PAD_L, GAP = 58, 84, 8, 14
local STRAP_H, SQUARE_H = 28, 36
local LINE_A = 0.07                   -- filet entre deux lignes (blanc)
local HOVER_A = 0.05                  -- fond du survol (blanc)
local MARK = { { 0, 0.22 }, { 0.7, 0.04 }, { 1, 0 } }  -- dégradé de l'accent de la ligne choisie
local CURRENT = 0.5                   -- poste actuel non choisi : marque à moitié
local GLIDE = 0.44
local LOCK_GREY = 125                 -- icône ronde d'un poste verrouillé : dessin grisé (sur 255), disque gardé

local PILL = { accent = "AccentText", ok = "Ok", warn = "Warn", bad = "Bad", info = "Info", muted = "Text2" }

-- === Marque du choix et glissement ==================================================================================

local glides = 0 -- glissements en cours (0 : les lignes ne cherchent pas d'hôte)

local function glideEase(t)
    local c = 0.9
    t = t - 1
    return 1 + (c + 1) * t * t * t + c * t * t
end

local function rectIn(host, pnl)
    local hx, hy = host:LocalToScreen(0, 0)
    local px, py = pnl:LocalToScreen(0, 0)
    return px - hx, py - hy, pnl:GetWide(), pnl:GetTall()
end

-- Marque à x, y, w, h (repère du panneau qui dessine) ; a = opacité 0 à 1.
local function paintMark(x, y, w, h, a)
    if a <= 0 or w <= 0 or h <= 0 then return end
    local acc = UI.Colors.Accent
    F4.HShade(x, y, w, h, acc, MARK, a)
    surface.SetDrawColor(acc.r, acc.g, acc.b, 255 * a)
    surface.DrawRect(math.Round(x), math.Round(y), S(3), math.Round(h))
end

local function endGlide(host)
    if host.f4Glide then
        host.f4Glide = nil
        glides = math.max(glides - 1, 0)
    end
end

local function glideOf(pnl)
    if glides == 0 then return nil end
    local p = pnl:GetParent()
    for _ = 1, 10 do
        if not IsValid(p) then return nil end
        local g = p.f4Glide
        if g then
            if not IsValid(g.to) or RealTime() - g.t0 >= GLIDE then
                endGlide(p)
                return nil
            end
            return g, p
        end
        p = p:GetParent()
    end
    return nil
end

-- Morceau de la marque qui glisse, dessiné dans pnl (ligne ou titre de groupe). Rend true s'il y en a un.
function F4.PaintRowGlide(pnl)
    local g, host = glideOf(pnl)
    if not g then return false end
    local t = glideEase(math.Clamp((RealTime() - g.t0) / GLIDE, 0, 1))
    local tx, ty, tw, th = rectIn(host, g.to)
    local f = g.from
    local mx, my = rectIn(host, pnl)
    paintMark(Lerp(t, f[1], tx) - mx, Lerp(t, f[2], ty) - my, Lerp(t, f[3], tw), Lerp(t, f[4], th), 1)
    return true
end

function F4.SelectRow(host, row, opts)
    opts = opts or {}
    if not IsValid(host) then return end
    local prev = host.f4Sel
    if prev == row and IsValid(row) then return end
    local fx, fy, fw, fh
    if IsValid(prev) and prev:IsVisible() then
        fx, fy, fw, fh = rectIn(host, prev)
    elseif host.f4SelRect then
        fx, fy, fw, fh = unpack(host.f4SelRect)
    end
    if IsValid(prev) then prev:SetSelected(false) end
    host.f4Sel = row
    endGlide(host)
    if not IsValid(row) then
        host.f4SelRect = nil
        return
    end
    row.f4SelHost = host
    row:SetSelected(true)
    if fx and opts.animate ~= false then
        host.f4Glide = { from = { fx, fy, fw, fh }, to = row, t0 = RealTime() }
        glides = glides + 1
    end
end

-- === Titre de groupe ================================================================================================

local UPPER = { ["à"] = "À", ["â"] = "Â", ["ä"] = "Ä", ["ç"] = "Ç", ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["ë"] = "Ë",
    ["î"] = "Î", ["ï"] = "Ï", ["ô"] = "Ô", ["ö"] = "Ö", ["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü" }
local function upper(text)
    text = string.upper(text)
    for lo, up in pairs(UPPER) do text = string.Replace(text, lo, up) end
    return text
end

local LABEL_LINE = { { 0, 0.45 }, { 1, 0 } }
local labelShadow = Color(0, 0, 0, 140)
local headShadow = Color(0, 0, 0, 150)

-- Capitales espacées (0,12 em) : lettre par lettre, avec une ombre. Rend le x de fin. thick : ombre plus large
-- (en-têtes de spécialité, lisibles sur une photo claire comme celle du 41st).
local function drawCaps(caps, font, x, y, col, track, thick)
    local shadow = thick and headShadow or labelShadow
    for _, ch in utf8.codes(caps) do
        local c = utf8.char(ch)
        if thick then
            draw.SimpleText(c, font, x + 1, y + 1, shadow, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(c, font, x, y + 2, shadow, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        draw.SimpleText(c, font, x, y + 1, shadow, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(c, font, x, y, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        x = x + UI.TextW(c, font) + track
    end
    return x - track
end

function F4.RowGroupLabel(parent, text, first)
    local l = vgui.Create("Panel", parent)
    l:Dock(TOP)
    l:SetTall(S(first and 22 or 40))
    l:SetMouseInputEnabled(false)
    local caps = upper(tostring(text or ""))
    l.Paint = function(s, w, h)
        F4.PaintRowGlide(s)
        local C = UI.Colors
        local y = h - S(11)
        local x = drawCaps(caps, F4.Font(11, 800), S(4), y, C.AccentText or C.Accent, S(1.3)) + S(10)
        if w - x > S(8) then F4.HShade(x, math.Round(y), w - x, 1, C.Accent, LABEL_LINE) end
    end
    return l
end

-- === En-tête d'un bloc dépliant (spécialité) =========================================================================

--[[ Même famille que les titres de groupe des Grades, en ligne cliquable : l'icône de la spécialité, son nom en
     petites capitales de l'accent (un cran plus grand que « HOMMES DU RANG »), le filet de l'accent qui s'efface
     vers la droite, la barre de niveau fine et la flèche de dépli. Pas de boîte ; un fond blanc très léger au survol.
     Bloc ouvert : accent plein ; blocs fermés : un peu atténués (l'accent tiré vers le gris du texte). ]]--
local HEAD_H, HEAD_ICON, BAR_W, BAR_H = 44, 26, 52, 3
local HEAD_DIM = 0.6                  -- bloc fermé : part de l'accent dans sa couleur (le reste : Text2)
local HEAD_LINE = { { 0, 0.5 }, { 1, 0 } }
local barTrack, barShade = Color(255, 255, 255, 34), Color(0, 0, 0, 90)

local HEAD = {}

function HEAD:Init()
    self:SetText("")
    self:Dock(TOP)
    self:SetTall(S(HEAD_H))
    self.caps = ""
end

function HEAD:SetLabel(text) self.label = tostring(text or "") self.caps = upper(self.label) return self end
function HEAD:SetCaret(open) self.open = open and true or false return self end
function HEAD:SetProgress(f, tip) self.progress, self.LimuleTip = f, tip return self end
function HEAD:SetImage(mat) self.image, self.icon = mat, nil return self end
function HEAD:SetIcon(name) self.icon, self.image = name, nil return self end

function HEAD:Paint(w, h)
    local C = UI.Colors
    F4.PaintRowGlide(self)
    local hov = UI.Anim(self, "h", self:IsHovered() and 1 or 0, 18)
    local o = UI.Anim(self, "o", self.open and 1 or 0, 14)
    if hov > 0 then UI.Box(0, 0, w, h, UI.Alpha(color_white, 255 * HOVER_A * 0.8 * hov), nil, S(6)) end

    local acc = C.AccentText or C.Accent
    local col = UI.Mix(UI.Mix(C.Text2, acc, HEAD_DIM), acc, math.max(o, hov * 0.6))
    local cy = math.Round(h / 2)

    -- Icône de la spécialité : le disque noir et son dessin, teinté de la couleur de la ligne.
    local x, is = S(4), S(HEAD_ICON)
    if self.image then
        local iy = math.Round(cy - is / 2)
        surface.SetMaterial(self.image)
        surface.SetDrawColor(0, 0, 0, 110)
        surface.DrawTexturedRect(x + 1, iy + S(2), is, is)
        surface.SetDrawColor(col.r, col.g, col.b, 255)
        surface.DrawTexturedRect(x, iy, is, is)
        draw.NoTexture()
    elseif self.icon then
        UI.DrawIcon(self.icon, x + is / 2, cy, 18, col)
    end
    x = drawCaps(self.caps, F4.Font(12, 800), x + is + S(12), cy, col, S(1.4), true) + S(12)

    -- À droite : la flèche, puis la barre de niveau.
    local right = w - S(12)
    UI.DrawIcon(self.open and "caret-up" or "caret-down", right - S(7), cy, 14, col, "bold")
    right = right - S(14) - S(14)
    if self.progress then
        local bw, bh = S(BAR_W), math.max(S(BAR_H), 2)
        local bx, by = right - bw, math.Round(cy - bh / 2)
        UI.RoundRect(bx, by + 1, bw, bh, bh / 2, barShade)
        UI.RoundRect(bx, by, bw, bh, bh / 2, barTrack)
        local fw = math.Round(bw * math.Clamp(self.progress, 0, 1))
        if fw > 0 then UI.RoundRect(bx, by, math.max(fw, bh), bh, bh / 2, col) end
        right = bx - S(12)
    end

    -- Filet de l'accent entre le nom et la barre, plus discret sur un bloc fermé.
    if right - x > S(8) then F4.HShade(x, cy, right - x, 1, C.Accent, HEAD_LINE, 0.45 + 0.55 * math.max(o, hov)) end
    return true
end

-- Le F4 joue son propre son au clic (JOBS:ToggleGroup), rien au survol.
function HEAD:OnCursorEntered() end

vgui.Register("LBDH_F4FoldHead", HEAD, "DButton")

-- === Ligne ==========================================================================================================

local ROW = {}

function ROW:Init()
    self:SetText("")
    self:Dock(TOP)
    self.label = ""
    self:SetTall(S(ROW_H))
end

function ROW:SetLabel(text) self.label = tostring(text or "") return self end
function ROW:GetLabel() return self.label end
function ROW:SetSub(text) self.sub = text ~= nil and tostring(text) or nil return self end
function ROW:SetValue(text) self.value = text ~= nil and tostring(text) or nil return self end
function ROW:SetPill(text, level) self.pill, self.pillLevel = text, level return self end
function ROW:SetLocked(reason)
    self.locked = reason ~= nil and reason ~= false
    self.lockTip = self.locked and isstring(reason) and reason or nil
    return self
end
function ROW:IsLocked() return self.locked == true end
function ROW:SetSelected(b) self.selected = b and true or nil return self end
function ROW:IsSelected() return self.selected == true end
-- Poste actuel du joueur : marque plus légère quand il n'est pas la ligne choisie.
function ROW:SetCurrent(b) self.current = b and true or nil return self end
-- Insigne (matériau) et ses proportions largeur / hauteur ; dans ses couleurs (keepColors) ou teinté comme une icône.
-- size : hauteur imposée (px 1080p) à la place de celle d'un grade ; pour les icônes rondes des spécialités et des
-- rôles d'escouade (disque noir, dessin blanc), qui sont alors grisées au lieu d'être effacées quand le poste est
-- verrouillé (à 45 % d'opacité, le disque noir disparaît sur la photo).
function ROW:SetImage(mat, ratio, keepColors, size)
    self.image = isstring(mat) and Material(mat, "smooth mips") or mat
    self.ratio = ratio or 1
    self.keepColors = keepColors and true or nil
    self.size = size
    self.icon = nil
    return self
end
function ROW:SetIcon(name, style) self.icon, self.iconStyle, self.image = name, style, nil return self end
-- Le séparateur du bas (false : aucun, pour la dernière ligne d'un bloc dépliant).
function ROW:SetLine(b) self.noLine = b == false or nil return self end

-- Taille de l'insigne : patte d'épaule (large) à STRAP_H de haut, insigne carré à SQUARE_H, dans SLOT_W.
local function badgeSize(ratio)
    local h = S(ratio >= 1.5 and STRAP_H or SQUARE_H)
    local w = h * ratio
    local maxW = S(SLOT_W)
    if w > maxW then h, w = h * maxW / w, maxW end
    return math.Round(w), math.Round(h)
end

local shadowCol = Color(0, 0, 0, 0)
local function shadowText(text, font, x, y, col, ax)
    shadowCol.a = math.Round(150 * (col.a or 255) / 255)
    draw.SimpleText(text, font, x, y + 1, shadowCol, ax or TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText(text, font, x, y, col, ax or TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

function ROW:Paint(w, h)
    local C = UI.Colors
    local on = self.selected == true
    local hov = UI.Anim(self, "h", (self:IsHovered() and not on) and 1 or 0, 18)
    local act = UI.Anim(self, "on", on and 1 or (self.current and CURRENT or 0), 16)

    if hov > 0 then UI.Box(0, 0, w, h, UI.Alpha(color_white, 255 * HOVER_A * hov), nil, S(6)) end
    if F4.PaintRowGlide(self) then
        -- La marque voyage : l'ancienne ligne ne garde pas la sienne, la nouvelle la reçoit à l'arrivée.
        UI.AnimSet(self, "on", on and 1 or (self.current and CURRENT or 0))
        if self.current and not on then paintMark(0, 0, w, h, CURRENT) end
    elseif act > 0 then
        paintMark(0, 0, w, h, act)
    end
    if on and IsValid(self.f4SelHost) and self.f4SelHost.f4Sel == self then
        local r = self.f4SelHost.f4SelRect or {}
        r[1], r[2], r[3], r[4] = rectIn(self.f4SelHost, self)
        self.f4SelHost.f4SelRect = r
    end
    if not self.noLine and act < 0.99 then
        surface.SetDrawColor(255, 255, 255, 255 * LINE_A * (1 - act))
        surface.DrawRect(0, h - 1, w, 1)
    end

    -- Insigne en grand, centré dans sa zone.
    local sx, sw = S(PAD_L), S(SLOT_W)
    local cx, cy = sx + sw / 2, h / 2
    if self.image then
        local iw, ih = badgeSize(self.ratio or 1)
        if self.size then
            ih = S(self.size)
            iw = math.min(math.Round(ih * (self.ratio or 1)), S(SLOT_W))
        end
        local ix, iy = math.Round(cx - iw / 2), math.Round(cy - ih / 2)
        local a = self.locked and 0.45 or 1
        surface.SetMaterial(self.image)
        if self.keepColors and self.size then
            local g = self.locked and LOCK_GREY or 255
            surface.SetDrawColor(0, 0, 0, 120)
            surface.DrawTexturedRect(ix + 1, iy + S(2), iw, ih)
            surface.SetDrawColor(g, g, g, 255)
        elseif self.keepColors then
            surface.SetDrawColor(0, 0, 0, 120 * a)
            surface.DrawTexturedRect(ix + 1, iy + S(2), iw, ih)
            surface.SetDrawColor(255, 255, 255, 255 * a)
        else
            local col = self.locked and C.Text3 or C.Text2
            surface.SetDrawColor(col.r, col.g, col.b, 255)
        end
        surface.DrawTexturedRect(ix, iy, iw, ih)
        draw.NoTexture()
    elseif self.icon then
        UI.DrawIcon(self.icon, cx, cy, 22, self.locked and C.Text3 or (on and (C.AccentText or C.Accent) or C.Text2), self.iconStyle)
    end

    -- À droite : cadenas, ou pastille, ou valeur.
    local right = w - S(12)
    if self.locked then
        UI.DrawIcon("lock-simple", right - S(7), h / 2, 15, C.Text2)
        right = right - S(14) - S(12)
    elseif self.pill then
        local col = C[PILL[self.pillLevel] or "Text2"] or C.Text2
        local font = F4.Font(11, 800)
        local pw, ph = UI.TextW(self.pill, font) + S(14), S(20)
        local px, py = right - pw, math.Round(h / 2 - ph / 2)
        UI.Box(px, py, pw, ph, UI.Alpha(col, 255 * 0.16), nil, S(5))
        UI.TextMid(self.pill, font, px + pw / 2, py + ph / 2, col, TEXT_ALIGN_CENTER)
        right = px - S(12)
    elseif self.value then
        local font = F4.Font(12, 600)
        shadowText(self.value, font, right, h / 2, C.Text2, TEXT_ALIGN_RIGHT)
        right = right - UI.TextW(self.value, font) - S(12)
    end

    -- Nom (15 px gras) et, dessous, l'effectif ou la raison du verrou.
    local tx = sx + sw + S(GAP)
    local maxW = math.max(right - tx, S(20))
    local nameFont = F4.Font(15, 700)
    local nameCol = self.locked and UI.Alpha(C.Text, 185) or C.Text
    local name = self.label
    if self.fitW ~= maxW or self.fitLabel ~= name then
        self.fitW, self.fitLabel = maxW, name
        self.fitName = UI.TextW(name, nameFont) > maxW and UI.Ellipsis(name, nameFont, maxW) or name
    end
    -- Info-bulle : la raison du verrou, sinon le nom entier s'il est coupé.
    self.LimuleTip = (self.locked and self.lockTip) or (self.fitName ~= name and name or nil)
    if self.sub then
        shadowText(self.fitName, nameFont, tx, h / 2 - S(9), nameCol)
        local subFont = F4.Font(12, 500)
        local sub = self.sub
        if UI.TextW(sub, subFont) > maxW then sub = UI.Ellipsis(sub, subFont, maxW) end
        shadowText(sub, subFont, tx, h / 2 + S(10), UI.Mix(C.Text2, C.Text, 0.3))
    else
        shadowText(self.fitName, nameFont, tx, h / 2, nameCol)
    end
    return true
end

-- Le F4 joue son propre son au clic (réglage SoundSelect), rien au survol.
function ROW:OnCursorEntered() end
function ROW:DoClickInternal() F4.PlayClick() end

vgui.Register("LBDH_F4Row", ROW, "DButton")


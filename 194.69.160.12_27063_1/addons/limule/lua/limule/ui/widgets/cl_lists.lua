-- oink.industries
-- lua source: addons/limule/lua/limule/ui/widgets/cl_lists.lua
--[[ Listes et étiquettes : ligne de liste cliquable (LimuleUIListRow), étiquettes en lecture seule (LimuleUITags,
     UI.DrawTag). Faites pour l'écran des postes du menu F4 (maquette V3, 11/11), utiles à toute liste à choisir :
     articles d'une boutique, membres d'une équipe, véhicules...

       local surf = vgui.Create("LimuleUISurface", parent)
       local head = vgui.Create("LimuleUIListRow", surf)
       head:SetLabel("Génie"):SetIcon("wrench"):SetBoxed(true):SetProgress(0.24, "Niveau de spécialité : 12"):SetCaret(true)
       local row = vgui.Create("LimuleUIListRow", surf)
       row:SetLabel("Engineer"):SetIcon("wrench"):SetValue("2 / 4"):SetSelected(true)
       row.DoClick = function() ... end
       -- Avec un portrait (visage d'un perso rendu par l'addon) et une deuxième ligne :
       row:SetPortrait(function() return monPortrait end, "materials/f4/ins/chev2.png", 1, true):SetSub("2 en poste")

     L'état se lit au fond (gris plus clair pour la ligne choisie) et à l'icône. Une seule exception, à demander :
     row:SetSelectStyle("outline") marque la ligne choisie d'un liseré intérieur de 2 px à l'accent (menu F4, où
     le choix doit se voir de loin). Rien de coloré sur les bords sinon.

     Choix qui glisse d'une ligne à l'autre : UI.SelectRow(hote, row). hote = le panneau qui contient toutes les
     lignes concernées (le canevas d'un LimuleUIScroll, par exemple) ; la marque part de l'ancienne ligne et
     rejoint la nouvelle, même dans un autre bloc ou un autre groupe.
       local canvas = scroll:GetCanvas()
       row.DoClick = function(r) UI.SelectRow(canvas, r, { style = "outline" }) end

     Portraits 3D figés : UI.FreezePortraits(scroll). Un portrait 3D (SetPortraitModel) redessine un modèle entier à
     chaque image ; une liste de douze postes en dessine douze. Figés, ils sont photographiés une fois, puis c'est la
     photo qui est affichée. La ligne survolée et la ligne choisie restent en 3D. ]]--

local UI = Limule.UI
local S = function(v) return UI.S(v) end

-- === Ligne de liste ==========================================================

local ROW = {}

function ROW:Init()
    self:SetText("")
    self:Dock(TOP)
    self.label = ""
    self:SetTall(S(46))
end

function ROW:SetLabel(text) self.label = tostring(text or "") return self end
function ROW:GetLabel() return self.label end
-- Icône Phosphor, ou image (matériau ou chemin) avec ses proportions largeur / hauteur (1 par défaut).
-- Image teintée comme l'icône (dessin blanc), ou dans ses couleurs avec keepColors (insigne de grade).
function ROW:SetIcon(name, style) self.icon, self.iconStyle, self.image = name, style, nil return self end
function ROW:SetImage(mat, ratio, keepColors)
    self.image = isstring(mat) and Material(mat, "smooth mips") or mat
    self.ratio = ratio or 1
    self.keepColors = keepColors and true or nil
    self.icon = nil
    return self
end
--[[ Portrait à gauche (à la place de l'icône) : matériau, ou fonction qui le rend (appelée à chaque dessin, nil tant
     qu'il n'est pas prêt : un carré gris et une silhouette en attendant). badge = insigne posé sur son coin bas droit
     (matériau, proportions, keepColors comme SetImage) ; sans badge, l'icône de SetIcon y va. Ligne de 66 px
     (boxed) ou 54 px. ]]--
function ROW:SetPortrait(mat, badge, ratio, keepColors)
    self.portrait = mat
    self.badge = isstring(badge) and Material(badge, "smooth mips") or badge
    self.badgeRatio = ratio or 1
    self.badgeKeep = keepColors and true or nil
    self:SetTall(S(self.boxed and 66 or 54))
    return self
end
--[[ Portrait en 3D : un petit LimuleUIScene à la place de l'image, qui cadre la tête du modèle (il respire avec
     son animation de repos). opts : bone (tête par défaut), radius (taille montrée autour de l'os, 11), yaw (200),
     pitch (2), offset (Vector, centre décalé ; par défaut un peu sous la tête pour prendre les épaules), stance.
     model vide ou nil : plus de portrait 3D. Le badge se règle comme avec SetPortrait (3e à 5e arguments). ]]--
function ROW:SetPortraitModel(model, opts, badge, ratio, keepColors)
    opts = opts or {}
    if not isstring(model) or model == "" then
        if IsValid(self.portraitScene) then self.portraitScene:Remove() end
        self.portraitScene, self.portraitModel = nil, nil
        return self
    end
    self:SetPortrait(false, badge, ratio, keepColors)
    local sc = self.portraitScene
    if not IsValid(sc) then
        sc = vgui.Create("LimuleUIScene", self)
        sc:SetMouseInputEnabled(false)
        sc:SetControls({ rotate = false, zoom = false, pan = false })
        sc:SetBackground("none")
        sc:SetFloor({ shadow = 0 })
        self.portraitScene = sc
    end
    if self.portraitModel ~= model then
        self.portraitModel = model
        sc:AddModel("p", model, { stance = opts.stance or "normal" })
    end
    sc:SetRadius(S(8))
    sc:FocusOn("p", { bone = opts.bone or "ValveBiped.Bip01_Head1", radius = opts.radius or 11,
        yaw = opts.yaw or 200, pitch = opts.pitch or 2, offset = opts.offset or Vector(0, 0, -3), instant = true })
    self:InvalidateLayout()
    return self
end

-- Place du portrait : x, y, côté.
function ROW:PortraitRect(h)
    local ps = self.boxed and S(50) or S(40)
    return S(12), math.Round((h - ps) / 2), ps
end

function ROW:PerformLayout(w, h)
    local sc = self.portraitScene
    if IsValid(sc) then
        local x, y, ps = self:PortraitRect(h)
        sc:SetPos(x, y)
        sc:SetSize(ps, ps)
    end
end

-- Deuxième ligne sous le nom (effectif, niveau requis...), plus petite et grise.
function ROW:SetSub(text) self.sub = text ~= nil and tostring(text) or nil return self end
-- Grande ligne d'en-tête : icône dans un carré gris de 40 px, ligne de 64 px.
function ROW:SetBoxed(b)
    self.boxed = b and true or nil
    self:SetTall(S(self.portrait ~= nil and (b and 66 or 54) or (b and 64 or 46)))
    return self
end
function ROW:SetValue(text) self.value = text ~= nil and tostring(text) or nil return self end
-- Pastille à droite : level = "accent", "ok", "warn", "bad", "info" ou "muted".
function ROW:SetPill(text, level) self.pill, self.pillLevel = text, level return self end
-- Barre fine à droite (0 à 1), avec son info-bulle.
function ROW:SetProgress(f, tip)
    self.progress = f and math.Clamp(f, 0, 1) or nil
    self.progressTip = tip
    return self
end
-- Flèche de dépli à droite : true = ouvert, false = fermé, nil = pas de flèche.
function ROW:SetCaret(open) self.caret = open return self end
-- Verrouillée : cadenas à droite, texte grisé, raison en info-bulle. Elle reste cliquable (voir ce qu'il faudrait).
function ROW:SetLocked(reason)
    self.locked = reason ~= nil and reason ~= false
    self.LimuleTip = self.locked and isstring(reason) and reason or nil
    return self
end
function ROW:IsLocked() return self.locked == true end
function ROW:SetSelected(b) self.selected = b and true or nil return self end
function ROW:IsSelected() return self.selected == true end
-- Marque de la ligne choisie : "fill" (fond Surface3, par défaut) ou "outline" (fond Surface2, liseré accent).
function ROW:SetSelectStyle(style) self.selStyle = style return self end
function ROW:GetSelectStyle()
    if self.selStyle then return self.selStyle end
    local host = self.limSelHost
    return IsValid(host) and host.limSelStyle or "fill"
end

local PILL = { accent = "AccentText", ok = "Ok", warn = "Warn", bad = "Bad", info = "Info", muted = "Text2" }

-- === Marque du choix et glissement ===========================================

local GLIDE = 0.44
local glides = 0 -- glissements en cours, toutes listes confondues (0 : les lignes ne cherchent pas d'hôte)

-- Léger dépassement en arrivant, comme la maquette (cubic-bezier .25, 1.15, .35, 1).
local function glideEase(t)
    local c = 0.9
    t = t - 1
    return 1 + (c + 1) * t * t * t + c * t * t
end

-- Position et taille d'un panneau dans le repère de l'hôte (suit le défilement si l'hôte est le canevas).
local function rectIn(host, pnl)
    local hx, hy = host:LocalToScreen(0, 0)
    local px, py = pnl:LocalToScreen(0, 0)
    return px - hx, py - hy, pnl:GetWide(), pnl:GetTall()
end

-- Marque à x, y, w, h (repère du panneau qui dessine) ; a = opacité 0 à 1. Le liseré n'a pas de demi-teinte :
-- deux boîtes pleines superposées (accent, puis fond) ne se mélangeraient pas proprement en transparence.
local function paintMark(x, y, w, h, style, a)
    local C = UI.Colors
    if style ~= "outline" then
        UI.Box(x, y, w, h, UI.Alpha(C.Surface3, 255 * a))
        return
    end
    if a < 0.5 then return end
    local r, t = UI.R(), S(2)
    UI.RoundRect(x, y, w, h, r, C.Accent)
    UI.RoundRect(x + t, y + t, w - t * 2, h - t * 2, math.max(r - t, 0), C.Surface2)
end

local function endGlide(host)
    if host.limGlide then
        host.limGlide = nil
        glides = math.max(glides - 1, 0)
    end
end

-- Glissement en cours qui passe par cette ligne : l'hôte (parent, grand-parent...) qui en porte un.
local function glideOf(row)
    if glides == 0 then return nil end
    local p = row:GetParent()
    for _ = 1, 10 do
        if not IsValid(p) then return nil end
        local g = p.limGlide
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

--[[ Choisit row dans hote (désélectionne la précédente). opts = { style = "outline" | "fill" (pour toutes les
     lignes de l'hôte), animate = false (pas de glissement) }. row = nil : plus rien de choisi. ]]--
function UI.SelectRow(host, row, opts)
    opts = opts or {}
    if not IsValid(host) then return end
    if opts.style then host.limSelStyle = opts.style end
    local prev = host.limSel
    if prev == row and IsValid(row) then return end
    local fx, fy, fw, fh
    if IsValid(prev) and prev:IsVisible() then
        fx, fy, fw, fh = rectIn(host, prev)
    elseif host.limSelRect then
        fx, fy, fw, fh = unpack(host.limSelRect)
    end
    if IsValid(prev) then prev:SetSelected(false) end
    host.limSel = row
    endGlide(host)
    if not IsValid(row) then
        host.limSelRect = nil
        return
    end
    row.limSelHost = host
    row:SetSelected(true)
    if fx and opts.animate ~= false then
        host.limGlide = { from = { fx, fy, fw, fh }, to = row, t0 = RealTime() }
        glides = glides + 1
    end
end

function UI.SelectedRow(host)
    return IsValid(host) and IsValid(host.limSel) and host.limSel or nil
end

-- Morceau du glissement qui passe sur cette ligne, dessiné sous son texte.
function ROW:PaintGlide(g, host)
    local t = glideEase(math.Clamp((RealTime() - g.t0) / GLIDE, 0, 1))
    local tx, ty, tw, th = rectIn(host, g.to)
    local f = g.from
    local x, y = Lerp(t, f[1], tx), Lerp(t, f[2], ty)
    local w, h = Lerp(t, f[3], tw), Lerp(t, f[4], th)
    local mx, my = rectIn(host, self)
    local style = g.to:GetSelectStyle()
    -- Écart avec les lignes voisines (marge du dock) : sans lui, la marque qui glisse serait coupée d'une barre
    -- sombre entre deux lignes. On l'y dessine aussi, sans déborder du cadre de la liste.
    local x0, y0, x1, y1 = self:GlideClip(host)
    if not x0 then
        paintMark(x - mx, y - my, w, h, style, 1)
        return
    end
    if x1 <= x0 or y1 <= y0 then return end
    local old = DisableClipping(true)
    render.SetScissorRect(x0, y0, x1, y1, true)
    paintMark(x - mx, y - my, w, h, style, 1)
    render.SetScissorRect(0, 0, 0, 0, false)
    DisableClipping(old)
end

-- Zone d'écran où cette ligne dessine la marque qui glisse : elle-même plus ses marges haute et basse, bornée au
-- cadre visible de la liste (le parent de l'hôte). nil : pas de marge, le découpage normal suffit.
function ROW:GlideClip(host)
    local _, mt, _, mb = self:GetDockMargin()
    mt, mb = mt or 0, mb or 0
    if mt <= 0 and mb <= 0 then return nil end
    local sx, sy = self:LocalToScreen(0, 0)
    local x0, y0, x1, y1 = sx, sy - mt, sx + self:GetWide(), sy + self:GetTall() + mb
    local frame = IsValid(host) and host:GetParent()
    if IsValid(frame) then
        local fx, fy = frame:LocalToScreen(0, 0)
        x0, y0 = math.max(x0, fx), math.max(y0, fy)
        x1, y1 = math.min(x1, fx + frame:GetWide()), math.min(y1, fy + frame:GetTall())
    end
    return x0, y0, x1, y1
end

function ROW:Paint(w, h)
    local C = UI.Colors
    if self.portraitScene and not self.limFreezeHost then
        local host = self:FindFreezeHost()
        if host then
            self.limFreezeHost = host
            host.limFreezeRows[self] = true
        end
    end
    local on = self.selected == true
    local hov = UI.Anim(self, "h", (self:IsHovered() and not on) and 1 or 0, 18)
    local act = UI.Anim(self, "on", on and 1 or 0, 16)
    if hov > 0 then UI.Box(0, 0, w, h, UI.Alpha(C.Surface2, 255 * hov)) end
    local g, host = glideOf(self)
    if g then
        -- La marque voyage : l'ancienne ligne ne garde pas la sienne, la nouvelle la reçoit à l'arrivée.
        self:PaintGlide(g, host)
        UI.AnimSet(self, "on", on and 1 or 0)
    elseif act > 0 then
        paintMark(0, 0, w, h, self:GetSelectStyle(), act)
    end
    if on and IsValid(self.limSelHost) and self.limSelHost.limSel == self then
        local r = self.limSelHost.limSelRect or {}
        r[1], r[2], r[3], r[4] = rectIn(self.limSelHost, self)
        self.limSelHost.limSelRect = r
    end
    local lit = on or (self.boxed and self.caret == true)
    local fg = self.locked and C.Text3 or C.Text
    local iconCol = self.locked and C.Text3 or (lit and C.AccentText or C.Text2)

    local x = S(12)
    local isz = self.boxed and S(40) or S(32)
    if self.portrait ~= nil then
        isz = self:PaintPortrait(x, h, on, hov)
    elseif self.boxed then
        UI.Box(x, (h - isz) / 2, isz, isz, on and C.Line or (lit and C.Surface3 or C.Surface2))
    end
    local ix, iy = x + isz / 2, h / 2
    if self.image and self.portrait == nil then
        local box = self.boxed and S(26) or S(20)
        local iw, ih = box, box
        if self.ratio > 1 then ih = math.Round(box / self.ratio) else iw = math.Round(box * self.ratio) end
        if self.keepColors then
            surface.SetDrawColor(255, 255, 255, self.locked and 110 or 255)
        else
            surface.SetDrawColor(iconCol.r, iconCol.g, iconCol.b, 255)
        end
        surface.SetMaterial(self.image)
        surface.DrawTexturedRect(math.Round(ix - iw / 2), math.Round(iy - ih / 2), iw, ih)
        draw.NoTexture()
    elseif self.icon and self.portrait == nil then
        UI.DrawIcon(self.icon, ix, iy, self.boxed and 20 or 18, iconCol, self.iconStyle)
    end
    local tx = x + isz + S(self.boxed and 14 or 6)

    -- À droite, du bord vers le texte : flèche, cadenas ou valeur ou pastille, barre.
    local right = w - S(14)
    if self.caret ~= nil then
        UI.DrawIcon(self.caret and "caret-up" or "caret-down", right - S(8), h / 2, 14, C.Text3, "bold")
        right = right - S(16) - S(14)
    end
    if self.locked then
        UI.DrawIcon("lock-simple", right - S(7), h / 2, 14, C.Text3)
        right = right - S(14) - S(12)
    elseif self.pill then
        local col = C[PILL[self.pillLevel] or "Text2"] or C.Text2
        local pw = UI.DrawPill(self.pill, right, h / 2, col, true, on and C.Surface3 or C.Surface1)
        right = right - pw - S(12)
    elseif self.value then
        local font = UI.Font(12, 600)
        draw.SimpleText(self.value, font, right, h / 2, C.Text3, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        right = right - UI.TextW(self.value, font) - S(12)
    end
    if self.progress then
        local bw = S(60)
        local bx = right - bw
        UI.RoundRect(bx, h / 2 - S(2), bw, S(4), S(2), C.Surface3)
        if self.progress > 0 then
            UI.RoundRect(bx, h / 2 - S(2), math.max(S(4), math.Round(bw * self.progress)), S(4), S(2), C.Accent)
        end
        if self.progressTip then UI.TipZone(self, bx - S(4), 0, bw + S(8), h, self.progressTip) end
        right = bx - S(12)
    end

    local font = UI.Font(self.boxed and 15 or 14, (on or self.boxed or self.sub) and 600 or 500)
    if self.sub then
        UI.DrawFit(self, self.label, font, tx, h / 2 - S(9), right - tx, fg, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        UI.DrawFit(self, self.sub, UI.Font(12, 500), tx, h / 2 + S(11), right - tx, C.Text3, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    else
        UI.DrawFit(self, self.label, font, tx, h / 2, right - tx, fg, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    return true
end

-- Portrait arrondi et son insigne en médaillon ; rend la largeur occupée.
function ROW:PaintPortrait(x, h, on, hov)
    local C = UI.Colors
    local _, py, ps = self:PortraitRect(h)
    local r = S(8)
    UI.Box(x, py, ps, ps, C.Surface3, nil, r)
    self.badgeState = (on or hov > 0.5) and C.Surface2 or C.Surface1
    local sc = self.portraitScene
    if IsValid(sc) then
        -- Le panneau 3D se dessine par-dessus ; l'insigne vient après lui (PaintOver). Verrouillé : perso pâli.
        local o = sc:GetObject("p")
        local a = self.locked and 0.5 or 1
        if o and o.alpha ~= a then o:SetAlpha(a) end
        -- Figé (UI.FreezePortraits) : la photo prise d'une image précédente, le panneau 3D ne se dessine plus.
        local shot = self:FrozenShot()
        if shot then
            if sc:IsVisible() then sc:SetVisible(false) end
            UI.MaskBegin(x, py, ps, ps, r)
            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(shot.mat)
            surface.DrawTexturedRectUV(x, py, ps, ps, shot.u0, shot.v0, shot.u1, shot.v1)
            draw.NoTexture()
            UI.MaskEnd()
        elseif not sc:IsVisible() then
            sc:SetVisible(true)
        end
        return ps + S(4)
    end
    local mat = self.portrait
    if isfunction(mat) then
        local ok, m = pcall(mat, self)
        mat = ok and m or nil
    end
    if mat then
        UI.MaskBegin(x, py, ps, ps, r)
        surface.SetDrawColor(255, 255, 255, self.locked and 120 or 255)
        surface.SetMaterial(mat)
        surface.DrawTexturedRect(x, py, ps, ps)
        draw.NoTexture()
        UI.MaskEnd()
    else
        UI.DrawIcon("user", x + ps / 2, h / 2, self.boxed and 22 or 18, C.Text3)
    end
    self:PaintBadge(x, py, ps)
    return ps + S(4)
end

function ROW:PaintOver(w, h)
    if IsValid(self.portraitScene) then
        local x, py, ps = self:PortraitRect(h)
        self:PaintBadge(x, py, ps)
        -- Pour UI.FreezePortraits : dessinée à cette image, à cet endroit de l'écran.
        local host = self.limFreezeHost
        if host then
            local sx, sy = self:LocalToScreen(x, py)
            self.limShotRect = { sx, sy, ps }
            self.limShotTick = host.limFreezeTick
        end
    end
end

-- === Portraits figés =========================================================

--[[ Une photo de l'écran, partagée : elle est prise dans le PaintOver de l'hôte (après toutes ses lignes, avant ce
     qui se dessine par-dessus lui), une fois par image au plus, et seulement quand un portrait en a besoin. Chaque
     ligne garde l'endroit de la photo où se trouve son portrait. Une nouvelle photo remplace l'ancienne : les
     lignes dessinées à cette image y retrouvent leur place (leur pixels sont justes, photo ou 3D), les autres
     repassent en 3D jusqu'à la suivante. ]]--
local freeze = { gen = 0 }
local focusWas = nil

local function freezeTarget()
    local w, h = ScrW(), ScrH()
    if freeze.w ~= w or freeze.h ~= h then
        local name = "limule_portraits_" .. w .. "x" .. h
        freeze.rt = GetRenderTarget(name, w, h)
        freeze.mat = CreateMaterial(name, "UnlitGeneric", { ["$basetexture"] = freeze.rt:GetName(), ["$nolod"] = 1 })
        freeze.mat:SetTexture("$basetexture", freeze.rt)
        freeze.w, freeze.h = w, h
        freeze.gen = freeze.gen + 1
    end
    return freeze.rt
end

-- Photo du portrait de cette ligne, si elle peut s'afficher à la place de la 3D. nil : 3D en direct.
function ROW:FrozenShot()
    local shot = self.limShot
    if not shot or not self.limFreezeHost then return nil end
    if shot.gen ~= freeze.gen or shot.locked ~= (self.locked == true) or shot.model ~= self.portraitModel then
        self.limShot = nil
        return nil
    end
    if not self:CanFreeze() then return nil end
    return shot
end

-- Peut être figée maintenant : ni choisie ni survolée (elles restent vivantes), opaque jusqu'à la fenêtre, modèle
-- arrivé (son fondu d'apparition fini), portrait entièrement visible dans l'hôte.
function ROW:CanFreeze()
    if self.selected or self:IsHovered() then return false end
    local sc = self.portraitScene
    if not IsValid(sc) then return false end
    local o = sc:GetObject("p")
    if not o or (o.fade or 1) < 1 then return false end
    local host = self.limFreezeHost
    -- Opaque jusqu'à la fenêtre : un écran qui entre ou sort en fondu serait photographié à moitié transparent.
    local p = self
    for _ = 1, 16 do
        if not IsValid(p) then break end
        if (p:GetAlpha() or 255) < 255 then return false end
        p = p:GetParent()
    end
    local r = self.limShotRect
    if not r or not IsValid(host) then return false end
    local hx, hy = host:LocalToScreen(0, 0)
    return r[1] >= hx and r[2] >= hy and r[1] + r[3] <= hx + host:GetWide() and r[2] + r[3] <= hy + host:GetTall()
end

local function freezeRows(host)
    local rows = {}
    for row in pairs(host.limFreezeRows) do
        if IsValid(row) and row.limFreezeHost == host then rows[#rows + 1] = row
        else host.limFreezeRows[row] = nil end
    end
    return rows
end

-- Photographie si besoin, depuis le PaintOver de l'hôte.
local function freezeTick(host)
    local tick = host.limFreezeTick
    host.limFreezeTick = tick + 1
    -- Alt+Tab peut vider les textures de rendu : la photo est reprise au retour.
    local focus = system.HasFocus()
    if focus ~= focusWas then
        focusWas = focus
        freeze.gen = freeze.gen + 1
    end
    if glides > 0 then return end -- la marque qui glisse passerait dans les coins
    local rows, need = freezeRows(host), false
    for _, row in ipairs(rows) do
        if row.limShotTick == tick and not row:FrozenShot() and row:CanFreeze() then
            need = true
            break
        end
    end
    if not need then return end
    local rt = freezeTarget()
    render.CopyRenderTargetToTexture(rt)
    freeze.gen = freeze.gen + 1
    local w, h = freeze.w, freeze.h
    for _, row in ipairs(rows) do
        local r = row.limShotRect
        if row.limShotTick == tick and r and row:CanFreeze() then
            row.limShot = { gen = freeze.gen, mat = freeze.mat, locked = row.locked == true, model = row.portraitModel,
                u0 = r[1] / w, v0 = r[2] / h, u1 = (r[1] + r[3]) / w, v1 = (r[2] + r[3]) / h }
        else
            row.limShot = nil
        end
    end
end

--[[ Fige les portraits 3D des lignes de host (le LimuleUIScroll qui les contient, ou tout panneau parent). Les
     lignes s'y rattachent d'elles-mêmes, à leur premier dessin. on = false : tout redevient 3D. ]]--
function UI.FreezePortraits(host, on)
    if not IsValid(host) then return end
    if on == false then
        host.limFreeze = nil
        for _, row in ipairs(host.limFreezeRows and freezeRows(host) or {}) do
            row.limFreezeHost, row.limShot = nil, nil
            if IsValid(row.portraitScene) then row.portraitScene:SetVisible(true) end
        end
        host.limFreezeRows = nil
        return
    end
    if host.limFreeze then return end
    host.limFreeze = true
    host.limFreezeRows = setmetatable({}, { __mode = "k" })
    host.limFreezeTick = 0
    local paintOver = host.PaintOver
    host.PaintOver = function(pnl, w, h)
        if paintOver then paintOver(pnl, w, h) end
        if pnl.limFreeze then freezeTick(pnl) end
    end
end

-- Hôte de figeage de cette ligne : le premier parent qui en est un.
function ROW:FindFreezeHost()
    local p = self:GetParent()
    for _ = 1, 12 do
        if not IsValid(p) then return nil end
        if p.limFreeze then return p end
        p = p:GetParent()
    end
    return nil
end

-- Insigne en médaillon sur le coin bas droit du portrait, assez haut pour ne jamais toucher le contour de la ligne.
function ROW:PaintBadge(x, py, ps)
    local C = UI.Colors
    if self.badge or self.icon then
        local bs = self.boxed and S(22) or S(18)
        local bx, by = x + ps - bs + S(5), py + ps - bs + S(2)
        local ring = self.badgeState or C.Surface1
        UI.Box(bx - S(2), by - S(2), bs + S(4), bs + S(4), ring, nil, S(7))
        UI.Box(bx, by, bs, bs, C.Surface3, nil, S(6))
        if not self.badge then
            UI.DrawIcon(self.icon, bx + bs / 2, by + bs / 2, self.boxed and 13 or 11, self.locked and C.Text3 or C.Text2, self.iconStyle)
            return
        end
        local box = bs - S(8)
        local iw, ih = box, box
        if self.badgeRatio > 1 then ih = math.Round(box / self.badgeRatio) else iw = math.Round(box * self.badgeRatio) end
        local col = self.locked and C.Text3 or C.Text2
        if self.badgeKeep then surface.SetDrawColor(255, 255, 255, self.locked and 110 or 255)
        else surface.SetDrawColor(col.r, col.g, col.b, 255) end
        surface.SetMaterial(self.badge)
        surface.DrawTexturedRect(math.Round(bx + bs / 2 - iw / 2), math.Round(by + bs / 2 - ih / 2), iw, ih)
        draw.NoTexture()
    end
end

function ROW:OnCursorEntered() UI.Sound("hover") end
function ROW:DoClickInternal() UI.Sound("click") end

vgui.Register("LimuleUIListRow", ROW, "DButton")

-- === Étiquettes ==============================================================
-- Comme les puces de LimuleUIChips (fond Surface3, texte du thème), sans croix : elles ne se modifient pas.

local function tagMetrics(large)
    if large then return UI.Font(13, 500), S(32), S(12), 15 end
    return UI.Font(12, 500), S(24), S(8), 14
end

-- Largeur d'une étiquette ; opts comme UI.DrawTag.
function UI.TagWidth(text, opts)
    opts = opts or {}
    local font, _, pad, isz = tagMetrics(opts.large)
    local icon = opts.icon or (opts.locked and "lock-simple")
    return pad * 2 + UI.TextW(text, font) + (icon and (S(isz) + S(6)) or 0)
end

--[[ Étiquette à x, y (coin haut gauche). opts = { icon, locked = true (cadenas, texte grisé), large = true (32 px),
     bg, col }. Renvoie sa largeur et sa hauteur. ]]--
function UI.DrawTag(text, x, y, opts)
    opts = opts or {}
    local C = UI.Colors
    local font, h, pad, isz = tagMetrics(opts.large)
    local icon = opts.icon or (opts.locked and "lock-simple")
    local w = UI.TagWidth(text, opts)
    UI.Box(x, y, w, h, opts.bg or C.Surface3)
    local col = opts.col or (opts.locked and C.Text3 or C.Text)
    local tx = x + pad
    if icon then
        UI.DrawIcon(icon, tx + S(isz) / 2, y + h / 2, isz, opts.locked and C.Text3 or col)
        tx = tx + S(isz) + S(6)
    end
    UI.TextMid(text, font, tx, y + h / 2, col)
    return w, h
end

--[[ Rangée d'étiquettes qui passe à la ligne ; sa hauteur suit.
       local t = vgui.Create("LimuleUITags", parent)
       t:SetTags({ { text = "Sacs de sable", icon = "stack" }, { text = "Thompson", locked = true, tip = "Niveau requis : 20" } })
       t:SetLarge(true) ]]--
local TAGS = {}

function TAGS:Init()
    self.tags = {}
    self:SetMouseInputEnabled(true)
    self:SetTall(S(24))
end

function TAGS:SetTags(list) self.tags = list or {} self:InvalidateLayout() return self end
function TAGS:SetLarge(b) self.large = b and true or nil self:InvalidateLayout() return self end

-- Places des étiquettes pour une largeur ; renvoie la hauteur.
function TAGS:Place(w)
    local gap = S(self.large and 8 or 6)
    local _, h = tagMetrics(self.large)
    local x, y = 0, 0
    self.spots = {}
    for i, t in ipairs(self.tags) do
        local tw = UI.TagWidth(t.text, { icon = t.icon, locked = t.locked, large = self.large })
        if x + tw > w and x > 0 then x, y = 0, y + h + gap end
        self.spots[i] = { x, y, tw }
        x = x + tw + gap
    end
    return #self.tags > 0 and (y + h) or 0
end

function TAGS:PerformLayout(w)
    if w <= 0 then return end
    local h = self:Place(w)
    if self:GetTall() ~= h then
        self:SetTall(h)
        UI.Bubble(self)
    end
end

function TAGS:Paint(w, h)
    if not self.spots then return end
    local _, th = tagMetrics(self.large)
    for i, t in ipairs(self.tags) do
        local s = self.spots[i]
        if s then
            UI.DrawTag(t.text, s[1], s[2], { icon = t.icon, locked = t.locked, large = self.large })
            if t.tip then UI.TipZone(self, s[1], s[2], s[3], th, t.tip) end
        end
    end
end

vgui.Register("LimuleUITags", TAGS, "Panel")


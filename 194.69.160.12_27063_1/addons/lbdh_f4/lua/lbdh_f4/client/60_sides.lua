-- oink.industries
-- lua source: addons/lbdh_f4/lua/lbdh_f4/client/60_sides.lua
--[[ Écran des camps (maquette v43) : un panneau pleine hauteur par camp, son diaporama derrière (fondu, léger zoom
     lent), le nom en très grand, « n joueurs en ligne » dessous, et « Choisir ce camp » au survol. Le camp
     survolé s'élargit. Au clic : sa radio, il s'agrandit jusqu'au plein écran, la photo se floute et le nom du camp
     vole jusqu'en haut de l'écran des régiments. Pas de titre au-dessus des camps (« Choisis ton camp » retiré le
     05/12). ]]--

local F4 = LBDH.F4
local UI = Limule.UI
local S = function(v) return UI.S(v) end

local SHADE_STOPS = { { 0, 0.25 }, { 0.3, 0 }, { 0.62, 0.55 }, { 1, 0.96 } }
local RES = 96 -- place gardée en bas pour le dock
local SIDE_DIM = 0.55 -- part d'opacité perdue par le texte du camp non survolé

-- === Un camp ========================================================================================================

local SIDE = {}

function SIDE:Init()
    self:SetText("")
    self.flex = 1
end

function SIDE:SetSide(screen, sideID, side)
    self.screen, self.sideID, self.side = screen, sideID, side
    self.info = F4.GetSideInfo(sideID) or {}

    -- Existence testée sur le disque : chaque photo n'est chargée qu'au moment où elle passe à l'écran (F4.DrawPhoto),
    -- au lieu des onze d'un coup à l'ouverture. La première de chaque camp est préchargée (92_prechargement.lua).
    local slides = {}
    for _, path in ipairs(self.info.slides or {}) do
        if F4.HasImage(path) then slides[#slides + 1] = path end
    end
    if #slides == 0 then
        local bg = F4.FirstPhoto(self.info.background)
        if bg then slides[1] = bg end
    end
    self.slides = slides
    self.cur = 1
    self.slideT0 = RealTime()
end

function SIDE:CurrentPhoto()
    return self.slides[self.cur]
end

function SIDE:SlideDuration()
    return math.max(tonumber(F4.Config.SlideDuration) or 5, 1)
end

function SIDE:Think()
    if #self.slides < 2 or self.screen.picked then return end
    if F4.Config.SlideFreezeOnHover and self:IsHovered() then
        self.slideT0 = self.slideT0 + RealFrameTime()
        return
    end
    if RealTime() - self.slideT0 >= self:SlideDuration() then
        self.prev, self.prevT0 = self.cur, self.slideT0
        self.cur = self.cur % #self.slides + 1
        self.slideT0 = RealTime()
        self.fadeT0 = RealTime()
    end
end

-- Zoom lent d'une diapositive (1,02 -> 1,09 sur sa durée et son fondu).
function SIDE:Zoom(t0)
    if not F4.Config.SlideZoom then return 1 end
    local span = self:SlideDuration() + (tonumber(F4.Config.SlideFade) or 1.2)
    return 1.02 + 0.07 * math.Clamp((RealTime() - t0) / span, 0, 1)
end

function SIDE:DoClick()
    self.screen:Pick(self)
end

-- Position du titre à l'écran, pour qu'il vole jusqu'à l'écran des régiments.
function SIDE:TitleRect()
    local x, y = self:LocalToScreen(S(72), self.titleY or 0)
    return { x = x, y = y, size = self.titleSize or 96 }
end

function SIDE:Paint(w, h)
    local C = UI.Colors
    local scr = self.screen
    local now = RealTime()

    -- Photo : la diapositive courante passe en fondu sur la précédente.
    if #self.slides == 0 then
        local t = self.info.tint or C.Surface2
        surface.SetDrawColor(t.r * 0.45, t.g * 0.45, t.b * 0.45, 255)
        surface.DrawRect(0, 0, w, h)
    else
        local fade = math.max(tonumber(F4.Config.SlideFade) or 1.2, 0.01)
        local f = self.fadeT0 and math.Clamp((now - self.fadeT0) / fade, 0, 1) or 1
        if self.prev and f < 1 then
            F4.DrawPhoto(self.slides[self.prev], 0, 0, w, h, self:Zoom(self.prevT0), 255)
        else
            self.prev = nil
        end
        F4.DrawPhoto(self.slides[self.cur], 0, 0, w, h, self:Zoom(self.slideT0), 255 * f)
    end

    -- Camp choisi : la photo se floute et s'assombrit, elle devient le fond de l'écran des régiments.
    local focus = scr.picked == self and F4.Step(scr.pickT0, F4.AnimTime(0.35), scr.focusAt) or 0
    if focus > 0 then
        if F4.Config.Blur then UI.DrawBlur(self, 6 * focus) end
        surface.SetDrawColor(8, 9, 10, 115 * focus)
        surface.DrawRect(0, 0, w, h)
    end

    -- Voile : les autres camps s'assombrissent quand on en survole un.
    local dimGoal = 0.1
    if scr.picked then dimGoal = 0
    elseif scr.hovered == self then dimGoal = 0
    elseif scr.hovered then dimGoal = 0.5 end
    local dim = UI.Anim(self, "dim", dimGoal, 8)
    if dim > 0.005 then
        surface.SetDrawColor(8, 9, 10, 255 * dim)
        surface.DrawRect(0, 0, w, h)
    end
    F4.VShade(0, 0, w, h, F4.SHADE, SHADE_STOPS, 1 - focus)

    -- Corps du panneau, collé en bas au-dessus du dock.
    local picked = scr.picked ~= nil
    local others = picked and scr.picked ~= self and (1 - F4.Step(scr.pickT0, F4.AnimTime(0.2))) or 1
    local extras = picked and (1 - F4.Step(scr.pickT0, F4.AnimTime(0.2))) or 1
    local hover = UI.Anim(self, "cta", (scr.hovered == self and not picked) and 1 or 0, 12)
    -- L'autre camp que celui survolé passe en retrait : nom et joueurs en ligne moins opaques.
    local textA = 1 - SIDE_DIM * UI.Anim(self, "textDim", (scr.hovered and scr.hovered ~= self and not picked) and 1 or 0, 12)
    self.textAlpha = textA

    local x = S(72)
    local ctaH, metaH, gap = S(52), S(36), S(18)
    local ctaY = h - S(RES + 68) - ctaH
    local metaY = ctaY - gap - metaH
    local grow = picked and scr.picked == self and F4.Step(scr.pickT0, scr.pickDur, 0, F4.EaseInOut) or 0
    local size = 96 + math.Round(14 * grow / 2) * 2
    local titleFont = UI.Font(size, 800)
    -- Ligne de base du titre 7 px au-dessus du bas de sa boîte (line-height 0,92 de la maquette).
    local titleY = F4.TopForBaseline(titleFont, metaY - gap - S(7))
    self.titleY, self.titleSize = titleY, size

    local label = self.info.label or self.sideID
    if others > 0.01 then
        draw.SimpleText(label, titleFont, x + S(2), titleY + S(6), Color(0, 0, 0, 90 * others * textA))
        draw.SimpleText(label, titleFont, x, titleY, UI.Alpha(C.Text, 255 * others * textA))
    end

    if extras > 0.01 then
        -- Joueurs en ligne, en une ligne sous le nom : point accent (gris si personne) puis le texte.
        if F4.Config.ShowPlayerCounts ~= false then
            local la = extras * textA
            local n = self.side.playerCount or 0
            local cy = metaY + math.Round(metaH / 2) - S(6)
            UI.Dot(x + S(4), cy, S(8), UI.Alpha(n > 0 and C.Accent or C.Text3, 255 * la))
            UI.TextMid(F4.OnlineText(n), F4.Font(22, 700), x + S(18), cy, UI.Alpha(C.Text2, 255 * la))
        end

        -- « Choisir ce camp » apparaît au survol.
        local ca = hover * extras
        if ca > 0.01 then
            local cf = F4.Font(16, 700)
            local cw = S(22) + UI.TextW("Choisir ce camp", cf) + S(10) + S(18) + S(22)
            local cy = ctaY + math.Round(S(8) * (1 - hover))
            UI.Box(x, cy, cw, ctaH, UI.Alpha(C.Accent, 255 * ca))
            UI.TextMid("Choisir ce camp", cf, x + S(22), cy + ctaH / 2, UI.Alpha(C.OnAccent, 255 * ca))
            UI.DrawIcon("arrow-right", x + cw - S(22) - S(9), cy + ctaH / 2, 18, UI.Alpha(C.OnAccent, 255 * ca), "bold")
        end
    end

    -- Séparation d'avec le camp voisin.
    if self.edge then
        surface.SetDrawColor(0, 0, 0, 153)
        surface.DrawRect(0, 0, 1, h)
    end
    return true
end

vgui.Register("LBDH_F4Side", SIDE, "DButton")

-- === L'écran ========================================================================================================

local SIDES = {}

function SIDES:Init()
    self.opaque = true
    self.panels = {}
    self.buttons = {}
end

function SIDES:Setup(frame)
    self.frame = frame
    local data = F4.GetData()
    for _, sideID in ipairs(data.sideOrder) do
        local side = data.sides[sideID]
        if side and #side.regimentOrder > 0 then
            local p = vgui.Create("LBDH_F4Side", self)
            p:SetSide(self, sideID, side)
            p.edge = #self.panels > 0
            self.panels[#self.panels + 1] = p
            -- Par camp, sous le nom que lit le guide des nouveaux (lbdh_accueil/cl_f4.lua).
            self.buttons[sideID] = p
        end
    end
end

function SIDES:Pick(p)
    if self.picked then return end
    F4.PlaySide(p.sideID)

    local dur = F4.AnimTime(0.7)
    if dur <= 0 then
        self.frame:OpenRegiments(p.sideID, { photo = p:CurrentPhoto() })
        return
    end

    self.picked = p
    self.pickT0, self.pickDur = RealTime(), dur
    self.focusAt = F4.AnimTime(0.62)
    self.openAt = F4.AnimTime(0.96)
    for _, q in ipairs(self.panels) do q.flexAtPick = q.flex end
    self:SetMouseInputEnabled(false)
end

function SIDES:Think()
    local w, h = self:GetWide(), self:GetTall()
    local hovered
    if not self.picked then
        for _, p in ipairs(self.panels) do
            if p:IsHovered() then hovered = p end
        end
    end
    self.hovered = hovered

    local total = 0
    local k = self.picked and F4.Step(self.pickT0, self.pickDur, 0, F4.EaseInOut) or 0
    for _, p in ipairs(self.panels) do
        if self.picked then
            local goal = (p == self.picked) and 1 or 0
            p.flex = p.flexAtPick + (goal - p.flexAtPick) * k
        else
            local goal = 1
            if hovered then goal = (hovered == p) and 1.18 or 0.82 end
            p.flex = UI.Anim(p, "flex", goal, 9)
        end
        total = total + p.flex
    end

    local x = 0
    for i, p in ipairs(self.panels) do
        local pw = (i == #self.panels) and (w - x) or math.Round(w * p.flex / math.max(total, 0.001))
        pw = math.max(pw, 0)
        if p.x ~= x or p:GetWide() ~= pw or p:GetTall() ~= h then
            p.x = x
            p:SetPos(x, 0)
            p:SetSize(pw, h)
        end
        x = x + pw
    end

    if self.picked and not self.opened and RealTime() - self.pickT0 >= self.openAt then
        self.opened = true
        local p = self.picked
        self.frame:OpenRegiments(p.sideID, { photo = p:CurrentPhoto(), titleFrom = p:TitleRect() })
    end
end

-- « 2 joueurs en ligne », « 1 joueur en ligne », « Personne en ligne ».
function F4.OnlineText(n)
    n = tonumber(n) or 0
    if n <= 0 then return "Personne en ligne" end
    return n .. (n == 1 and " joueur" or " joueurs") .. " en ligne"
end

function SIDES:Paint(w, h)
    if #self.panels == 0 then
        local C = UI.Colors
        surface.SetDrawColor(C.Bg.r, C.Bg.g, C.Bg.b, 255)
        surface.DrawRect(0, 0, w, h)
        UI.DrawIcon("flag", w / 2, h / 2 - S(40), 32, C.Text3)
        draw.SimpleText("Aucun camp", F4.Font(18, 700), w / 2, h / 2, C.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Les régiments apparaissent ici dès que leurs jobs sont chargés.", F4.Font(14, 500), w / 2, h / 2 + S(28),
            C.Text3, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

vgui.Register("LBDH_F4Sides", SIDES, "Panel")


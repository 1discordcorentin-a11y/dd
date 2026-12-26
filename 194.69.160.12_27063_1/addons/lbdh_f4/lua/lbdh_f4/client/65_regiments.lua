-- oink.industries
-- lua source: addons/lbdh_f4/lua/lbdh_f4/client/65_regiments.lua
--[[ Écran des régiments d'un camp (maquette v43, cartes C) : nom du camp en haut au milieu, une carte photo par
     régiment sur deux colonnes (insigne, nom, corps, « n en ligne »). Survol : liseré de l'accent et photo qui
     s'approche ; clic : la carte s'enfonce, les autres s'effacent, puis elle s'agrandit jusqu'au plein écran et sa
     photo floutée devient le fond de l'écran des postes. Pas de sous-titre (D8). ]]--

local F4 = LBDH.F4
local UI = Limule.UI
local S = function(v) return UI.S(v) end

local RES = 96
local CARD_H, GAP, PAD_X, HEAD_Y = 340, 20, 120, 56
local CARD_R = 12
local CARD_SHADE = { { 0, 0.92 }, { 0.38, 0.7 }, { 0.75, 0 }, { 1, 0 } }
local SHADE_COL = Color(12, 13, 15)
local MONO_BG = Color(15, 17, 19, 204)

-- Photo d'un régiment : la sienne, sinon celle de son camp.
local function regimentPhoto(regiment, sideInfo)
    return F4.FirstPhoto(regiment.background, sideInfo and sideInfo.slides, sideInfo and sideInfo.background)
end

-- Carte : photo, voile à gauche, insigne, nom, corps, effectif en ligne. rect = { x, y, w, h } (repère du panneau
-- qui dessine), a = opacité du texte, zoom = rapprochement de la photo.
local function paintCard(card, x, y, w, h, opts)
    local C = UI.Colors
    local r = opts.radius or S(CARD_R)
    UI.MaskBegin(x, y, w, h, r)
    surface.SetDrawColor(C.Surface1.r, C.Surface1.g, C.Surface1.b, 255)
    surface.DrawRect(x, y, w, h)
    if card.photo then F4.DrawPhoto(card.photo, x, y, w, h, opts.zoom or 1, 255) end
    if (opts.dark or 0) > 0 then
        surface.SetDrawColor(0, 0, 0, 255 * opts.dark)
        surface.DrawRect(x, y, w, h)
    end
    F4.HShade(x, y, w, h, SHADE_COL, CARD_SHADE, opts.shade or 1)

    local a = opts.textAlpha or 1
    if a > 0.01 then
        local bx, by = x + S(36), y + S(34)
        UI.Box(bx, by, S(60), S(60), UI.Alpha(MONO_BG, MONO_BG.a * a), nil, S(12))
        if card.logo then
            surface.SetDrawColor(255, 255, 255, 255 * a)
            F4.DrawContain(card.logo, bx + S(10), by + S(10), S(40), S(40))
        else
            draw.SimpleText(card.code, F4.Font(20, 800), bx + S(30), by + S(30), UI.Alpha(C.Text, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        local bottom = y + h - S(32)
        local pillY = bottom - S(36)
        local corpsY = pillY - S(20) - S(20)
        local nameFont = F4.Font(30, 800)
        local maxW = math.max(w * 0.46, S(220))
        local lines = UI.Wrap(card.name, nameFont, maxW)
        local lh = math.Round(UI.LineH(nameFont) * 1.0)
        local nameY = corpsY - S(8) - #lines * lh
        for i, line in ipairs(lines) do
            draw.SimpleText(line, nameFont, bx, nameY + (i - 1) * lh, UI.Alpha(C.Text, 255 * a))
        end
        if card.corps then
            draw.SimpleText(card.corps, F4.Font(15, 600), bx, corpsY, UI.Alpha(C.Text2, 255 * a))
        end
        if F4.Config.ShowPlayerCounts then
            F4.DrawMetaPill(bx, pillY, card.regiment.playerCount or 0, "en ligne", { dot = true, alpha = a })
        end
    end
    UI.MaskEnd()
end

-- === Carte ==========================================================================================================

local CARD = {}

function CARD:Init()
    self:SetText("")
end

function CARD:SetRegiment(screen, regiment)
    self.screen, self.regiment = screen, regiment
    self.name = regiment.display or regiment.name
    self.corps = regiment.corps
    self.code = F4.RegimentCode(self.name)
    self.logo = F4.Material(regiment.logo)
    self.photo = regimentPhoto(regiment, screen.info)
end

function CARD:DoClick()
    self.screen:Pick(self)
end

function CARD:OnCursorEntered() end

function CARD:Paint(w, h)
    local C = UI.Colors
    local scr = self.screen
    local hov = UI.Anim(self, "h", (self:IsHovered() and not scr.picked) and 1 or 0, 14)
    local down = UI.Anim(self, "d", ((self:IsDown() and self:IsHovered()) or scr.picked == self) and 1 or 0, 30)
    local zoom = UI.Anim(self, "z", 1 + 0.06 * hov, 6)

    -- Enfoncée : un peu plus petite (0,975).
    local inset = math.Round(math.min(w, h) * 0.0125 * down)
    local x, y, cw, ch = inset, inset, w - inset * 2, h - inset * 2

    paintCard(self, x, y, cw, ch, { zoom = zoom, dark = 0.1 * (1 - hov) })

    -- Liseré de l'accent à l'intérieur (2 px, 3 px enfoncée).
    local ring = math.max(hov, scr.picked == self and 1 or 0)
    if ring > 0.01 then
        local t = math.Round(S(2) + S(1) * down)
        UI.RoundOutline(x, y, cw, ch, S(CARD_R), t, UI.Alpha(C.Accent, 255 * ring))
    end
    return true
end

vgui.Register("LBDH_F4RegimentCard", CARD, "DButton")

-- === Agrandissement de la carte choisie ============================================================================

-- Dessiné par-dessus l'écran : la photo de la carte passe de sa place au plein écran, son texte s'en va, puis elle
-- se floute ; l'écran des postes prend alors sa place pendant qu'elle s'efface.
local GHOST = {}

function GHOST:Init()
    self:SetMouseInputEnabled(false)
end

function GHOST:Paint(w, h)
    local card = self.card
    if not IsValid(card) then return end
    local k = F4.Step(self.t0, self.dur, 0, F4.EaseInOut)
    local f = self.from
    local x = f.x * (1 - k)
    local y = f.y * (1 - k)
    local gw = f.w + (w - f.w) * k
    local gh = f.h + (h - f.h) * k
    local text = 1 - F4.Step(self.t0, self.dur * 0.43)
    local shade = 1 - F4.Step(self.t0, self.dur * 0.5, self.dur * 0.6)
    paintCard(card, math.Round(x), math.Round(y), math.Round(gw), math.Round(gh),
        { radius = math.Round(S(CARD_R) * (1 - k)), zoom = 1.06, textAlpha = text, shade = shade })

    local blur = F4.Step(self.t0, self.dur * 0.4, self.dur * 0.93)
    if blur > 0 then
        if F4.Config.Blur then UI.DrawBlur(self, 6 * blur) end
        surface.SetDrawColor(8, 9, 10, 115 * blur)
        surface.DrawRect(0, 0, w, h)
    end
end

vgui.Register("LBDH_F4RegimentGhost", GHOST, "Panel")

-- === L'écran ========================================================================================================

local REG = {}

function REG:Init()
    self.opaque = true
    self.cards = {}
end

function REG:Setup(frame, sideID, opts)
    opts = opts or {}
    self.frame, self.sideID = frame, sideID
    self.side = F4.GetSideData(sideID)
    self.info = F4.GetSideInfo(sideID) or {}
    self.title = self.info.label or sideID
    self.photo = F4.FirstPhoto(opts.photo, self.info.slides, self.info.background)

    for _, regiment in ipairs(self.side and self.side.regimentOrder or {}) do
        local card = vgui.Create("LBDH_F4RegimentCard", self)
        card:SetRegiment(self, regiment)
        self.cards[#self.cards + 1] = card
    end

    -- Le titre du camp arrive du panneau agrandi ; les cartes attendent qu'il soit posé.
    local fly = opts.titleFrom and F4.AnimTime(0.62) or 0
    if fly > 0 then
        self.fly = { from = opts.titleFrom, t0 = RealTime(), dur = fly }
        self.cardsT0 = RealTime() + fly
        for _, card in ipairs(self.cards) do card:SetAlpha(0) end
    end
end

function REG:PerformLayout(w, h)
    local n = #self.cards
    if n == 0 then return end
    local cols = n == 1 and 1 or 2
    local rows = math.ceil(n / cols)
    local top = S(HEAD_Y) + S(40) + S(36)
    local avail = h - top - S(RES) - S(16)
    local ch = math.min(S(CARD_H), math.floor((avail - S(GAP) * (rows - 1)) / rows))
    local cw = math.floor((w - S(PAD_X) * 2 - S(GAP) * (cols - 1)) / cols)
    local gridH = rows * ch + (rows - 1) * S(GAP)
    local y0 = math.max(top, math.Round(S(32) + (h - S(32) - S(RES) - gridH) / 2))
    for i, card in ipairs(self.cards) do
        local col, row = (i - 1) % cols, math.floor((i - 1) / cols)
        card.baseX = S(PAD_X) + col * (cw + S(GAP))
        card.baseY = y0 + row * (ch + S(GAP))
        card:SetPos(card.baseX, card.baseY)
        card:SetSize(cw, ch)
    end
end

function REG:Pick(card)
    if self.picked then return end
    F4.PlayRegiment(card.regiment.name)
    self.frame.dock:SetTabsVisible(false)

    local params = { mode = "regiment", side = self.sideID, regiment = card.regiment.name }
    local wait, grow = F4.AnimTime(0.22), F4.AnimTime(0.6)
    if grow <= 0 then
        self.frame:OpenJobs(params)
        return
    end

    self.picked = card
    self.pickT0 = RealTime()
    self.params = params
    self.growAt, self.growDur = wait, grow
    self:SetMouseInputEnabled(false)
end

function REG:Think()
    local now = RealTime()

    -- Entrée des cartes après le vol du titre : fondu et montée de 24 px, l'une après l'autre.
    if self.cardsT0 then
        -- La place de chaque carte est relue de la mise en page à chaque image : le guide des nouveaux
        -- (lbdh_accueil) enveloppe PerformLayout pour descendre les cartes sous sa consigne.
        self:PerformLayout(self:GetWide(), self:GetTall())
        local done = true
        for i, card in ipairs(self.cards) do
            local k = F4.Step(self.cardsT0, F4.AnimTime(0.5), (i - 1) * 0.06)
            card:SetAlpha(255 * k)
            local hx, hy = card:GetPos()
            card:SetPos(hx, hy + math.Round(S(24) * (1 - k)))
            if k < 1 then done = false end
        end
        if done then self.cardsT0 = nil end
    end

    if not self.picked then return end

    -- Les autres cartes s'effacent.
    local out = F4.Step(self.pickT0, F4.AnimTime(0.25))
    for _, card in ipairs(self.cards) do
        if card ~= self.picked then card:SetAlpha(255 * (1 - out)) end
    end

    if not self.ghost and now - self.pickT0 >= self.growAt then
        local card = self.picked
        local x, y = card:GetPos()
        local g = vgui.Create("LBDH_F4RegimentGhost", self)
        g:SetPos(0, 0)
        g:SetSize(self:GetWide(), self:GetTall())
        g.card = card
        g.from = { x = x, y = y, w = card:GetWide(), h = card:GetTall() }
        g.t0, g.dur = now, self.growDur
        self.ghost = g
        card:SetAlpha(0)
    end

    if self.ghost and not self.opened and now - self.ghost.t0 >= self.growDur * 1.5 then
        self.opened = true
        self.frame:OpenJobs(self.params, { expanded = true })
    end
end

function REG:Paint(w, h)
    local C = UI.Colors
    F4.PaintBlurredPhoto(self, self.photo, w, h, 6, 0.45)
    F4.PaintBottomFade(w, h)

    -- Titre du camp, en haut au milieu ; il peut arriver en volant depuis l'écran des camps.
    local size, x, y = 40, w / 2, S(HEAD_Y)
    local ax = TEXT_ALIGN_CENTER
    local fly = self.fly
    if fly then
        local k = F4.Step(fly.t0, fly.dur, 0, F4.EaseInOut)
        local font = UI.Font(40, 800)
        local tw = UI.TextW(self.title, font)
        local fx, fy = self:ScreenToLocal(fly.from.x, fly.from.y)
        local sz = fly.from.size + (40 - fly.from.size) * k
        size = math.max(math.Round(sz / 2) * 2, 2)
        -- Le titre part du bord gauche du panneau du camp et finit centré : on suit son bord gauche.
        local endX = w / 2 - tw / 2
        x = fx + (endX - fx) * k
        y = fy + (S(HEAD_Y) - fy) * k
        ax = TEXT_ALIGN_LEFT
        if k >= 1 then self.fly = nil end
    end
    local font = size == 40 and F4.Font(40, 800) or UI.Font(size, 800)
    draw.SimpleText(self.title, font, x, y, C.Text, ax)

    if #self.cards == 0 then
        draw.SimpleText("Aucun régiment dans ce camp pour l'instant.", F4.Font(15, 600), w / 2, h / 2, C.Text3, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

vgui.Register("LBDH_F4Regiments", REG, "Panel")


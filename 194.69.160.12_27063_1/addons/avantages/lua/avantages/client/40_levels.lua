-- oink.industries
-- lua source: addons/avantages/lua/avantages/client/40_levels.lua
-- L'onglet Niveaux : le niveau du joueur dans son anneau d'XP, puis la frise des paliers et ce que chacun donne.
local A = Limule.GetAddon("avantages")
local UI = Limule.UI
local S = function(v) return UI.S(v) end
local AV = Avantages

-- XP totale qu'il faut pour atteindre un niveau (même calcul que le serveur).
local function xpFor(level)
    local cat = AV.Catalog or {}
    local base, step = math.max(cat.levelBase or 100, 1), cat.levelStep or 50
    local total = 0
    for k = 1, level - 1 do total = total + base + (k - 1) * step end
    return total
end

-- === En-tête : niveau et XP ====================================================

local function buildHead(body)
    local st, cat = AV.State, AV.Catalog or {}
    local p = vgui.Create("Panel", body)
    p:Dock(TOP)
    p:DockMargin(0, 0, 0, S(20))
    p:SetTall(S(136))
    p.Paint = function(s, w, h)
        local C, a = UI.Colors, AV.Accent()
        UI.Box(0, 0, w, h, UI.Mix(C.Surface1, a, 0.09), UI.Mix(C.Line, a, 0.5))
        -- Le niveau en grand, dans l'anneau de l'XP gagnée vers le suivant.
        local d = S(96)
        local cx, cy = S(24) + d / 2, h / 2
        UI.Ring(cx, cy, d / 2, S(7), AV.RingSegs(st.lvlCur, st.lvlNeed))
        UI.TextMid(Limule.String.Upper(A.L("level.word")), UI.Font(10, 700), cx, cy - S(14), AV.AccentText(), TEXT_ALIGN_CENTER)
        UI.TextMid(tostring(st.level), UI.Font(30, 700), cx, cy + S(8), C.Text, TEXT_ALIGN_CENTER)

        local x = S(24) + d + S(24)
        local bw = w - x - S(24)
        UI.Text(A.L("level.short", { n = st.level }), UI.Font(20, 700), x, S(22), C.Text)
        local max = st.lvlNeed == 0
        local line = max and A.L("level.max")
            or A.L("level.next", { cur = AV.Number(st.lvlCur), need = AV.Number(st.lvlNeed), n = st.level + 1 })
        UI.Text(line, UI.Font(13, 500), x, S(52), C.Text2)
        local frac = max and 1 or math.Clamp(st.lvlCur / st.lvlNeed, 0, 1)
        local f = UI.Anim(s, "xp", frac, 8)
        UI.Pill(x, S(80), bw, S(10), C.Surface3)
        UI.Pill(x, S(80), math.max(bw * f, S(10)), S(10), C.Ok)
        UI.Text(A.L("level.how", { n = AV.Number(cat.xph or 0), total = AV.Number(st.xp) }), UI.Font(12, 500), x, S(102), C.Text3)
    end
end

-- === Un palier de la frise =====================================================

local ROW = {}
local PAD, BADGE, PILL_H, LANE = 16, 40, 24, 56

function ROW:Setup(r, opts)
    self.r = r
    self.first, self.last = opts.first, opts.last
    self.next, self.nextReached = opts.next, opts.nextReached
    self.rewards = AV.Rewards({
        points = r.points, money = r.money, group = r.group, weapons = r.weapons, label = r.label,
    })
    self:InvalidateLayout()
end

function ROW:PerformLayout(w, h)
    if not self.r or w < S(160) then return end
    local font = UI.Font(12, 600)
    self.status = self:StatusText()
    local statusW = UI.TextW(self.status, UI.Font(12, 700)) + S(40)
    local x0 = S(LANE) + S(PAD)
    local maxW = w - x0 - S(PAD) - statusW
    local x, y = 0, 0
    self.pills = {}
    for _, rw in ipairs(self.rewards) do
        local pw = S(10) + S(14) + S(6) + UI.TextW(rw.text, font) + S(10)
        if x > 0 and x + pw > maxW then x, y = 0, y + S(PILL_H) + S(6) end
        self.pills[#self.pills + 1] = { x = x0 + x, y = y, w = math.min(pw, maxW), r = rw }
        x = x + pw + S(6)
    end
    local pillsH = y + S(PILL_H)
    AV.SetHeight(self, math.max(S(BADGE) + S(16), pillsH + S(PAD) * 2 + S(8)))
    self.pillsY = math.Round((self:GetTall() - pillsH) / 2)
end

function ROW:StatusText()
    if self.r.level <= AV.State.level then return A.L("state.claimed") end
    if self.next then return A.L("level.upcoming", { n = AV.Number(math.max(xpFor(self.r.level) - AV.State.xp, 0)) }) end
    return A.L("level.locked")
end

function ROW:Paint(w, h)
    if not self.r or not self.pills then return end
    local C, a = UI.Colors, AV.Accent()
    local got = self.r.level <= AV.State.level

    -- La frise : un trait qui relie les paliers, vert jusqu'au niveau atteint.
    local lx = S(LANE) / 2
    local cy = h / 2
    if not self.first then UI.Rect(lx - S(1), 0, S(2), cy, got and C.Ok or C.Line2) end
    if not self.last then UI.Rect(lx - S(1), cy, S(2), h - cy, self.nextReached and C.Ok or C.Line2) end
    local d = S(BADGE)
    local ring = got and C.Ok or (self.next and a or C.Line2)
    UI.Dot(lx, cy, d, ring)
    UI.Dot(lx, cy, d - S(4), got and UI.Mix(C.Surface2, C.Ok, 0.25) or UI.Mix(C.Surface2, a, self.next and 0.25 or 0))
    UI.TextMid(tostring(self.r.level), UI.Font(14, 700), lx, cy,
        got and C.Ok or (self.next and AV.AccentText() or C.Text3), TEXT_ALIGN_CENTER)

    -- La carte du palier : ses récompenses, puis son état à droite.
    local bx, by = S(LANE), S(4)
    local bw, bh = w - S(LANE), h - S(8)
    if self.next then
        UI.Box(bx, by, bw, bh, UI.Mix(C.Surface1, a, 0.09), UI.Mix(C.Line, a, 0.5))
    else
        UI.Box(bx, by, bw, bh, C.Surface1, C.Line)
    end
    local font = UI.Font(12, 600)
    for _, p in ipairs(self.pills) do
        local px, py, ph = p.x, self.pillsY + p.y, S(PILL_H)
        UI.Box(px, py, p.w, ph, C.Surface2, C.Line, ph / 2)
        UI.DrawIcon(p.r.icon, px + S(10) + S(7), py + ph / 2, 14, got and C.Text3 or AV.AccentText(), "fill")
        UI.TextMid(UI.Ellipsis(p.r.text, font, p.w - S(40)), font, px + S(30), py + ph / 2, got and C.Text3 or C.Text)
    end

    local sf = UI.Font(12, 700)
    local col = got and C.Ok or (self.next and AV.AccentText() or C.Text3)
    local icon = got and "check" or (self.next and "arrow-right" or "lock-simple")
    local rx = w - S(PAD)
    UI.TextMid(self.status, sf, rx, cy, col, TEXT_ALIGN_RIGHT)
    UI.DrawIcon(icon, rx - UI.TextW(self.status, sf) - S(12), cy, 14, col, "bold")
end

vgui.Register("AvantagesLevelRow", ROW, "Panel")

-- === Page ======================================================================

AV.Pages.levels = {
    Build = function(body)
        buildHead(body)
        local levels = AV.Catalog and AV.Catalog.levels or {}
        if #levels == 0 then
            UI.Empty(body, A.L("level.none"), "medal")
            return
        end
        UI.SectionHeader(body, A.L("level.rewards"), #levels)
        local level, marked = AV.State.level, false
        for i, r in ipairs(levels) do
            local row = vgui.Create("AvantagesLevelRow", body)
            row:Dock(TOP)
            -- Le premier palier pas encore atteint est mis en avant.
            local next = not marked and r.level > level
            if next then marked = true end
            row:Setup(r, {
                first = i == 1, last = i == #levels, next = next,
                nextReached = levels[i + 1] ~= nil and levels[i + 1].level <= level,
            })
        end
    end,
    Sig = function() return AV.State.level .. ":" .. AV.State.xp end,
}


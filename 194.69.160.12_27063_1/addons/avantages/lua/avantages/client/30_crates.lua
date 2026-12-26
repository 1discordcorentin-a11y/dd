-- oink.industries
-- lua source: addons/avantages/lua/avantages/client/30_crates.lua
-- L'onglet Caisses : une carte par caisse (prix, lots possibles et leurs chances), et l'ouverture :
-- une bande de lots qui défile, ralentit et s'arrête sur celui que le serveur a tiré.
local A = Limule.GetAddon("avantages")
local UI = Limule.UI
local S = function(v) return UI.S(v) end
local AV = Avantages

local ROLL = 5.5             -- durée du défilement (le serveur renvoie le solde après 5,8 s)
local STRIP, WIN_AT = 46, 38 -- cases dans la bande, case du lot tiré
local CELL_W, CELL_H, GAP = 128, 128, 8

-- === Lots ======================================================================

-- Commun, rare, épique, légendaire.
local RARITY = { Color(150, 156, 166), Color(76, 141, 235), Color(168, 92, 230), Color(232, 172, 52) }

function AV.RarityColor(r) return RARITY[r] or RARITY[1] end

local ICONS = { points = "coins", xp = "star", money = "money", weapon = "package", group = "crown-simple", command = "sparkle" }

function AV.LootIcon(l) return ICONS[l.kind] or "gift" end

function AV.LootText(l)
    if l.label ~= "" then return l.label end
    local n = tonumber(l.value) or 0
    if l.kind == "points" then return A.L("reward.pts", { n = AV.Number(n) }) end
    if l.kind == "xp" then return A.L("reward.xp", { n = AV.Number(n) }) end
    if l.kind == "money" then return "+" .. AV.Money(n) end
    if l.kind == "weapon" then return AV.WeaponName(l.value) end
    if l.kind == "group" then return A.L("reward.group", { group = AV.GroupName(l.value) }) end
    return A.L("reward.bonus")
end

local function percent(x)
    local s = x >= 10 and tostring(math.Round(x)) or string.format("%.1f", x)
    if UI.LangCode() == "fr" then s = string.gsub(s, "%.", ",") end
    return s .. " %"
end

-- Une case de lot (bande et résultat) : fond teinté de sa rareté, icône, nom. glow : la case gagnante, entourée.
local function drawCell(l, x, y, w, h, glow)
    local C = UI.Colors
    local col = AV.RarityColor(l.rarity)
    if glow then
        UI.Box(x - S(4), y - S(4), w + S(8), h + S(8), nil, col, UI.R() + S(4))
        UI.Box(x - S(3), y - S(3), w + S(6), h + S(6), nil, UI.Alpha(col, 140), UI.R() + S(3))
    end
    UI.Box(x, y, w, h, UI.Mix(C.Surface2, col, glow and 0.30 or 0.14), UI.Mix(C.Line, col, glow and 0.9 or 0.45))
    UI.RoundRectEx(x, y + h - S(5), w, S(5), UI.R(), col, false, false, true, true)
    UI.DrawIcon(AV.LootIcon(l), x + w / 2, y + h * 0.40, 36, col, "fill")
    local font = UI.Font(12, 600)
    UI.TextMid(UI.Ellipsis(AV.LootText(l), font, w - S(14)), font, x + w / 2, y + h * 0.76, C.Text, TEXT_ALIGN_CENTER)
end

-- === Ouverture =================================================================

local ROLLP = {}

function ROLLP:Init()
    self.started = RealTime()
    self.close = vgui.Create("LimuleUIButton", self)
    self.close:SetLabel(A.L("close"))
    self.close:SetVisible(false)
    self.close.DoClick = function() self:Remove() end
    self.again = vgui.Create("LimuleUIButton", self)
    self.again:SetIcon("arrows-clockwise")
    AV.Primary(self.again)
    self.again:SetVisible(false)
    self.again.DoClick = function()
        local crate = self.crate
        self:Remove()
        AV.StartCrate(crate)
    end
end

function ROLLP:SetCrate(crate)
    self.crate = crate
    self.again:SetLabel(A.L("crate.again", { n = AV.Number(crate.price) }))
end

-- Lot tiré : la bande est remplie au hasard (pondéré comme la caisse), le lot tiré posé en WIN_AT.
function ROLLP:Start(data)
    local loot, total = self.crate.loot, 0
    for _, l in ipairs(loot) do total = total + l.weight end
    self.strip = {}
    for i = 1, STRIP do
        local r, pickL = math.random() * total, loot[#loot]
        for _, l in ipairs(loot) do
            r = r - l.weight
            if r < 0 then pickL = l break end
        end
        self.strip[i] = pickL
    end
    self.strip[WIN_AT] = data.loot
    self.result = data
    self.rollStart = RealTime()
    -- Arrêt quelque part dans la case, pas toujours pile au milieu : un peu de suspense.
    self.jitter = (math.random() - 0.5) * 0.7
end

function ROLLP:Think()
    if not self.rollStart then
        -- Pas de réponse du serveur (pas assez de points, caisse retirée) : on n'attend pas.
        if RealTime() - self.started > 3 then
            AV.HeldPoints = nil
            self:Remove()
        end
        return
    end
    local t = math.Clamp((RealTime() - self.rollStart) / ROLL, 0, 1)
    self.t = 1 - (1 - t) ^ 4
    local idx = math.floor(self:Offset() / S(CELL_W + GAP))
    if idx ~= self.lastIdx then
        if self.lastIdx then UI.Sound("step_up") end
        self.lastIdx = idx
    end
    if t >= 1 and not self.finished then
        self.finished = true
        UI.Sound("success")
        self.close:SetVisible(true)
        self.again:SetVisible(true)
        self:InvalidateLayout()
    end
    if self.finished then self.again:SetEnabled(AV.ShownPoints() >= self.crate.price) end
end

-- Décalage de la bande : la case WIN_AT finit sous le repère, au milieu du cadre.
function ROLLP:Offset()
    local step = S(CELL_W + GAP)
    local target = S(12) + (WIN_AT - 1) * step + S(CELL_W) / 2 + (self.jitter or 0) * S(CELL_W) - (self.stripW or 0) / 2
    return target * (self.t or 0)
end

function ROLLP:PerformLayout(w, h)
    self.cardW = math.min(w - S(48), S(860))
    self.cardH = S(360)
    self.cardX, self.cardY = math.Round((w - self.cardW) / 2), math.Round((h - self.cardH) / 2)
    self.stripW = self.cardW - S(48)
    local by = self.cardY + self.cardH - S(24) - self.close:GetTall()
    self.again:SetPos(self.cardX + self.cardW - S(24) - self.again:GetWide(), by)
    self.close:SetPos(self.cardX + self.cardW - S(24) - self.again:GetWide() - S(8) - self.close:GetWide(), by)
end

function ROLLP:OnMousePressed() end -- le clic ne traverse pas vers la fenêtre

function ROLLP:Paint(w, h)
    local C = UI.Colors
    UI.Box(0, 0, w, h, UI.Alpha(C.Veil, 200))
    local x, y, cw, ch = self.cardX, self.cardY, self.cardW, self.cardH
    if not x then return end
    UI.Box(x, y, cw, ch, C.Surface1, C.Line2)
    UI.DrawIcon("treasure-chest", x + S(24) + S(11), y + S(32), 22, AV.AccentText(), "fill")
    UI.TextMid(self.crate.name, UI.Font(18, 700), x + S(24) + S(30), y + S(32), C.Text)

    local sx, sy, sw = x + S(24), y + S(64), self.stripW
    UI.Box(sx, sy, sw, S(CELL_H) + S(24), C.Bg, C.Line)
    if not self.strip then
        UI.TextMid(A.L("crate.opening"), UI.Font(14, 600), sx + sw / 2, sy + (S(CELL_H) + S(24)) / 2, C.Text3, TEXT_ALIGN_CENTER)
        return
    end

    -- La bande, coupée aux bords de son cadre.
    local step, off = S(CELL_W + GAP), self:Offset()
    UI.MaskBegin(sx + 1, sy + 1, sw - 2, S(CELL_H) + S(22), UI.R())
    local first = math.max(math.floor(off / step), 1)
    for i = first, math.min(first + math.ceil(sw / step) + 2, STRIP) do
        local cx = sx + S(12) + (i - 1) * step - off
        drawCell(self.strip[i], cx, sy + S(12), S(CELL_W), S(CELL_H), self.finished and i == WIN_AT)
    end
    -- Bords en fondu : les cases arrivent de l'ombre et y repartent.
    local bands, bw, fh = 14, S(9), S(CELL_H) + S(24)
    for i = 0, bands - 1 do
        local alpha = 255 * (1 - i / bands) ^ 1.6
        surface.SetDrawColor(C.Bg.r, C.Bg.g, C.Bg.b, alpha)
        surface.DrawRect(sx + i * bw, sy, bw, fh)
        surface.DrawRect(sx + sw - (i + 1) * bw, sy, bw, fh)
    end
    UI.MaskEnd()

    -- Le repère, au milieu, pointé en haut et en bas.
    local mx = sx + sw / 2
    local a = AV.Accent()
    UI.RoundRect(mx - S(1.5), sy - S(4), S(3), fh + S(8), S(1.5), a)
    UI.DrawIcon("caret-down", mx, sy - S(6), 18, a, "fill")
    UI.DrawIcon("caret-up", mx, sy + fh + S(6), 18, a, "fill")

    if self.finished then
        local r = self.result
        local col = AV.RarityColor(r.loot.rarity)
        local ty = sy + fh + S(26)
        UI.Text(A.L("crate.won"), UI.Font(12, 600), sx, ty, C.Text3)
        UI.Text(AV.LootText(r.loot), UI.Font(22, 700), sx, ty + S(18), col)
        local total = 0
        for _, l in ipairs(self.crate.loot) do total = total + l.weight end
        local sub = A.L("crate.chance", {
            rarity = A.L("rarity." .. (AV.RARITIES[r.loot.rarity] or "common")),
            pct = percent(total > 0 and r.loot.weight / total * 100 or 0),
        })
        UI.Text(r.dup and A.L("crate.dup", { n = AV.Number(r.refund) }) or sub, UI.Font(12, 500), sx, ty + S(48), C.Text2)
    end
end

vgui.Register("AvantagesRoll", ROLLP, "Panel")

-- Ouvre une caisse : la fenêtre passe au défilement, le serveur tire le lot et répond (AV.OnCrate).
function AV.StartCrate(crate)
    local f = AV.Frame
    if not IsValid(f) or IsValid(f.overlay) then return end
    if AV.ShownPoints() < crate.price then return UI.Sound("refused") end
    AV.HeldPoints = AV.ShownPoints() - crate.price
    local o = vgui.Create("AvantagesRoll", f.box)
    o:SetCrate(crate)
    f.overlay = o
    f:InvalidateLayout(true)
    UI.Sound("open")
    AV.Send("crate", "", crate.name)
end

function AV.OnCrate(data)
    local f = AV.Frame
    local o = IsValid(f) and f.overlay
    if IsValid(o) and o.crate and o.crate.name == data.crate and not o.rollStart then
        o:Start(data)
        return
    end
    -- Fenêtre fermée entre-temps : le lot s'affiche en notification.
    AV.HeldPoints = nil
    Limule.Notify.Show(A.L("crate.won") .. " " .. AV.LootText(data.loot), Limule.NOTIFY.SUCCESS)
end

-- === Carte d'une caisse ========================================================

local CRATE = {}
local PAD, TILE, ROW_H = 18, 44, 26

function CRATE:Init()
    self.open = vgui.Create("LimuleUIButton", self)
    self.open:SetIcon("lock-simple-open")
    AV.Primary(self.open)
    self.open.DoClick = function() AV.StartCrate(self.crate) end
end

function CRATE:Setup(crate)
    self.crate = crate
    local total = 0
    for _, l in ipairs(crate.loot) do total = total + l.weight end
    self.rows = {}
    for _, l in ipairs(crate.loot) do
        self.rows[#self.rows + 1] = { l = l, pct = total > 0 and l.weight / total * 100 or 0 }
    end
    -- Du plus commun au plus rare.
    table.sort(self.rows, function(a, b)
        if a.l.rarity ~= b.l.rarity then return a.l.rarity < b.l.rarity end
        return a.pct > b.pct
    end)
    -- Chances par rareté (la barre), et le meilleur lot : le plus rare, puis le moins probable.
    local byRarity = {}
    for _, r in ipairs(self.rows) do byRarity[r.l.rarity] = (byRarity[r.l.rarity] or 0) + r.pct end
    self.odds = {}
    for i = 1, #AV.RARITIES do
        if byRarity[i] then self.odds[#self.odds + 1] = { rarity = i, pct = byRarity[i] } end
    end
    self.best = self.rows[#self.rows]
    for _, r in ipairs(self.rows) do
        if r.l.rarity > self.best.l.rarity or (r.l.rarity == self.best.l.rarity and r.pct < self.best.pct) then self.best = r end
    end
    local missing = crate.price - AV.ShownPoints()
    self.affordable = missing <= 0
    self.open:SetLabel(self.affordable and A.L("crate.open") or A.L("crate.missing", { n = AV.Number(missing) }))
    self.open:SetEnabled(self.affordable)
    self:InvalidateLayout()
end

function CRATE:PerformLayout(w, h)
    if not self.crate then return end
    local pad = S(PAD)
    -- En-tête, barre des chances et sa légende, meilleur lot, puis la liste.
    local nat = pad + S(TILE) + S(16) + S(8) + S(8) + S(18) + S(14) + S(40) + S(16) + #self.rows * S(ROW_H) + pad
    if h < nat then AV.SetHeight(self, nat) h = nat end
    self.open:SetPos(w - pad - self.open:GetWide(), pad + math.Round((S(TILE) - self.open:GetTall()) / 2))
end

function CRATE:Paint(w, h)
    if not self.crate then return end
    local C, a = UI.Colors, AV.Accent()
    local pad, tile = S(PAD), S(TILE)
    if self.affordable then
        UI.Box(0, 0, w, h, UI.Mix(C.Surface1, a, 0.07), UI.Mix(C.Line, a, 0.35))
    else
        UI.Box(0, 0, w, h, C.Surface1, C.Line)
    end
    UI.RoundRect(pad, pad, tile, tile, UI.R(), UI.Mix(C.Surface2, a, 0.20))
    UI.DrawIcon("treasure-chest", pad + tile / 2, pad + tile / 2, 24, AV.AccentText(), "fill")
    local tx = pad + tile + S(14)
    local maxW = w - tx - pad - self.open:GetWide() - S(12)
    UI.DrawFit(self, self.crate.name, UI.Font(15, 700), tx, pad + S(2), maxW, C.Text)
    UI.Text(A.L("pts", { n = AV.Number(self.crate.price) }), UI.Font(12, 600), tx, pad + S(24), AV.AccentText())

    -- Barre des chances par rareté, et sa légende.
    local y = pad + tile + S(16)
    local bw, x = w - pad * 2, pad
    UI.MaskBegin(pad, y, bw, S(8), S(4))
    for _, o in ipairs(self.odds) do
        local segW = math.max(math.Round(bw * o.pct / 100), S(3))
        UI.Rect(x, y, segW, S(8), AV.RarityColor(o.rarity))
        x = x + segW + S(2)
    end
    UI.MaskEnd()
    y = y + S(8) + S(8)
    local lf, lx = UI.Font(11, 600), pad
    for _, o in ipairs(self.odds) do
        local text = A.L("rarity." .. AV.RARITIES[o.rarity]) .. " " .. percent(o.pct)
        UI.Dot(lx + S(4), y + S(9), S(8), AV.RarityColor(o.rarity))
        UI.TextMid(text, lf, lx + S(13), y + S(9), C.Text2)
        lx = lx + S(13) + UI.TextW(text, lf) + S(14)
    end
    y = y + S(18) + S(14)

    -- Meilleur lot, teinté de sa rareté.
    if self.best then
        local col = AV.RarityColor(self.best.l.rarity)
        local bh = S(40)
        UI.Box(pad, y, w - pad * 2, bh, UI.Mix(C.Surface2, col, 0.12), UI.Mix(C.Line, col, 0.45))
        UI.DrawIcon("trophy", pad + S(12) + S(9), y + bh / 2, 17, col, "fill")
        local label = A.L("crate.best")
        UI.TextMid(label, UI.Font(12, 600), pad + S(40), y + bh / 2, C.Text2)
        local pct = percent(self.best.pct)
        local pf0 = UI.Font(12, 500, { mono = true })
        UI.TextMid(pct, pf0, w - pad - S(12), y + bh / 2, C.Text2, TEXT_ALIGN_RIGHT)
        local lx2 = pad + S(40) + UI.TextW(label, UI.Font(12, 600)) + S(10)
        local maxT = w - pad - S(12) - UI.TextW(pct, pf0) - S(12) - lx2
        UI.TextMid(UI.Ellipsis(AV.LootText(self.best.l), UI.Font(13, 700), maxT), UI.Font(13, 700), lx2, y + bh / 2, col)
        y = y + bh + S(16)
    end

    surface.SetDrawColor(C.Line.r, C.Line.g, C.Line.b, 255)
    surface.DrawRect(pad, y - S(8), w - pad * 2, 1)
    local font, pf = UI.Font(12, 500), UI.Font(12, 500, { mono = true })
    for _, r in ipairs(self.rows) do
        local cy = y + S(ROW_H) / 2
        local col = AV.RarityColor(r.l.rarity)
        UI.Dot(pad + S(4), cy, S(8), col)
        UI.DrawIcon(AV.LootIcon(r.l), pad + S(22), cy, 14, col, "fill")
        local pct = percent(r.pct)
        local pw = UI.TextW(pct, pf)
        UI.TextMid(UI.Ellipsis(AV.LootText(r.l), font, w - pad * 2 - S(34) - pw - S(10)), font, pad + S(34), cy, C.Text)
        UI.TextMid(pct, pf, w - pad, cy, C.Text3, TEXT_ALIGN_RIGHT)
        y = y + S(ROW_H)
    end
end

vgui.Register("AvantagesCrate", CRATE, "Panel")

-- === Page ======================================================================

AV.Pages.crates = {
    Build = function(body)
        local cat = AV.Catalog
        local intro = vgui.Create("LimuleUIText", body)
        intro:Dock(TOP)
        intro:DockMargin(0, 0, 0, S(16))
        intro:SetFontSpec(13, 500)
        intro:SetColor(UI.Colors.Text3)
        intro:SetText(A.L("crate.intro", { n = cat and cat.pph or 0 }))
        local crates = cat and cat.crates or {}
        if #crates == 0 then
            UI.Empty(body, A.L("crate.none"), "package")
            return
        end
        local grid = vgui.Create("LimuleUIGrid", body)
        grid:Dock(TOP)
        grid:SetColumns(2)
        for _, c in ipairs(crates) do
            local card = vgui.Create("AvantagesCrate", grid)
            card:Setup(c)
        end
    end,
    -- Refaite quand le solde change (boutons « Ouvrir » / « Il manque »).
    Sig = function() return tostring(AV.ShownPoints()) end,
}


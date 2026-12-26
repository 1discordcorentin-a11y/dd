-- oink.industries
-- lua source: addons/avantages/lua/avantages/client/20_frame.lua
-- La fenêtre des avantages : en-tête (niveau, points), onglets Accueil / Avantages / Caisses / Niveaux, pied avec le
-- compte Discord. Avantages.Open(tab) l'ouvre ; chat !avantages ; console avantages_menu ; icône du menu C.
-- À l'arrivée, elle s'ouvre seule sur l'Accueil (25_welcome.lua) si un avantage est à réclamer, sinon au plus une
-- fois par jour ; jamais tant que le joueur suit le guide des nouveaux (lbdh_accueil), qui passe avant.
local A = Limule.GetAddon("avantages")
local UI = Limule.UI
local S = function(v) return UI.S(v) end
local AV = Avantages

local BOX_W, BOX_H, HEAD_H, TABS_H, FOOT_H, PAD = 1040, 744, 120, 48, 68, 28

AV.Pages = AV.Pages or {}
AV.Floats = AV.Floats or {} -- gains de points qui s'envolent au-dessus du solde : { text, t0 }

local TABS = {
    { id = "welcome", icon = "house" },
    { id = "quests", icon = "gift" },
    { id = "crates", icon = "package" },
    { id = "levels", icon = "medal" },
}

-- Ordre des cartes : à réclamer, en cours, suspendus, obtenus.
local RANK = { [1] = 0, [0] = 1, [3] = 2, [2] = 3 }

local function sorted(quests)
    local list = {}
    for i, q in ipairs(quests) do list[i] = { q = q, i = i } end
    table.sort(list, function(a, b)
        local ra, rb = RANK[a.q.state] or 9, RANK[b.q.state] or 9
        if ra ~= rb then return ra < rb end
        return a.i < b.i
    end)
    for i, e in ipairs(list) do list[i] = e.q end
    return list
end

local function counts(st)
    local ready, got = 0, 0
    for _, q in ipairs(st.quests) do
        if q.state == 1 then ready = ready + 1 elseif q.state >= 2 then got = got + 1 end
    end
    return ready, got, #st.quests
end
AV.Counts = counts

-- Le solde affiché : pendant qu'une caisse défile, celui d'avant le tirage (le lot reste une surprise).
function AV.ShownPoints()
    if AV.HeldPoints then return AV.HeldPoints end
    return AV.State and AV.State.points or 0
end

-- === Saisies ===================================================================

function AV.AskLink()
    UI.Prompt({
        title = A.L("link.title"), text = A.L("link.text"), placeholder = A.L("link.placeholder"),
        max = 32, mono = true, remember = "avantages.discord",
        validate = function(v) return #string.Trim(v) >= 2 end,
        onSubmit = function(v) AV.Send("link", "", string.Trim(v)) end,
    })
end

function AV.AskLinkCode(name)
    UI.Prompt({
        title = A.L("link.code_title"), text = A.L("link.code_text", { name = name }), placeholder = "123456",
        max = 6, mono = true,
        validate = function(v) return string.match(string.Trim(v), "^%d%d%d%d%d%d$") ~= nil or A.L("link.six") end,
        onSubmit = function(v) AV.Send("linkcode", "", string.Trim(v)) end,
    })
end

function AV.AskSponsor()
    UI.Prompt({
        title = A.L("sponsor.title"), text = A.L("sponsor.text"), placeholder = A.L("sponsor.placeholder"),
        max = 8, mono = true,
        onSubmit = function(v) AV.Send("sponsor", "", string.upper(string.Trim(v))) end,
    })
end

function AV.AskCode()
    UI.Prompt({
        title = A.L("code.title"), text = A.L("code.text"), placeholder = A.L("code.placeholder"),
        max = 32, mono = true,
        onSubmit = function(v) AV.Send("code", "", string.Trim(v)) end,
    })
end

-- === Page des avantages ========================================================

-- En cours (à réclamer d'abord) en cartes ; obtenus repliés en liste compacte, en bas.
local function split()
    local open, done = {}, {}
    for _, q in ipairs(sorted(AV.State.quests)) do
        if q.state == 2 then done[#done + 1] = q else open[#open + 1] = q end
    end
    return open, done
end

AV.Pages.quests = {
    Build = function(body, frame)
        frame.cards = {}
        if #AV.State.quests == 0 then
            UI.Empty(body, A.L("empty"), "gift")
            return
        end
        local open, done = split()

        local banner = vgui.Create("AvantagesBanner", body)
        banner:Dock(TOP)
        banner:DockMargin(0, 0, 0, S(20))
        banner:Setup()
        frame.banner = banner

        if #open > 0 then
            UI.SectionHeader(body, A.L("section.open"), #open)
            local grid = vgui.Create("LimuleUIGrid", body)
            grid:Dock(TOP)
            grid:DockMargin(0, 0, 0, S(20))
            grid:SetColumns(2)
            for i, q in ipairs(open) do
                local card = vgui.Create("AvantagesCard", grid)
                card:Setup(q)
                frame.cards[i] = card
            end
        end

        if #done > 0 then
            UI.SectionHeader(body, A.L("section.done"), #done)
            local list = vgui.Create("Panel", body)
            list:Dock(TOP)
            list.PerformLayout = function(s) AV.SetHeight(s, UI.VisibleHeight(s)) end
            list.Paint = function(_, w, h) UI.Box(0, 0, w, h, nil, UI.Colors.Line) end
            for i, q in ipairs(done) do
                local row = vgui.Create("AvantagesDoneRow", list)
                row:Dock(TOP)
                row:Setup(q, i == 1)
            end
        end
    end,
    -- Mêmes cartes dans le même ordre : mises à jour sur place (pas de saut). Sinon la page est refaite.
    Sig = function()
        local keys = {}
        for i, q in ipairs(sorted(AV.State.quests)) do keys[i] = q.key .. "=" .. q.state end
        return table.concat(keys, "|") .. (AV.State.linked and "+" or "-")
    end,
    Update = function(frame)
        if IsValid(frame.banner) then frame.banner:Setup() end
        local open = split()
        for i, q in ipairs(open) do
            if IsValid(frame.cards[i]) then frame.cards[i]:Setup(q) end
        end
    end,
}

-- === Barre d'onglets ===========================================================

local function tabBadge(id)
    if id == "quests" and AV.State then return (counts(AV.State)) end
    if id == "crates" then
        -- Une pastille si une caisse est à portée de bourse.
        for _, c in ipairs(AV.Catalog and AV.Catalog.crates or {}) do
            if AV.ShownPoints() >= c.price then return -1 end
        end
    end
    return 0
end

local function buildTabs(frame, parent)
    local bar = vgui.Create("Panel", parent)
    bar.buttons = {}
    local font = UI.Font(13, 600)
    for _, t in ipairs(TABS) do
        local b = vgui.Create("DButton", bar)
        b:SetText("")
        b.tab = t
        b.label = A.L("tab." .. t.id)
        b:SetWide(S(16) + S(18) + S(8) + UI.TextW(b.label, font) + S(30))
        b.DoClick = function()
            if frame.current ~= t.id then UI.Sound("tab") end
            frame:Select(t.id)
        end
        b.Paint = function(s, w, h)
            local C = UI.Colors
            local on = frame.current == t.id
            local act = UI.Anim(s, "on", on and 1 or 0, 16)
            local hov = UI.Anim(s, "h", (s:IsHovered() and not on) and 1 or 0, 18)
            local col = UI.LerpColor(UI.PC(s, "fg"), act, UI.LerpColor(UI.PC(s, "fg0"), hov, C.Text3, C.Text), AV.AccentText())
            UI.DrawIcon(t.icon, S(16) + S(9), h / 2, 18, col, on and "fill" or "regular")
            local tx = S(16) + S(18) + S(8)
            UI.TextMid(s.label, font, tx, h / 2, col)
            -- Pastille : nombre à réclamer, ou simple point (une caisse est payable).
            local n = tabBadge(t.id)
            if n ~= 0 then
                local bx = tx + UI.TextW(s.label, font) + S(12)
                UI.Dot(bx, h / 2, S(7), AV.Accent())
            end
            return true
        end
        bar.buttons[#bar.buttons + 1] = b
    end
    bar.PerformLayout = function(s, w, h)
        local x = S(PAD) - S(16)
        for _, b in ipairs(s.buttons) do
            b:SetPos(x, 0)
            b:SetTall(h)
            x = x + b:GetWide()
        end
    end
    bar.Paint = function(s, w, h)
        local C = UI.Colors
        surface.SetDrawColor(C.Surface1.r, C.Surface1.g, C.Surface1.b, 255)
        surface.DrawRect(1, 0, w - 2, h)
        surface.SetDrawColor(C.Line.r, C.Line.g, C.Line.b, 255)
        surface.DrawRect(1, 0, w - 2, 1)
        surface.DrawRect(1, h - 1, w - 2, 1)
        for _, b in ipairs(s.buttons) do
            if b.tab.id == frame.current then
                local bx = b:GetPos()
                local ux = UI.Anim(s, "x", bx + S(12), 16)
                local uw = UI.Anim(s, "w", b:GetWide() - S(24), 16)
                UI.RoundRect(ux, h - S(3), uw, S(3), S(1), AV.Accent())
            end
        end
    end
    return bar
end

-- === Pied =====================================================================

local function buildFooter(frame, parent)
    local st = AV.State
    local foot = vgui.Create("Panel", parent)
    foot.left = {}
    local function add(label, icon, run)
        local b = vgui.Create("LimuleUIButton", foot)
        b:SetIcon(icon)
        b:SetLabel(label)
        b.DoClick = run
        foot.left[#foot.left + 1] = b
    end
    -- Compte Discord : le lier, ou dire auquel on est lié (le texte est dessiné dans Paint).
    -- Sur l'Accueil, la carte Discord le fait déjà : le pied propose plutôt de ne plus ouvrir la fenêtre à l'arrivée.
    local welcome = frame.current == "welcome"
    foot.welcome = welcome
    if welcome then
        if A.Settings.Get("on_join") ~= false then
            local b = vgui.Create("LimuleUIButton", foot)
            b:SetVariant("ghost")
            b:SetSmall(true)
            b:SetIcon("bell-slash")
            b:SetLabel(A.L("welcome.mute"))
            b.DoClick = function()
                A.Settings.Set("on_join", false)
                Limule.Notify.Show(A.L("welcome.muted", { cmd = "!avantages" }), Limule.NOTIFY.INFO)
                frame:Close()
            end
            foot.left[#foot.left + 1] = b
        end
    else
        if st.bot and not st.linked then add(A.L("btn.link"), "link", AV.AskLink) end
        if st.invite ~= "" and not st.member then
            add(A.L("btn.join_discord"), "discord-logo", function() gui.OpenURL(st.invite) end)
        end
    end

    foot.close = vgui.Create("LimuleUIButton", foot)
    foot.close:SetLabel(welcome and A.L("welcome.go") or A.L("close"))
    AV.Primary(foot.close)
    foot.close.DoClick = function() frame:Close() end

    foot.PerformLayout = function(s, w, h)
        local x = S(PAD)
        if st.linked and not s.welcome then x = x + S(24) + UI.TextW(A.L("link.linked", { name = st.dname }), UI.Font(13, 600)) + S(16) end
        s.textX = S(PAD)
        for _, b in ipairs(s.left) do
            b:SetPos(x, math.Round((h - b:GetTall()) / 2))
            x = x + b:GetWide() + S(8)
        end
        s.close:SetPos(w - S(PAD) - s.close:GetWide(), math.Round((h - s.close:GetTall()) / 2))
        s.hintRight = w - S(PAD) - s.close:GetWide() - S(16)
        s.hintLeft = x + S(8)
    end
    foot.Paint = function(s, w, h)
        local C = UI.Colors
        surface.SetDrawColor(C.Line.r, C.Line.g, C.Line.b, 255)
        surface.DrawRect(1, 0, w - 2, 1)
        if st.linked and not s.welcome then
            UI.DrawIcon("discord-logo", s.textX + S(9), h / 2, 18, C.Ok, "fill")
            UI.TextMid(A.L("link.linked", { name = st.dname }), UI.Font(13, 600), s.textX + S(24), h / 2, C.Text)
        end
        local hint = A.L("reopen", { cmd = "!avantages" })
        local font = UI.Font(12, 500)
        if s.hintRight and s.hintRight - UI.TextW(hint, font) > s.hintLeft then
            UI.TextMid(hint, font, s.hintRight, h / 2, C.Text3, TEXT_ALIGN_RIGHT)
        end
    end
    return foot
end

-- === Fenêtre ==================================================================

local FRAME = {}

function FRAME:Init()
    self.limuleRoot = true -- UI.Bubble s'arrête ici
    self:SetSize(ScrW(), ScrH())
    UI.Play(self, "open", 0.22)

    self.box = vgui.Create("EditablePanel", self)
    self.box.Paint = function(_, w, h) self:PaintBox(w, h) end

    self.closeBtn = vgui.Create("LimuleUIIconButton", self.box)
    self.closeBtn:SetIcon("x", 18)
    self.closeBtn:SetTip(A.L("close"))
    self.closeBtn.DoClick = function() self:Close() end

    self.tabs = buildTabs(self, self.box)
    self.content = vgui.Create("Panel", self.box)
    self.cards = {}
end

-- Ouvre un onglet ; keep : garde le défilement (la page est refaite au même endroit).
function FRAME:Select(id, keep)
    if not AV.Pages[id] then id = "quests" end
    local scroll = 0
    if keep and IsValid(self.page) then scroll = self.page:GetVBar():GetScroll() end
    self.current = id
    if IsValid(self.page) then self.page:Remove() end

    local page = vgui.Create("LimuleUIScroll", self.content)
    page:Dock(FILL)
    if not keep then
        UI.Play(page, "in", 0.18)
        page.Think = function(s)
            local t = UI.Progress(s, "in")
            if t ~= s.lastT then s.lastT = t s:SetAlpha(255 * t) end
        end
    end
    self.page = page

    local body = vgui.Create("Panel", page)
    body:Dock(TOP)
    body:DockPadding(S(PAD), S(22), S(PAD), S(12))
    body.PerformLayout = function(s) AV.SetHeight(s, UI.VisibleHeight(s)) end

    -- Le pied dépend de l'onglet (Accueil ou non) : refait quand on passe de l'un à l'autre.
    local welcome = id == "welcome"
    if self.footWelcome ~= nil and self.footWelcome ~= welcome and AV.State then
        if IsValid(self.footer) then self.footer:Remove() end
        self.footer = buildFooter(self, self.box)
        self:InvalidateLayout(true)
    end
    self.footWelcome = welcome

    local def = AV.Pages[id]
    self.sig = def.Sig and def.Sig() or nil
    Limule.Try("avantages page " .. id, def.Build, body, self)
    if scroll > 0 then
        timer.Simple(0, function() if IsValid(page) then page:GetVBar():SetScroll(scroll) end end)
    end
end

-- Nouvel état ou nouveau catalogue : le pied est refait ; la page suit, sur place si elle sait le faire.
function FRAME:Apply()
    if IsValid(self.footer) then self.footer:Remove() end
    self.footer = buildFooter(self, self.box)
    self:InvalidateLayout(true)

    local def = AV.Pages[self.current]
    if not def then return end
    local sig = def.Sig and def.Sig() or nil
    if sig ~= nil and sig == self.sig and def.Update then
        Limule.Try("avantages page " .. self.current, def.Update, self)
    elseif sig == nil or sig ~= self.sig then
        self:Select(self.current, true)
    end
end

function FRAME:PerformLayout(w, h)
    local bw = math.min(S(BOX_W), w - S(48))
    local bh = math.min(S(BOX_H), h - S(48))
    self.box:SetSize(bw, bh)
    self.boxX, self.boxY = math.Round((w - bw) / 2), math.Round((h - bh) / 2)
    self.box:SetPos(self.boxX, self.boxY)

    local headH, tabsH, footH = S(HEAD_H), S(TABS_H), S(FOOT_H)
    self.headH = headH
    self.tabs:SetPos(0, headH)
    self.tabs:SetSize(bw, tabsH)
    self.content:SetPos(1, headH + tabsH)
    self.content:SetSize(bw - 2, bh - headH - tabsH - footH)
    if IsValid(self.footer) then
        self.footer:SetPos(0, bh - footH)
        self.footer:SetSize(bw, footH)
    end
    self.closeBtn:SetPos(bw - S(18) - self.closeBtn:GetWide(), S(16))
    if IsValid(self.overlay) then
        self.overlay:SetPos(0, 0)
        self.overlay:SetSize(bw, bh)
    end
end

function FRAME:Think()
    local t = self.closing and (1 - UI.Progress(self, "close")) or UI.Progress(self, "open")
    if t ~= self.lastT then
        self.lastT = t
        self:SetAlpha(255 * t)
        if self.boxY then self.box:SetPos(self.boxX, self.boxY + math.Round((1 - t) * S(14))) end
    end
end

function FRAME:Paint(w, h)
    local v = UI.Colors.Veil
    surface.SetDrawColor(v.r, v.g, v.b, v.a)
    surface.DrawRect(0, 0, w, h)
end

function FRAME:PaintBox(w, h)
    local C, a = UI.Colors, AV.Accent()
    local headH, pad = self.headH or S(HEAD_H), S(PAD)
    UI.Box(0, 0, w, h, C.Surface1, C.Line2)

    -- En-tête teinté ; les haies de la vitrine si elle est là. La barre d'onglets cache ce qui dépasse.
    UI.MaskBegin(1, 1, w - 2, headH + UI.R(), UI.R())
    UI.HGradient(1, 1, w - 2, headH, UI.Mix(C.Surface1, a, 0.14), C.Surface1)
    if Vitrine and Vitrine.DrawHedges then
        Vitrine.DrawHedges(w, headH + S(10), UI.Mix(C.Bg, a, 0.08), 5, 30)
    end
    UI.MaskEnd()

    local badge = S(60)
    local bx, by = pad, math.Round((headH - badge) / 2)
    UI.RoundRect(bx, by, badge, badge, S(16), UI.Mix(C.Line2, a, 0.55))
    UI.RoundRect(bx + 1, by + 1, badge - 2, badge - 2, S(15), UI.Mix(C.Surface2, a, 0.22))
    -- Sur l'Accueil, l'en-tête salue le joueur ; ailleurs, c'est la fenêtre des avantages.
    local welcome = self.current == "welcome"
    UI.DrawIcon(welcome and "hand-waving" or "gift", bx + badge / 2, by + badge / 2, 32, AV.AccentText(), "fill")

    local x = bx + badge + S(20)
    local statsW = self:PaintStats(w)
    local maxW = w - x - statsW - S(24)
    local title, sub = A.L("title"), A.L("sub")
    if welcome then
        local me = LocalPlayer()
        local name = IsValid(me) and me:Nick() or ""
        title = name ~= "" and A.L("welcome.title", { name = name }) or A.L("welcome.title_anon")
        sub = A.L("welcome.sub")
    end
    UI.DrawFit(self.box, title, UI.Font(28, 700), x, by + S(2), maxW, C.Text)
    UI.DrawFit(self.box, sub, UI.Font(14, 500), x, by + S(40), maxW, C.Text2)
end

-- Les segments d'un anneau de progression (UI.Ring) : la part faite en vert, le reste en gris.
function AV.RingSegs(cur, need)
    local C = UI.Colors
    if need <= 0 then return { { C.Ok, 1 } } end
    if cur <= 0 then return { { C.Surface3, 1 } } end
    return { { C.Ok, cur }, { C.Surface3, math.max(need - cur, 0) } }
end

-- À droite de l'en-tête, de droite à gauche : le niveau (anneau d'XP), les points de caisse (le gain s'envole
-- au-dessus), le nombre d'avantages à réclamer. Renvoie la largeur prise.
function FRAME:PaintStats(w)
    local C = UI.Colors
    local st = AV.State
    local font = UI.Font(12, 600)
    local cy = math.Round((self.headH or S(HEAD_H)) / 2)
    local ph = S(32)
    local right = w - S(18) - self.closeBtn:GetWide() - S(12)
    local start = right

    -- Niveau : anneau d'XP autour du numéro, puis « Niveau 4 » et « 170 / 250 XP ».
    local lvlText = A.L("level.short", { n = st.level })
    local xpText = st.lvlNeed > 0 and A.L("level.xp", { cur = AV.Number(st.lvlCur), need = AV.Number(st.lvlNeed) })
        or A.L("level.maxed")
    local monoF = UI.Font(11, 500, { mono = true })
    local bh, d = S(44), S(34)
    local bw = S(5) + d + S(10) + math.max(UI.TextW(lvlText, font), UI.TextW(xpText, monoF)) + S(14)
    local bx = right - bw
    local flash = RealTime() - (AV.LastLevelUp or -10) < 3
    UI.Box(bx, cy - bh / 2, bw, bh, flash and UI.Mix(C.Surface2, C.Ok, 0.25) or C.Surface2, C.Line, bh / 2)
    local rcx = bx + S(5) + d / 2
    UI.Ring(rcx, cy, d / 2, S(4), AV.RingSegs(st.lvlCur, st.lvlNeed))
    UI.TextMid(tostring(st.level), UI.Font(12, 700), rcx, cy, C.Text, TEXT_ALIGN_CENTER)
    local tx = bx + S(5) + d + S(10)
    UI.Text(lvlText, font, tx, cy - UI.LineH(font) + S(1), C.Text)
    UI.Text(xpText, monoF, tx, cy + S(1), C.Text3)
    right = bx - S(8)

    local function pill(icon, text, col, tint)
        local pw = S(12) + S(16) + S(8) + UI.TextW(text, font) + S(14)
        local px = right - pw
        UI.Box(px, cy - ph / 2, pw, ph, tint and UI.Mix(C.Surface2, AV.Accent(), 0.25) or C.Surface2, C.Line, ph / 2)
        UI.DrawIcon(icon, px + S(12) + S(8), cy, 14, col, "fill")
        UI.TextMid(text, font, px + S(12) + S(16) + S(8), cy, C.Text)
        right = px - S(8)
        return px, pw
    end

    local px, pw = pill("coins", A.L("pts", { n = AV.Number(AV.ShownPoints()) }), AV.AccentText())
    -- Points gagnés : « +300 points » monte au-dessus du solde et s'efface.
    local now = RealTime()
    for i = #AV.Floats, 1, -1 do
        local f = AV.Floats[i]
        local k = (now - f.t0) / 1.4
        if k >= 1 then
            table.remove(AV.Floats, i)
        else
            UI.TextMid(f.text, UI.Font(14, 700), px + pw / 2, cy - ph / 2 - S(10) - S(26) * k,
                UI.Alpha(AV.AccentText(), 255 * (1 - k * k)), TEXT_ALIGN_CENTER)
        end
    end

    local ready = counts(st)
    if ready > 0 then pill("gift", Limule.Plural("avantages.to_claim", ready), AV.AccentText(), true) end
    return start - right
end

function FRAME:OnMousePressed()
    -- Clic sur le voile, hors de la boîte : on ferme (pas pendant qu'une caisse défile).
    if IsValid(self.overlay) and not self.overlay.finished then return end
    self:Close()
end

function FRAME:OnKeyCodePressed(code)
    if code == KEY_ESCAPE then self:Close() end
end

function FRAME:Close()
    if self.closing then return end
    if IsValid(self.overlay) and not self.overlay.finished then return end
    self.closing = true
    UI.Sound("close")
    self:SetMouseInputEnabled(false)
    self:SetKeyboardInputEnabled(false)
    UI.Play(self, "close", 0.14)
    timer.Simple(0.14, function() if IsValid(self) then self:Remove() end end)
end

function FRAME:OnRemove()
    if AV.Frame == self then AV.Frame = nil end
    AV.HeldPoints = nil
end

vgui.Register("AvantagesFrame", FRAME, "EditablePanel")

-- === Ouverture ================================================================

function AV.Open(tab)
    if not AV.State then
        -- Rien reçu encore : le serveur renvoie l'état, puis ouvre.
        RunConsoleCommand("limule", "avantages", "menu") -- 3.0.4 : limule <addon> <commande>
        return
    end
    if IsValid(AV.Frame) and not AV.Frame.closing then
        if tab then AV.Frame:Select(tab) end
        return AV.Frame
    end
    if IsValid(AV.Frame) then AV.Frame:Remove() end
    UI.Sound("open")
    local f = vgui.Create("AvantagesFrame")
    f:MakePopup()
    f:Select(tab or "quests")
    f:Apply()
    AV.Frame = f
    cookie.Set("avantages_day", os.date("%Y-%m-%d"))
    return f
end

function AV.Close()
    if IsValid(AV.Frame) then AV.Frame:Close() end
end

concommand.Add("avantages_menu", function(_, _, args) AV.Open(args[1]) end)

-- Échap ferme la fenêtre sans ouvrir le menu pause par-dessus.
hook.Add("OnPauseMenuShow", "avantages", function()
    if IsValid(AV.Frame) and not AV.Frame.closing then
        AV.Frame:Close()
        return false
    end
end)

-- Nouvelle échelle ou nouvelle résolution : les tailles sont à refaire, on rouvre au même onglet.
local function reopen()
    if not IsValid(AV.Frame) or AV.Frame.closing or IsValid(AV.Frame.overlay) then return end
    local tab = AV.Frame.current
    AV.Frame:Remove()
    AV.Open(tab)
end
hook.Add("Limule.UI.ScaleChanged", "avantages", reopen)
hook.Add("OnScreenSizeChanged", "avantages", reopen)

-- Menu C (bureau de Sandbox) : une icône à côté de celle de LimuleLib.
list.Set("DesktopWindows", "LimuleAvantages", {
    title = "Avantages",
    icon = file.Exists("materials/avantages/icon64.png", "GAME") and "avantages/icon64.png" or "icon64/tool.png",
    width = 1, height = 1, onewindow = true,
    init = function(_, window)
        window:Remove()
        AV.Open()
    end,
})

-- === État reçu, et ouverture à l'arrivée ======================================

A.Settings.Define("on_join", {
    type = "bool", default = true,
    name = "avantages.setting.on_join", desc = "avantages.setting.on_join_desc",
})

local gameReadyAt

Limule.OnGameReady(function() gameReadyAt = RealTime() end)

-- À l'arrivée : un avantage à réclamer, ou pas encore vue aujourd'hui (l'Accueil rappelle l'essentiel chaque jour).
local function wantsAuto(st)
    if not st.auto or A.Settings.Get("on_join") == false then return false end
    if counts(st) > 0 then return true end
    return cookie.GetString("avantages_day", "") ~= os.date("%Y-%m-%d")
end

-- Le guide des nouveaux (lbdh_accueil) passe avant : tant que le joueur le suit, la fenêtre ne s'ouvre pas seule.
-- nil : pas encore su (l'état du guide n'est pas encore arrivé), on attend.
local function guideFirst()
    local G = LBDH_Accueil
    if not G or not G.Etat then return false end
    if G.Actif and not G.Actif() then return false end
    if not G.Etat.recu then return nil end
    return G.Etat.nouveau == true and G.Etat.fini ~= true
end

-- La vitrine s'ouvre 2,5 s après l'arrivée : on lui laisse la place, puis on attend qu'elle soit fermée.
-- Un menu ouvert (F4, Échap, fenêtre du guide) : on attend aussi, 3 min au plus.
local function autoOpen()
    timer.Create("avantages.auto", 1, 180, function()
        if IsValid(AV.Frame) then return timer.Remove("avantages.auto") end
        if not gameReadyAt or RealTime() - gameReadyAt < 5 then return end
        local guide = guideFirst()
        if guide == nil then return end
        if guide then return timer.Remove("avantages.auto") end
        if Vitrine and IsValid(Vitrine.Frame) then return end
        if gui.IsGameUIVisible() or vgui.CursorVisible() then return end
        if LBDH and LBDH.F4 and LBDH.F4.IsOpen and LBDH.F4.IsOpen() then return end
        timer.Remove("avantages.auto")
        AV.Open("welcome")
    end)
end

function AV.OnState(st)
    local before = AV.State and AV.ShownPoints()
    AV.State = st
    -- Le solde réel reprend la main dès que la caisse a fini de défiler.
    local o = IsValid(AV.Frame) and AV.Frame.overlay
    if AV.HeldPoints and not (IsValid(o) and not o.finished) then AV.HeldPoints = nil end
    local after = AV.ShownPoints()
    if before and after > before and IsValid(AV.Frame) then
        AV.Floats[#AV.Floats + 1] = { text = A.L("reward.pts", { n = AV.Number(after - before) }), t0 = RealTime() }
    end
    if IsValid(AV.Frame) and not AV.Frame.closing then AV.Frame:Apply() end
    if wantsAuto(st) then autoOpen() end
end

function AV.OnCatalog(cat)
    AV.Catalog = cat
    if IsValid(AV.Frame) and not AV.Frame.closing then AV.Frame:Select(AV.Frame.current, true) end
end

-- Niveau gagné : la pastille du niveau s'éclaire 3 s si la fenêtre est ouverte (le serveur notifie déjà).
function AV.OnLevelUp(level)
    AV.LastLevelUp = RealTime()
    UI.Sound("success")
end


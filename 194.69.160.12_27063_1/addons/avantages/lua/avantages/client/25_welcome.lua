-- oink.industries
-- lua source: addons/avantages/lua/avantages/client/25_welcome.lua
-- La page « Accueil » de la fenêtre : celle qui s'ouvre à l'arrivée (29/11).
-- D'abord ce qu'il faut retenir pour jouer (touches et commandes), puis le compte Discord à lier, puis ce que
-- rapportent les avantages. Les avantages eux-mêmes restent dans leur onglet.
local A = Limule.GetAddon("avantages")
local UI = Limule.UI
local S = function(v) return UI.S(v) end
local AV = Avantages

AV.Pages = AV.Pages or {}

local DISCORD = Color(88, 101, 242) -- le violet de Discord : la carte du compte se reconnaît d'un coup d'œil
local GAP, ROW_H, CARD_PAD = 20, 50, 20

-- Nom de la touche liée chez le joueur (celui du guide des nouveaux s'il est là), sinon la touche par défaut.
local function keyName(token, bind)
    local G = LBDH_Accueil
    if G and G.NomTouche then
        local ok, name = pcall(G.NomTouche, token)
        if ok and isstring(name) and name ~= "" then return name end
    end
    if bind then
        local k = input.LookupBinding(bind, true)
        if k and k ~= "" then return string.upper(k) end
    end
    return token
end

-- Ce qu'il faut retenir : { pastille, mono (commande du chat), titre, détail }.
local function reminders()
    return {
        { keyName("F4", "gm_showspare2"), false, A.L("welcome.r.f4"), A.L("welcome.r.f4_d") },
        { keyName("F2"), false, A.L("welcome.r.f2"), A.L("welcome.r.f2_d") },
        { "!guide", true, A.L("welcome.r.guide"), A.L("welcome.r.guide_d") },
        { "!ticket", true, A.L("welcome.r.ticket"), A.L("welcome.r.ticket_d") },
        { "!nlr", true, A.L("welcome.r.nlr"), A.L("welcome.r.nlr_d") },
    }
end

-- Les avantages qui attendent la liaison Discord : combien, et ce qu'ils rapportent.
local function linkGains(st)
    local n, pts, xp = 0, 0, 0
    for _, q in ipairs(st.quests) do
        local t = AV.TYPE[q.kind]
        if t and t.link and q.state == 0 then n, pts, xp = n + 1, pts + q.points, xp + q.xp end
    end
    return n, pts, xp
end

-- Ce que la carte Discord montre : « link » (à lier), « linked » (lié), « join » (pas de bot : l'invitation), nil.
local function discordMode(st)
    if st.bot and st.linked then return "linked" end
    if st.bot then return "link" end
    if st.invite ~= "" then return "join" end
end

local function chipFont(mono) return mono and UI.Font(12, 700, { mono = true }) or UI.Font(13, 700) end

-- === Le panneau ===============================================================

local PANEL = {}

function PANEL:Init()
    self.buttons = {}
end

local function button(self, label, icon, run, style)
    local b = vgui.Create("LimuleUIButton", self)
    b:SetIcon(icon)
    b:SetLabel(label)
    if style == "primary" then AV.Primary(b)
    elseif style == "discord" then b:SetColors(DISCORD, UI.Mix(DISCORD, color_white, 0.12), color_white) end
    b.DoClick = run
    self.buttons[#self.buttons + 1] = b
    return b
end

function PANEL:Setup()
    for _, b in ipairs(self.buttons) do b:Remove() end
    self.buttons = {}
    local st = AV.State
    self.rows = reminders()
    self.mode = discordMode(st)

    -- Carte Discord : ses boutons, en bas à droite de la carte.
    self.cardBtns = {}
    if self.mode == "link" then
        if st.invite ~= "" and not st.member then
            self.cardBtns[#self.cardBtns + 1] = button(self, A.L("btn.join"), "sign-in", function() gui.OpenURL(st.invite) end)
        end
        self.cardBtns[#self.cardBtns + 1] = button(self, A.L("btn.link"), "link", AV.AskLink, "discord")
    elseif self.mode == "linked" and st.invite ~= "" then
        self.cardBtns[#self.cardBtns + 1] = button(self, A.L("welcome.d.open"), "discord-logo", function() gui.OpenURL(st.invite) end)
    elseif self.mode == "join" then
        self.cardBtns[#self.cardBtns + 1] = button(self, A.L("btn.join_discord"), "discord-logo",
            function() gui.OpenURL(st.invite) end, "discord")
    end

    -- Bandeau des avantages : un seul bouton, vers l'onglet (plein s'il y a de quoi réclamer).
    local ready = AV.Counts(st)
    self.ready = ready
    self.cta = button(self, ready > 0 and Limule.Plural("avantages.to_claim", ready) or A.L("welcome.a.see"),
        ready > 0 and "gift" or "arrow-right", function()
            local f = AV.Frame
            if IsValid(f) then
                UI.Sound("tab")
                f:Select("quests")
            end
        end, ready > 0 and "primary" or nil)
    self.cta:SetSmall(true)

    local cat = AV.Catalog
    self.steps = {
        { "clock", A.L("welcome.a.play"), (cat and cat.pph > 0)
            and A.L("welcome.a.play_d", { points = AV.Number(cat.pph), xp = AV.Number(cat.xph) }) or A.L("welcome.a.play_d0") },
        { "gift", A.L("welcome.a.quests"), A.L("welcome.a.quests_d", { tag = st.tag ~= "" and st.tag or "LBDH" }) },
        { "package", A.L("welcome.a.crates"), A.L("welcome.a.crates_d") },
    }
    self:InvalidateLayout()
end

function PANEL:PerformLayout(w)
    if not self.rows or w < S(300) then return end
    local st = AV.State
    local gap = S(GAP)
    local hasCard = self.mode ~= nil
    local leftW = hasCard and math.floor((w - gap) * 0.54) or w
    local cardX, cardW = leftW + gap, w - leftW - gap
    self.leftW, self.cardX, self.cardW = leftW, cardX, cardW

    -- Colonne de gauche : l'intitulé puis une rangée par rappel. Largeur des pastilles alignée sur la plus grande.
    local chipW = S(44)
    for _, r in ipairs(self.rows) do chipW = math.max(chipW, UI.TextW(r[1], chipFont(r[2])) + S(18)) end
    self.chipW = chipW
    local eyebrowH = UI.LineH(UI.Font(11, 700)) + S(12)
    self.topH = eyebrowH + #self.rows * S(ROW_H)

    -- Carte Discord : textes coupés à sa largeur ; sa hauteur suit la colonne de gauche (au moins son contenu).
    if hasCard then
        local pad = S(CARD_PAD)
        local tw = cardW - pad * 2
        local titleF, textF = UI.Font(17, 700), UI.Font(13, 500)
        local mode = self.mode
        self.cTitle = mode == "linked" and A.L("welcome.d.linked") or mode == "join" and A.L("welcome.d.join")
            or A.L("welcome.d.link")
        local text = mode == "linked" and A.L("welcome.d.linked_text", { name = st.dname })
            or mode == "join" and A.L("welcome.d.join_text") or A.L("welcome.d.link_text")
        self.cTitleX = pad + S(44) + S(14)
        self.cText = UI.Wrap(text, textF, tw)
        local y = pad + S(44) + S(12)
        self.cTextY = y
        y = y + #self.cText * (UI.LineH(textF) + S(2))

        self.cSteps = nil
        if mode == "link" then
            self.cSteps = {}
            local stepF = UI.Font(13, 600)
            y = y + S(12)
            for i, key in ipairs({ "welcome.d.step1", "welcome.d.step2", "welcome.d.step3" }) do
                local lines = UI.Wrap(A.L(key), stepF, tw - S(34))
                self.cSteps[i] = { lines = lines, y = y }
                y = y + math.max(S(24), #lines * UI.LineH(stepF)) + S(4)
            end
            local n, pts, xp = linkGains(st)
            self.cGain = n > 0 and Limule.Plural("avantages.welcome.d.gain", n, { points = AV.Number(pts), xp = AV.Number(xp) })
                or nil
            if self.cGain then
                self.cGainLines = UI.Wrap(self.cGain, UI.Font(12, 600), tw - S(22))
                y = y + S(4)
                self.cGainY = y
                y = y + #self.cGainLines * UI.LineH(UI.Font(12, 600))
            end
        end

        -- Lié : où en sont les avantages du Discord (rejoindre, inviter, booster).
        self.cLinked = nil
        if mode == "linked" then
            self.cLinked = {}
            y = y + S(10)
            for _, q in ipairs(st.quests) do
                local t = AV.TYPE[q.kind]
                if t and t.link and #self.cLinked < 4 then
                    local status, col
                    if q.state == 1 then status, col = A.L("state.ready"), "accent"
                    elseif q.state >= 2 then status, col = A.L("state.claimed"), "ok"
                    elseif AV.HasBar(q) then status, col = AV.ProgressText(q), "text3"
                    else status, col = A.L("welcome.d.todo"), "text3" end
                    self.cLinked[#self.cLinked + 1] = { icon = t.icon, title = AV.Title(q), status = status, col = col, y = y }
                    y = y + S(32)
                end
            end
        end
        local natural = y + S(12) + S(34) + pad
        self.topH = math.max(self.topH, natural)

        local bx = cardX + cardW - pad
        for i = #self.cardBtns, 1, -1 do
            local b = self.cardBtns[i]
            bx = bx - b:GetWide()
            b:SetPos(bx, self.topH - pad - b:GetTall())
            bx = bx - S(8)
        end
    end

    -- Bandeau des avantages, sous les deux colonnes.
    local pad = S(CARD_PAD)
    local stripY = self.topH + gap
    self.stripY = stripY
    local headH = math.max(UI.LineH(UI.Font(15, 700)), self.cta:GetTall())
    self.stripHeadY = stripY + pad
    self.stripHeadH = headH
    local colGap = S(18)
    local colW = math.floor((w - pad * 2 - colGap * 2) / 3)
    self.colW, self.colGap = colW, colGap
    local textF = UI.Font(12, 500)
    local colY = stripY + pad + headH + S(14)
    local colH = 0
    for _, s in ipairs(self.steps) do
        s.lines = UI.Wrap(s[3], textF, colW - S(36) - S(12))
        colH = math.max(colH, UI.LineH(UI.Font(13, 700)) + S(2) + #s.lines * (UI.LineH(textF) + S(1)))
    end
    self.colY = colY
    local stripH = (colY - stripY) + math.max(colH, S(36)) + pad
    self.stripH = stripH
    self.cta:SetPos(w - pad - self.cta:GetWide(), math.Round(self.stripHeadY + (headH - self.cta:GetTall()) / 2))

    AV.SetHeight(self, stripY + stripH)
end

function PANEL:PaintLeft()
    local C, a = UI.Colors, AV.Accent()
    UI.Text(Limule.String.Upper(A.L("welcome.remember")), UI.Font(11, 700), 0, 0, AV.AccentText())
    local y0 = UI.LineH(UI.Font(11, 700)) + S(12)
    local rowH = S(ROW_H)
    local titleF, detailF = UI.Font(14, 700), UI.Font(12, 500)
    local chipH = S(28)
    for i, r in ipairs(self.rows) do
        local y = y0 + (i - 1) * rowH
        if i > 1 then
            surface.SetDrawColor(C.Line.r, C.Line.g, C.Line.b, 255)
            surface.DrawRect(0, y, self.leftW, 1)
        end
        local cy = y + rowH / 2
        -- Une touche : pleine, de l'accent ; une commande du chat : en creux, en chasse fixe.
        if r[2] then
            UI.Box(0, math.Round(cy - chipH / 2), self.chipW, chipH, UI.Mix(C.Surface2, a, 0.10), UI.Mix(C.Line, a, 0.45), S(6))
            UI.TextMid(r[1], chipFont(true), self.chipW / 2, cy, AV.AccentText(), TEXT_ALIGN_CENTER)
        else
            UI.RoundRect(0, math.Round(cy - chipH / 2), self.chipW, chipH, S(6), a)
            UI.TextMid(r[1], chipFont(false), self.chipW / 2, cy, C.OnAccent, TEXT_ALIGN_CENTER)
        end
        local tx = self.chipW + S(16)
        local maxW = self.leftW - tx
        local th, dh = UI.LineH(titleF), UI.LineH(detailF)
        local ty = math.Round(cy - (th + dh) / 2)
        UI.Text(UI.Ellipsis(r[3], titleF, maxW), titleF, tx, ty, C.Text)
        UI.Text(UI.Ellipsis(r[4], detailF, maxW), detailF, tx, ty + th, C.Text2)
    end
end

function PANEL:PaintCard()
    if not self.mode or not self.cText then return end
    local C = UI.Colors
    local x, w, h = self.cardX, self.cardW, self.topH
    local pad = S(CARD_PAD)
    local linked = self.mode == "linked"
    local tint = linked and C.Ok or DISCORD
    UI.Box(x, 0, w, h, UI.Mix(C.Surface1, tint, 0.10), UI.Mix(C.Line, tint, 0.55))

    local tile = S(44)
    UI.RoundRect(x + pad, pad, tile, tile, S(12), linked and UI.Mix(C.Surface2, C.Ok, 0.25) or DISCORD)
    UI.DrawIcon("discord-logo", x + pad + tile / 2, pad + tile / 2, 24, linked and C.Ok or color_white, "fill")
    if linked then
        -- petite coche sur le coin de la tuile
        local cx, cy = x + pad + tile - S(2), pad + tile - S(2)
        UI.Dot(cx, cy, S(18), C.Surface1)
        UI.Dot(cx, cy, S(14), C.Ok)
        UI.DrawIcon("check", cx, cy, 10, C.OnAccent, "bold")
    end

    local tx = x + self.cTitleX
    local eyebrowF, titleF = UI.Font(11, 700), UI.Font(17, 700)
    local eyebrow = Limule.String.Upper(A.L(linked and "welcome.d.eyebrow_ok" or "welcome.d.eyebrow"))
    local ty = pad + math.Round((tile - UI.LineH(eyebrowF) - UI.LineH(titleF)) / 2)
    UI.Text(eyebrow, eyebrowF, tx, ty, linked and C.Ok or UI.Mix(DISCORD, color_white, 0.35))
    UI.Text(UI.Ellipsis(self.cTitle, titleF, w - self.cTitleX - pad), titleF, tx, ty + UI.LineH(eyebrowF), C.Text)

    local textF = UI.Font(13, 500)
    local y = self.cTextY
    for _, l in ipairs(self.cText) do
        UI.Text(l, textF, x + pad, y, C.Text2)
        y = y + UI.LineH(textF) + S(2)
    end

    if self.cLinked then
        local rowF, stF = UI.Font(13, 600), UI.Font(12, 600)
        for i, r in ipairs(self.cLinked) do
            local cy = r.y + S(16)
            if i > 1 then
                surface.SetDrawColor(C.Line.r, C.Line.g, C.Line.b, 255)
                surface.DrawRect(x + pad, r.y, w - pad * 2, 1)
            end
            local col = r.col == "accent" and AV.AccentText() or r.col == "ok" and C.Ok or C.Text3
            UI.DrawIcon(r.col == "ok" and "check-circle" or r.icon, x + pad + S(9), cy, 16, r.col == "text3" and C.Text2 or col, "fill")
            local sw = UI.TextW(r.status, stF)
            UI.TextMid(r.status, stF, x + w - pad, cy, col, TEXT_ALIGN_RIGHT)
            UI.TextMid(UI.Ellipsis(r.title, rowF, w - pad * 2 - S(28) - sw - S(12)), rowF, x + pad + S(28), cy, C.Text)
        end
    end

    if self.cSteps then
        local stepF = UI.Font(13, 600)
        for i, s in ipairs(self.cSteps) do
            local lh = UI.LineH(stepF)
            local blockH = math.max(S(24), #s.lines * lh)
            local cy = s.y + blockH / 2
            UI.Dot(x + pad + S(12), cy, S(22), UI.Mix(C.Surface2, DISCORD, 0.35))
            UI.TextMid(tostring(i), UI.Font(12, 700), x + pad + S(12), cy, C.Text, TEXT_ALIGN_CENTER)
            local ly = math.Round(cy - #s.lines * lh / 2)
            for _, l in ipairs(s.lines) do
                UI.Text(l, stepF, x + pad + S(34), ly, C.Text)
                ly = ly + lh
            end
        end
        if self.cGainLines then
            local gF = UI.Font(12, 600)
            local gy = self.cGainY
            UI.DrawIcon("gift", x + pad + S(7), gy + UI.LineH(gF) / 2, 14, AV.AccentText(), "fill")
            for _, l in ipairs(self.cGainLines) do
                UI.Text(l, gF, x + pad + S(22), gy, AV.AccentText())
                gy = gy + UI.LineH(gF)
            end
        end
    end
end

function PANEL:PaintStrip(w)
    local C, a = UI.Colors, AV.Accent()
    local y, h, pad = self.stripY, self.stripH, S(CARD_PAD)
    UI.Box(0, y, w, h, C.Surface1, C.Line)

    local headF = UI.Font(15, 700)
    local cy = self.stripHeadY + self.stripHeadH / 2
    UI.DrawIcon("gift", pad + S(9), cy, 18, AV.AccentText(), "fill")
    UI.TextMid(A.L("welcome.a.title"), headF, pad + S(28), cy, C.Text)
    local tw = UI.TextW(A.L("welcome.a.title"), headF)
    local sub = A.L("welcome.a.sub")
    local subF = UI.Font(12, 500)
    local room = (self.cta:GetPos()) - S(16) - (pad + S(28) + tw + S(12))
    if room > S(80) then
        UI.TextMid(UI.Ellipsis(sub, subF, room), subF, pad + S(28) + tw + S(12), cy, C.Text3)
    end

    local titleF, textF = UI.Font(13, 700), UI.Font(12, 500)
    for i, s in ipairs(self.steps) do
        local x = pad + (i - 1) * (self.colW + self.colGap)
        local tile = S(36)
        UI.RoundRect(x, self.colY, tile, tile, S(10), UI.Mix(C.Surface2, a, 0.20))
        UI.DrawIcon(s[1], x + tile / 2, self.colY + tile / 2, 18, AV.AccentText(), "fill")
        local tx = x + tile + S(12)
        UI.Text(s[2], titleF, tx, self.colY, C.Text)
        local ly = self.colY + UI.LineH(titleF) + S(2)
        for _, l in ipairs(s.lines or {}) do
            UI.Text(l, textF, tx, ly, C.Text2)
            ly = ly + UI.LineH(textF) + S(1)
        end
    end
end

function PANEL:Paint(w, h)
    if not self.rows or not self.stripY then return end
    self:PaintLeft()
    self:PaintCard()
    self:PaintStrip(w)
end

vgui.Register("AvantagesWelcome", PANEL, "Panel")

AV.Pages.welcome = {
    Build = function(body, frame)
        local p = vgui.Create("AvantagesWelcome", body)
        p:Dock(TOP)
        p:Setup()
        frame.welcome = p
    end,
    -- Refaite quand ce qu'elle montre change : compte Discord, avantages à réclamer, gains de la liaison.
    Sig = function()
        local st = AV.State
        local ready = AV.Counts(st)
        local n, pts = linkGains(st)
        return table.concat({ discordMode(st) or "-", st.dname, tostring(st.member), ready, n, pts,
            AV.Catalog and AV.Catalog.pph or -1 }, "|")
    end,
}


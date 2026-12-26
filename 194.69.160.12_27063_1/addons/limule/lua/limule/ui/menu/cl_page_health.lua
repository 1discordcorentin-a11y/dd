-- oink.industries
-- lua source: addons/limule/lua/limule/ui/menu/cl_page_health.lua
--[[ Santé : deux anneaux de résumé (vérifications, conseils), puis à régler, erreurs Lua, conseils, vérifications
     qui passent. Rapport à copier pour le support. Maquette maquettes/limule_health.html, « R2 revu » (24/09) :
     trois niveaux affichés, erreur (rouge), warning (ambre, l'info y compte), OK (vert).
     OpenMenu("health", { focus = addonId }) : défile jusqu'au premier point de cet addon et le fait clignoter. ]]--

local UI = Limule.UI
local S = function(v) return UI.S(v) end
UI.Pages = UI.Pages or {}

local LEVEL_RANK = { bad = 1, warn = 2, info = 3 }

function UI.AddonName(data, id)
    if id == "limule" then return "LimuleLib" end
    for _, e in ipairs(data and data.addons or {}) do
        if e.id == id then return e.name end
    end
    return id
end

local function levelColor(level)
    local C = UI.Colors
    return (level == "bad" and C.Bad) or ((level == "warn" or level == "info") and C.Warn) or C.Ok
end

local function levelIcon(level)
    return (level == "bad" and "x-circle") or ((level == "warn" or level == "info") and "warning") or "check-circle"
end

-- === Bande de résumé : deux anneaux ============================================

local RING, RING_TH = 72, 7

--[[ Légende { { icon, style, color, n, word, key } } ; dessinée si doDraw. Chaque entrée qui a une clé est
     cliquable : sa zone va dans hits, et celle sous la souris (hot) s'éclaire. Renvoie la largeur. ]]--
local function legend(items, x, cy, a, doDraw, hits, hot)
    local C = UI.Colors
    local num, word = UI.Font(13, 700), UI.Font(13, 500)
    local x0 = x
    for i, it in ipairs(items) do
        if i > 1 then x = x + S(16) end
        local ix = x
        local lit = hot ~= nil and it[6] ~= nil and hot == it[6]
        if doDraw then UI.DrawIcon(it[1], x + S(8), cy, 16, UI.Alpha(it[3], a), it[2]) end
        x = x + S(16) + S(6)
        local n = tostring(it[4])
        if doDraw then UI.TextMid(n, num, x, cy, UI.Alpha(C.Text, a)) end
        x = x + UI.TextW(n, num) + S(5)
        if doDraw then UI.TextMid(it[5], word, x, cy, UI.Alpha(lit and C.Text or C.Text2, a)) end
        x = x + UI.TextW(it[5], word)
        if lit and doDraw then
            surface.SetDrawColor(C.Text2.r, C.Text2.g, C.Text2.b, a)
            surface.DrawRect(ix + S(22), cy + S(10), x - ix - S(22), 1)
        end
        if hits and it[6] then hits[#hits + 1] = { ix - S(4), cy - S(11), x + S(4), cy + S(11), it[6] } end
    end
    return x - x0
end

-- Un groupe : anneau, puis titre et légende. Renvoie sa largeur.
local function ringGroup(x, segs, center, title, items, a, doDraw, ringA, hits, hot)
    local C = UI.Colors
    local r = S(RING) / 2
    if doDraw then
        UI.Ring(x + r, r, r, S(RING_TH), segs, ringA)
        UI.TextMid(center, UI.Font(17, 700), x + r, r, UI.Alpha(C.Text, a), TEXT_ALIGN_CENTER)
    end
    local tx = x + S(RING) + S(18)
    local titleFont = UI.Font(15, 700)
    local th = UI.LineH(titleFont)
    local top = math.Round((S(RING) - th - S(8) - S(18)) / 2)
    if doDraw then draw.SimpleText(title, titleFont, tx, top, UI.Alpha(C.Text, a)) end
    local lw = legend(items, tx, top + th + S(8) + S(9), a, doDraw, hits, hot)
    return S(RING) + S(18) + math.max(UI.TextW(title, titleFont), lw)
end

--[[ Bande de résumé. Un clic sur une entrée de légende (« 3 erreurs », « 1 recommandé »…) appelle
     onPick(key) : la page défile jusqu'à la section. Seules les entrées non nulles qui ont une section sont
     cliquables (les modules installés ne sont listés nulle part). ]]--
local function summaryBand(parent, health, onPick)
    local C = UI.Colors
    local ok, bad, warn = 0, 0, 0
    for _, c in ipairs(health.checks) do
        if c.level == "ok" then ok = ok + 1 elseif c.level == "bad" then bad = bad + 1 else warn = warn + 1 end
    end
    local ts = health.tipStats or { installed = 0, recommended = 0, optional = 0 }
    local tipTotal = ts.installed + ts.recommended + ts.optional
    local function key(n, k) return n > 0 and k or nil end
    local checkItems = {
        { "x-circle", "fill", C.Bad, bad, UI.Plural("health.lg_errors", bad), key(bad, "bad") },
        { "warning", "fill", C.Warn, warn, UI.Plural("health.lg_warnings", warn), key(warn, "warn") },
        { "check-circle", "fill", C.Ok, ok, UI.T("health.lg_ok"), key(ok, "ok") },
    }
    local tipItems = {
        { "check-circle", "fill", C.Ok, ts.installed, UI.Plural("health.lg_installed", ts.installed) },
        { "star", "fill", C.Warn, ts.recommended, UI.Plural("health.lg_recommended", ts.recommended), key(ts.recommended, "tips") },
        { "circle-dashed", nil, C.Text3, ts.optional, UI.Plural("health.lg_optional", ts.optional), key(ts.optional, "tips") },
    }
    local band = vgui.Create("Panel", parent)
    band:Dock(TOP)
    band:SetTall(S(RING) + S(24) + 1)
    band:DockMargin(0, 0, 0, S(28))
    band.hits = {}
    -- Entrée sous la souris (d'après les zones de la dernière image).
    function band:HotKey()
        if not self:IsHovered() then return nil end
        local mx, my = self:CursorPos()
        for _, z in ipairs(self.hits) do
            if mx >= z[1] and mx <= z[3] and my >= z[2] and my <= z[4] then return z[5] end
        end
    end
    function band:Think()
        local hot = self:HotKey()
        if hot ~= self.lastHot then
            self.lastHot = hot
            self:SetCursor(hot and "hand" or "arrow")
        end
    end
    function band:OnMousePressed(code)
        local hot = code == MOUSE_LEFT and self:HotKey()
        if hot and onPick then onPick(hot) end
    end
    band.Paint = function(self, w, h)
        local a = 255
        -- Les anneaux sont des maillages : ils ignorent le fondu des panneaux, on le leur passe.
        local ringA = UI.PanelAlpha(self)
        local hot = self.lastHot
        local hits = {}
        local x = 0
        x = x + ringGroup(x, { { C.Ok, ok }, { C.Bad, bad }, { C.Warn, warn } }, ok .. "/" .. #health.checks,
            UI.T("health.ring_checks"), checkItems, a, true, ringA, hits, hot)
        if tipTotal > 0 then
            ringGroup(x + S(36), { { C.Ok, ts.installed }, { C.Warn, ts.recommended }, { C.Surface3, ts.optional } },
                ts.installed .. "/" .. tipTotal, UI.T("health.ring_tips"), tipItems, a, true, ringA, hits, hot)
        end
        self.hits = hits
        surface.SetDrawColor(C.Line.r, C.Line.g, C.Line.b, 255)
        surface.DrawRect(0, h - 1, w, 1)
    end
    return band
end

-- Rapport texte (versions, addons, vérifications, erreurs) pour le support.
function UI.BuildReport(data)
    local lines = {}
    local function add(s) lines[#lines + 1] = s end
    local lib = data.lib or {}
    add("LimuleLib " .. tostring(lib.version) .. " | " .. tostring(lib.server) .. " | " .. tostring(lib.map))
    add("DB: " .. tostring(lib.backend) .. " " .. tostring(lib.sqlite or "") .. " | admin mod: " .. tostring(lib.adminMod or "none")
        .. " | lang: " .. tostring(lib.svLang) .. " | dev: " .. tostring(lib.dev) .. " | " .. os.date("%Y-%m-%d %H:%M", data.now or os.time()))
    if lib.bootError then add("BOOT ERROR: " .. lib.bootError) end
    add("")
    add("Addons:")
    for _, e in ipairs(data.addons or {}) do
        add(string.format("  %-24s %-10s %s%s", e.name, tostring(e.version), tostring(e.state), e.reason and (" - " .. e.reason) or ""))
    end
    add("")
    add("Checks:")
    for _, c in ipairs(data.health and data.health.checks or {}) do
        add(string.format("  [%s] %s: %s%s%s", string.upper(c.level), UI.AddonName(data, c.addon), c.title,
            c.detail and (" - " .. c.detail) or "", c.at and os.date(" (%H:%M)", c.at) or ""))
    end
    local errors = data.health and data.health.errors or {}
    if #errors > 0 then
        add("")
        add("Lua errors:")
        for _, g in ipairs(errors) do
            add(string.format("  x%d [%s] %s", g.count, string.upper(g.realm), g.msg))
            if g.stack and g.stack ~= "" then add(g.stack) end
        end
    end
    return table.concat(lines, "\n")
end

-- « · vérifié à 14:32 » pour le résultat d'une sonde, sinon rien.
local function checkedAt(c)
    if not c.at then return "" end
    return "  ·  " .. UI.T("health.checked_at", { time = UI.When(c.at) })
end

-- Ligne « à régler » : point, titre + addon, détail, à faire.
local function issueRow(parent, c, data)
    local row = vgui.Create("Panel", parent)
    row:Dock(TOP)
    local titleFont, smallFont, textFont = UI.Font(14, 700), UI.Font(12, 600), UI.Font(13, 500)
    local addonName = UI.AddonName(data, c.addon) .. checkedAt(c)
    function row:PerformLayout(w)
        local x = S(16) + S(10) + S(14)
        local tw = w - x - S(16)
        if tw < S(40) then return end
        self.detail = c.detail and UI.Wrap(c.detail, textFont, tw) or {}
        self.fix = (c.fix and c.level ~= "ok") and UI.Wrap(UI.T("health.todo_label") .. " " .. c.fix, smallFont, tw) or {}
        local h = S(16) + UI.LineH(titleFont)
        if #self.detail > 0 then h = h + S(4) + #self.detail * (UI.LineH(textFont) + S(2)) end
        if #self.fix > 0 then h = h + S(8) + #self.fix * (UI.LineH(smallFont) + S(2)) end
        h = h + S(16)
        if self:GetTall() ~= h then self:SetTall(h) end
    end
    function row:Paint(w, h)
        local C = UI.Colors
        -- Clignotement court ; en retrait d'un pixel pour ne pas recouvrir le cadre de la liste (il disparaissait
        -- sur la première ligne puis revenait d'un coup).
        local flash = math.Clamp(((self.flashUntil or 0) - RealTime()) / 0.5, 0, 1)
        if flash > 0 then
            UI.RoundRect(1, 1, w - 2, h - 2, math.max(UI.R() - 1, 0), UI.Mix(C.Surface1, levelColor(c.level), 0.12 * flash))
            -- Première ligne : on repasse le trait du haut du cadre par-dessus, au cas où.
            local _, ry = self:GetPos()
            if ry <= 0 then
                surface.SetDrawColor(C.Line.r, C.Line.g, C.Line.b, 255)
                surface.DrawRect(UI.R(), 0, w - UI.R() * 2, 1)
            end
        end
        UI.DrawIcon(levelIcon(c.level), S(16) + S(8), S(16) + S(10), 16, levelColor(c.level), "fill")
        local x, y = S(16) + S(24), S(16)
        draw.SimpleText(c.title, titleFont, x, y, C.Text)
        draw.SimpleText(addonName, smallFont, x + UI.TextW(c.title, titleFont) + S(10), y + S(2), C.Text3)
        y = y + UI.LineH(titleFont)
        if self.detail and #self.detail > 0 then
            y = y + S(4)
            for _, l in ipairs(self.detail) do
                draw.SimpleText(l, textFont, x, y, C.Text2)
                y = y + UI.LineH(textFont) + S(2)
            end
        end
        if self.fix and #self.fix > 0 then
            y = y + S(8)
            for _, l in ipairs(self.fix) do
                draw.SimpleText(l, smallFont, x, y, C.Text3)
                y = y + UI.LineH(smallFont) + S(2)
            end
        end
    end
    return row
end

-- Groupe d'erreurs : compteur, SV/CL, message ; clic = trace dépliée (animée).
local function errorRow(parent, g, data)
    local row = vgui.Create("Panel", parent)
    row:Dock(TOP)
    local head = vgui.Create("DButton", row)
    head:SetText("")
    head:Dock(TOP)
    head:SetTall(S(68))
    head.LimuleErrorRow = true -- repère pour les tests (plutôt que sa hauteur)
    local body = vgui.Create("LimuleUICollapse", row)
    body:Dock(TOP)
    body:SetOpen(false, true)

    -- Déplié : un bloc de code (message complet, puis la trace), et un bouton pour tout copier.
    local code = vgui.Create("Panel", body.content)
    code:Dock(TOP)
    code:DockMargin(S(16), S(2), S(16), S(16))
    code:DockPadding(S(14), S(12), S(48), S(12))
    code.Paint = function(_, w, h) UI.Box(0, 0, w, h, UI.Colors.Bg, UI.Colors.Line) end
    local msg = vgui.Create("LimuleUIText", code)
    msg:Dock(TOP)
    msg:SetFontSpec(12, 500, true)
    msg:SetText(g.msg)
    msg:SetColor(UI.Colors.Text)
    if g.stack ~= "" then
        local trace = vgui.Create("LimuleUIText", code)
        trace:Dock(TOP)
        trace:DockMargin(0, S(10), 0, 0)
        trace:SetFontSpec(12, 400, true)
        trace:SetText(g.stack)
        trace:SetColor(UI.Colors.Text2)
    end
    local copy = vgui.Create("LimuleUIIconButton", code)
    copy:SetIcon("copy", 15)
    copy:SetSize(S(28), S(28))
    copy:SetTip(UI.T("health.copy_error"))
    copy.DoClick = function()
        SetClipboardText(g.msg .. (g.stack ~= "" and ("\n" .. g.stack) or ""))
        Limule.Notify.Show(UI.T("health.error_copied"), Limule.NOTIFY.SUCCESS, 3)
    end
    code.PerformLayout = function(s, w)
        copy:SetPos(w - S(8) - copy:GetWide(), S(8))
        local h = UI.VisibleHeight(s)
        if s:GetTall() ~= h then s:SetTall(h) end
    end
    row.PerformLayout = function(r)
        local h = UI.VisibleHeight(r)
        if r:GetTall() ~= h then r:SetTall(h) end
    end

    local mono, small = UI.Font(12, 500, { mono = true }), UI.Font(12, 500)
    local when = UI.T("health.first_last", { first = UI.When(g.first), last = UI.When(g.last) })
    local sub = UI.AddonName(data, g.addon) .. "    " .. when
    if (g.nplayers or 0) > 0 then sub = sub .. "    " .. UI.Plural("health.players", g.nplayers) end

    head.Paint = function(s, w, h)
        local C = UI.Colors
        local hov = UI.Anim(s, "h", s:IsHovered() and 1 or 0, 18)
        if hov > 0 then UI.Rect(1, 1, w - 2, h - 1, UI.Alpha(C.Surface2, 255 * hov)) end
        local y1 = S(24)
        local x = S(16)
        UI.TextMid("×" .. g.count, mono, x, y1, C.Text)
        x = x + S(42)
        local realmCol = g.realm == "cl" and C.Warn or C.Info
        local rw = UI.TextW(string.upper(g.realm), mono) + S(10)
        UI.Box(x, y1 - S(9), rw, S(18), UI.Mix(C.Surface1, realmCol, 0.14), nil, S(3))
        UI.TextMid(string.upper(g.realm), mono, x + rw / 2, y1, realmCol, TEXT_ALIGN_CENTER)
        x = x + rw + S(10)
        UI.TextMidFit(s, g.msg, mono, x, y1, w - x - S(50), C.Text)
        draw.SimpleText(sub, small, S(16), S(48), C.Text3, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local open = UI.Anim(s, "o", body.open and 1 or 0, 16)
        UI.DrawIcon(open > 0.5 and "caret-up" or "caret-down", w - S(26), y1, 14, UI.LerpColor(UI.PC(s, "c"), hov, C.Text3, C.Text))
        return true
    end
    head.DoClick = function()
        UI.Sound(body.open and "collapse" or "expand")
        body:SetOpen(not body.open)
    end
    return row
end

local function tipCard(parent, tip)
    local card = vgui.Create("Panel", parent)
    card:SetTall(S(150))
    local btn = vgui.Create("LimuleUIButton", card)
    btn:SetSmall(true)
    btn:SetLabel(UI.T("health.module_page"))
    btn:SetIcon("arrow-square-out", true)
    btn:SetVisible(tip.url ~= nil)
    btn.DoClick = function() gui.OpenURL(tip.url) end
    card.PerformLayout = function(c, w, h) btn:SetPos(w - S(16) - btn:GetWide(), h - S(12) - btn:GetTall()) end
    card.Paint = function(_, w, h)
        local C = UI.Colors
        UI.Box(0, 0, w, h, C.Surface1, C.Line)
        local pad = S(16)
        draw.SimpleText(tip.name, UI.Font(16, 700), pad, pad, C.Text)
        UI.DrawState(tip.level == "optional" and UI.T("health.optional") or UI.T("health.recommended"), w - pad, pad + S(9),
            tip.level == "optional" and "ok" or "info", true)
        if tip.desc then
            local font = UI.Font(13, 500)
            local lines = UI.Wrap(tip.desc, font, w - pad * 2)
            local lh = UI.LineH(font) + S(3)
            for i = 1, math.min(#lines, 3) do
                local l = lines[i]
                if i == 3 and #lines > 3 then l = UI.Ellipsis(l .. " …", font, w - pad * 2) end
                draw.SimpleText(l, font, pad, pad + S(32) + (i - 1) * lh, C.Text2)
            end
            -- Plus de 3 lignes : la description complète au survol.
            if #lines > 3 then UI.TipZone(card, pad, pad + S(32), w - pad * 2, 3 * lh, tip.desc) end
        end
        surface.SetDrawColor(C.Line.r, C.Line.g, C.Line.b, 255)
        surface.DrawRect(pad, h - S(52), w - pad * 2, 1)
        local names = table.concat(tip.addons or {}, ", ")
        local small = UI.Font(12, 500)
        UI.DrawFit(card, UI.T("health.useful_for", { names = names }), small, pad, h - S(12) - btn:GetTall() / 2,
            w - pad * 3 - btn:GetWide(), C.Text3, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    return card
end

local function passRow(parent, c, data)
    local row = vgui.Create("Panel", parent)
    row:Dock(TOP)
    row:SetTall(S(42))
    local name = UI.AddonName(data, c.addon) .. checkedAt(c)
    row.Paint = function(_, w, h)
        local C = UI.Colors
        UI.DrawIcon("check-circle", S(26), h / 2, 16, levelColor(c.level), "fill")
        local font = UI.Font(13, 500)
        local nameW = UI.TextW(name, UI.Font(12, 500))
        local title = c.title .. (c.detail and ("  ·  " .. c.detail) or "")
        UI.DrawFit(row, title, font, S(46), h / 2, w - S(56) - nameW - S(24), C.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(name, UI.Font(12, 500), w - S(16), h / 2, C.Text3, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    return row
end

UI.Pages.health = {
    order = 2, icon = "heartbeat", staff = true, live = true, needsData = true,
    badge = function(data) return UI.IssueCount(data) end, badgeColor = "warn",
    Build = function(page, root, arg)
        local data = root.data
        local health = data and data.health
        local rerun
        UI.PageTop(page, root, {
            title = UI.T("nav.health"),
            sub = health and UI.T("health.sub", { time = os.date("%H:%M", health.at or os.time()) }) or UI.T("loading"),
            right = function(top)
                local copy = vgui.Create("LimuleUIButton", top)
                copy:SetLabel(UI.T("health.copy"))
                copy:SetIcon("copy")
                copy:Dock(RIGHT)
                copy:DockMargin(S(8), S(25), 0, S(25))
                copy:SetEnabled(data ~= nil)
                copy.DoClick = function()
                    SetClipboardText(UI.BuildReport(root.data))
                    Limule.Notify.Show(UI.T("health.copied"), Limule.NOTIFY.SUCCESS, 3)
                end
                rerun = vgui.Create("LimuleUIButton", top)
                rerun:SetVariant("ghost")
                rerun:SetLabel(UI.T("health.rerun"))
                rerun:SetIcon("arrow-clockwise")
                rerun:Dock(RIGHT)
                rerun:DockMargin(S(8), S(25), 0, S(25))
                -- Les sondes en ligne repassent d'abord : le serveur répond quand elles ont fini (10 s au plus),
                -- et la page reconstruite à l'arrivée remet le bouton au repos.
                UI.BusyUntilData(rerun, UI.T("checking"), 12, function() Limule.Dash.Ask("probe") end)
            end,
        })
        local body, scroll = UI.PageBody(page)
        if not health then
            UI.Loading(body)
            return
        end

        -- Défile jusqu'à pnl (en haut de la zone, avec un peu d'air) ; flash = le fait clignoter.
        local function scrollTo(pnl, flash)
            if not IsValid(pnl) or not IsValid(scroll) then return end
            local _, ry = pnl:LocalToScreen(0, 0)
            local _, cy = scroll:GetCanvas():LocalToScreen(0, 0)
            scroll:GetVBar():AnimateTo(math.max(ry - cy - S(16), 0), 0.4, 0, 0.3)
            if flash then pnl.flashUntil = RealTime() + 0.8 end
        end
        -- Cibles des entrées de la légende, remplies en construisant les sections plus bas.
        local targets = {}
        summaryBand(body, health, function(key)
            local t = targets[key]
            if not t then return end
            if t.open then t.open() end
            scrollTo(t.pnl, t.flash)
        end)
        local focus = arg and arg.focus
        local focusRow

        -- À régler
        local todo = {}
        for _, c in ipairs(health.checks) do
            if LEVEL_RANK[c.level] then todo[#todo + 1] = c end
        end
        table.sort(todo, function(a, b)
            if LEVEL_RANK[a.level] ~= LEVEL_RANK[b.level] then return LEVEL_RANK[a.level] < LEVEL_RANK[b.level] end
            return a.title < b.title
        end)
        local sec = UI.Section(body, UI.T("health.todo"), #todo)
        if #todo == 0 then
            UI.Empty(sec, UI.T("health.none_todo"), "check-circle")
        else
            local surf = vgui.Create("LimuleUISurface", sec)
            surf:Dock(TOP)
            for _, c in ipairs(todo) do
                local row = issueRow(surf, c, data)
                if focus and not focusRow and (c.addon == focus or c.about == focus) then focusRow = row end
                -- Premier point de chaque niveau : où mènent « erreurs » et « warnings » de la légende.
                local k = c.level == "bad" and "bad" or "warn"
                if not targets[k] then targets[k] = { pnl = row, flash = true } end
            end
        end
        page.focusRow = focusRow
        -- Arrivée depuis une carte de l'accueil : on descend jusqu'au point, une seule fois (pas à chaque rafraîchissement).
        if focusRow and not page.focusDone then
            page.focusDone = true
            timer.Simple(0.05, function() scrollTo(focusRow, true) end)
        end

        -- Erreurs Lua
        local errSec, errHdr = UI.Section(body, UI.T("health.errors"),
            #health.errors > 0 and UI.T("health.errors_n", { n = #health.errors }) or nil)
        if #health.errors == 0 then
            UI.Empty(errSec, UI.T("health.no_errors"))
        else
            errHdr:AddRight(UI.LinkButton(nil, UI.T("health.clear"), function() Limule.Dash.Ask("clear") end))
            local surf = vgui.Create("LimuleUISurface", errSec)
            surf:Dock(TOP)
            for _, g in ipairs(health.errors) do errorRow(surf, g, data) end
        end

        -- Conseils
        if #health.tips > 0 then
            local tipSec = UI.Section(body, UI.T("health.tips"), #health.tips)
            targets.tips = { pnl = tipSec }
            local grid = vgui.Create("LimuleUIGrid", tipSec)
            grid:Dock(TOP)
            grid:SetColumns(2)
            for _, tip in ipairs(health.tips) do tipCard(grid, tip) end
        end

        -- Vérifications qui passent (repliées)
        local passed = {}
        for _, c in ipairs(health.checks) do if c.level == "ok" then passed[#passed + 1] = c end end
        if #passed > 0 then
            local passSec, passHdr = UI.Section(body, UI.T("health.passed"), #passed, 0)
            local fold = vgui.Create("LimuleUICollapse", passSec)
            fold:Dock(TOP)
            fold:SetOpen(page.showPassed == true, true)
            local link
            link = UI.LinkButton(nil, page.showPassed and UI.T("health.hide") or UI.T("health.show"), function()
                page.showPassed = not fold.open
                UI.Sound(page.showPassed and "expand" or "collapse")
                fold:SetOpen(page.showPassed)
                link:SetLabel(page.showPassed and UI.T("health.hide") or UI.T("health.show"))
            end)
            passHdr:AddRight(link)
            -- « OK » dans la légende : déplie la section et y descend.
            targets.ok = { pnl = passSec, open = function()
                if fold.open then return end
                page.showPassed = true
                fold:SetOpen(true)
                link:SetLabel(UI.T("health.hide"))
            end }
            local surf = vgui.Create("LimuleUISurface", fold.content)
            surf:Dock(TOP)
            for _, c in ipairs(passed) do passRow(surf, c, data) end
        end
    end,
}


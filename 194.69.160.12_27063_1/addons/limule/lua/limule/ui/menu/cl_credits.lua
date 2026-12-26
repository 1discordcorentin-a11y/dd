-- oink.industries
-- lua source: addons/limule/lua/limule/ui/menu/cl_credits.lua
--[[ Crédits (Préférences, tout en bas) : un tiroir à droite (UI.OpenDrawer) avec le logo, l'auteur, les testeurs,
     les ressources incluses dans la lib (Limule.Credits.Lib) et les addons du serveur (Limule.Credits.Addons).
     Une carte ouvre la page du projet ; « Générique » fait défiler le tout. UI.OpenCredits() l'ouvre d'ailleurs. ]]--

local UI = Limule.UI
local S = function(v) return UI.S(v) end
local Cr = Limule.Credits

local SIDE = 18      -- marge du contenu dans le tiroir
local ROLL_SPEED = 34 -- générique : px/s à 1080p

-- Chaque bloc apparaît à son tour à l'ouverture (fondu, i-ème après i × 50 ms).
local function appear(pnl, i)
    UI.Play(pnl, "in", 0.35, 0.08 + i * 0.05)
    pnl:SetAlpha(0)
    local think = pnl.Think
    pnl.Think = function(s)
        if think then think(s) end
        if s.appeared then return end
        local t = UI.Progress(s, "in")
        s:SetAlpha(255 * t)
        if t >= 1 then s.appeared = true end
    end
    return pnl
end

-- Texte en capitales espacées (titres de blocs), centré sur cx.
local function drawSpaced(text, font, cx, y, col)
    text = Limule.String.Upper(text)
    surface.SetFont(font)
    local chars, widths, total = {}, {}, 0
    local gap = S(2)
    for ch in string.gmatch(text, utf8.charpattern) do
        local w = surface.GetTextSize(ch)
        chars[#chars + 1], widths[#widths + 1] = ch, w
        total = total + w
    end
    total = total + gap * math.max(#chars - 1, 0)
    local x = math.Round(cx - total / 2)
    for i, ch in ipairs(chars) do
        draw.SimpleText(ch, font, x, y, col)
        x = x + widths[i] + gap
    end
end

local function block(parent, h, top)
    local p = vgui.Create("Panel", parent)
    p:Dock(TOP)
    p:SetTall(S(h))
    p:DockMargin(S(SIDE), S(top or 0), S(SIDE), 0)
    return p
end

local function label(parent, text, top)
    local p = block(parent, 26, top)
    p.Paint = function(_, w) drawSpaced(text, UI.Font(11, 500, { mono = true }), w / 2, S(4), UI.Colors.Text3) end
    return p
end

-- === En-tête : logo, nom, version ==============================================

local function hero(parent)
    local p = block(parent, 168, 4)
    p.Paint = function(_, w)
        local C = UI.Colors
        local cx = w / 2
        UI.DrawLogo(cx, S(38), S(64), S(64))
        local font = UI.Font(30, 700)
        local a, b = "Limule", "Lib"
        local wa, wb = UI.TextW(a, font), UI.TextW(b, font)
        local x = math.Round(cx - (wa + wb) / 2)
        draw.SimpleText(a, font, x, S(98), C.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(b, font, x + wa, S(98), C.AccentText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local mono = UI.Font(12, 500, { mono = true })
        local ver = UI.T("credits.version", { v = Limule.Version })
        local vw, vh = UI.TextW(ver, mono) + S(20), S(24)
        UI.Box(math.Round(cx - vw / 2), S(128), vw, vh, C.Bg, C.Line, vh / 2)
        UI.TextMid(ver, mono, cx, S(128) + vh / 2, C.Text2, TEXT_ALIGN_CENTER)
    end
    return p
end

-- Noms centrés, repliés sur plusieurs lignes s'il le faut.
local function names(parent, list, size, top)
    local p = block(parent, 30, top)
    local font = UI.Font(size, size >= 22 and 700 or 600)
    p.PerformLayout = function(s, w)
        local lines, line, lw = {}, {}, 0
        local gap = S(22)
        for _, n in ipairs(list) do
            local nw = UI.TextW(n, font)
            if #line > 0 and lw + gap + nw > w then
                lines[#lines + 1] = { items = line, w = lw }
                line, lw = {}, 0
            end
            lw = lw + (#line > 0 and gap or 0) + nw
            line[#line + 1] = { text = n, w = nw }
        end
        if #line > 0 then lines[#lines + 1] = { items = line, w = lw } end
        s.lines = lines
        local h = math.max(#lines, 1) * (UI.LineH(font) + S(4))
        if s:GetTall() ~= h then s:SetTall(h) end
    end
    p.Paint = function(s, w)
        local y = 0
        for _, l in ipairs(s.lines or {}) do
            local x = math.Round((w - l.w) / 2)
            for _, it in ipairs(l.items) do
                draw.SimpleText(it.text, font, x, y, UI.Colors.Text)
                x = x + it.w + S(22)
            end
            y = y + UI.LineH(font) + S(4)
        end
    end
    return p
end

-- === Cartes ===================================================================

local BARS = { 0.4, 0.8, 0.55, 0.95, 0.35 }

-- Échantillon dans le carré de gauche (x, y : coin du carré, s : son côté).
local function drawSample(card, kind, x, y, s)
    local C = UI.Colors
    local cx, cy = x + s / 2, y + s / 2
    if kind == "paint" then
        local w, h = S(30), S(20)
        local rx, ry = math.Round(cx - w / 2), math.Round(cy - h / 2)
        UI.MaskBegin(rx, ry, w, h, S(6))
        UI.HGradient(rx, ry, w, h, C.Accent, C.Info)
        UI.MaskEnd()
    elseif kind == "icon" then
        UI.DrawIcon("house", cx, cy, 24, C.AccentText)
    elseif kind == "text" then
        UI.TextMid("Aa", UI.Font(20, 700), cx, cy, C.Text, TEXT_ALIGN_CENTER)
    elseif kind == "mono" then
        UI.TextMid("{ }", UI.Font(15, 500, { mono = true }), cx, cy, C.AccentText, TEXT_ALIGN_CENTER)
    elseif kind == "sound" then
        local bw, gap, full = S(3), S(3), S(24)
        local total = #BARS * bw + (#BARS - 1) * gap
        local playing = (card.playUntil or 0) > RealTime()
        for i, f in ipairs(BARS) do
            if playing then f = f * (0.45 + 0.55 * math.abs(math.sin(RealTime() * 14 + i * 1.3))) end
            local bh = math.max(math.Round(full * f), S(3))
            UI.RoundRect(math.Round(cx - total / 2 + (i - 1) * (bw + gap)), math.Round(cy - bh / 2), bw, bh,
                math.floor(bw / 2), C.Accent)
        end
    else
        UI.DrawIcon(isstring(kind) and kind or "puzzle-piece", cx, cy, 22, C.AccentText)
    end
end

--[[ Carte : échantillon, nom, rôle, auteur et licence ; clic : la page du projet (si url).
     e = { name, role, author, license, url, sample } ; sub = ligne sous le nom à la place du rôle. ]]--
local function card(parent, e, top, sub)
    local c = vgui.Create("DButton", parent)
    c:SetText("")
    c:Dock(TOP)
    c:DockMargin(S(SIDE), S(top or 10), S(SIDE), 0)
    c:SetTall(S(e.license and 80 or 64))
    c:SetCursor(e.url and "hand" or "arrow")
    c.LimuleTip = e.url
    local name, role = Limule.Text(e.name) or "", sub or Limule.Text(e.role)
    local sq = S(48)

    local function inSample(mx, my)
        local h = c:GetTall()
        local y = math.Round((h - sq) / 2)
        return mx >= S(14) and mx < S(14) + sq and my >= y and my < y + sq
    end

    c.DoClick = function()
        local mx, my = c:CursorPos()
        if e.sample == "sound" and inSample(mx, my) then
            c.playUntil = RealTime() + 0.6
            return UI.Sound("success", nil, true)
        end
        if not e.url then return end
        UI.Sound("click")
        gui.OpenURL(e.url)
    end

    c.Paint = function(s, w, h)
        local C = UI.Colors
        local hov = UI.Anim(s, "h", s:IsHovered() and e.url and 1 or 0, 16)
        UI.Box(0, 0, w, h, C.Surface1, UI.LerpColor(UI.PC(s, "b"), hov, C.Line, C.Line2))
        local y0 = math.Round((h - sq) / 2)
        UI.Box(S(14), y0, sq, sq, C.Surface2)
        drawSample(s, e.sample or e.icon, S(14), y0, sq)
        if e.sample == "sound" then UI.TipZone(s, S(14), y0, sq, sq, UI.T("credits.listen")) end

        local x = S(14) + sq + S(14)
        local right = w - (e.url and S(44) or S(16))
        local nameF, roleF, mono = UI.Font(15, 700), UI.Font(13, 500), UI.Font(11, 500, { mono = true })
        local chipH = S(18)
        local metaH = (e.author or e.license) and chipH or 0
        local contentH = UI.LineH(nameF) + (role and S(2) + UI.LineH(roleF) or 0) + (metaH > 0 and S(6) + metaH or 0)
        local y = math.Round((h - contentH) / 2)
        UI.DrawFit(s, name, nameF, x, y, right - x, C.Text)
        y = y + UI.LineH(nameF)
        if role then
            y = y + S(2)
            UI.DrawFit(s, role, roleF, x, y, right - x, C.Text2)
            y = y + UI.LineH(roleF)
        end
        if metaH > 0 then
            y = y + S(6)
            local lic = e.license and Limule.Text(e.license)
            local chipW = lic and UI.TextW(lic, mono) + S(12) or 0
            local mx = x
            if e.author then
                local aw = right - x - (lic and chipW + S(8) or 0)
                UI.DrawFit(s, Limule.Text(e.author), mono, mx, y + chipH / 2, aw, C.Text3, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                mx = mx + math.min(UI.TextW(Limule.Text(e.author), mono), aw) + S(8)
            end
            if lic then
                UI.Box(mx, y, chipW, chipH, C.Surface1, C.Line, S(4))
                UI.TextMid(lic, mono, mx + chipW / 2, y + chipH / 2, C.Text3, TEXT_ALIGN_CENTER)
            end
        end
        if e.url then
            UI.DrawIcon("arrow-square-out", w - S(24), h / 2, 16, UI.LerpColor(UI.PC(s, "i"), hov, C.Text3, C.Text))
        end
    end
    return c
end

-- === Tiroir ===================================================================

-- Particules menthe qui montent lentement (graine fixe : le même ciel à chaque ouverture).
local SPECKS = {}
do
    local seed = 7
    local function rnd() seed = (seed * 16807) % 2147483647 return seed / 2147483647 end
    for i = 1, 46 do
        SPECKS[i] = { x = rnd(), y = rnd(), v = 0.12 + rnd() * 0.35, s = 1 + math.floor(rnd() * 2), a = 20 + rnd() * 70 }
    end
end

local function paintBack(dr, w, h)
    local C = UI.Colors
    -- Lueur derrière le logo : celle de la lib (UI.PaintGlow), comme les bannières.
    UI.PaintGlow(w / 2, S(96), S(220), S(180), C.Accent, UI.PanelAlpha(dr))
    local t = RealTime() * 60
    for _, p in ipairs(SPECKS) do
        local y = (p.y * h - t * p.v * UI.S(1)) % (h + S(8)) - S(4)
        surface.SetDrawColor(C.Accent.r, C.Accent.g, C.Accent.b, p.a)
        surface.DrawRect(math.Round(p.x * w), math.Round(y), S(p.s), S(p.s))
    end
end

-- Générique : le contenu défile seul ; la molette ou la barre l'arrêtent.
local function rollButton(bar, dr)
    local btn = vgui.Create("LimuleUIButton")
    btn:SetVariant("ghost")
    btn:SetSmall(true)
    local function refresh()
        btn:SetLabel(UI.T(dr.rolling and "credits.stop" or "credits.roll"))
        btn:SetIcon(dr.rolling and "stop" or "play")
        bar:InvalidateLayout()
    end
    function dr:SetRolling(on)
        self.rolling = on and true or nil
        if on then
            self.rollPos = 0
            self.body:GetVBar():SetScroll(0)
        end
        refresh()
    end
    btn.DoClick = function() dr:SetRolling(not dr.rolling) end
    refresh()
    bar:Add(btn)

    local think = dr.body.Think
    dr.body.Think = function(s)
        if think then think(s) end
        if not dr.rolling then return end
        local vbar = s:GetVBar()
        if math.abs(vbar:GetScroll() - dr.rollPos) > S(6) then return dr:SetRolling(false) end -- le joueur a défilé
        dr.rollPos = dr.rollPos + S(ROLL_SPEED) * RealFrameTime()
        local max = vbar.CanvasSize or 0
        if dr.rollPos >= max then
            dr.rollPos = max
            vbar:SetScroll(max)
            return dr:SetRolling(false)
        end
        vbar:SetScroll(dr.rollPos)
    end
end

local function build(body, dr)
    local n = 0
    local function nxt() n = n + 1 return n end

    appear(hero(body), nxt())

    local lib = Cr.Lib
    appear(label(body, UI.T("credits.made_by"), 14), nxt())
    appear(names(body, { lib.by }, 24, 2), n)

    if #lib.testers > 0 then
        appear(label(body, UI.T("credits.testers"), 24), nxt())
        appear(names(body, lib.testers, 18, 2), n)
    end

    appear(label(body, UI.T("credits.included"), 28), nxt())
    for i, e in ipairs(lib.items) do appear(card(body, e, i == 1 and 4 or 10), nxt()) end

    local addons = Cr.Addons()
    if #addons > 0 then
        appear(label(body, UI.T("credits.addons"), 28), nxt())
        for i, a in ipairs(addons) do
            local sub = a.author and UI.T("credits.by", { name = a.author }) or nil
            if a.version and a.version ~= "0.0.0" then sub = (sub and sub .. " · " or "") .. "v" .. a.version end
            appear(card(body, { name = a.label, icon = a.icon or "puzzle-piece" }, i == 1 and 4 or 10, sub), nxt())
            for _, e in ipairs(a.items) do appear(card(body, e, 6), n) end
        end
    end

    local thanks = block(body, 72, 30)
    thanks.Paint = function(_, w)
        UI.TextMidFit(thanks, UI.T("credits.thanks"), UI.Font(13, 500), w / 2, S(18), w, UI.Colors.Text2, TEXT_ALIGN_CENTER)
    end
    appear(thanks, nxt())
end

function UI.OpenCredits()
    return UI.OpenDrawer({
        width = 440,
        build = build,
        actions = rollButton,
        paintBack = paintBack,
    })
end

--[[ Bouton en bas des Préférences : carte « Crédits » avec le logo, et la version de la lib dessous.
     Renvoie le panneau (pour le cacher pendant une recherche). ]]--
function UI.CreditsButton(parent)
    local wrap = vgui.Create("Panel", parent)
    wrap:Dock(TOP)
    wrap:SetTall(S(68 + 34))
    wrap:DockMargin(0, S(4), 0, 0)

    local b = vgui.Create("DButton", wrap)
    b:SetText("")
    b:Dock(TOP)
    b:SetTall(S(68))
    b.DoClick = function()
        UI.Sound("click")
        UI.OpenCredits()
    end
    b.Paint = function(s, w, h)
        local C = UI.Colors
        local hov = UI.Anim(s, "h", s:IsHovered() and 1 or 0, 16)
        UI.Box(0, 0, w, h, C.Surface1, UI.LerpColor(UI.PC(s, "b"), hov, C.Line, C.Line2))
        if hov > 0 then UI.Box(1, 1, w - 2, h - 2, UI.Alpha(C.Accent, 10 * hov)) end
        UI.DrawLogo(S(18) + S(16), h / 2, S(32), S(32))

        local btnF = UI.Font(13, 700)
        local openText = UI.T("credits.open")
        local bw, bh = UI.TextW(openText, btnF) + S(14) * 2 + S(16), S(34)
        local bx = w - S(16) - bw
        UI.Box(bx, math.Round((h - bh) / 2), bw, bh, UI.LerpColor(UI.PC(s, "a"), hov, C.Accent, C.AccentHover))
        UI.TextMid(openText, btnF, bx + S(14), h / 2, C.OnAccent)
        UI.DrawIcon("caret-right", bx + bw - S(14) - S(6), h / 2, 14, C.OnAccent, "bold")

        local x = S(18) + S(32) + S(16)
        local titleF, descF = UI.Font(15, 600), UI.Font(13, 500)
        local top = math.Round((h - UI.LineH(titleF) - S(2) - UI.LineH(descF)) / 2)
        UI.DrawFit(s, UI.T("credits.title"), titleF, x, top, bx - x - S(16), C.Text)
        UI.DrawFit(s, UI.T("credits.desc"), descF, x, top + UI.LineH(titleF) + S(2), bx - x - S(16), C.Text3)
    end

    local ver = vgui.Create("Panel", wrap)
    ver:Dock(FILL)
    ver.Paint = function(_, w, h)
        UI.TextMid("LimuleLib " .. Limule.Version, UI.Font(12, 400, { mono = true }), w / 2, h / 2 + S(2), UI.Colors.Text3, TEXT_ALIGN_CENTER)
    end
    return wrap
end


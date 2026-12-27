-- oink.industries
-- lua source: lua/voice_studio/cl_menu.lua
-- Voice Studio (client): the admin menu. !voiceconfig in chat or voice_studio in the console.
-- GENERAL, ALL GAMEMODES and ONE GAMEMODE ((1.29.0) three fixed tabs over one page; before, one tab with General and All
-- gamemodes in its list): their settings in sections (LAYOUT). ONE GAMEMODE has every installed gamemode on the left (its
-- search box filters them and marks the settings that match). A change goes to the server at once; the server checks it,
-- uses it right away, saves it in data/voice_studio/settings.json and sends it back to every admin who has the menu open.
-- LIVE CHECK: the living players right now, how far apart they are and how loud they hear each other.

-- (1.22.0) Uploaded during a map, changed files run again one by one, but a new file never does: without sh_studio.lua
-- (new in 1.22.0, the loader includes it before this file) this copy stops here and the one from before stays whole
-- until the next map, instead of half old, half new
if not (VoiceStudio and VoiceStudio.Studio and VoiceStudio.Studio.FromCustom) then return end

local VS = VoiceStudio
-- (1.29.0, its review) In that upload this file also runs before the new sh_config.lua: what it needs from there until then,
-- or !voiceconfig didn't open for those seconds
VS.MAX_RANGES, VS.RANGE_LETTERS = VS.MAX_RANGES or 8, VS.RANGE_LETTERS or 20
VS.CleanRanges = VS.CleanRanges or function() return {} end

local C = {
    bg = Color(16, 19, 26, 252),
    head = Color(24, 29, 38),
    panel = Color(21, 25, 34),
    row = Color(27, 32, 43),
    rowHover = Color(33, 39, 52),
    selected = Color(30, 58, 80),
    line = Color(45, 52, 66),
    accent = Color(56, 189, 248),
    green = Color(16, 185, 129),
    amber = Color(245, 158, 11),
    red = Color(220, 55, 55),
    text = Color(238, 242, 250),
    sub = Color(172, 184, 204),
    dim = Color(130, 143, 164),
    btn = Color(40, 47, 60),
    btnHover = Color(56, 65, 82),
    dark = Color(13, 16, 23),
    link = Color(70, 82, 102), -- (1.26.4) the line from a setting to the ones under it that belong to it
    on = Color(11, 122, 86), off = Color(58, 67, 84) -- (1.29.0) ON / OFF on the tabs
}

--------------------------------------------------------------------------------
-- SIZES AND FONTS: every size is written for a 1080p screen. S() makes it bigger on taller screens and with a
-- bigger text size (voice_studio_textsize, 80 - 150 %: the A- / A+ buttons in !voiceconfig and !voice, kept on
-- this PC). When either changes, the open windows are made again (Rescale at the end of this file).
-- extended: letters outside Latin-1 too (Polish ą ć ę ł ń ś ź ż, cl_lang.lua)
--------------------------------------------------------------------------------
VS.CvarTextSize = VS.CvarTextSize or CreateClientConVar("voice_studio_textsize", "100", true, false,
    "Voice Studio: text size of its menus and displays, in % (80-150)", 80, 150)

local Scale = 1
local function S(px) return math.max(1, math.Round(px * Scale)) end

local FontH = {} -- [font] = the height of one line, emptied when the fonts change

local FONTS = { VS_Hdr = { 26, 800 }, VS_Big = { 22, 800 }, VS_Lbl = { 19, 700 }, VS_Txt = { 17, 500 }, VS_Bdg = { 15, 700 } }

local function BuildFonts()
    Scale = math.Clamp(ScrH() / 1080, 0.85, 2) * math.Clamp(VS.CvarTextSize:GetInt(), 80, 150) / 100
    for name, f in pairs(FONTS) do
        surface.CreateFont(name, { font = "Roboto", size = S(f[1]), weight = f[2], antialias = true, extended = true })
    end
    FontH = {}
end
BuildFonts()

-- The height of one line of a font, and of a line in a block of text
local function H(font)
    local h = FontH[font]
    if not h then
        surface.SetFont(font)
        local _, th = surface.GetTextSize("Ag")
        h = math.max(1, th)
        FontH[font] = h
    end
    return h
end

local function LineH(font)
    return H(font) + S(1)
end

local function TextW(font, text)
    surface.SetFont(font)
    return (surface.GetTextSize(text))
end

--------------------------------------------------------------------------------
-- SKIN: dark text boxes, dropdowns, sliders and scrollbars (like MapVote Studio's)
--------------------------------------------------------------------------------
local SKIN = setmetatable({}, { __index = function(_, k)
    local base = derma.GetNamedSkin("Default")
    return base and base[k]
end })
SKIN.colTextEntryText = C.text
SKIN.colTextEntryTextHighlight = Color(56, 189, 248, 110)
SKIN.colTextEntryTextCursor = C.accent
SKIN.colTextEntryTextPlaceholder = Color(115, 128, 148)

local function InputBox(panel, w, h, active)
    local border = (active and C.accent) or (panel:IsHovered() and Color(95, 110, 135)) or Color(64, 75, 96)
    draw.RoundedBox(S(4), 0, 0, w, h, border)
    draw.RoundedBox(S(4), 1, 1, w - 2, h - 2, active and Color(18, 23, 32) or C.dark)
end

local function Triangle(w, h, up, col)
    local cx, cy, s = w / 2, h / 2, math.max(2, math.floor(math.min(w, h) * 0.28))
    draw.NoTexture()
    surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
    if up then
        surface.DrawPoly({ { x = cx - s, y = cy + s / 2 }, { x = cx, y = cy - s / 2 }, { x = cx + s, y = cy + s / 2 } })
    else
        surface.DrawPoly({ { x = cx - s, y = cy - s / 2 }, { x = cx + s, y = cy - s / 2 }, { x = cx, y = cy + s / 2 } })
    end
end

function SKIN:PaintTextEntry(panel, w, h)
    if panel.m_bBackground then InputBox(panel, w, h, panel:HasFocus()) end -- slider number boxes have none
    -- While the box is empty the placeholder is drawn as its text
    local ph = panel.GetPlaceholderText and panel:GetPlaceholderText()
    if isstring(ph) and string.Trim(ph) ~= "" and (panel:GetText() or "") == "" then
        panel:SetText(ph)
        panel:DrawTextEntryText(panel:GetPlaceholderColor(), panel:GetHighlightColor(), panel:GetCursorColor())
        panel:SetText("")
        return
    end
    panel:DrawTextEntryText(panel:GetTextColor(), panel:GetHighlightColor(), panel:GetCursorColor())
end

function SKIN:PaintComboBox(panel, w, h)
    InputBox(panel, w, h, panel.Depressed or (panel.IsMenuOpen and panel:IsMenuOpen()))
    if not panel.vsTextColored then
        panel.vsTextColored = true
        panel:SetTextColor(C.text)
    end
end
function SKIN:PaintComboDownArrow(panel, w, h)
    local combo = panel.ComboBox
    local open = IsValid(combo) and combo.IsMenuOpen and combo:IsMenuOpen()
    Triangle(w, h, open, ((IsValid(combo) and combo:IsHovered()) or open) and C.text or C.sub)
end

function SKIN:PaintVScrollBar(panel, w, h)
    if not panel.vsSlim then
        panel.vsSlim = true
        if panel.SetHideButtons then panel:SetHideButtons(true) end
        panel:SetWide(S(12))
        local parent = panel:GetParent()
        if IsValid(parent) then parent:InvalidateLayout() end
    end
    draw.RoundedBox(S(4), 0, 0, w, h, Color(18, 22, 30))
end
function SKIN:PaintScrollBarGrip(panel, w, h)
    local bar = panel:GetParent()
    local dragging = panel.Depressed or (IsValid(bar) and bar.Dragging)
    draw.RoundedBox(S(4), 1, 1, w - 2, h - 2, dragging and C.accent or (panel:IsHovered() and Color(112, 128, 155) or Color(70, 82, 104)))
end
function SKIN:PaintButtonUp(panel, w, h) Triangle(w, h, true, panel:IsHovered() and C.text or C.sub) end
function SKIN:PaintButtonDown(panel, w, h) Triangle(w, h, false, panel:IsHovered() and C.text or C.sub) end

function SKIN:PaintNumSlider(panel, w, h)
    local kw = IsValid(panel.Knob) and panel.Knob:GetWide() or 15
    local frac = math.Clamp((panel.GetSlideX and panel:GetSlideX()) or 0, 0, 1)
    local x0, x1 = kw / 2, w - kw / 2
    local t = S(4)
    local y = math.floor((h - t) / 2)
    draw.RoundedBox(math.floor(t / 2), x0, y, x1 - x0, t, C.line)
    draw.RoundedBox(math.floor(t / 2), x0, y, math.max(t, (x1 - x0) * frac), t, C.accent)
end
function SKIN:PaintSliderKnob(panel, w, h)
    local s = math.min(w, h)
    local x, y = (w - s) / 2, (h - s) / 2
    local active = panel:IsHovered() or panel.Depressed
    local b = S(3)
    draw.RoundedBox(math.floor(s / 2), x, y, s, s, active and Color(255, 255, 255) or C.accent)
    draw.RoundedBox(math.max(1, math.floor(s / 2) - b), x + b, y + b, s - b * 2, s - b * 2, active and C.accent or Color(16, 19, 26))
end

derma.DefineSkin("VoiceStudio", "Voice Studio (dark)", SKIN)

--------------------------------------------------------------------------------
-- (1.26.0, the owner: "add some icons for the right click", like Server Portal's menu) MENUS: the Icon Studio's
-- right-click menu and its lists, dark, the line under the mouse in blue, a tick on the line now picked, a small
-- icon at the left of a line and its keys at the right, the text as big as the menus' other text (rows grow with A+).
-- A skin of their own (the other menus and lists of Voice Studio stay as they are); it has SKIN's scrollbars too.
--------------------------------------------------------------------------------
local MSKIN = {}
for k, v in pairs(SKIN) do MSKIN[k] = v end
function MSKIN:PaintMenu(panel, w, h)
    draw.RoundedBox(S(5), 0, 0, w, h, Color(84, 98, 124))
    draw.RoundedBox(S(5), 1, 1, w - 2, h - 2, Color(20, 24, 32, 252))
end
function MSKIN:PaintMenuOption(panel, w, h)
    if panel.m_bBackground and panel:IsEnabled() and (panel.Hovered or panel.Highlight) then
        draw.RoundedBox(S(4), S(3), 1, w - S(6), h - 2, Color(40, 70, 105))
    end
    if panel.GetChecked and panel:GetChecked() then
        draw.SimpleText("✔", "VS_Bdg", S(15), h / 2, C.accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    if isstring(panel.vsKeys) then
        draw.SimpleText(panel.vsKeys, "VS_Bdg", w - S(12), h / 2, panel:IsEnabled() and C.dim or Color(80, 90, 108), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
end
function MSKIN:PaintMenuSpacer(panel, w, h)
    surface.SetDrawColor(60, 70, 88, 255)
    surface.DrawRect(S(8), math.floor(h / 2), w - S(16), 1)
end
function MSKIN:PaintMenuRightArrow(panel, w, h)
    local s = math.max(2, math.floor(math.min(w, h) * 0.3))
    local cx, cy = w / 2, h / 2
    draw.NoTexture()
    surface.SetDrawColor(C.sub.r, C.sub.g, C.sub.b, 255)
    surface.DrawPoly({ { x = cx - s / 2, y = cy - s }, { x = cx + s / 2, y = cy }, { x = cx - s / 2, y = cy + s } })
end
derma.DefineSkin("VoiceStudioMenu", "Voice Studio (menus)", MSKIN)

-- One line of such a menu (o: a DMenuOption): the font, its colour, a silk icon ("icon16/....png"), the keys that do
-- the same, drawn at the right; as tall as the text needs (GMod's own lines are 22 px whatever the text size)
local function MenuLine(o, icon, keys, col)
    if not IsValid(o) then return o end
    o:SetFont("VS_Txt")
    o:SetTextColor(col or C.text)
    if icon then o:SetIcon(icon) end
    o.vsKeys = keys
    o:SetTextInset(S(32), 0) -- (the first measure already with the room for the icon or the tick)
    o.PerformLayout = function(s, w)
        local cw = tonumber((s:GetContentSize())) or TextW("VS_Txt", s:GetText() or "")
        local kw = isstring(s.vsKeys) and (TextW("VS_Bdg", s.vsKeys) + S(28)) or 0
        local rh = math.max(S(28), H("VS_Txt") + S(10))
        w = math.max(IsValid(s:GetParent()) and s:GetParent():GetWide() or 0, cw + S(40) + kw)
        s:SetSize(w, rh)
        if IsValid(s.SubMenuArrow) then
            s.SubMenuArrow:SetSize(S(14), S(14))
            s.SubMenuArrow:CenterVertical()
            s.SubMenuArrow:AlignRight(S(6))
        end
        if DButton and isfunction(DButton.PerformLayout) then DButton.PerformLayout(s, w, rh) end
        -- (the review) the icon in the middle of an S(32) column at the left and the text after it, as the tick: GMod's
        -- own layout moves the icon right on taller lines while the text starts where it did, so they met at A+
        local inset = S(32)
        if IsValid(s.m_Image) then
            s.m_Image:SetPos(math.floor((inset - s.m_Image:GetWide()) / 2), math.floor((rh - s.m_Image:GetTall()) / 2))
        end
        s:SetTextInset(inset, 0)
    end
    return o
end

-- A list (DComboBox) as it opens (its OnMenuOpened): the same look, a tick and the editor's blue on its value now, and
-- back on the screen when the taller lines made it reach under it. most: (1.30.1) at most this many lines show and the rest
-- scrolls, the value now in sight (a list of every player here: the game's own is as high as the screen before it scrolls)
local function ListLook(cb, menu, most)
    if not IsValid(menu) then return end
    menu:SetSkin("VoiceStudioMenu")
    local now = IsValid(cb) and cb.GetSelected and cb:GetSelected() or nil
    local lines, at = 0, nil
    for _, o in ipairs(menu:GetCanvas():GetChildren()) do
        if o.SetIcon and o.GetText then
            local cur = now ~= nil and o:GetText() == now
            lines = lines + 1
            if cur then at = lines end
            MenuLine(o, nil, nil, cur and C.accent or C.text)
            if cur and o.SetChecked then o:SetChecked(true) end
        end
    end
    menu:InvalidateLayout(true)
    local x, y = menu:GetPos()
    if most and lines > most and IsValid(cb) then
        local rh = math.max(S(28), H("VS_Txt") + S(10)) -- (as MenuLine)
        menu:SetMaxHeight(most * rh)
        menu:SetMinimumWidth(menu:GetWide() + S(14)) -- (the bar's room, so it doesn't lie on a long name)
        menu:InvalidateLayout(true)
        local bar = menu:GetVBar()
        if at and IsValid(bar) then bar:SetScroll((at - most / 2) * rh) end
        -- under its box, or over it where there is no room: the game placed it when it was as high as the screen
        local _, top = cb:LocalToScreen(0, 0)
        y = top + cb:GetTall()
        if y + menu:GetTall() > ScrH() then y = math.max(0, top - menu:GetTall()) end
        menu:SetPos(math.Clamp(x, 0, math.max(0, ScrW() - menu:GetWide())), y) -- (wider now: not over the right edge)
    elseif y + menu:GetTall() > ScrH() then
        menu:SetPos(x, math.max(0, ScrH() - menu:GetTall()))
    end
end

--------------------------------------------------------------------------------
-- STATE
--------------------------------------------------------------------------------
local Frame -- the open menu
local Picker -- the "+ ADD MAP" window
-- The server's maps ("maps", asked once when the menu opens): { n = file name, t = real name, w = Workshop ID }
local MapList, MapIndex, MapAsked = nil, {}, false
local Data -- settings, gamemode and map lists from the server ("all"), changed by "profile"
-- kept between openings. tab: "general", "all" (ALL GAMEMODES), "gamemodes" (ONE GAMEMODE), "check", "log" or "icons";
-- selected: the settings page made last ("general", VS.BASE or a gamemode); gm: (1.29.0) the gamemode ONE GAMEMODE shows;
-- search: typed over its list; find: typed in General's and All gamemodes' own search box (OV.Query)
local State = { tab = "gamemodes", selected = nil, gm = nil, search = "", find = "", filter = "all" }
local Status -- { text, color }: the line under the title
local Controls = {} -- the controls on the right side; c:Sync() shows the current value
local RebuildList, ShowScope -- made when the window is built
local NextCheck, NextLog = 0, 0

local function Send(action, write)
    net.Start(VS.NET_ADMIN)
    net.WriteString(action)
    if write then write() end
    net.SendToServer()
end

-- The settings of "general", of All gamemodes (VS.BASE, 1.28.0) or of a gamemode
local function Holder(scope)
    if not Data then return nil end
    if scope == "general" then return Data.general end
    if scope == VS.BASE then return Data.all end
    return Data.profiles and Data.profiles[scope]
end

-- (1.28.0) ALL GAMEMODES: does this gamemode have its own value in this setting, or is it the same as All gamemodes?
-- (The server decides, sv_core.lua's ALL GAMEMODES; the menu shows the same at once.)
VS.MenuOwn = function(scope, key)
    local own = Data and Data.own and Data.own[scope]
    return own ~= nil and own[key] == true
end

local function Get(scope, key)
    local h = Holder(scope)
    if h then return h[key] end
    return nil
end

-- (1.27.0) The sound preview shows what the setting being changed is about (SoundPreview): a whisper's distances show
-- Whisper, the volume behind a wall shows Behind a wall, the two distances show Normal
local function PreviewFollow(scope, key)
    if scope == "general" then return end
    if key == "whisperRange" then
        State.pvMode = "whisper"
    elseif key == "shoutRange" then
        State.pvMode = "shout"
    elseif key == "fullRange" or key == "silentRange" then
        State.pvMode = "normal"
    elseif key == "walls" or key == "wallVolume" then
        State.pvWall = true
    elseif key == "waterVolume" then
        State.pvWater = true
    end
end

-- A change is shown at once and sent to the server; delay: sliders wait until you stop moving them
local function SetValue(scope, key, value, delay)
    local h = Holder(scope)
    if not h then return end
    h[key] = value
    -- (1.28.0) shown at once as the server does it: a gamemode's change is its own value from now on; a change of All
    -- gamemodes reaches every gamemode without its own value (the server's answer then has the checked values)
    local pair = (key == "fullRange" or key == "silentRange")
    if scope == VS.BASE then
        for name, p in pairs(Data.profiles or {}) do
            if not VS.MenuOwn(name, key) and (p[key] ~= nil or pair) then p[key] = value end
        end
    elseif scope ~= "general" and VS.IsBaseKey(key) then
        Data.own = Data.own or {}
        local own = Data.own[scope] or {}
        Data.own[scope] = own
        own[key] = true
        if pair then own.fullRange, own.silentRange = true, true end
    end
    VS.MenuOwnVersion = (VS.MenuOwnVersion or 0) + 1 -- (the rows' signs of own values look again)
    PreviewFollow(scope, key)
    local function Go()
        Send("set", function()
            net.WriteString(scope)
            net.WriteString(key)
            if isbool(value) then
                net.WriteUInt(1, 2)
                net.WriteBool(value)
            elseif isnumber(value) then
                net.WriteUInt(2, 2)
                net.WriteDouble(value)
            else
                net.WriteUInt(3, 2)
                net.WriteString(tostring(value))
            end
        end)
    end
    local name = "VoiceStudio_Set_" .. scope .. "_" .. key
    if delay then
        timer.Create(name, delay, 1, Go)
    else
        -- a value sent at once wins over an older one still waiting for the same setting: a number typed in "Full
        -- volume up to", then a click on a Quick range (the click took the focus, so the typed number waited 0.3 s
        -- and came after the Quick range: 30 / 31 m instead of 5 / 12)
        timer.Remove(name)
        Go()
    end
    Status = { text = "● Sending...", color = C.amber }
end

local function GamemodeInfo(name)
    for _, g in ipairs(Data and Data.gamemodes or {}) do
        if g.name == name then return g end
    end
    return { name = tostring(name), title = tostring(name), installed = false }
end

-- 8 -> "8", 8.5 -> "8.5"
local function Num(v)
    v = tonumber(v) or 0
    if v == math.floor(v) then return tostring(v) end
    return string.format("%.1f", v)
end

-- Shortens text with "..." so it fits in maxW pixels (cuts whole UTF-8 characters)
local function FitText(txt, font, maxW)
    txt = tostring(txt or "")
    surface.SetFont(font)
    if surface.GetTextSize(txt) <= maxW then return txt end
    while txt ~= "" and surface.GetTextSize(txt .. "...") > maxW do
        local cut = string.gsub(txt, "[%z\1-\127\194-\244][\128-\191]*$", "")
        if cut == txt then cut = string.sub(txt, 1, -2) end
        txt = cut
    end
    return txt .. "..."
end

-- Text broken into lines of at most maxW pixels
local function Wrap(text, font, maxW)
    surface.SetFont(font)
    local lines = {}
    for _, para in ipairs(string.Explode("\n", tostring(text or ""))) do
        local line = ""
        for word in string.gmatch(para, "%S+") do
            local try = (line == "") and word or (line .. " " .. word)
            if line ~= "" and surface.GetTextSize(try) > maxW then
                lines[#lines + 1] = line
                line = word
            else
                line = try
            end
        end
        lines[#lines + 1] = line
    end
    return lines
end

local function Matches(query, ...)
    if query == "" then return true end
    for _, s in ipairs({ ... }) do
        if string.find(string.lower(tostring(s or "")), query, 1, true) then return true end
    end
    return false
end

VS.CvarMenuSounds = VS.CvarMenuSounds or CreateClientConVar("voice_studio_menusounds", "1", true, false,
    "Voice Studio: the sounds of its menus (1 = on, 0 = off)", 0, 1)

-- Every sound of the menus goes through here: the speaker at the top switches them off, on this PC
local function MenuSound(name)
    if VS.CvarMenuSounds:GetBool() then surface.PlaySound(name) end
end

local function Click()
    MenuSound("ui/buttonclick.wav")
end

-- w: the width, or nil for as wide as the text (h: already scaled, like every size passed in)
local function Button(parent, text, w, h, danger)
    local b = vgui.Create("DButton", parent)
    b:SetText(text)
    b:SetFont("VS_Bdg")
    b:SetTextColor(C.text)
    b:SetSize(w or (TextW("VS_Bdg", text) + S(28)), h)
    b.Paint = function(s, bw, bh)
        local col
        if danger then
            col = s:IsHovered() and Color(232, 70, 70) or Color(185, 50, 55)
        else
            col = s:IsHovered() and C.btnHover or C.btn
        end
        draw.RoundedBox(S(6), 0, 0, bw, bh, col)
    end
    return b
end

-- The text size, 80 - 150 %, kept on this PC; Rescale (at the end) makes the windows again with it. win: the window of the
-- clicked A- / A+ (b): (1.29.3) it keeps which one it was and where on it the mouse is (0 - 1 from its left and its top; not
-- on it: its middle), so the window made again has that point of the button under the mouse (VS.UI.PlaceLike)
local function ChangeTextSize(step, win, b)
    local now = math.Clamp(VS.CvarTextSize:GetInt(), 80, 150)
    local new = math.Clamp(now + step, 80, 150)
    if new == now then
        MenuSound("buttons/button10.wav")
        return
    end
    local function Part(v, size)
        v = (tonumber(v) or -1) / math.max(1, size)
        return (v >= 0 and v <= 1) and v or 0.5
    end
    local x, y = b:CursorPos()
    win.vsSizeClick = { id = (step > 0) and "plus" or "minus", x = Part(x, b:GetWide()), y = Part(y, b:GetTall()) }
    Click()
    RunConsoleCommand("voice_studio_textsize", tostring(new))
end

-- A- / 100 % / A+ for a window's header, h high; the tooltips in the window's language
local function TextSizeControl(parent, h, tipSmaller, tipBigger)
    local p = vgui.Create("DPanel", parent)
    local bw, mid = S(46), TextW("VS_Bdg", "150 %") + S(16)
    p:SetSize(bw * 2 + mid, h)
    p.vsButtonW = bw -- (1.29.3: PlaceLike)
    p.Paint = function(_, w, ph)
        draw.SimpleText(math.Clamp(VS.CvarTextSize:GetInt(), 80, 150) .. " %", "VS_Bdg", w / 2, ph / 2, C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    local smaller = Button(p, "A-", bw, h)
    smaller:SetFont("VS_Lbl")
    smaller:SetTooltip(tipSmaller)
    smaller.DoClick = function() ChangeTextSize(-10, parent, smaller) end
    local bigger = Button(p, "A+", bw, h)
    bigger:SetFont("VS_Lbl")
    bigger:SetPos(bw + mid, 0)
    bigger:SetTooltip(tipBigger)
    bigger.DoClick = function() ChangeTextSize(10, parent, bigger) end
    return p
end

-- A speaker made of shapes, so it is sharp at every size and needs no language: two bars next to it while the menus'
-- sounds are on, a red cross while they are off
local function PaintSpeaker(w, h, on)
    local u = S(2)
    local x, y = math.floor(w / 2 - 6 * u), math.floor(h / 2 - 5 * u)
    draw.NoTexture()
    surface.SetDrawColor(on and C.text or C.dim)
    surface.DrawRect(x, y + 3 * u, 3 * u, 4 * u)
    surface.DrawPoly({
        { x = x + 3 * u, y = y + 3 * u }, { x = x + 7 * u, y = y },
        { x = x + 7 * u, y = y + 10 * u }, { x = x + 3 * u, y = y + 7 * u }
    })
    if on then
        surface.DrawRect(x + 9 * u, y + 3 * u, u, 4 * u)
        surface.DrawRect(x + 11 * u, y + u, u, 8 * u)
    else
        surface.SetDrawColor(C.red)
        surface.DrawTexturedRectRotated(x + 10.5 * u, y + 5 * u, 7 * u, u, 45)
        surface.DrawTexturedRectRotated(x + 10.5 * u, y + 5 * u, 7 * u, u, -45)
    end
end

-- The menus' sounds ON / OFF for a window's header, h high; the tooltip in the window's language. Back on: one click,
-- so you hear it.
local function MenuSoundsButton(parent, h, tip)
    local b = Button(parent, "", S(46), h)
    b:SetTooltip(tip)
    local paintButton = b.Paint
    b.Paint = function(s, w, ph)
        paintButton(s, w, ph)
        PaintSpeaker(w, ph, VS.CvarMenuSounds:GetBool())
    end
    b.DoClick = function()
        local on = not VS.CvarMenuSounds:GetBool()
        RunConsoleCommand("voice_studio_menusounds", on and "1" or "0")
        if on then surface.PlaySound("ui/buttonclick.wav") end
    end
    return b
end

--------------------------------------------------------------------------------
-- (1.29.0) THE CHRISTMAS LOOK. The owner: "We have christmmes. Is it possble to add something for it? and make it
-- automatically dissepeir when the christmess will be over ... With a off button of course." From 1 December to 6 January
-- by the server's date (sv_core.lua's VS.TellChristmas: VoiceStudio_Christmas): snow over the top of !voiceconfig and
-- !voice that fades out before it reaches the settings, a string of lights under their head, and a Santa hat on the
-- talking icons (cl_hud.lua, VS.Xmas.Hat). Two ways to turn it off: General's "Christmas look" for everyone, the
-- snowflake button at the top of both menus for this PC. Everything is drawn from the time alone, only while a menu is
-- open or someone talks. Shapes only: no pictures to load.
--------------------------------------------------------------------------------
VS.Xmas = VS.Xmas or {}
VS.Xmas.Cvar = VS.Xmas.Cvar or CreateClientConVar("voice_studio_christmas", "1", true, false,
    "Voice Studio: the Christmas look on this PC, 1 December - 6 January (1 = on, 0 = off)", 0, 1)
-- is it on for this server now (the snowflake button shows), and on this PC too?
function VS.Xmas.Season() return GetGlobalBool("VoiceStudio_Christmas", false) end
function VS.Xmas.On() return VS.Xmas.Season() and VS.Xmas.Cvar:GetBool() end
do
    -- a small filled circle: its corners are kept and moved for each one (no new tables in every frame)
    local function Shape(n)
        local unit, buf = {}, {}
        for i = 1, n do
            local a = 2 * math.pi * (i - 1) / n
            unit[i], buf[i] = { math.cos(a), math.sin(a) }, { x = 0, y = 0 }
        end
        return { unit = unit, buf = buf }
    end
    local SIX, TWELVE = Shape(6), Shape(12)
    local function Dot(shape, x, y, r)
        local buf = shape.buf
        for i, u in ipairs(shape.unit) do
            buf[i].x, buf[i].y = x + u[1] * r, y + u[2] * r
        end
        surface.DrawPoly(buf)
    end

    -- the snow over the top of a window w wide: it is gone h below its top. Each flake: across and down (0 - 1), its
    -- size, how fast it falls, where it is in its swing.
    local FLAKES = {}
    function VS.Xmas.Snow(w, h)
        if #FLAKES == 0 then
            for i = 1, 110 do
                FLAKES[i] = { math.Rand(0, 1), math.Rand(0, 1), math.Rand(0.9, 2.6), math.Rand(0.035, 0.085), math.Rand(0, 6) }
            end
        end
        local t, unit, swing = RealTime(), S(10) / 10, S(8)
        draw.NoTexture()
        for i = 1, math.min(#FLAKES, math.floor(w / S(9))) do
            local f = FLAKES[i]
            local down = (f[2] + t * f[4]) % 1
            surface.SetDrawColor(255, 255, 255, 204 * (1 - down))
            Dot(SIX, (f[1] * w + math.sin(t * 0.8 + f[5]) * swing) % w, down * h, f[3] * unit)
        end
    end

    -- the lights along a window's head, w wide: a wire hanging from y in bows, a bulb where two bows meet, each colour
    -- brighter and darker in 2.4 s, 0.6 s after the one before
    local BULBS = { { 239, 68, 68 }, { 245, 158, 11 }, { 34, 197, 94 }, { 56, 189, 248 } }
    function VS.Xmas.Lights(w, y)
        local n = math.max(6, math.Round(w / S(48)))
        local bow, sag, r = w / n, S(6), S(4)
        surface.SetDrawColor(86, 99, 122, 255)
        local px, py = 0, y
        for i = 0, n - 1 do
            for k = 1, 6 do
                local x2, y2 = (i + k / 6) * bow, y + math.sin(math.pi * k / 6) * sag
                surface.DrawLine(px, py, x2, y2)
                px, py = x2, y2
            end
        end
        draw.NoTexture()
        local t = RealTime() / 2.4
        for i = 1, n - 1 do
            local k = (i - 1) % 4
            local c = BULBS[k + 1]
            local lit = 0.65 + 0.35 * math.cos((t - k * 0.25) * math.pi * 2)
            surface.SetDrawColor(c[1], c[2], c[3], 70 * lit) -- (its glow)
            Dot(TWELVE, i * bow, y + S(1) + r, r * 1.8)
            surface.SetDrawColor(c[1], c[2], c[3], 255 * lit)
            Dot(TWELVE, i * bow, y + S(1) + r, r)
        end
    end

    -- a snowflake: three bars through its middle, two short ones on each arm
    local function PaintFlake(w, h, on)
        local cx, cy, r, t = w / 2, h / 2, S(10), math.max(1, S(2) - 1)
        draw.NoTexture()
        surface.SetDrawColor(on and 125 or C.dim.r, on and 211 or C.dim.g, on and 252 or C.dim.b, 255)
        for arm = 30, 150, 60 do surface.DrawTexturedRectRotated(cx, cy, r * 2, t, arm) end
        for arm = 30, 330, 60 do
            local a = math.rad(arm)
            for side = -50, 50, 100 do
                local b = math.rad(arm + side)
                surface.DrawTexturedRectRotated(cx + math.cos(a) * r * 0.55 + math.cos(b) * r * 0.2,
                    cy - math.sin(a) * r * 0.55 - math.sin(b) * r * 0.2, r * 0.4, t, arm + side)
            end
        end
    end

    -- the snowflake button for a window's header, h high: this PC's own on / off, there only in the season
    function VS.Xmas.Button(parent, h, tip)
        local b = Button(parent, "", S(46), h)
        b:SetTooltip(tip)
        b:SetVisible(VS.Xmas.Season())
        b.vsXmas = true
        local paintButton = b.Paint
        b.Paint = function(s, w, ph)
            paintButton(s, w, ph)
            PaintFlake(w, ph, VS.Xmas.Cvar:GetBool())
        end
        b.DoClick = function()
            Click()
            RunConsoleCommand("voice_studio_christmas", VS.Xmas.Cvar:GetBool() and "0" or "1")
        end
        return b
    end

    -- a window with that button, once a frame (its Paint): the season began or ended, or General's switch changed, while
    -- it is open: the button comes or goes. Gives back the room the button takes in the header.
    function VS.Xmas.Room(frame, b)
        local season = VS.Xmas.Season()
        if b:IsVisible() ~= season then
            b:SetVisible(season)
            frame:InvalidateLayout()
        end
        return season and (b:GetWide() + S(10)) or 0
    end
end

--------------------------------------------------------------------------------
-- GAMEMODE ICONS: the gamemode's own icon24.png when this PC has the gamemode; else, with MapVote Studio
-- installed, its pictures (the same icons as in !mvconfig); else the Workshop preview (kept in
-- data/voice_studio/icons/); else a coloured badge with two letters.
--------------------------------------------------------------------------------
local ICON_DIR = "voice_studio/icons"
local LocalIcons = {} -- [gamemode] = IMaterial, or false when this PC doesn't have one
local WSMat, WSState, WSQueue = {}, {}, {} -- [wsid] = IMaterial; [wsid] = "queued" / "loading" / "failed"; waiting list

local PALETTE = {
    Color(56, 189, 248), Color(16, 185, 129), Color(245, 158, 11), Color(168, 85, 247), Color(236, 72, 153),
    Color(239, 68, 68), Color(20, 184, 166), Color(99, 102, 241), Color(132, 204, 22), Color(249, 115, 22)
}

local function GoodMat(path)
    local m = Material(path, "smooth")
    if m and not m:IsError() then return m end
    return nil
end

local function LocalIcon(name)
    local file24 = "gamemodes/" .. name .. "/icon24.png"
    if not file.Exists(file24, "GAME") then return false end
    return GoodMat("../" .. file24) or GoodMat(file24) or false
end

-- A Workshop preview saved as png or jpg (told apart by the first bytes)
local function SavePreview(wsid, body)
    local ext
    if string.sub(body, 1, 4) == "\137PNG" then
        ext = "png"
    elseif string.sub(body, 1, 2) == "\255\216" then
        ext = "jpg"
    else
        return nil
    end
    file.CreateDir(ICON_DIR)
    local path = ICON_DIR .. "/" .. wsid .. "." .. ext
    file.Write(path, body)
    local m = GoodMat("../data/" .. path)
    if not m then file.Delete(path) end
    return m
end

local function FetchPreview(wsid)
    WSState[wsid] = "loading"
    if not (steamworks and steamworks.FileInfo) then
        WSState[wsid] = "failed"
        return
    end
    steamworks.FileInfo(wsid, function(res)
        local url = istable(res) and res.previewurl
        if not isstring(url) or url == "" then
            WSState[wsid] = "failed"
            return
        end
        http.Fetch(url, function(body)
            local m = isstring(body) and SavePreview(wsid, body)
            if m then WSMat[wsid] = m else WSState[wsid] = "failed" end
        end, function() WSState[wsid] = "failed" end)
    end)
end

-- One Workshop lookup at a time, so a long list doesn't send 40 requests at once
timer.Create("VoiceStudio_Icons", 0.15, 0, function()
    local wsid = table.remove(WSQueue, 1)
    if wsid then FetchPreview(wsid) end
end)

local function WorkshopIcon(wsid)
    wsid = tostring(wsid or "")
    if not string.match(wsid, "^%d+$") or wsid == "0" then return nil end
    if WSMat[wsid] then return WSMat[wsid] end
    if WSState[wsid] then return nil end
    for _, ext in ipairs({ "png", "jpg" }) do -- downloaded before
        local path = ICON_DIR .. "/" .. wsid .. "." .. ext
        if file.Exists(path, "DATA") then
            local m = GoodMat("../data/" .. path)
            if m then
                WSMat[wsid] = m
                return m
            end
        end
    end
    WSState[wsid] = "queued"
    WSQueue[#WSQueue + 1] = wsid
    return nil
end

local function GamemodeIcon(g)
    if LocalIcons[g.name] == nil then LocalIcons[g.name] = LocalIcon(g.name) end
    if LocalIcons[g.name] then return LocalIcons[g.name] end
    if CustomMapVote and isfunction(CustomMapVote.GetGamemodeMenuMat) then
        -- no Workshop ID: nil, so MapVote Studio looks it up itself
        local ok, m = pcall(CustomMapVote.GetGamemodeMenuMat, g.name, nil, (g.wsid ~= "" and g.wsid) or nil)
        return ok and m or nil
    end
    return WorkshopIcon(g.wsid)
end

local function DrawBadge(id, title, x, y, s)
    local hash = 0
    for i = 1, #id do hash = hash + string.byte(id, i) end
    local pal = PALETTE[(hash % #PALETTE) + 1]
    draw.RoundedBox(S(6), x, y, s, s, Color(pal.r * 0.3, pal.g * 0.3, pal.b * 0.3))
    surface.SetDrawColor(pal.r, pal.g, pal.b, 180)
    surface.DrawOutlinedRect(x, y, s, s, 1)
    local initials = ""
    for word in string.gmatch(title or id, "%w+") do
        initials = initials .. string.upper(string.sub(word, 1, 1))
        if #initials >= 2 then break end
    end
    if #initials < 2 then initials = string.upper(string.sub(id, 1, 2)) end
    draw.SimpleText(initials, (s <= S(36)) and "VS_Bdg" or "VS_Lbl", x + s / 2, y + s / 2, pal, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function DrawGamemodeIcon(g, x, y, s)
    local m = GamemodeIcon(g)
    if m then
        surface.SetDrawColor(255, 255, 255, g.installed == false and 120 or 255)
        surface.SetMaterial(m)
        surface.DrawTexturedRect(x, y, s, s)
    else
        DrawBadge(g.name, g.title, x, y, s)
    end
end

--------------------------------------------------------------------------------
-- MAP NAMES AND PICTURES (Ranges per map). The name: the map's own name from MapVote Studio or its Workshop
-- title (the server sends them), else one made from the file name ("ttt_minecraft_b5" -> "Minecraft").
-- The picture: with MapVote Studio its pictures (the same as in the vote, also the ones its server sends);
-- else the map's thumbnail on this PC (maps/thumb/<map>.png) or the Workshop preview.
--------------------------------------------------------------------------------
local TitleCache = {}

local function PrettyMapName(name)
    if CustomMapVote and isfunction(CustomMapVote.PrettyMapName) then
        local ok, s = pcall(CustomMapVote.PrettyMapName, name) -- with the name rules set in !mvconfig
        if ok and isstring(s) and s ~= "" then return s end
    end
    local words = {}
    for w in string.gmatch(name, "[^_]+") do words[#words + 1] = w end
    if #words >= 2 then table.remove(words, 1) end -- the prefix: ttt_, gm_, mu_ ...
    -- version endings: _v2, _b5, _a1, _rc1, _final, _fix
    while #words >= 2 do
        local last = words[#words]
        if not (string.match(last, "^[vbar]%d+%w*$") or string.match(last, "^rc%d*$") or last == "final" or last == "fix") then break end
        table.remove(words)
    end
    for i, w in ipairs(words) do words[i] = string.upper(string.sub(w, 1, 1)) .. string.sub(w, 2) end
    return table.concat(words, " ")
end

local function MapTitle(name)
    local t = TitleCache[name]
    if t then return t end
    local e = MapIndex[name]
    t = (e and isstring(e.t) and e.t ~= "") and e.t or PrettyMapName(name)
    TitleCache[name] = t
    return t
end

-- Search by file name ("ttt_minecraft_b5"), its words ("minecraft b5") or the real name. q: lower case, trimmed.
local function MapMatches(name, q)
    if q == "" then return true end
    return string.find(name, q, 1, true) ~= nil
        or string.find((string.gsub(name, "_", " ")), q, 1, true) ~= nil
        or string.find(string.lower(MapTitle(name)), q, 1, true) ~= nil
end

local MapThumb = {} -- [map] = this PC's thumbnail, or false
local thumbFrame, thumbsLeft = -1, 0

local function MapPicture(name)
    local e = MapIndex[name]
    local wsid = e and e.w or nil
    if CustomMapVote and isfunction(CustomMapVote.GetMapPreviewMat) then
        local ok, m = pcall(CustomMapVote.GetMapPreviewMat, name, nil, nil, wsid)
        return ok and m or nil
    end
    local t = MapThumb[name]
    if t == nil then
        -- at most 4 maps looked up per frame, so a long list doesn't freeze the game
        if thumbFrame ~= FrameNumber() then thumbFrame, thumbsLeft = FrameNumber(), 4 end
        if thumbsLeft <= 0 then return nil end
        thumbsLeft = thumbsLeft - 1
        t = false
        for _, p in ipairs({ "maps/thumb/" .. name .. ".png", "maps/" .. name .. ".png" }) do
            if file.Exists(p, "GAME") then
                t = GoodMat(p) or GoodMat("../" .. p) or false
                if t then break end
            end
        end
        MapThumb[name] = t
    end
    if t then return t end
    return WorkshopIcon(wsid)
end

-- The picture filling the box (the middle stays when it has another shape), or a coloured badge without one
local function DrawMapPicture(name, x, y, w, h)
    local m = MapPicture(name)
    if not m then
        draw.RoundedBox(S(4), x, y, w, h, Color(24, 29, 38))
        DrawBadge(name, MapTitle(name), x + math.floor((w - h) / 2), y, h)
        return
    end
    local pr, br = math.max(1, m:Width()) / math.max(1, m:Height()), w / h
    local u0, v0, u1, v1 = 0, 0, 1, 1
    if pr > br then
        local cut = (1 - br / pr) / 2
        u0, u1 = cut, 1 - cut
    elseif pr < br then
        local cut = (1 - pr / br) / 2
        v0, v1 = cut, 1 - cut
    end
    surface.SetDrawColor(255, 255, 255, 255)
    surface.SetMaterial(m)
    surface.DrawTexturedRectUV(x, y, w, h, u0, v0, u1, v1)
end

-- The map list comes once per menu session (asked when the menu opens)
local function AskMaps()
    if MapList or MapAsked then return end
    MapAsked = true
    Send("maps")
end

-- Shared with the !voice menu (cl_players.lua) and the displays (cl_hud.lua)
VS.UI = { C = C, FitText = FitText, Button = Button, Click = Click, Wrap = Wrap, Matches = Matches, S = S, H = H, LineH = LineH, TextW = TextW,
    TextSize = TextSizeControl, MenuSounds = MenuSoundsButton, MenuLine = MenuLine, ListLook = ListLook, MenuSkin = MSKIN } -- (1.26.0: the menus' look)
-- (1.22.0) for the Icon Studio (cl_studio_menu.lua): sending, the status line, the server's data, the window
VS.UI.Send = Send
VS.UI.SetStatus = function(text, color) Status = text and { text = text, color = color or C.sub } or nil end
VS.UI.Data = function() return Data end
VS.UI.Num = Num -- (1.31.0) for the two tabs in cl_players.lua (LIVE CHECK, VOICE LOG)
VS.MenuPages = VS.MenuPages or {}
VS.UI.MenuSound = MenuSound
-- hides the window for a few seconds (Try it in game: the heads behind it), then shows it again. (1.25.0) No seconds:
-- until VS.UI.ShowHiddenMenu (Try it in game "Until Esc", and Esc during any try)
VS.UI.HideMenuFor = function(seconds)
    if not IsValid(Frame) then return end
    Frame:SetVisible(false)
    timer.Remove("VoiceStudio_ShowMenu")
    if not seconds or seconds <= 0 then return end
    timer.Create("VoiceStudio_ShowMenu", seconds, 1, function()
        if IsValid(Frame) then
            Frame:SetVisible(true)
            Frame:MakePopup()
        end
    end)
end
VS.UI.ShowHiddenMenu = function()
    timer.Remove("VoiceStudio_ShowMenu")
    if IsValid(Frame) and not Frame:IsVisible() then
        Frame:SetVisible(true)
        Frame:MakePopup()
    end
end

-- A docked panel that grows to fit its text; the server's warnings and the info boxes
local function NoteBox(parent, text, col)
    local p = vgui.Create("DPanel", parent)
    p:Dock(TOP)
    p:DockMargin(0, 0, 0, S(8))
    p.lines = {}
    p.PerformLayout = function(s, w, h)
        s.lines = Wrap(text, "VS_Txt", math.max(S(120), w - S(36)))
        local want = S(18) + #s.lines * LineH("VS_Txt")
        if h ~= want then s:SetTall(want) end
    end
    p.Paint = function(s, w, h)
        draw.RoundedBox(S(8), 0, 0, w, h, C.row)
        draw.RoundedBoxEx(S(8), 0, 0, S(4), h, col, true, false, true, false)
        for i, l in ipairs(s.lines) do
            draw.SimpleText(l, "VS_Txt", S(18), S(9) + (i - 1) * LineH("VS_Txt"), (i == 1 and col ~= C.sub) and col or C.text)
        end
    end
    return p
end

--------------------------------------------------------------------------------
-- EXPORT / IMPORT (the OTHER SERVERS button on General): all settings as a text, to copy them to another server.
-- The text is the settings as compressed JSON in Base64, with EXPORT_MARK in front. The server cleans what it gets
-- like a saved file, and keeps the settings from before in data/voice_studio/settings_before_import.json.
--------------------------------------------------------------------------------
local EXPORT_MARK = "VOICESTUDIO1:"

-- A window with a big text box, to copy a text out of the game or paste one in. buttons: { text, function(the box's
-- text), hover colour }. The function can return a text (the window stays open and shows it in red) or a function
-- (called when the window has closed). A button without a function only closes the window.
local function TextWindow(title, intro, text, editable, buttons)
    local W = math.min(ScrW() - S(40), S(760))
    local lines = Wrap(intro, "VS_Txt", W - S(44))
    local top, bh, gap, boxH = S(50), S(40), S(8), S(200)
    local boxY = top + S(14) + #lines * LineH("VS_Txt") + S(8)
    local noteY = boxY + boxH + S(6)
    local btnY = noteY + H("VS_Bdg") + S(10)
    local f = vgui.Create("DFrame")
    f:SetSkin("VoiceStudio")
    f:SetTitle("")
    f:ShowCloseButton(false)
    f:SetSize(W, btnY + #buttons * (bh + gap) + S(10))
    f:Center()
    f:MakePopup()
    f:DoModal()
    f.Paint = function(s, w, h)
        draw.RoundedBox(S(10), 0, 0, w, h, C.bg)
        draw.RoundedBoxEx(S(10), 0, 0, w, top, C.head, true, true, false, false)
        draw.SimpleText(FitText(title, "VS_Lbl", w - S(36)), "VS_Lbl", S(18), top / 2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        for i, l in ipairs(lines) do draw.SimpleText(l, "VS_Txt", S(22), top + S(14) + (i - 1) * LineH("VS_Txt"), C.text) end
        if s.vsNote then draw.SimpleText(FitText(s.vsNote, "VS_Bdg", w - S(44)), "VS_Bdg", S(22), noteY, C.red) end
    end
    local entry = vgui.Create("DTextEntry", f)
    entry:SetPos(S(18), boxY)
    entry:SetSize(W - S(36), boxH)
    entry:SetMultiline(true)
    entry:SetFont("VS_Bdg")
    entry:SetEditable(editable)
    entry:SetText(text or "")
    entry:SetVerticalScrollbarEnabled(true)
    if editable then entry:RequestFocus() end
    local y = btnY
    for _, def in ipairs(buttons) do
        local b = Button(f, def[1], W - S(36), bh)
        b:SetPos(S(18), y)
        b.Paint = function(s, w, h) draw.RoundedBox(S(6), 0, 0, w, h, s:IsHovered() and (def[3] or C.btnHover) or C.btn) end
        b.DoClick = function()
            Click()
            local out = def[2] and def[2](entry:GetValue() or "")
            if isstring(out) then
                f.vsNote = out
                return
            end
            f:Close()
            if isfunction(out) then out() end
        end
        y = y + bh + gap
    end
    return f
end
VS.UI.TextWindow = TextWindow

-- (1.22.1) A window's size from its corner is kept on this PC (the cookies <name>_w and <name>_h) and used the next time
-- it opens, also when A- / A+ or a new screen size makes it again. KeptSize: that size, inside the screen and never
-- under the window's smallest size (w, h when none is kept). KeepSize: remembers the size when the corner is let go
-- (DFrame keeps Sizing while its corner is held; moving the window by its head doesn't count).
function VS.UI.KeptSize(name, w, h, minW, minH)
    local kw, kh = cookie.GetNumber(name .. "_w", 0), cookie.GetNumber(name .. "_h", 0)
    if not (kw and kh and kw > 0 and kh > 0) then return w, h end
    return math.floor(math.Clamp(kw, minW, ScrW())), math.floor(math.Clamp(kh, minH, ScrH()))
end
function VS.UI.KeepSize(frame, name)
    local base = baseclass.Get("DFrame")
    local release = base and base.OnMouseReleased
    frame.OnMouseReleased = function(s, ...)
        local sized = istable(s.Sizing) -- (a table while the corner is held, nil otherwise)
        if release then release(s, ...) end
        if sized then
            cookie.Set(name .. "_w", tostring(math.floor(s:GetWide())))
            cookie.Set(name .. "_h", tostring(math.floor(s:GetTall())))
        end
    end
end

-- (1.29.3) A- / A+ STAY UNDER THE MOUSE. A window made again goes where the old one is (old; nil: there is none, false comes
-- back and nothing was moved). ctl: its A- / 100 % / A+. The top left corner stayed before: the window grows with the text
-- and the buttons of its head are laid out from its right edge, so A- / A+ ran away from the mouse, and the second click on
-- A+ hit A-. A new text size keeps the clicked point of A- / A+ where it was on the screen (the number between them when the
-- size came from the console), a new language the top right corner. Where the screen ends the window is narrower (left) or
-- less tall (below) instead of moving, not under minW / minH: then its lower end is out of the screen (moved up, the next
-- click would hit a setting). Dragged partly out of the screen it stays so. When it can't go as far left as A- / A+ need (at
-- the screen's left edge and minW wide), there is free room right of them: f.vsSizeGap, for its PerformLayout and its title.
-- When it can't go as far right, the buttons right of them get narrower: give, one after the other, each { b = it, pad = the
-- room beside its text, texts = its text and shorter ones }.
function VS.UI.PlaceLike(f, old, ctl, minW, minH, give)
    local w, h = f:GetSize()
    f:PerformLayout(w, h) -- (its head's buttons at their places)
    local x, y = ctl:GetPos()
    local at = { scale = Scale, right = w - x, top = y, w = ctl:GetWide(), h = ctl:GetTall(), b = ctl.vsButtonW }
    f.vsSizeAt = at
    if not IsValid(old) then return false end
    local ox, oy = old:GetPos()
    local edge, top = ox + old:GetWide(), oy -- where its right edge and its top go
    local far = math.max(ScrW(), edge)
    local was, click = old.vsSizeAt, old.vsSizeClick
    if istable(was) and was.scale ~= Scale then
        local id, px, py = "size", 0.5, 0.5
        if istable(click) then id, px, py = click.id, click.x, click.y end
        -- the point of A-, A+ or the number between them: how far it is from the window's right edge, and from its top
        local function Spot(a)
            local from = (id == "minus") and 0 or (id == "plus") and (a.w - a.b) or a.b
            local wide = (id == "size") and (a.w - a.b * 2) or a.b
            return a.right - from - wide * px, a.top + a.h * py
        end
        local x0, y0 = Spot(was)
        local x1, y1 = Spot(at)
        edge, top = math.Round(edge - x0 + x1), math.Round(top + y0 - y1)
    end
    if edge < w then w = math.max(minW, edge) end
    if top + h > ScrH() then h = math.max(minH, ScrH() - top) end
    local left = math.min(edge, far) - w
    if ox >= 0 and left < 0 then left = 0 end
    f:SetSize(w, h)
    f:SetPos(left, math.max(0, top))
    local off = left + w - edge -- its right edge, how much further right than A- / A+ need it (under 0: further left)
    f.vsSizeGap = math.max(0, off)
    at.right = at.right + f.vsSizeGap
    for _, g in ipairs(give) do
        local had = g.b:GetWide()
        local now = math.max(TextW("VS_Bdg", g.texts[#g.texts]) + g.pad, had + math.min(0, off))
        if now < had then
            g.b:SetWide(now)
            off, at.right = off - (now - had), at.right + now - had
            for _, text in ipairs(g.texts) do
                if TextW("VS_Bdg", text) + g.pad <= now then
                    g.b:SetText(text)
                    break
                end
            end
        end
    end
    return true
end

-- (1.29.3) The text, or its short form, or nothing: whatever fits as a whole
function VS.UI.Whole(font, maxW, text, short)
    if TextW(font, text) <= maxW then return text end
    return short and TextW(font, short) <= maxW and short or ""
end

-- The owner's icons as the server keeps them, in the text too, so the other server gets them (1.21.0: picture links;
-- 1.22.0: the Icon Studio's recipes with their stamps, and "Your pictures"). Each icon also gets "url", the link of
-- its first picture part with one: a server still on 1.21.1 drops every icon without a url, and keeps these as
-- picture icons (1.22.0 reads the recipe and ignores it). (1.26.2) And "at", where each voice's look sits over the head.
local function IconsForExport()
    local out = {}
    for _, e in ipairs(VS.CustomIcons or {}) do
        local url
        for _, p in ipairs(istable(e.parts) and e.parts or {}) do
            if istable(p) and p.type == "picture" and isstring(p.url) and p.url ~= "" then
                url = p.url
                break
            end
        end
        out[#out + 1] = { id = e.id, name = e.name, kind = e.kind, made = e.made, parts = e.parts, at = e.at, url = url }
    end
    return out
end

-- (1.23.0) The icons players can't pick, as lists of ids (the server sends them with the icons: VS.BlockedIcons). The
-- other server moves the owner's icons in them with the icons' numbers there.
local function BlockedForExport()
    local out = { talk = {}, type = {} }
    for kind, list in pairs(out) do
        for id in pairs(VS.BlockedIcons[kind] or {}) do list[#list + 1] = id end
        table.sort(list)
    end
    return out
end

local function ExportText()
    local t = { host = GetHostName(), at = os.time(), general = Data.general, profiles = Data.profiles, icons = IconsForExport(),
        pictures = Data.pictures, blocked = BlockedForExport() }
    t.all, t.own = Data.all, Data.own or {} -- (1.28.0) All gamemodes and the gamemodes' own settings
    t.ranges = Data.ranges or {} -- (1.29.0) your own quick ranges
    local json = util.TableToJSON(t)
    local text = util.Base64Encode(util.Compress(json) or "", true) or ""
    -- in lines, so the box shows all of it (ReadExport takes the line breaks out again)
    return EXPORT_MARK .. "\n" .. string.gsub(text, string.rep(".", 90), "%0\n")
end

-- The settings in a pasted text, or nil
local function ReadExport(text)
    local plain = string.gsub(tostring(text or ""), "%s+", "")
    local body = string.match(plain, "^" .. EXPORT_MARK .. "(.+)$")
    local raw = body and util.Base64Decode(body)
    local json = raw and util.Decompress(raw, 4000000)
    local t = json and util.JSONToTable(json)
    return (istable(t) and istable(t.general) and istable(t.profiles)) and t or nil
end

local function SendImport(t)
    local icons = (istable(t.icons) and #t.icons > 0) and t.icons or nil -- (none in the text: this server keeps its own)
    local send = { host = t.host, general = t.general, profiles = t.profiles, icons = icons,
        pictures = istable(t.pictures) and t.pictures or nil, blocked = istable(t.blocked) and t.blocked or nil }
    -- (1.28.0) a text of 1.28.0 or newer: its All gamemodes and its gamemodes' own settings
    if istable(t.all) and istable(t.own) then send.all, send.own = t.all, t.own end
    if istable(t.ranges) and #t.ranges > 0 then send.ranges = t.ranges end -- (1.29.0) they join this server's
    local data = util.Compress(util.TableToJSON(send)) or ""
    if #data == 0 or #data > 60000 then
        Status = { text = "✕ That text is too big to send", color = C.red }
        return
    end
    Send("import", function()
        net.WriteUInt(#data, 32)
        net.WriteData(data, #data)
    end)
    Status = { text = "● Sending...", color = C.amber }
end

local function AskImport(t)
    local n = table.Count(t.profiles)
    -- (a text from 1.21.0 or newer has the owner's icons: they take the place of this server's; none: this server's stay)
    local icons = ""
    if istable(t.icons) and #t.icons > 0 then
        icons = "\nThe " .. #t.icons .. " icon" .. (#t.icons == 1 and "" or "s") .. " of the Icon Studio in the text take the place of this server's."
    end
    -- (1.29.0) your own quick ranges in the text
    local ranges = istable(t.ranges) and #t.ranges or 0
    if ranges > 0 then
        icons = icons .. "\nIts " .. ranges .. " own quick range" .. (ranges == 1 and " comes" or "s come") .. " to this server's (" .. VS.MAX_RANGES .. " at most; the same name: the text's)."
    end
    -- (1.28.0) a text with All gamemodes brings it; the gamemodes that aren't in the text keep their own values and have
    -- its in the rest. An older text: this server's All gamemodes stays, and what the text's gamemodes have different
    -- from it becomes their own (they work as in the text).
    local what
    if istable(t.all) and istable(t.own) then
        what = "General, All gamemodes and " .. n .. " gamemode" .. (n == 1 and "" or "s") .. " change at once, for everyone on this server. Gamemodes that aren't in the text keep their own values; the rest of their settings is the same as the new All gamemodes."
    else
        what = "General and " .. n .. " gamemode" .. (n == 1 and "" or "s") .. " change at once, for everyone on this server (a text from before 1.28.0: All gamemodes stays as it is here, what they have different from it is their own). Gamemodes that aren't in the text stay as they are."
    end
    Derma_Query("Use the settings of " .. tostring(t.host or "?") .. " (" .. os.date("%d.%m.%Y %H:%M", tonumber(t.at) or 0) .. ")?\n" ..
        what .. icons .. "\n" ..
        "The settings as they are now stay in data/voice_studio/settings_before_import.json.",
        "Voice Studio", "Import", function() SendImport(t) end, "Cancel")
end

local function ExportWindow()
    local text = ExportText()
    TextWindow("Export all settings", "All settings of this server: General, All gamemodes, every gamemode, the ranges per map, your own quick ranges, and the Icon Studio's icons and pictures. Copy this text and paste it into Import on the other server.", text, false, {
        { "COPY THE TEXT", function()
            SetClipboardText(text)
            Status = { text = "✔ Copied. On the other server: General -> OTHER SERVERS -> Import", color = C.green }
        end, C.accent },
        { "CLOSE" }
    })
end

local function ImportWindow()
    TextWindow("Import settings", "Paste the text from Export on the other server (Ctrl + V).", "", true, {
        { "NEXT", function(text)
            local t = ReadExport(text)
            if not t then return "This is not a text from Export. Copy all of it and try again." end
            return function() AskImport(t) end
        end, C.accent },
        { "CANCEL" }
    })
end

--------------------------------------------------------------------------------
-- (1.28.0) ALL GAMEMODES IN THE MENU (sv_core.lua's ALL GAMEMODES). The owner: "I want our proximity to work generally
-- for everything and to have our 'profiles'/'gamemodes' to change things which doesn't fit us". All gamemodes has a page
-- laid out like a gamemode's ((1.29.0) its own tab): every gamemode has its values, setting by setting, unless it has
-- its own. On a gamemode's page a setting with its own value says what All gamemodes has there, with USE IT (BasePill:
-- the server's "follow"). (1.28.1) On All gamemodes' page a setting that gamemodes have as their own value shows an amber
-- button with them, which opens the own values panel (OWN VALUES below).
-- (1.29.0) The words. The owner: "Don't you think 'follow all gamemodes' may be confusing?" The menu says "the same as All
-- gamemodes" and "own value" everywhere; "follow" is only the name of the server's action and of the console command.
-- The arrows are drawn: ↺ and › aren't in the menus' fonts for sure (a box). VS.MenuOwnVersion counts the changes of the
-- settings, so the rows make their signs again only then.
--------------------------------------------------------------------------------
VS.MenuOwnVersion = VS.MenuOwnVersion or 0
local OV = {} -- (1.28.1) the own values panel (OWN VALUES, after SortedGamemodes)

-- How many own settings a gamemode has (the two distances as one)
VS.MenuOwnCount = function(scope)
    local n = 0
    for k, v in pairs(Data and Data.own and Data.own[scope] or {}) do
        if v == true and k ~= "silentRange" then n = n + 1 end
    end
    return n
end

-- A value as a short list shows it: ON / OFF, 8 m, 40 %, a choice's name
local function ShortValue(def, v)
    if def.kind == "bool" then return (v == true) and "ON" or "OFF" end
    if def.kind == "metres" then return Num(v) .. " m" end
    if def.kind == "percent" then return Num(v) .. " %" end
    if def.kind == "seconds" then return Num(v) .. " s" end
    if def.kind == "names" then -- (1.31.0) the radio channels' names: the first three, "+2" for more
        local list = {}
        for _, name in ipairs(VS.SplitNames(v)) do
            if name ~= "" then list[#list + 1] = name end
        end
        return (#list == 0) and "no names" or table.concat(list, " / ", 1, math.min(3, #list)) .. ((#list > 3) and ("  +" .. (#list - 3)) or "")
    end
    for _, c in ipairs(def.choices or {}) do
        if c[1] == v then return c[2] end
    end
    return tostring(v)
end

-- The gamemodes that have their own value in this setting, by title: { "Title value", ... } (at most max, then "and N
-- more"), and how many. installed: only the installed ones.
local function OwnNames(key, def, max, installed)
    local list = {}
    for _, g in ipairs(Data and Data.gamemodes or {}) do
        if Holder(g.name) and VS.MenuOwn(g.name, key) and (not installed or g.installed ~= false) then list[#list + 1] = g end
    end
    table.sort(list, function(a, b) return string.lower(a.title) < string.lower(b.title) end)
    local parts = {}
    for i, g in ipairs(list) do
        if i > max then
            parts[#parts + 1] = "and " .. (#list - max) .. " more"
            break
        end
        parts[#parts + 1] = g.title .. " " .. ShortValue(def, Get(g.name, key))
    end
    return parts, #list
end

-- A round arrow (counter-clockwise) around cx, cy, radius r, as ↺: an open circle, its head at the top pointing left
local function RoundArrow(cx, cy, r, col)
    surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
    local a0, a1, steps = math.rad(-200), math.rad(100), 16
    local px, py
    for i = 0, steps do
        local a = a0 + (a1 - a0) * i / steps
        local x, y = cx + math.cos(a) * r, cy - math.sin(a) * r
        if px then
            surface.DrawLine(px, py, x, y)
            surface.DrawLine(px + 1, py, x + 1, y) -- (two lines: thick enough at any text size)
        end
        px, py = x, y
    end
    -- the head: from the end on round (counter-clockwise), as wide as the line's bend
    local tx, ty = -math.sin(a1), -math.cos(a1) -- the way on round
    local nx, ny = math.cos(a1), -math.sin(a1) -- outwards
    local hl, hw = math.max(3, r * 0.75), math.max(2, r * 0.55)
    local tri = { { x = px + tx * hl, y = py + ty * hl }, { x = px + nx * hw, y = py + ny * hw }, { x = px - nx * hw, y = py - ny * hw } }
    -- (surface.DrawPoly only draws corners that go clockwise on the screen)
    local area = (tri[2].x - tri[1].x) * (tri[3].y - tri[1].y) - (tri[3].x - tri[1].x) * (tri[2].y - tri[1].y)
    if area < 0 then tri[2], tri[3] = tri[3], tri[2] end
    draw.NoTexture()
    surface.DrawPoly(tri)
end

-- (1.28.1) An arrow to the right (as ›, "open") around cx, cy, r: two lines, thick enough at any text size
local function Chevron(cx, cy, r, col)
    surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
    local x1, x2 = math.floor(cx - r * 0.45), math.floor(cx + r * 0.45)
    for o = 0, 1 do
        surface.DrawLine(x1 + o, cy - r, x2 + o, cy)
        surface.DrawLine(x2 + o, cy, x1 + o, cy + r)
    end
end
-- A cross (close, remove) around cx, cy, r: (1.29.2) two bars, as thick as the cross is big (thin lines before)
local function Cross(cx, cy, r, col)
    local long, thick = math.Round(r * 2.8), math.max(2, math.Round(r * 0.45))
    draw.NoTexture()
    surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
    surface.DrawTexturedRectRotated(cx, cy, long, thick, 45)
    surface.DrawTexturedRectRotated(cx, cy, long, thick, -45)
end

-- (1.28.1) A setting's value in a gamemode as the own values panel and the overview show it: the two distances as one
-- pair ("10 - 30 m"; 1.28.0 showed only "Fade starts at", 10 m, where the gamemodes had their own "Silent at")
local function ValueText(def, scope)
    if def.key == "fullRange" or def.key == "silentRange" then
        return Num(Get(scope, "fullRange")) .. " - " .. Num(Get(scope, "silentRange")) .. " m"
    end
    return ShortValue(def, Get(scope, def.key))
end

-- (1.28.1) Does this gamemode have the setting? ("Dead players and spectators talk to" isn't in TTT)
local function HasSetting(scope, key)
    for _, d in ipairs(VS.SettingsFor(scope)) do
        if d.key == key then return true end
    end
    return false
end

-- (the review of 1.28.1) Names in a question (Derma_Query): its window is as wide as its longest line, so the names go in
-- lines of up to about 560 px, not all in one (eight long ones were wider than the screen)
OV.Join = function(list)
    local lines, line = {}, ""
    for _, t in ipairs(list) do
        local add = (line == "") and t or (line .. ", " .. t)
        if line ~= "" and TextW("DermaDefault", add) > 560 then
            lines[#lines + 1] = line .. ","
            line = t
        else
            line = add
        end
    end
    if line ~= "" then lines[#lines + 1] = line end
    return table.concat(lines, "\n")
end

-- (1.28.1) These gamemodes are the same as All gamemodes again in this setting (key nil: in everything), shown at once as
-- the server does it ("follow" / "follow_all" sent by the caller; its answer brings the checked values). The two
-- distances go together.
local function FollowHere(names, key)
    local base = Data.all or {}
    for _, name in ipairs(names) do
        local own, p = Data.own and Data.own[name], Holder(name)
        if own and p then
            for k in pairs(own) do
                if key == nil or k == key or ((key == "fullRange" or key == "silentRange") and (k == "fullRange" or k == "silentRange")) then
                    own[k] = nil
                    if base[k] ~= nil then p[k] = base[k] end
                    -- (the review of 1.28.1) a slider's value still waiting (SetValue's 0.3 s) would come after the
                    -- "follow" and make it its own value again: it goes
                    timer.Remove("VoiceStudio_Set_" .. name .. "_" .. k)
                end
            end
        end
    end
    VS.MenuOwnVersion = VS.MenuOwnVersion + 1
    Status = { text = "● Sending...", color = C.amber }
    for _, c in ipairs(Controls) do
        if IsValid(c) and c.Sync then c:Sync() end
    end
end

-- (1.29.0) On a gamemode's page, at a setting it has as its own value: what All gamemodes has there ("All gamemodes:
-- 7.0 m") and USE IT with the round arrow, always in sight. The owner about CHANGED HERE (1.28.0), which told it in its
-- tooltip: "I need to hover my mouse to get to know what is going on". USE IT: the same as All gamemodes again (the
-- server's "follow"), shown at once. An own value that All gamemodes has too at the moment is still the gamemode's own (a
-- change of All gamemodes doesn't reach it), so it says that; of the two distances, own together, only one that differs
-- has the sign. p:Refresh(): as the values are now (SettingRow's Think, after a change); true when it changed.
local PILL = { bg = Color(58, 44, 18), text = Color(251, 191, 74), dark = Color(26, 18, 4), hover = Color(255, 196, 84) }
local function BasePill(parent, scope, def)
    local p = vgui.Create("DPanel", parent)
    p:SetVisible(false)
    p:SetTall(H("VS_Bdg") + S(10))
    p.vsText, p.vsW, p.vsFitW, p.vsFitFor, p.vsFitText = "", false, false, false, ""
    local label = "USE IT"
    local use = vgui.Create("DButton", p)
    use:SetText("")
    use:SetSize(TextW("VS_Bdg", label) + S(36), H("VS_Bdg") + S(4))
    use:SetTooltip("Use All gamemodes' value here: this gamemode's own value goes")
    use.Paint = function(s, w, h)
        draw.RoundedBox(math.floor(h / 2), 0, 0, w, h, s:IsHovered() and PILL.hover or C.amber)
        RoundArrow(S(15), h / 2, math.max(3, math.floor(h * 0.24)), PILL.dark)
        draw.SimpleText(label, "VS_Bdg", S(26), h / 2, PILL.dark, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    use.DoClick = function()
        Click()
        Send("follow", function()
            net.WriteString(scope)
            net.WriteString(def.key)
        end)
        FollowHere({ scope }, def.key)
    end
    p.vsUse = use
    local pair = def.key == "fullRange" or def.key == "silentRange"
    local other = (def.key == "fullRange") and "silentRange" or "fullRange"
    p.Refresh = function(s)
        local show, text = VS.MenuOwn(scope, def.key), ""
        if show then
            local base = Get(VS.BASE, def.key)
            local same = Get(scope, def.key) == base
            if same and pair and (def.key ~= "fullRange" or Get(scope, other) ~= Get(VS.BASE, other)) then show = false end
            local value = (def.kind == "metres") and string.format("%.1f m", tonumber(base) or 0) or ShortValue(def, base)
            text = (same and "Own value  ·  " or "") .. "All gamemodes: " .. value
        end
        local changed = s:IsVisible() ~= show or s.vsText ~= text
        if changed then
            s.vsText = text
            s.vsW = S(12) + TextW("VS_Bdg", text) + S(10) + use:GetWide() + S(3) -- (its whole width: SettingRow gives it less where the row has less)
            s:SetVisible(show)
        end
        return changed
    end
    p.PerformLayout = function(_, w, h) use:SetPos(w - use:GetWide() - S(3), math.floor((h - use:GetTall()) / 2)) end
    p.Paint = function(s, w, h)
        draw.RoundedBox(math.floor(h / 2), 0, 0, w, h, PILL.bg)
        if s.vsFitW ~= w or s.vsFitFor ~= s.vsText then
            s.vsFitW, s.vsFitFor = w, s.vsText
            s.vsFitText = FitText(s.vsText, "VS_Bdg", w - S(12) - S(10) - use:GetWide() - S(3))
        end
        draw.SimpleText(s.vsFitText, "VS_Bdg", S(12), h / 2, PILL.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    return p
end

-- (1.28.1) The gamemodes that have their own value in this setting, running one first, then installed, then by title
local function OwnGamemodes(key)
    local list = {}
    for _, g in ipairs(Data and Data.gamemodes or {}) do
        if Holder(g.name) and VS.MenuOwn(g.name, key) then list[#list + 1] = g end
    end
    table.sort(list, function(a, b)
        local ra, rb = a.name == Data.running, b.name == Data.running
        if ra ~= rb then return ra end
        if (a.installed ~= false) ~= (b.installed ~= false) then return a.installed ~= false end
        return string.lower(a.title) < string.lower(b.title)
    end)
    return list
end

-- (1.28.1) Up to max gamemode icons overlapping from x (each s big, the first on top, a dark ring around each); gives back
-- the width drawn
local function IconStack(list, x, y, s, max)
    local n = math.min(max, #list)
    if n == 0 then return 0 end
    local step = math.floor(s * 0.62)
    for i = n, 1, -1 do
        local ix = x + (i - 1) * step
        draw.RoundedBox(S(5), ix - S(2), y - S(2), s + S(4), s + S(4), C.panel)
        DrawGamemodeIcon(list[i], ix, y, s)
    end
    return s + (n - 1) * step
end

-- (1.28.1) On All gamemodes' page, under a setting: the gamemodes that have their own value in it, as one amber button
-- (up to three of their icons, "+N", "6 gamemodes have their own on / off" and an arrow); a click opens the own values
-- panel for the setting (OV.Open). Hidden while every gamemode is the same in it. The two distances are one pair: only
-- "Fade starts at" has it. s:Refresh() after a change of the own settings (SettingRow's Think).
local function OwnChip(parent, def)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b:SetVisible(false)
    b.vsList, b.vsW, b.vsFitW = {}, false, false
    local pair = def.key == "fullRange" or def.key == "silentRange"
    b.Refresh = function(s)
        local list = OwnGamemodes(def.key)
        local n = #list
        local what = pair and "distances" or ((def.kind == "bool") and "on / off" or (def.kind == "names") and "names" or "value")
        s.vsList = list
        s.vsText = n .. " gamemode" .. ((n == 1) and " has its own " or "s have their own ") .. what
        s.vsMore = (n > 3) and ("+" .. (n - 3)) or false
        local ic = H("VS_Bdg") + S(6)
        local iw = (n > 0) and (ic + (math.min(3, n) - 1) * math.floor(ic * 0.62)) or 0
        -- (its whole width: SettingRow makes it narrower where the row leaves less room)
        s.vsW = S(10) + iw + (s.vsMore and (S(6) + TextW("VS_Bdg", s.vsMore)) or 0) + S(10) + TextW("VS_Bdg", s.vsText) + S(30)
        s:SetSize(s.vsW, ic + S(10))
        s:SetTooltip("See which gamemodes have their own value in \"" .. (pair and "Fade starts at / Silent at" or def.label) .. "\", change one, or make them the same as All gamemodes")
        if s:IsVisible() ~= (n > 0) then s:SetVisible(n > 0) end
        return n
    end
    b.Paint = function(s, w, h)
        local hov = s:IsHovered()
        draw.RoundedBox(math.floor(h / 2), 0, 0, w, h, Color(C.amber.r, C.amber.g, C.amber.b, hov and 70 or 36))
        local list, text = s.vsList, s.vsText or ""
        local ic = h - S(10)
        local room = w - S(30) -- (the arrow's part on the right)
        -- (the review of 1.28.1) made narrower (a narrow window, big text): fewer icons first, then the text shortened,
        -- never under the arrow. Worked out again only for a new width or text.
        if s.vsFitW ~= w or s.vsFitFor ~= text then
            local step, tw = math.floor(ic * 0.62), TextW("VS_Bdg", text)
            local function Need(k)
                local more = #list - k
                return S(10) + ic + (k - 1) * step + ((more > 0) and (S(6) + TextW("VS_Bdg", "+" .. more)) or 0) + S(10) + tw
            end
            local n = math.min(3, #list)
            while n > 1 and Need(n) > room do n = n - 1 end
            local more = #list - n
            local x = S(10) + ((n > 0) and (ic + (n - 1) * step) or 0) + ((more > 0) and (S(6) + TextW("VS_Bdg", "+" .. more)) or 0)
            s.vsFitW, s.vsFitFor, s.vsFitN = w, text, n
            s.vsFitMore = (more > 0) and ("+" .. more) or false
            s.vsFitText = FitText(text, "VS_Bdg", math.max(S(10), room - x - S(10)))
        end
        local x = S(10) + IconStack(list, S(10), S(5), ic, s.vsFitN)
        if s.vsFitMore then
            x = x + S(6)
            draw.SimpleText(s.vsFitMore, "VS_Bdg", x, h / 2, C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            x = x + TextW("VS_Bdg", s.vsFitMore)
        end
        draw.SimpleText(s.vsFitText, "VS_Bdg", x + S(10), h / 2, hov and C.text or C.amber, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        Chevron(w - S(16), math.floor(h / 2), math.max(3, math.floor(h * 0.2)), hov and C.text or C.amber)
    end
    b.DoClick = function()
        Click()
        OV.Open("setting", def)
    end
    return b
end

-- All gamemodes' "Proximity voice": asks first, as it reaches every gamemode without its own on / off
local function AskBaseSwitch(on)
    local follow, other = 0, 0 -- (other: their own on / off isn't what this turns on or off)
    for _, g in ipairs(Data.gamemodes or {}) do
        if g.installed ~= false and Holder(g.name) then
            if not VS.MenuOwn(g.name, "enabled") then
                follow = follow + 1
            elseif (Get(g.name, "enabled") == true) ~= on then
                other = other + 1
            end
        end
    end
    local parts, own = OwnNames("enabled", VS.ProfileDef("enabled"), 6, true)
    local q = "Turn proximity voice " .. (on and "ON" or "OFF") .. " in All gamemodes?\n" .. follow .. " installed gamemode" ..
        (follow == 1 and " is" or "s are") .. " the same as All gamemodes in this and change" .. (follow == 1 and "s" or "") .. " with it at once."
    if own > 0 then q = q .. "\n" .. own .. (own == 1 and " keeps its" or " keep their") .. " own on / off:\n" .. OV.Join(parts) .. "." end
    -- (1.29.2: EVERY GAMEMODE, which changed these too, is gone)
    if other > 0 then q = q .. "\nTo change " .. (own == 1 and "it" or "them") .. " too: the amber button under this switch." end
    Derma_Query(q, "Voice Studio", on and "Turn ON" or "Turn OFF", function() SetValue(VS.BASE, "enabled", on) end, "Cancel")
end

--------------------------------------------------------------------------------
-- CONTROLS: each reads its value from Data (Sync) and sends changes with SetValue
--------------------------------------------------------------------------------
local function MakeSwitch(parent, scope, def)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b:SetSize(S(60), S(30))
    b.anim = Get(scope, def.key) and 1 or 0
    b.Paint = function(s, w, h)
        local on = Get(scope, def.key) == true
        s.anim = math.Approach(s.anim, on and 1 or 0, RealFrameTime() * 8)
        local a = s.anim
        local track = Color(Lerp(a, C.line.r, C.green.r), Lerp(a, C.line.g, C.green.g), Lerp(a, C.line.b, C.green.b))
        draw.RoundedBox(math.floor(h / 2), 0, 0, w, h, track)
        local m = S(3)
        local k = h - m * 2
        draw.RoundedBox(math.floor(k / 2), m + (w - k - m * 2) * a, m, k, k, s:IsHovered() and Color(255, 255, 255) or Color(225, 232, 242))
    end
    b.DoClick = function()
        Click()
        local on = not (Get(scope, def.key) == true)
        if scope == VS.BASE and def.key == "enabled" then return AskBaseSwitch(on) end -- (1.28.0)
        SetValue(scope, def.key, on)
    end
    b.Sync = function() end -- Paint reads the value every frame
    return b
end

-- A slider's number box: a typed value counts when Enter is pressed or the box is left, not at every key. GMod's own
-- DNumSlider takes every key as a value: typing 20 sent 2 first, "Silent at" 2 is closer than "Full volume" 10, so the
-- server moved "Full volume" down to 1, and it stayed there (a cleared box even sent the lowest value). The box is also
-- wide enough for the largest value ("150.0" showed as "50.0"). step: a typed number is rounded to the slider's step
-- first, so the box shows what is kept (42 in a slider of 5 % steps is 40). minW: the box's smallest width. Also used
-- by !voice (cl_players.lua), through VS.UI.
local function TypedOnEnter(s, decimals, widest, step, minW)
    local box = s.TextArea
    box:SetWide(math.max(minW or S(58), TextW("VS_Lbl", widest) + S(18)))
    -- a key only remembers what the slider had when the typing began (GMod's own OnChange set the value at every key);
    -- nil = nothing typed since the last Enter or leaving the box
    local typedOver
    box.OnChange = function()
        if typedOver == nil then typedOver = tonumber(s:GetValue()) or 0 end
    end
    -- a value as the box writes it: on the step, with the slider's decimals (rounded, never cut)
    local function Text(v)
        if step then v = math.Round(v / step) * step end
        return (decimals > 0) and string.format("%." .. decimals .. "f", v) or tostring(math.Round(v))
    end
    -- the box shows the slider's value: kept inside the limits and on the step, or the value from before after a
    -- wrong text
    local function Show(t)
        t:SetText(Text(tonumber(s:GetValue()) or 0))
    end
    local function Commit(t)
        local v = tonumber(string.Trim(tostring(t:GetText() or "")))
        if v and step then v = math.Round(v / step) * step end
        if v then s:SetValue(v) end
        Show(t)
    end
    box.OnEnter = function(t)
        typedOver = nil
        Commit(t)
    end
    -- Leaving the box: the game takes the keyboard from the box a frame after a click elsewhere, so a click on this
    -- slider's bar has already moved it by now. That click is newer than the typed number: it stays, and the box shows
    -- it. (Before, the typed 30 came back over a click at 10.) Nothing typed: the box only shows the value again.
    local function Leave(t)
        local over = typedOver
        typedOver = nil
        if over ~= nil and math.abs((tonumber(s:GetValue()) or 0) - over) < 0.0001 then
            Commit(t)
        else
            Show(t)
        end
    end
    -- (1.22.0) the same rule for the Icon Studio (cl_studio_menu.lua E.FlushTyped), which takes a typed number at the
    -- click that moves on, before the box loses the keyboard: a newer change meanwhile (the wheel) stays
    box.vsFlush = Leave
    local lose = box.OnLoseFocus
    box.OnLoseFocus = function(t)
        Leave(t)
        if isfunction(lose) then lose(t) end
    end
    -- Given back for the slider's OnValueChanged: after a drag the box shows the number that is kept. GMod writes the
    -- box of a slider without decimals with "%i", and the 64-bit game cuts that: 42.7 showed 42 while 43 was saved, and
    -- 212.7 % showed 212 while 215 was kept. Not while the box has the keyboard (as GMod's own rule).
    return function(v)
        if vgui.GetKeyboardFocus() == box then return end
        box:SetText(Text(tonumber(v) or 0))
    end
end
VS.UI.TypedOnEnter = TypedOnEnter

-- "metres" (steps of 0.5), "percent" and "seconds" (steps of 5)
local function MakeSlider(parent, scope, def)
    local percent = def.kind == "percent" or def.kind == "seconds"
    local s = vgui.Create("DNumSlider", parent)
    s:SetSize(S(330), S(34))
    s:SetMin(def.min)
    s:SetMax(def.max)
    s:SetDecimals(percent and 0 or 1)
    s.Label:SetVisible(false)
    s.PerformLayout = function(p) p.Label:SetWide(0) end
    local showKept = TypedOnEnter(s, percent and 0 or 1, percent and tostring(def.max) or string.format("%.1f", def.max), percent and 5 or 0.5)
    s.TextArea:SetFont("VS_Lbl")
    s.TextArea:SetTextColor(C.text)
    s.Slider.Knob:SetSize(S(16), S(16))
    s.syncing = true
    s:SetValue(tonumber(Get(scope, def.key)) or def.default)
    s.syncing = false
    s.OnValueChanged = function(p, v)
        if p.syncing then return end
        v = tonumber(v) or def.default
        v = percent and (math.Round(v / 5) * 5) or (math.Round(v * 2) / 2)
        v = math.Clamp(v, def.min, def.max)
        showKept(v)
        if v == Get(scope, def.key) then return end
        SetValue(scope, def.key, v, 0.3)
    end
    s.Sync = function(p)
        if p:IsEditing() then return end
        local v = tonumber(Get(scope, def.key)) or def.default
        if math.abs((tonumber(p:GetValue()) or 0) - v) < 0.01 then return end
        p.syncing = true
        p:SetValue(v)
        p.syncing = false
    end
    return s
end

local function MakeChoice(parent, scope, def)
    local cb = vgui.Create("DComboBox", parent)
    cb:SetSize(S(270), S(34))
    cb:SetFont("VS_Txt")
    cb:SetSortItems(false)
    local ids = {}
    for i, c in ipairs(def.choices) do
        cb:AddChoice(c[2], c[1])
        ids[c[1]] = i
    end
    cb.Sync = function(p)
        local id = ids[Get(scope, def.key)]
        if not id or p:GetSelectedID() == id then return end
        p.syncing = true
        p:ChooseOptionID(id)
        p.syncing = false
    end
    cb.OnSelect = function(p, _, _, value)
        if p.syncing or value == Get(scope, def.key) then return end
        Click()
        SetValue(scope, def.key, value)
    end
    cb:Sync()
    return cb
end

-- (1.31.0) "names" (the radio's "Channel names"): a box for each channel, with its number over it ("Channel 8  ·  locked", in
-- amber, while "Locked radio channels" has it), four, two or one beside each other. A typed name counts at Enter (which goes on
-- to the next box) or when the box is left. It lies under its row's texts, as wide as the row (SettingRow, OV.SettingRowFor):
-- c.vsHigh(w) is how high it is then.
local function MakeNames(parent, scope, def)
    local c = vgui.Create("DPanel", parent)
    c.vsBoxes = {}
    local function Keep(box)
        if not box.vsTyped then return end -- (nothing typed: another admin's new name isn't put back to the old one)
        box.vsTyped = false
        local names = VS.SplitNames(Get(scope, def.key))
        local was = VS.JoinNames(names)
        names[box.vsCh] = box:GetText() or ""
        local now = VS.JoinNames(names)
        box:SetText(VS.SplitNames(now)[box.vsCh]) -- (as it is kept: 20 letters, one line)
        if now ~= was then SetValue(scope, def.key, now) end
    end
    for ch = 1, VS.RADIO_CHANNELS do
        local box = vgui.Create("DTextEntry", c)
        box.vsCh, box.vsTyped = ch, false
        box:SetFont("VS_Txt")
        box:SetPlaceholderText(tostring(ch))
        box.OnChange = function(s) s.vsTyped = true end
        box.OnEnter = Keep
        local lose = box.OnLoseFocus
        box.OnLoseFocus = function(s)
            Keep(s)
            if isfunction(lose) then lose(s) end
        end
        c.vsBoxes[ch] = box
    end
    c.Sync = function(s)
        local names = VS.SplitNames(Get(scope, def.key))
        for ch, box in ipairs(s.vsBoxes) do
            if not box.vsTyped and box:GetText() ~= names[ch] then box:SetText(names[ch]) end
        end
    end
    c:Sync()
    local GAP, BOX = S(10), S(34)
    local LABEL = H("VS_Bdg") + S(4)
    local function Cols(w) return (w >= S(150) * 4 + GAP * 3) and 4 or (w >= S(150) * 2 + GAP) and 2 or 1 end
    c.vsHigh = function(w) return math.ceil(VS.RADIO_CHANNELS / Cols(w)) * (LABEL + BOX + GAP) - GAP end
    c.PerformLayout = function(s, w)
        local cols = Cols(w)
        local bw = math.floor((w - GAP * (cols - 1)) / cols)
        for i, box in ipairs(s.vsBoxes) do
            box:SetSize(bw, BOX)
            box:SetPos((i - 1) % cols * (bw + GAP), math.floor((i - 1) / cols) * (LABEL + BOX + GAP) + LABEL)
        end
    end
    c.Paint = function(s)
        local open = VS.RADIO_CHANNELS - (tonumber(Get(scope, "radioLocked")) or 0)
        for i, box in ipairs(s.vsBoxes) do
            local x, y = box:GetPos()
            draw.SimpleText("Channel " .. i .. ((i > open) and "  ·  locked" or ""), "VS_Bdg", x + S(2), y - LABEL, (i > open) and C.amber or C.sub)
        end
    end
    return c
end

-- A key: click it, then press the key; right-click = no key
local function MakeKey(parent, scope, def)
    local b = vgui.Create("DBinder", parent)
    b:SetSize(S(170), S(34))
    b:SetFont("VS_Bdg")
    b:SetTextColor(C.text)
    b.Paint = function(s, w, h)
        draw.RoundedBox(S(6), 0, 0, w, h, (s.Trapping and C.accent) or (s:IsHovered() and C.btnHover) or C.btn)
    end
    b:SetValue(tonumber(Get(scope, def.key)) or def.default)
    b.OnChange = function(s, num) -- set after SetValue, so building the row doesn't send it
        if s.syncing or num == Get(scope, def.key) then return end
        Click()
        SetValue(scope, def.key, num)
    end
    b.Sync = function(s)
        if s.Trapping then return end
        local v = tonumber(Get(scope, def.key)) or def.default
        if s:GetValue() == v then return end
        s.syncing = true
        s:SetValue(v)
        s.syncing = false
    end
    return b
end

-- A setting's control, by its kind (in Controls: Sync at every change)
local function MakeControl(parent, scope, def)
    local kind = def.kind
    local make = (kind == "bool") and MakeSwitch or (kind == "metres" or kind == "percent" or kind == "seconds") and MakeSlider or
        (kind == "key") and MakeKey or (kind == "names") and MakeNames or MakeChoice
    local c = make(parent, scope, def)
    Controls[#Controls + 1] = c
    return c
end

-- A style for the icons above heads (def.picker "talk" / "type", General): name and explanation on top, then a
-- tile for each style that shows it moving (cl_hud.lua, the same tiles as in !voice). The row grows to fit.
local function PickerRow(parent, scope, def)
    local row = vgui.Create("DPanel", parent)
    row:Dock(TOP)
    row:DockMargin(0, 0, 0, S(8))
    row:SetTall(S(190))
    row.vsKey = def.key -- (1.26.4, as SettingRow's)
    local names = {}
    for _, c in ipairs(def.choices) do names[c[1]] = c[2] end
    local picker = VS.IconStylePicker(row, {
        kind = def.picker,
        get = function() return Get(scope, def.key) or def.default end,
        set = function(id) SetValue(scope, def.key, id) end,
        names = function(id) return names[id] or id end
    })
    picker.Sync = function() end -- the tiles read the setting while they draw
    Controls[#Controls + 1] = picker
    row.lines = {}
    local function Top() return S(12) + H("VS_Lbl") + S(4) end
    row.PerformLayout = function(s, w, h)
        s.lines = Wrap(def.desc, "VS_Txt", math.max(S(120), w - S(36)))
        local y = Top() + #s.lines * LineH("VS_Txt") + S(10)
        picker:SetPos(S(18), y)
        picker:SetWide(w - S(36))
        picker:InvalidateLayout(true)
        local want = y + picker:GetTall() + S(14)
        if h ~= want then
            s:SetTall(want)
            local scroll = IsValid(s:GetParent()) and s:GetParent():GetParent()
            if IsValid(scroll) then scroll:InvalidateLayout() end
        end
    end
    row.Paint = function(s, w, h)
        draw.RoundedBox(S(8), 0, 0, w, h, C.row)
        local query = OV.Query(scope) -- (1.29.0)
        if query ~= "" and Matches(query, def.label, def.desc) then
            draw.RoundedBoxEx(S(8), 0, 0, S(4), h, C.accent, true, false, true, false)
        end
        draw.SimpleText(def.label, "VS_Lbl", S(18), S(12), C.text)
        for i, l in ipairs(s.lines) do
            draw.SimpleText(l, "VS_Txt", S(18), Top() + (i - 1) * LineH("VS_Txt"), C.sub)
        end
    end
    return row
end

-- (1.23.0) General -> "Icons players can pick", right under "Players pick their own icon, for everyone": every icon of
-- each kind (the built-in styles, then the Icon Studio's) as a tile; a click blocks it for players or allows it again
-- (sv_core.lua, "icon_block"). The tile shows the new state at once; the server's icons message confirms it
-- (VS.BlockedIcons) and makes the tiles again when the icons change. Not one of sh_config.lua's settings: those also make
-- the console commands, the export's General and the help.
local BLOCK_TITLE = "Icons players can pick"
local BLOCK_DESC = "Click an icon to block or allow it. Players can't pick a blocked icon in !voice (for themselves, or for everyone when the switch above is on); those who use one get the server's icon. The server's icons above can still be any icon."
local function BlockRow(parent)
    local row = vgui.Create("DPanel", parent)
    row:Dock(TOP)
    row:DockMargin(0, 0, 0, S(8))
    row:SetTall(S(300))
    row.lines = {}
    row.kinds = {}
    for _, kind in ipairs({ "talk", "type" }) do
        local names = {}
        for _, d in ipairs(VS.GeneralSettings) do
            if d.picker == kind then
                for _, c in ipairs(d.choices) do names[c[1]] = c[2] end
            end
        end
        local picker = VS.IconStylePicker(row, {
            kind = kind,
            toggle = true,
            get = function() return false end,
            blocked = function(id) return VS.IconBlocked(id, kind) end,
            set = function(id)
                local now = not VS.IconBlocked(id, kind)
                VS.BlockedIcons[kind][id] = now or nil -- (shown at once; the server's icons message confirms it)
                Send("icon_block", function()
                    net.WriteString(kind)
                    net.WriteString(id)
                    net.WriteBool(now)
                end)
            end,
            names = function(id) return names[id] or id end
        })
        row.kinds[#row.kinds + 1] ={ kind = kind, picker = picker, label = (kind == "talk") and "Talking" or "Typing", y = 0, countY = 0 }
    end
    local function Top() return S(12) + H("VS_Lbl") + S(4) end
    row.PerformLayout = function(s, w, h)
        s.lines = Wrap(BLOCK_DESC, "VS_Txt", math.max(S(120), w - S(36)))
        local y = Top() + #s.lines * LineH("VS_Txt") + S(10)
        for _, k in ipairs(s.kinds) do
            k.y = y
            y = y + H("VS_Lbl") + S(6)
            k.picker:SetPos(S(18), y)
            k.picker:SetWide(w - S(36))
            k.picker:InvalidateLayout(true)
            y = y + k.picker:GetTall() + S(6)
            k.countY = y
            y = y + H("VS_Bdg") + S(12)
        end
        local want = y + S(2)
        if h ~= want then
            s:SetTall(want)
            local scroll = IsValid(s:GetParent()) and s:GetParent():GetParent()
            if IsValid(scroll) then scroll:InvalidateLayout() end
        end
    end
    row.Paint = function(s, w, h)
        draw.RoundedBox(S(8), 0, 0, w, h, C.row)
        local query = OV.Query("general") -- (1.29.0)
        if query ~= "" and Matches(query, BLOCK_TITLE, BLOCK_DESC) then
            draw.RoundedBoxEx(S(8), 0, 0, S(4), h, C.accent, true, false, true, false)
        end
        draw.SimpleText(BLOCK_TITLE, "VS_Lbl", S(18), S(12), C.text)
        for i, l in ipairs(s.lines) do
            draw.SimpleText(l, "VS_Txt", S(18), Top() + (i - 1) * LineH("VS_Txt"), C.sub)
        end
        for _, k in ipairs(s.kinds) do
            -- how many of these icons players can pick
            local open, all = 0, 0
            for _, b in ipairs(k.picker.tiles) do
                all = all + 1
                if not VS.IconBlocked(b.blockId, k.kind) then open = open + 1 end
            end
            draw.SimpleText(k.label, "VS_Lbl", S(18), k.y, C.text)
            draw.SimpleText("Players can pick " .. open .. " of " .. all, "VS_Bdg", S(18), k.countY, (open < all) and C.amber or C.sub)
        end
    end
    return row
end

-- (1.26.4) A title over some rows of a settings page (like !voice's MY VOICE), and a short line under it when it has
-- one. first: the page's first title (no room above it).
local function SectionTitle(parent, title, intro, first)
    local p = vgui.Create("DPanel", parent)
    p:Dock(TOP)
    p:DockMargin(0, first and 0 or S(12), 0, S(6))
    p:SetTall(H("VS_Lbl"))
    p.lines = {}
    p.vsTitle = title
    p.PerformLayout = function(s, w, h)
        s.lines = intro and Wrap(intro, "VS_Txt", math.max(S(120), w - S(8))) or {}
        local want = H("VS_Lbl") + ((#s.lines > 0) and (S(3) + #s.lines * LineH("VS_Txt")) or 0)
        if h ~= want then
            s:SetTall(want)
            local scroll = IsValid(s:GetParent()) and s:GetParent():GetParent()
            if IsValid(scroll) then scroll:InvalidateLayout() end
        end
    end
    p.Paint = function(s)
        draw.SimpleText(title, "VS_Lbl", S(4), 0, C.accent)
        for i, l in ipairs(s.lines) do
            draw.SimpleText(l, "VS_Txt", S(4), H("VS_Lbl") + S(3) + (i - 1) * LineH("VS_Txt"), C.sub)
        end
    end
    return p
end

-- (1.26.4) A setting's value that counts as on, for the rows that belong to it: a switch that is on, a number above 0
-- ("Mic spam limit"), a choice other than "off" (the "Player volumes" button)
local function IsOn(v)
    if isbool(v) then return v end
    if isnumber(v) then return v > 0 end
    if isstring(v) then return v ~= "off" and v ~= "" end
    return false
end
local OFF_ALPHA = 110 -- (1.27.2) such a row while the setting it belongs to is off (1.26.4 - 1.27.1: its control at 140)

-- (1.29.0) what is typed in the search box of this page: the one over ONE GAMEMODE's list, or General's and All
-- gamemodes' own
OV.Query = function(scope)
    return (scope == "general" or scope == VS.BASE) and State.find or State.search
end

-- (1.29.0) General's "Christmas look": this server's icon above heads with the hat (without it while the switch is off)
function VS.Xmas.Picture(row, x, y, w, h)
    local style = VS.ServerTalkStyle()
    local high, wide = VS.IconStyleHeight("talk", style, 100) / 100, VS.IconStyleWidth("talk", style, 100) / 100
    local size = math.max(8, math.floor(math.min((h - S(4)) / (high + 0.42), (w - S(8)) / math.max(0.1, wide + 0.1))))
    local cx, tip = math.floor(x + w / 2), y + h - S(2)
    VS.DrawTalkStyle(style, cx, tip, size, 0.5 + 0.5 * math.sin(RealTime() * 2.5), 1, 2, LocalPlayer(), row:LocalToScreen(0, 0))
    if Get("general", "christmas") ~= false and VS.Xmas.Hat then VS.Xmas.Hat(style, cx, tip, size, 1, 2) end
end

-- One setting: name and explanation on the left, the control on the right ((1.31.0) the channels' names: under them, as wide
-- as the row). The row grows to fit the text.
-- (1.26.4) opts (all can be left out):
--   under = the key of the setting this one belongs to, right above it: a row that only does something while that one is
--     on. It sits further right with a line from the left, and while that setting is off its name is grey and (1.27.2)
--     the whole row much paler (it still works, so it can be set first).
--   when = (1.26.5) the value of that setting that counts as on, for a choice (no row uses it since 1.27.0: it was for
--     "Louder 3D voices" under "3D or flat sound"); without it IsOn decides.
--   next = the row after this one belongs to it or to the same setting: no room under this one (that row keeps the room
--     above its own box), so the line runs on unbroken.
--   note = { text, color }: a line under the explanation (a gamemode's round info, its teams right now, TTT). (1.27.0)
--     text can be a function that gives it as it is now (whisper / shout's distances): the row looks at it in Think.
--   pic = { w, h, draw }: (1.29.0) a picture left of the control, draw(row, x, y, w, h) (General's "Christmas look").
local function SettingRow(parent, scope, def, opts)
    if def.picker then return PickerRow(parent, scope, def) end
    opts = opts or {}
    local ox = opts.under and S(28) or 0 -- where the row's box starts
    -- (the review) a row under another one keeps the room above its box itself: the game draws a row only inside its own
    -- area, so a line drawn in a gap between two rows would never show; this way the line from the row above runs through
    local oy = opts.under and S(3) or 0
    local row = vgui.Create("DPanel", parent)
    row:Dock(TOP)
    row:DockMargin(0, 0, 0, opts.next and 0 or S(8))
    row:SetTall(S(70) + oy)
    row.vsKey, row.vsUnder = def.key, opts.under
    row.vsFlash = 0 -- (1.28.1) OV.OpenPage
    -- (1.28.0) ALL GAMEMODES: on a gamemode's page what All gamemodes has, at a setting with an own value ((1.29.0)
    -- BasePill); on All gamemodes' page (1.28.1) the button with the gamemodes that have their own value in it (OwnChip;
    -- the two distances: under "Fade starts at" only). They look again in Think after a change (VS.MenuOwnVersion). (Made
    -- before the control: the control stays the row's last button.)
    local pill = (scope ~= "general" and scope ~= VS.BASE and VS.IsBaseKey(def.key)) and BasePill(row, scope, def) or nil
    row.vsPill = pill or false
    local pic = opts.pic
    local follow = (scope == VS.BASE and def.key ~= "silentRange") and OwnChip(row, def) or nil
    -- (1.28.1) All gamemodes' page is about every gamemode: "Off: this gamemode's normal voice chat" there read as if
    -- about one gamemode
    local desc = def.desc
    if scope == VS.BASE then
        desc = string.Replace(string.Replace(tostring(desc or ""), "this gamemode's", "each gamemode's"), "in this gamemode", "in each gamemode")
    end
    local ctrl, wide = MakeControl(row, scope, def), def.kind == "names"
    row.lines, row.noteLines = {}, {}
    -- the explanation starts under the name; (1.26.4) the note under the explanation
    local function Top() return oy + S(12) + H("VS_Lbl") + S(4) end
    local function NoteTop(s) return Top() + #s.lines * LineH("VS_Txt") + S(4) end
    local liveNote = opts.note ~= nil and isfunction(opts.note[1]) -- (1.27.0)
    local function NoteText()
        if not opts.note then return nil end
        if liveNote then return tostring(opts.note[1]() or "") end
        return opts.note[1]
    end
    row.PerformLayout = function(s, w, h)
        local cw = wide and 0 or ctrl:GetWide()
        local tw = math.max(S(120), w - ox - cw - S(60) - (pic and (pic.w + S(14)) or 0))
        s.lines = Wrap(desc, "VS_Txt", tw)
        local note = NoteText()
        s.vsNote = note
        s.noteLines = (note and note ~= "") and Wrap(note, "VS_Txt", tw) or {}
        local textH = (#s.noteLines > 0) and (NoteTop(s) + #s.noteLines * LineH("VS_Txt")) or (Top() + #s.lines * LineH("VS_Txt"))
        -- (1.28.1) the own values' button under the text; (1.29.0) All gamemodes' value after the name, or under the text
        -- where the name leaves no room for it
        if follow and follow:IsVisible() then
            -- (as wide as it needs, but no wider than the text: it grows back in a wider window)
            local fw = math.min(tonumber(follow.vsW) or follow:GetWide(), tw)
            if follow:GetWide() ~= fw then follow:SetWide(fw) end
            follow:SetPos(ox + S(18), textH + S(8))
            textH = textH + S(8) + follow:GetTall()
        end
        if pill and pill:IsVisible() then
            local lx = ox + S(18) + TextW("VS_Lbl", def.label) + S(12)
            local pw = tonumber(pill.vsW) or pill:GetWide()
            local under = lx + pw > ox + S(18) + tw
            if under then pw = math.min(pw, tw) end
            if pill:GetWide() ~= pw then pill:SetWide(pw) end
            if under then
                pill:SetPos(ox + S(18), textH + S(6))
                textH = textH + S(6) + pill:GetTall()
            else
                pill:SetPos(lx, oy + S(12) + math.floor((H("VS_Lbl") - pill:GetTall()) / 2))
            end
        end
        if wide then
            ctrl:SetPos(ox + S(18), textH + S(10))
            ctrl:SetSize(w - ox - S(36), ctrl.vsHigh(w - ox - S(36)))
            textH = textH + S(10) + ctrl:GetTall() + S(4)
        end
        local want = math.max(S(70) + oy, textH + S(12), pic and (oy + pic.h + S(12)) or 0)
        if h ~= want then
            s:SetTall(want)
            local scroll = IsValid(s:GetParent()) and s:GetParent():GetParent()
            if IsValid(scroll) then scroll:InvalidateLayout() end
        end
        if not wide then ctrl:SetPos(w - cw - S(16), oy + math.floor((want - oy - ctrl:GetTall()) / 2)) end
    end
    -- (1.26.4) a row that belongs to the setting above it: paler while that one is off (it does nothing then). (1.27.2) The
    -- owner: "We can see the grey out part but it is not showing so much of it": the whole row fades (OFF_ALPHA), its
    -- box, texts and control, not only the control.
    local function Off()
        if opts.under == nil then return false end
        local v = Get(scope, opts.under)
        if opts.when ~= nil then return v ~= opts.when end
        return not IsOn(v)
    end
    if opts.under or liveNote then
        row.Think = function(s)
            local off = Off()
            if s.vsOff ~= off then
                s.vsOff = off
                s:SetAlpha(off and OFF_ALPHA or 255)
            end
            if liveNote and s.vsNote ~= NoteText() then s:InvalidateLayout() end -- (1.27.0)
        end
    end
    if pill or follow then
        -- (1.28.0) the marks as the own settings are now: looked at again only after a change (VS.MenuOwnVersion)
        local first = row.Think
        row.Think = function(s)
            if first then first(s) end
            if s.vsOwnV == VS.MenuOwnVersion then return end
            s.vsOwnV = VS.MenuOwnVersion
            if pill and pill:Refresh() then s:InvalidateLayout() end
            if follow then
                local was, w0 = follow:IsVisible(), follow:GetWide()
                follow:Refresh()
                if follow:IsVisible() ~= was or follow:GetWide() ~= w0 then s:InvalidateLayout() end
            end
        end
    end
    row.Paint = function(s, w, h)
        if opts.under then
            -- the line from the setting above (from this row's top, the edge of the row above): down on the left, then
            -- across to this row's box at its name; on down to the next row when that one belongs to it too
            local lx, lw = S(12), math.max(2, S(2))
            local mid = oy + math.floor(math.min((h - oy) / 2, S(12) + H("VS_Lbl") / 2))
            surface.SetDrawColor(C.link.r, C.link.g, C.link.b, 255)
            surface.DrawRect(lx, 0, lw, opts.next and h or (mid + lw))
            surface.DrawRect(lx, mid, ox - lx, lw)
        end
        draw.RoundedBox(S(8), ox, oy, w - ox, h - oy, C.row)
        -- the search box marks the settings that match
        local query = OV.Query(scope)
        if query ~= "" and Matches(query, def.label, desc) then
            draw.RoundedBoxEx(S(8), ox, oy, S(4), h - oy, C.accent, true, false, true, false)
        end
        -- (1.28.1) opened from the own values panel at this setting (OV.OpenPage): an amber frame that fades in 2 s
        local flash = (tonumber(s.vsFlash) or 0) - RealTime()
        if flash > 0 then
            surface.SetDrawColor(C.amber.r, C.amber.g, C.amber.b, math.floor(255 * math.min(1, flash)))
            surface.DrawOutlinedRect(ox, oy, w - ox, h - oy, math.max(2, S(2)))
        end
        draw.SimpleText(def.label, "VS_Lbl", ox + S(18), oy + S(12), Off() and C.sub or C.text)
        if pic then pic.draw(s, w - ctrl:GetWide() - S(30) - pic.w, oy + math.floor((h - oy - pic.h) / 2), pic.w, pic.h) end
        local top = Top()
        for i, l in ipairs(s.lines) do
            draw.SimpleText(l, "VS_Txt", ox + S(18), top + (i - 1) * LineH("VS_Txt"), C.sub)
        end
        if #s.noteLines > 0 then
            local ny = NoteTop(s)
            for i, l in ipairs(s.noteLines) do
                draw.SimpleText(l, "VS_Txt", ox + S(18), ny + (i - 1) * LineH("VS_Txt"), (opts.note and opts.note[2]) or C.accent)
            end
        end
    end
    if pill or follow then row:Think() end -- (1.28.0: the marks right away, not one frame later)
    return row
end

-- (1.27.0) THE SOUND PREVIEW on a gamemode's page (1.26.4 - 1.26.5: a chart under the two distances): how loud a talker
-- is at each distance, from 0 m to a bit past "Silent at", as players hear it. Chips: Normal / Whisper / Shout, Behind a
-- wall, Under water. The bright part is what players hear: in 3D (two standing players, the talker in front) with the
-- game's own 3D fade, and behind a wall its own wall part (a talker fully behind it), and what Voice Studio makes up for:
-- only the quieter fade counts, and (1.27.1) behind a wall the quieter wall part on it (LOUDER 3D VOICES and WALLS in
-- sv_core.lua). The pale part above it is Voice Studio's own volume (what its settings alone give). The mouse over the
-- bars shows the distance and the volume there; a line under them: loudest, half volume at, silent at, at 10 m. It
-- follows the setting being changed (PreviewFollow above SetValue). HIDE folds it to its title (kept while the game runs,
-- like the chips).
-- (1.27.2) Where it is. The owner: the two switches ("Proximity voice", "Only during a round") first, the preview where
-- the sound settings begin (HOW FAR VOICES REACH, HOW VOICES SOUND, WHISPER AND SHOUT, marked preview = true in LAYOUT),
-- moving down with you while you scroll through them and stopping at WHO HEARS WHOM ("We don't need to have it all the
-- way down"). Its place in the page is a spot: an empty panel as tall as the preview (PreviewSpot); the preview lies on
-- the settings' scroll canvas over it and over the rows that scroll under it (p:Follow), never above its spot or past
-- the stop (an empty panel where WHO HEARS WHOM begins). PIN TO TOP put it back above the settings, where it stays as in
-- 1.27.0 - 1.27.1 (saved on this PC: cookie voice_studio_preview_pinned); UNPIN brought it back down. HIDE stays.
-- (the review of 1.27.2) It moves down only while it leaves about two rows of the settings in sight under it (ROOM): in a
-- small window or with big text it stays on its spot and scrolls away like a row. It shows only once the game has placed
-- its spot (a page just made gets its places at the end of the frame), and its spot changes with it in the same frame.
-- (1.27.3) The owner after trying 1.27.2: "an option for the sound preview just to put this back on the place without
-- moving it". PIN TO TOP / UNPIN became one button with three places (PLACES in SoundPreview): Moves with you (1.27.2's
-- way, the default), Stays in place (on its spot under the two switches, never moving: it scrolls away like a row) and
-- Always on top (1.27.2's PIN TO TOP). Saved on this PC in the same cookie: 0, 1 (on top: a PC that pinned it in 1.27.2
-- keeps it there) or 2. The line under the bars starts with where full volume ends ("Full volume up to"): with 3D sound
-- the game's own fade begins at about 1.8 m whatever "Fade starts at" says (Lua can only make a voice quieter); with flat
-- sound it is "Fade starts at". Only there the bars are green and a volume says 100 %.
local GAME_WALL = (VS.OBSCURED_STEP or 0.7328) ^ 3 -- the game's own wall part, the talker fully behind the wall
local SEP = "   |   " -- (as INFO_SEP in LIVE CHECK, cl_players.lua)
local PREVIEW_CHIPS = { { "normal", "Normal" }, { "whisper", "Whisper" }, { "shout", "Shout" }, { "wall", "Behind a wall" }, { "water", "Under water" } }

-- The distances the preview shows: fade starts at, silent at (metres), for its Normal / Whisper / Shout chip
local function PreviewRange(scope)
    local full, silent = tonumber(Get(scope, "fullRange")) or 8, tonumber(Get(scope, "silentRange")) or 20
    local scale = 1
    if State.pvMode == "whisper" then
        scale = (tonumber(Get(scope, "whisperRange")) or 35) / 100
    elseif State.pvMode == "shout" then
        scale = (tonumber(Get(scope, "shoutRange")) or 200) / 100
    end
    return full * scale, math.max(silent, full + 1) * scale, scale
end

-- What players hear at m metres (0-1), and Voice Studio's own volume there
local function PreviewVolume(scope, m, full, silent)
    local open = VS.Fade(m, full, silent)
    if State.pvWater then open = open * (tonumber(Get(scope, "waterVolume")) or 35) / 100 end
    local ownWall = State.pvWall and Get(scope, "walls") == true
    local wf = (tonumber(Get(scope, "wallVolume")) or 40) / 100
    local f = ownWall and open * wf or open
    -- (VS.Game3DVolume is new in 1.26.5: not there while an older sh_config.lua runs, an upload during a map)
    if Get(scope, "sound") ~= "3d" or not VS.Game3DVolume or not VS.EYE_HEIGHT then return f, f end
    local s = VS.Game3DVolume(math.sqrt((m * VS.UNITS_PER_METRE) ^ 2 + VS.EYE_HEIGHT ^ 2))
    if not State.pvWall then return math.min(s, f), f end
    if ownWall then return math.min(s, open) * math.min(wf, GAME_WALL), f end -- (WALLS, 1.27.1: the quieter fade times the quieter wall part)
    return math.min(s, f) * GAME_WALL, f -- (walls off: only the game's own part)
end

-- (1.27.2) the preview's spot in the page, and where it stops: empty panels in the settings' column
local function PreviewSpot(parent)
    local p = vgui.Create("DPanel", parent)
    p:Dock(TOP)
    p:SetTall(0)
    p.vsSpot = true
    p.Paint = function() end
    -- (the review of 1.27.2) laid out: the settings' canvas has placed it, so its place and width are real (Follow)
    p.PerformLayout = function(s) s.vsLaid = true end
    return p
end
-- (1.27.3) where the preview is, as left on this PC: 0 moves with you, 1 always on top (1.27.2's PIN TO TOP), 2 stays in place
local PIN_COOKIE = "voice_studio_preview_pinned"

-- home: the panel it is pinned in (above the settings); scroll: the settings' scroll panel
local function SoundPreview(home, scroll)
    local p = vgui.Create("DPanel", home)
    p:Dock(TOP)
    p:DockMargin(0, 0, 0, S(8))
    p:SetVisible(false)
    -- (kept here, not on the panel: the page shown, the layout's two rows or one, the line under the bars; (1.27.2) the
    -- spot and the stop on this page, and whether it lies over the rows now)
    local pvScope, pvTwo, pvLegend, pvLegendText = nil, false, {}, nil
    local spot, stop, stuck = nil, nil, false
    local CH = H("VS_Bdg") + S(10) -- a chip's height
    local BARS = S(100)
    local BAND = S(8) -- (1.27.2) moving with the page: the gap under its box, part of it (the rows scroll under it)
    local ROOM = S(160) -- (the review of 1.27.2) the settings it leaves in sight under it while it moves (about two rows)
    -- (1.27.3) the three places: its id, its number in the cookie, the button's word, its line in the button's menu
    local PLACES = {
        -- ((the review of 1.27.3) only in a window tall enough: ROOM, Follow)
        { "move", 0, "MOVES WITH YOU", "Moves with you: down with the sound settings, until WHO HEARS WHOM (in a tall enough window)" },
        { "stay", 2, "STAYS IN PLACE", "Stays in place: under the two switches, it scrolls away like a row" },
        { "top", 1, "ALWAYS ON TOP", "Always on top: above the settings, all the time" },
    }
    local FULL = 1 - 1e-6 -- (1.27.3) full volume: nothing taken off (green bars, "Full volume up to", 100 %)
    -- (1.27.3) as left on this PC; a PC that pinned it in 1.27.2 (1) keeps it on top
    if State.pvPlace == nil then
        local n = cookie.GetNumber(PIN_COOKIE, 0)
        State.pvPlace = (n == 1 and "top") or (n == 2 and "stay") or "move"
    end
    -- on the settings' canvas over its spot (Moves with you, Stays in place), not above the settings (Always on top)
    local function Follows() return State.pvPlace ~= "top" and IsValid(spot) and IsValid(stop) and IsValid(scroll) end
    -- (1.27.3) a volume in % for its texts: 100 only at full volume, so none says 100 % past "Full volume up to"
    local function Pct(v)
        local n = math.Round(v * 100)
        if n >= 100 and v < FULL then n = 99 end
        return n
    end
    local chips = {}
    local function ChipOn(id)
        if id == "wall" then return State.pvWall == true end
        if id == "water" then return State.pvWater == true end
        return (State.pvMode or "normal") == id
    end
    for i, c in ipairs(PREVIEW_CHIPS) do
        local b = vgui.Create("DButton", p)
        b:SetText("")
        b:SetSize(TextW("VS_Bdg", c[2]) + S(24), CH)
        b.Paint = function(s, w, h)
            local on = ChipOn(c[1])
            draw.RoundedBox(S(6), 0, 0, w, h, (on and C.accent) or (s:IsHovered() and C.btnHover) or C.btn)
            draw.SimpleText(c[2], "VS_Bdg", w / 2, h / 2, on and C.dark or C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        b.DoClick = function()
            Click()
            if c[1] == "wall" then
                State.pvWall = (not State.pvWall) or nil
            elseif c[1] == "water" then
                State.pvWater = (not State.pvWater) or nil
            else
                State.pvMode = c[1]
            end
        end
        chips[i] = b
    end
    local fold = vgui.Create("DButton", p)
    fold:SetText("")
    fold:SetSize(math.max(TextW("VS_Bdg", "HIDE"), TextW("VS_Bdg", "SHOW")) + S(24), CH)
    fold:SetTooltip("Fold the sound preview away, or show it again")
    fold.Paint = function(s, w, h)
        draw.RoundedBox(S(6), 0, 0, w, h, s:IsHovered() and C.btnHover or C.line)
        draw.SimpleText(State.pvHidden and "SHOW" or "HIDE", "VS_Bdg", w / 2, h / 2, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    fold.DoClick = function()
        Click()
        State.pvHidden = (not State.pvHidden) or nil
        -- (the review of 1.27.2) its new height now, and its spot's with it (Follow), not a frame later
        p:InvalidateLayout(true)
        p:Follow()
    end
    -- (1.27.3) where it is, left of HIDE: its place's word and a menu of the three, the one it has checked (1.27.2: PIN
    -- TO TOP / UNPIN). One tooltip for all three (GMod makes a tooltip's box once, when the mouse comes onto the button).
    local pin = vgui.Create("DButton", p)
    pin:SetText("")
    local pinW = 0
    for _, o in ipairs(PLACES) do pinW = math.max(pinW, TextW("VS_Bdg", o[3] .. " ▼")) end
    pin:SetSize(pinW + S(24), CH)
    pin:SetTooltip("Where the sound preview is: it moves with you, stays in place or is always on top. Kept on this PC.")
    local function PlaceWord()
        for _, o in ipairs(PLACES) do
            if o[1] == State.pvPlace then return o[3] end
        end
        return PLACES[1][3]
    end
    pin.Paint = function(s, w, h)
        draw.RoundedBox(S(6), 0, 0, w, h, s:IsHovered() and C.btnHover or C.line)
        draw.SimpleText(PlaceWord() .. " ▼", "VS_Bdg", w / 2, h / 2, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    pin.DoClick = function()
        Click()
        local menu = DermaMenu()
        -- (the review of 1.27.3) the menus' own look, as the Icon Studio's: dark, its text as big as the menu's other
        -- text (it grows with A+), the place now in blue with a tick
        if isfunction(menu.SetSkin) then menu:SetSkin("VoiceStudioMenu") end
        for _, o in ipairs(PLACES) do
            local cur = o[1] == (State.pvPlace or "move")
            local opt = menu:AddOption(o[4], function()
                State.pvPlace = o[1]
                cookie.Set(PIN_COOKIE, tostring(o[2]))
                p:Place()
            end)
            MenuLine(opt, nil, nil, cur and C.accent or C.text)
            if IsValid(opt) and cur then opt:SetChecked(true) end
        end
        menu:Open()
    end

    -- the line under the bars that says what they show. (1.27.2) The owner asked what "3D" and "Voice Studio's own
    -- volume" mean: said plainer.
    local function LegendText()
        -- (the review of 1.27.0) the bars show the profile's two distances: the maps in Ranges per map use their own
        local maps = Get(pvScope, "maps")
        local n = istable(maps) and #maps or 0
        local note = (n > 0) and (" Maps in Ranges per map (" .. n .. ") use their own two distances.") or ""
        if Get(pvScope, "sound") ~= "3d" then return "Flat sound: players hear this, the same in both ears." .. note end
        return "Bright bars: what players really hear. Pale bars: what Voice Studio's settings alone would give. With 3D sound the game itself also makes voices quieter with distance, and only the quieter of the two counts (two standing players, the talker in front)" ..
            (not State.pvWall and "" or (Get(pvScope, "walls") == true and ". Behind a wall the game makes it quieter too, and again the quieter of the two counts (a closed door: only Voice Studio's)"
                or ". Behind a wall only the game makes it quieter (Voice Studio's walls are off)")) ..
            ". For exactly Voice Studio's volume, use flat sound." .. note
    end
    -- the room the title and the chips need in one row
    local function ChipsW()
        local w = fold:GetWide() + S(6) + pin:GetWide()
        for _, b in ipairs(chips) do w = w + b:GetWide() + S(6) end
        return w
    end
    -- the title's row: as tall as the title or a button, whichever is taller (the place button and HIDE sit in it)
    local function TitleRowH() return math.max(H("VS_Lbl"), CH) end
    local function TopH(two) return two and (S(10) + TitleRowH() + S(6) + CH + S(8)) or (S(10) + TitleRowH() + S(8)) end
    p.PerformLayout = function(s, w, h)
        local two = w < S(18) + TextW("VS_Lbl", "SOUND PREVIEW") + S(24) + ChipsW() + S(18)
        pvTwo = two
        local top = TopH(two)
        local hidden = State.pvHidden == true
        -- the chips right-aligned in the top row, the place button (1.27.3; 1.27.2: PIN TO TOP) and HIDE / SHOW last.
        -- (the review of 1.27.3) Too narrow for one row: the chips alone in a second row, the two buttons stay in the
        -- title's row (as while folded). With all of them in the second row, the wider place button pushed Normal off
        -- the left in a small window.
        local y = two and (S(10) + TitleRowH() + S(6)) or math.floor((top - CH) / 2)
        local by = (hidden or two) and math.floor((TopH(false) - CH) / 2) or y
        local x = w - S(18) - fold:GetWide()
        fold:SetPos(x, by)
        x = x - S(6) - pin:GetWide()
        pin:SetPos(x, by)
        if two then x = w - S(18) + S(6) end -- (the chips' row: from the right edge)
        for i = #chips, 1, -1 do
            local b = chips[i]
            x = x - S(6) - b:GetWide()
            b:SetPos(x, y)
            b:SetVisible(not hidden)
        end
        pvLegendText = LegendText()
        pvLegend = Wrap(pvLegendText, "VS_Txt", math.max(S(120), w - S(36)))
        local want = hidden and TopH(false) or (top + BARS + S(6) + H("VS_Bdg") + S(8) + LineH("VS_Txt") + S(4) + #pvLegend * LineH("VS_Txt") + S(10))
        if Follows() then want = want + BAND end
        if h ~= want then s:SetTall(want) end
    end
    -- (1.27.2) moving with the page: on its spot, or at the top of the settings in sight, but never past the stop. Called
    -- each frame and at once when the settings scroll (the scroll panel's OnVScroll, BuildGamemodesPage).
    function p:Follow()
        if not Follows() then return end
        local canvas = self:GetParent()
        if not IsValid(canvas) or canvas ~= scroll:GetCanvas() then return end
        -- (the review of 1.27.2) not before the game has placed the spot (a page just made: its place and width come at the
        -- end of this frame): unseen till then, not a frame in the wrong place
        if spot.vsLaid ~= true then
            if self:GetAlpha() ~= 0 then self:SetAlpha(0) end
            return
        end
        -- as wide as the spot, and (the review of 1.27.2) its height for that width now, so the spot gets the right one
        local w = spot:GetWide()
        if self:GetWide() ~= w then
            self:SetWide(w)
            self:InvalidateLayout(true)
        end
        local h = self:GetTall()
        if spot:GetTall() ~= h then -- the spot as tall as the preview (HIDE / SHOW, the text, the window's size)
            spot:SetTall(h)
            canvas:InvalidateLayout(true) -- (the review of 1.27.2) the rows under it placed now, not a frame later
        end
        local _, cy = canvas:GetPos() -- (below 0 while scrolled down)
        local sx, sy = spot:GetPos()
        local _, ty = stop:GetPos()
        local y = sy
        -- (the review of 1.27.2) moving only while it leaves room for the settings under it; (1.27.3) Stays in place: never
        if State.pvPlace ~= "stay" and h <= scroll:GetTall() - ROOM then y = math.min(math.max(-cy, sy), math.max(sy, ty - h)) end
        stuck = y > sy
        local px, py = self:GetPos()
        if px ~= sx or py ~= y then self:SetPos(sx, y) end
        if self:GetAlpha() ~= 255 then self:SetAlpha(255) end
    end
    -- (the review of 1.28.1) where it would lie on the settings' canvas with them scrolled to t (its top and bottom, the
    -- gap under it too), as Follow places it; nil while it lies over no rows (pinned to the top, its spot not placed yet)
    function p:Over(t)
        if not Follows() or spot.vsLaid ~= true or self:GetParent() ~= scroll:GetCanvas() then return nil end
        local h = self:GetTall()
        local _, sy = spot:GetPos()
        local _, ty = stop:GetPos()
        local y = sy
        if State.pvPlace ~= "stay" and h <= scroll:GetTall() - ROOM then y = math.min(math.max(t, sy), math.max(sy, ty - h)) end
        return y, y + h
    end
    -- (1.27.2) pinned above the settings (in home, between the page's title and the settings), or on the settings' canvas
    -- over its spot (drawn over the rows)
    function p:Place()
        stuck = false
        if Follows() then
            local canvas = scroll:GetCanvas()
            if self:GetParent() ~= canvas then self:SetParent(canvas) end
            self:Dock(NODOCK)
            self:SetZPos(100)
            -- (the review of 1.27.2) its height and its spot's at once, so the rows leave its room in the first frame
            self:InvalidateLayout(true)
            if spot:GetTall() ~= self:GetTall() then spot:SetTall(self:GetTall()) end
            self:Follow()
        else
            if self:GetParent() ~= home then self:SetParent(home) end
            self:Dock(TOP)
            self:DockMargin(0, 0, 0, S(8))
            self:SetZPos(0)
            if self:GetAlpha() ~= 255 then self:SetAlpha(255) end -- (it may have waited for a spot to be placed: Follow)
            if IsValid(spot) and spot:GetTall() ~= 0 then spot:SetTall(0) end
        end
        self:InvalidateLayout()
        if IsValid(scroll) then scroll:InvalidateLayout() end
        if IsValid(home) then home:InvalidateLayout() end -- (the settings take its room above them, or give it back)
    end
    -- (1.27.2) a page's spot and stop (none: General, or the page is being made again); out of the settings first, as
    -- making the page again removes what is in them
    function p:SetSpot(newSpot, newStop)
        spot, stop = newSpot, newStop
        self:Place()
    end
    p.Think = function(s)
        -- (the review of 1.27.2: laid out now, so Follow gives the spot the new height in this frame)
        if pvScope and pvLegendText ~= LegendText() then s:InvalidateLayout(true) end
        s:Follow()
    end

    local cache = {}
    -- the bars' heights and the line under them, made again only when a value they use changes
    local function Bars(w, x0, x1)
        local scope = pvScope
        local full, silent, scale = PreviewRange(scope)
        local key = table.concat({ w, full, silent, tostring(Get(scope, "sound")), tostring(Get(scope, "walls")), tostring(Get(scope, "wallVolume")),
            tostring(Get(scope, "waterVolume")), tostring(Get(scope, "silentRange")), tostring(State.pvWall), tostring(State.pvWater) }, "|")
        if cache.key == key then return cache end
        -- one scale for Normal, Whisper and Shout: the longer of the normal range and the one shown
        local maxM = math.max(silent, silent / scale) * 1.15
        local bars = math.max(10, math.floor((x1 - x0) / S(6)))
        local heard, own = {}, {}
        for i = 1, bars do heard[i], own[i] = PreviewVolume(scope, (i - 0.5) / bars * maxM, full, silent) end
        -- the line under the bars. (1.27.3) It starts with where full volume ends (the owner wants full volume up to
        -- "Fade starts at"; with 3D sound the game's own fade begins nearer): nothing taken off up to there, found to a
        -- hair (halved 30 times between 0 m, full, and "silent at": the volume only falls with distance); or, when it is
        -- never full (under water, behind a wall), the loudest it gets.
        local loud = PreviewVolume(scope, 0, full, silent)
        local fullTo
        if loud >= FULL then
            local lo, hi = 0, silent
            for _ = 1, 30 do
                local mid = (lo + hi) / 2
                if PreviewVolume(scope, mid, full, silent) >= FULL then lo = mid else hi = mid end
            end
            fullTo = lo
        end
        local half
        for i = 0, 800 do
            local m = i / 800 * silent
            if PreviewVolume(scope, m, full, silent) < 0.5 then
                half = m
                break
            end
        end
        local at10 = PreviewVolume(scope, 10, full, silent)
        local parts = {
            fullTo and ("Full volume up to " .. Num(math.Round(fullTo, 1)) .. " m") or ("Loudest: " .. Pct(loud) .. " %"),
            (loud < 0.5 and "never above half volume") or ("half volume at " .. Num(math.Round(half or silent, 1)) .. " m"),
            "silent at " .. Num(math.Round(silent, 1)) .. " m",
            "at 10 m: " .. Pct(at10) .. " %",
        }
        -- (the review of 1.27.3) in a narrow window whole parts go from the end (the 10 m one first), instead of the
        -- last one cut with "..."
        local stats = table.concat(parts, SEP)
        while #parts > 1 and TextW("VS_Txt", stats) > w - S(36) do
            parts[#parts] = nil
            stats = table.concat(parts, SEP)
        end
        cache = { key = key, maxM = maxM, bars = bars, heard = heard, own = own, stats = stats, full = full, silent = silent }
        return cache
    end

    p.Paint = function(s, w, h)
        -- (1.27.2) moving with the page: the band under its box is part of it; while it lies over rows, the window's own
        -- background under it, so no row shows at its round corners or in the band
        local box = Follows() and math.max(0, h - BAND) or h
        if stuck then
            surface.SetDrawColor(C.bg.r, C.bg.g, C.bg.b, 255)
            surface.DrawRect(0, 0, w, h)
        end
        draw.RoundedBox(S(8), 0, 0, w, box, C.row)
        local scope = pvScope
        if not scope then return end
        draw.SimpleText("SOUND PREVIEW", "VS_Lbl", S(18), S(10), C.accent)
        if State.pvHidden then return end
        local top = TopH(pvTwo)
        local x0, x1 = S(18), w - S(18)
        local y0, y1 = top, top + BARS
        local d = Bars(w, x0, x1)
        local bw = (x1 - x0) / d.bars
        for i = 1, d.bars do
            local hv, ov = d.heard[i], d.own[i]
            local col = (hv >= FULL and C.green) or (hv > 0 and C.accent) or C.line -- (1.27.3: full volume only; 1.27.0 - 1.27.2: 99.5 %)
            local x, bw2 = math.floor(x0 + (i - 1) * bw), math.max(1, math.floor(bw) - S(2))
            local bh = math.max(2, math.floor(BARS * hv))
            local oh = math.floor(BARS * ov)
            if oh > bh then
                surface.SetDrawColor(col.r, col.g, col.b, 60)
                surface.DrawRect(x, y1 - oh, bw2, oh - bh)
            end
            surface.SetDrawColor(col.r, col.g, col.b, 255)
            surface.DrawRect(x, y1 - bh, bw2, bh)
        end
        local step = (d.maxM <= 30 and 5) or (d.maxM <= 80 and 10) or (d.maxM <= 200 and 25) or 50
        for m = 0, d.maxM, step do
            draw.SimpleText(m .. " m", "VS_Bdg", x0 + (x1 - x0) * m / d.maxM, y1 + S(5), C.dim, TEXT_ALIGN_CENTER)
        end
        local ty = y1 + S(6) + H("VS_Bdg") + S(8)
        draw.SimpleText(FitText(d.stats, "VS_Txt", w - S(36)), "VS_Txt", S(18), ty, C.text)
        for i, l in ipairs(pvLegend) do
            draw.SimpleText(l, "VS_Txt", S(18), ty + LineH("VS_Txt") + S(4) + (i - 1) * LineH("VS_Txt"), C.sub)
        end
        -- the mouse over the bars: that distance and its volume
        local mx, my = s:CursorPos()
        if s:IsHovered() and mx >= x0 and mx <= x1 and my >= y0 - S(4) and my <= y1 + S(4) then
            local m = (mx - x0) / (x1 - x0) * d.maxM
            local hv, ov = PreviewVolume(scope, m, d.full, d.silent)
            surface.SetDrawColor(C.text.r, C.text.g, C.text.b, 200)
            surface.DrawRect(math.floor(mx), y0, math.max(1, S(1)), BARS)
            -- (1.27.2) plainer: "heard", and the pale part as "Voice Studio's settings" (1.27.0 - 1.27.1: "(Voice Studio: 100 %)")
            local text = Num(math.Round(m, 1)) .. " m: heard " .. Pct(hv) .. " %" ..
                ((ov > hv + 0.005) and ("  (Voice Studio's settings: " .. Pct(ov) .. " %)") or "")
            local tw = TextW("VS_Bdg", text) + S(16)
            local tx = math.Clamp(math.floor(mx) + S(10), x0, x1 - tw)
            if tx < mx and mx < tx + tw then tx = math.max(x0, math.floor(mx) - S(10) - tw) end
            draw.RoundedBox(S(4), tx, y0 + S(2), tw, H("VS_Bdg") + S(6), C.dark)
            draw.SimpleText(text, "VS_Bdg", tx + S(8), y0 + S(5), C.text)
        end
    end
    -- the page shown now: a gamemode's (the preview shows), or General (it hides)
    function p:SetScope(scope)
        pvScope = (scope ~= "general" and Holder(scope)) and scope or nil
        self:SetVisible(pvScope ~= nil)
        cache = {}
        self:InvalidateLayout()
    end
    return p
end

--------------------------------------------------------------------------------
-- THE SETTINGS PAGES: GENERAL, ALL GAMEMODES, ONE GAMEMODE
--------------------------------------------------------------------------------
-- A gamemode page's info. (1.26.4) Each line about one setting is a note under that setting (notes, by its key, each
-- { text, color }); the lines about the whole page go into the GOOD TO KNOW box at the end (box).
local NOTE_KEYS = { "roundOnly", "traitorTeamGlobal", "teamVoice", "deadHear" } -- (in the page's order)
local function ProfileInfo(scope)
    local g = GamemodeInfo(scope)
    local box = { "Who is affected: the range counts between living players, and for dead players and spectators with \"Only near their camera\". Admin mutes (like ULX gag) and the gamemode's own rules always count: Voice Studio never lets anyone hear a player the gamemode mutes, except an admin using the admin broadcast (General) and the player an admin gave the floor (!floor)." }
    local notes = {}
    if scope == "terrortown" then
        notes.deadHear = { "Dead players and spectators: TTT itself stops living players from hearing them during a round (ttt_limit_spectator_voice), so \"Dead players and spectators talk to\" isn't here.", C.accent }
        if Data.ttt2 then
            -- (the review) its two halves apart: the team voice under the team voice, the scoreboard in the box
            notes.traitorTeamGlobal = { "TTT2 found: every team's voice counts like traitor voice.", C.accent }
            box[#box + 1] = "TTT2 found: its scoreboard sets the same volumes and mutes as !voice."
        end
    end
    if not g.installed then
        box[#box + 1] = "This gamemode is not installed right now. Its settings are kept."
    elseif Data.running == scope then
        if Data.roundInfo then
            notes.roundOnly = { "Round info found (" .. Data.roundInfo .. "), so \"Only during a round\" works here.", C.green }
        else
            notes.roundOnly = { "Voice Studio doesn't know this gamemode's round info, so \"Only during a round\" has no effect: proximity voice is always on.", C.amber }
        end
        -- for "Teammates hear each other everywhere": the teams players are in right now
        if scope ~= "terrortown" then
            local teams = {}
            for id, t in pairs(team.GetAllTeams()) do
                local n = team.NumPlayers(id)
                if n > 0 then teams[#teams + 1] = tostring(t.Name or id) .. " " .. n end
            end
            table.sort(teams)
            notes.teamVoice = { "Teams right now: " .. ((#teams > 0) and table.concat(teams, ",  ") or "nobody in a team") ..
                ". \"Teammates hear each other everywhere\" only makes sense with two or more teams.", C.accent }
        end
    else
        notes.roundOnly = { "Round info is checked while this gamemode runs (see LIVE CHECK).", C.sub }
    end
    return notes, box
end

-- Quick ranges under the two distance sliders: { name, fade starts at, silent at } in metres
local RANGE_PRESETS = { { "Small room", 5, 12 }, { "Normal", 8, 19 }, { "Big", 15, 35 }, { "Open map", 25, 60 } }

-- (1.29.0) YOUR OWN QUICK RANGES. The owner: "letting people making their own 'quick ranges' somewhere possible to
-- reach". A second line under the four: "+ SAVE 8 / 19 m" keeps this page's two distances as they are now under a name the
-- admin types, the cross on a button removes it. They are the server's (settings.json; sv_core.lua's VS.Base.RangeAction),
-- so every admin has the same ones, on every gamemode's page, on All gamemodes' and in a map's QUICK RANGE; at most
-- VS.MAX_RANGES. The server's answer ("ranges") changes the line: VS.MenuRangesVersion.
VS.MenuRangesVersion = VS.MenuRangesVersion or 0
function VS.MenuRanges() return Data and istable(Data.ranges) and Data.ranges or {} end

local function PresetRow(parent, scope)
    local bh = H("VS_Bdg") * 2 + S(10) -- a button: two lines
    local gap, pad = S(8), S(8)
    local row = vgui.Create("DPanel", parent)
    row:Dock(TOP)
    row:DockMargin(0, 0, 0, S(8))
    row:SetTall(pad + bh + gap + bh + pad)
    row.vsRangesV = -1
    row.Paint = function(_, w, h)
        draw.RoundedBox(S(8), 0, 0, w, h, C.row)
        draw.SimpleText("Quick ranges", "VS_Lbl", S(18), pad + bh / 2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("Your own", "VS_Lbl", S(18), pad + bh + gap + bh / 2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    -- a button that sets both distances; own: one of the server's own, with the cross that removes it
    local function RangeButton(name, full, silent, own)
        local b = vgui.Create("DButton", row)
        b:SetText("")
        b:SetTooltip("Fade starts at " .. Num(full) .. " m, silent at " .. Num(silent) .. " m")
        local far = Num(full) .. " / " .. Num(silent) .. " m"
        local side = own and S(18) or 0 -- (the cross's room on the right, so it never lies on the name)
        b.vsRange, b.vsOwn, b.vsCross = name, own == true, false
        b.vsNeed = math.Clamp(math.max(TextW("VS_Bdg", name), TextW("VS_Bdg", far)) + S(22) + side, S(96), S(200))
        b.vsFitW, b.vsFit = false, name
        local function Active() return Get(scope, "fullRange") == full and Get(scope, "silentRange") == silent end
        b.Paint = function(s, w, h)
            local active = Active()
            draw.RoundedBox(S(6), 0, 0, w, h, (active and C.accent) or (s:IsHovered() and C.btnHover) or C.btn)
            local tc = active and Color(10, 14, 20) or C.text
            local half, cx = H("VS_Bdg") / 2, (w - side) / 2
            if s.vsFitW ~= w then s.vsFitW, s.vsFit = w, FitText(name, "VS_Bdg", w - side - S(8)) end
            draw.SimpleText(s.vsFit, "VS_Bdg", cx, h / 2 - half, tc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(far, "VS_Bdg", cx, h / 2 + half, active and tc or C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        b.DoClick = function()
            Click()
            -- in this order the server never has to move the other distance for good
            SetValue(scope, "fullRange", full)
            SetValue(scope, "silentRange", silent)
            for _, c in ipairs(Controls) do
                if IsValid(c) and c.Sync then c:Sync() end
            end
        end
        if own then
            local x = vgui.Create("DButton", b)
            x:SetText("")
            x:SetSize(S(20), S(20))
            x:SetTooltip("Remove this quick range (no gamemode's distances change)")
            x.vsRemove = name
            x.Paint = function(s, w, h)
                local hov = s:IsHovered()
                if hov then draw.RoundedBox(S(4), 0, 0, w, h, C.red) end
                Cross(math.floor(w / 2), math.floor(h / 2), math.max(2, math.floor(w * 0.2)), hov and C.text or (Active() and PILL.dark) or C.sub)
            end
            x.DoClick = function()
                Click()
                Send("range_del", function() net.WriteString(name) end)
                Status = { text = "Sending...", color = C.amber }
            end
            b.vsCross = x
        end
        return b
    end

    -- "+ SAVE 8 / 19 m": this page's distances now, and why they can't be saved as one more (nil: they can)
    local function Now()
        local full, silent = tonumber(Get(scope, "fullRange")) or 8, tonumber(Get(scope, "silentRange")) or 20
        for _, p in ipairs(RANGE_PRESETS) do
            if p[2] == full and p[3] == silent then return full, silent, "These two distances have a button already: " .. p[1] end
        end
        local list = VS.MenuRanges()
        for _, r in ipairs(list) do
            if r.full == full and r.silent == silent then return full, silent, "These two distances have a button already: " .. r.name end
        end
        if #list >= VS.MAX_RANGES then return full, silent, "There are " .. #list .. " of your own quick ranges already. Remove one first (its ×)." end
        return full, silent, nil
    end
    local save = vgui.Create("DButton", row)
    save:SetText("")
    save:SetTooltip("Keep the two distances of this page as a button, for every gamemode")
    save.vsSave = true
    save.vsNeed = TextW("VS_Bdg", "+ SAVE 88.5 / 88.5 m") + S(24)
    save.Paint = function(s, w, h)
        local full, silent, why = Now()
        if s:IsHovered() and not why then draw.RoundedBox(S(6), 0, 0, w, h, Color(C.accent.r, C.accent.g, C.accent.b, 36)) end
        local col = why and C.link or C.accent
        surface.SetDrawColor(col.r, col.g, col.b, 255)
        local dash = S(5)
        for x = 0, w - 1, dash * 2 do
            local l = math.min(dash, w - x)
            surface.DrawRect(x, 0, l, 1)
            surface.DrawRect(x, h - 1, l, 1)
        end
        for y = 0, h - 1, dash * 2 do
            local l = math.min(dash, h - y)
            surface.DrawRect(0, y, 1, l)
            surface.DrawRect(w - 1, y, 1, l)
        end
        draw.SimpleText(FitText("+ SAVE " .. Num(full) .. " / " .. Num(silent) .. " m", "VS_Bdg", w - S(8)), "VS_Bdg", w / 2, h / 2, why and C.dim or Color(125, 211, 252), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    save.DoClick = function()
        local full, silent, why = Now()
        if why then
            MenuSound("buttons/button10.wav")
            Status = { text = why, color = C.amber }
            return
        end
        Click()
        -- a free name to start with: GMod's window marks it, so typing replaces it
        local taken, n = {}, 1
        for _, r in ipairs(VS.MenuRanges()) do taken[string.lower(r.name)] = true end
        while taken["my range " .. n] do n = n + 1 end
        Derma_StringRequest("Voice Studio", "A name for the quick range " .. Num(full) .. " / " .. Num(silent) .. " m (up to " .. VS.RANGE_LETTERS .. " letters):",
            "My range " .. n, function(text)
                local name = VS.CleanRangeName(text)
                if not name then
                    Status = { text = "A quick range needs a name.", color = C.red }
                    return
                end
                Send("range_add", function()
                    net.WriteString(name)
                    net.WriteDouble(full)
                    net.WriteDouble(silent)
                end)
                Status = { text = "Sending...", color = C.amber }
            end, nil, "Save", "Cancel")
    end

    local buttons, mine = {}, {}
    for i, p in ipairs(RANGE_PRESETS) do buttons[i] = RangeButton(p[1], p[2], p[3]) end
    -- your own again, after the server's answer
    row.Think = function(s)
        if s.vsRangesV == VS.MenuRangesVersion then return end
        s.vsRangesV = VS.MenuRangesVersion
        for _, b in ipairs(mine) do
            if IsValid(b) then
                b:SetVisible(false) -- (it goes at the end of the frame)
                b:Remove()
            end
        end
        mine = {}
        for i, r in ipairs(VS.MenuRanges()) do mine[i] = RangeButton(r.name, r.full, r.silent, true) end
        s:InvalidateLayout()
    end
    row.PerformLayout = function(s, w, h)
        local labelW = math.max(TextW("VS_Lbl", "Quick ranges"), TextW("VS_Lbl", "Your own")) + S(36)
        local right = w - S(16)
        local bw = math.min(S(140), math.floor((right - labelW) / #buttons) - gap)
        for i, b in ipairs(buttons) do
            b:SetSize(bw, bh)
            b:SetPos(right - (#buttons - i + 1) * (bw + gap) + gap, pad)
        end
        -- your own, in as many lines as they need, each ending at the right like the four above; SAVE after the last one
        local room = math.max(S(96), right - labelW)
        local lines, line, lineW = {}, {}, 0
        for i = 1, #mine + 1 do
            local b = mine[i] or save
            local need = math.min(b.vsNeed, room)
            if #line > 0 and lineW + gap + need > room then
                lines[#lines + 1] = { line, lineW }
                line, lineW = {}, 0
            end
            lineW = lineW + ((#line > 0) and gap or 0) + need
            line[#line + 1] = { b, need }
        end
        lines[#lines + 1] = { line, lineW }
        local y = pad + bh + gap
        for _, l in ipairs(lines) do
            local x = right - l[2]
            for _, e in ipairs(l[1]) do
                local b, bwide = e[1], e[2]
                b:SetSize(bwide, bh)
                b:SetPos(x, y)
                if b.vsCross and IsValid(b.vsCross) then b.vsCross:SetPos(bwide - b.vsCross:GetWide() - S(1), S(1)) end
                x = x + bwide + gap
            end
            y = y + bh + gap
        end
        local want = y - gap + pad
        if h ~= want then
            s:SetTall(want)
            local scroll = IsValid(s:GetParent()) and s:GetParent():GetParent()
            if IsValid(scroll) then scroll:InvalidateLayout() end
        end
    end
    row:Think()
    return row
end

--------------------------------------------------------------------------------
-- RANGES PER MAP: maps in a profile's list use their own two distances in that gamemode
--------------------------------------------------------------------------------
-- A map's card: its name and two buttons, then the two sliders
local function CardH() return S(84) end

local function MapEntry(scope, name)
    for _, e in ipairs(Get(scope, "maps") or {}) do
        if e.map == name then return e end
    end
    return nil
end

local function SyncControls()
    for _, c in ipairs(Controls) do
        if IsValid(c) and c.Sync then c:Sync() end
    end
end

-- Shown at once and sent to the server (sliders wait until you stop moving them). Adds the map when it isn't
-- in the list yet. changed: "full" or "silent" (it stays when the two distances clash).
local function SetMap(scope, name, full, silent, changed, delay)
    local h = Holder(scope)
    if not h then return end
    h.maps = h.maps or {}
    local e = MapEntry(scope, name)
    if not e then
        e = { map = name }
        h.maps[#h.maps + 1] = e
        table.sort(h.maps, function(a, b) return a.map < b.map end)
    end
    e.full, e.silent = full, silent
    local function Go()
        Send("map", function()
            net.WriteString(scope)
            net.WriteString(name)
            net.WriteUInt(1, 2)
            net.WriteDouble(full)
            net.WriteDouble(silent)
            net.WriteString(changed or "full")
        end)
    end
    local tname = "VoiceStudio_Map_" .. scope .. "_" .. name
    if delay then
        timer.Create(tname, delay, 1, Go)
    else
        timer.Remove(tname) -- (as in SetValue: QUICK RANGE wins over a typed distance still waiting)
        Go()
    end
    Status = { text = "● Sending...", color = C.amber }
end

local function RemoveMap(scope, name)
    local h = Holder(scope)
    if not (h and h.maps) then return end
    for i, e in ipairs(h.maps) do
        if e.map == name then
            table.remove(h.maps, i)
            break
        end
    end
    timer.Remove("VoiceStudio_Map_" .. scope .. "_" .. name)
    Send("map", function()
        net.WriteString(scope)
        net.WriteString(name)
        net.WriteUInt(2, 2)
    end)
    Status = { text = "● Sending...", color = C.amber }
end

-- A new map starts with the profile's two distances
local function AddMap(scope, name)
    if MapEntry(scope, name) then return end
    SetMap(scope, name, tonumber(Get(scope, "fullRange")) or 8, tonumber(Get(scope, "silentRange")) or 20, "full")
end

-- One of a map's two distances (field "full" or "silent"), in steps of 0.5 m
local function MapSlider(parent, scope, name, field)
    local def = VS.ProfileDef(field == "full" and "fullRange" or "silentRange")
    local function Current()
        local e = MapEntry(scope, name)
        return (e and tonumber(e[field])) or def.default
    end
    local s = vgui.Create("DNumSlider", parent)
    s:SetSize(S(200), S(32))
    s:SetMin(def.min)
    s:SetMax(def.max)
    s:SetDecimals(1)
    s.Label:SetVisible(false)
    s.PerformLayout = function(p) p.Label:SetWide(0) end
    local showKept = TypedOnEnter(s, 1, string.format("%.1f", def.max), 0.5)
    s.TextArea:SetFont("VS_Lbl")
    s.TextArea:SetTextColor(C.text)
    s.Slider.Knob:SetSize(S(16), S(16))
    s.syncing = true
    s:SetValue(Current())
    s.syncing = false
    s.OnValueChanged = function(p, v)
        local e = MapEntry(scope, name)
        if p.syncing or not e then return end
        v = math.Clamp(math.Round((tonumber(v) or def.default) * 2) / 2, def.min, def.max)
        showKept(v)
        if v == e[field] then return end
        SetMap(scope, name, field == "full" and v or e.full, field == "silent" and v or e.silent, field, 0.3)
    end
    s.Sync = function(p)
        if p:IsEditing() then return end
        local v = Current()
        if math.abs((tonumber(p:GetValue()) or 0) - v) < 0.01 then return end
        p.syncing = true
        p:SetValue(v)
        p.syncing = false
    end
    Controls[#Controls + 1] = s
    return s
end

-- One map: its name, QUICK RANGE and REMOVE, and its two distances
local function MapCard(parent, scope, name)
    local card = vgui.Create("DPanel", parent)
    local BH = S(28)
    local quick = Button(card, "QUICK RANGE", nil, BH)
    quick:SetTooltip("Set both distances to one of the quick ranges")
    quick.DoClick = function()
        local menu = DermaMenu()
        local function Add(title, f, s)
            menu:AddOption(title .. "  (" .. Num(f) .. " / " .. Num(s) .. " m)", function()
                Click()
                SetMap(scope, name, f, s, "full")
                SyncControls()
            end)
        end
        for _, p in ipairs(RANGE_PRESETS) do Add(p[1], p[2], p[3]) end
        -- (1.29.0) your own
        local mine = VS.MenuRanges()
        if #mine > 0 then menu:AddSpacer() end
        for _, r in ipairs(mine) do Add(r.name, r.full, r.silent) end
        menu:Open()
    end
    local remove = Button(card, "REMOVE", nil, BH, true)
    remove:SetTooltip("This map uses the profile's two distances again")
    remove.DoClick = function()
        Click()
        RemoveMap(scope, name)
    end
    local full = MapSlider(card, scope, name, "full")
    local silent = MapSlider(card, scope, name, "silent")
    local LABELS = { "Fade starts at (m)", "Silent at (m)" } -- (1.27.0: was "Full volume up to")
    local SLIDER_Y = S(8) + BH + S(8)
    -- the map's picture on the left, as high as the card
    local PH = CardH() - S(16)
    local PW = math.floor(PH * 4 / 3)
    local X0 = S(8) + PW + S(12)
    card.PerformLayout = function(_, w)
        remove:SetPos(w - remove:GetWide() - S(10), S(8))
        quick:SetPos(w - remove:GetWide() - S(10) - S(8) - quick:GetWide(), S(8))
        local lw = math.max(TextW("VS_Bdg", LABELS[1]), TextW("VS_Bdg", LABELS[2])) + S(12)
        local half = math.floor((w - X0 - S(12)) / 2)
        full:SetPos(X0 + lw, SLIDER_Y)
        full:SetWide(math.max(S(80), half - lw - S(12)))
        silent:SetPos(X0 + half + lw, SLIDER_Y)
        silent:SetWide(math.max(S(80), half - lw - S(12)))
    end
    card.Paint = function(_, w, h)
        draw.RoundedBox(S(6), 0, 0, w, h, C.panel)
        DrawMapPicture(name, S(8), S(8), PW, PH)
        -- the real name, then the file name, then whether it is played now
        local nameW = w - X0 - remove:GetWide() - quick:GetWide() - S(40)
        local title = FitText(MapTitle(name), "VS_Lbl", nameW)
        local cy = S(8) + BH / 2
        draw.SimpleText(title, "VS_Lbl", X0, cy, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local x = X0 + TextW("VS_Lbl", title) + S(10)
        local rest = nameW - (x - X0)
        if rest > S(40) then
            local file = FitText(name, "VS_Bdg", rest)
            draw.SimpleText(file, "VS_Bdg", x, cy, C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            x = x + TextW("VS_Bdg", file) + S(10)
            if Data.running == scope and Data.map == name and nameW - (x - X0) > TextW("VS_Bdg", "● PLAYING NOW") then
                draw.SimpleText("● PLAYING NOW", "VS_Bdg", x, cy, C.green, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
        local half = math.floor((w - X0 - S(12)) / 2)
        local ly = SLIDER_Y + S(16)
        draw.SimpleText(LABELS[1], "VS_Bdg", X0, ly, C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(LABELS[2], "VS_Bdg", X0 + half, ly, C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    return card
end

-- "+ ADD MAP": the server's maps with their pictures, real names and file names, and a search box for any of
-- them. The gamemode's own maps (its map name pattern, like "^ttt_") come first; maps already in the list are
-- greyed out.
local PICKER_MAX = 150

local function OpenMapPicker(scope)
    if IsValid(Picker) then Picker:Remove() end
    if not MapList then
        MapAsked = false -- no answer yet: ask again
        AskMaps()
    end
    local g = GamemodeInfo(scope)
    local head = S(12) + H("VS_Lbl") + S(14)
    local fw, fh = math.min(ScrW() - 40, S(600)), math.min(ScrH() - 80, S(700))
    Picker = vgui.Create("DFrame")
    Picker:SetSkin("VoiceStudio")
    Picker:SetSize(fw, fh)
    Picker:Center()
    Picker:SetTitle("")
    Picker:ShowCloseButton(false)
    Picker:DockPadding(S(12), head + S(10), S(12), S(12))
    Picker:MakePopup()
    local close = Button(Picker, "CLOSE", nil, S(32))
    close:SetPos(fw - close:GetWide() - S(10), math.floor((head - S(32)) / 2))
    close.Paint = function(s, w, h) draw.RoundedBox(S(6), 0, 0, w, h, s:IsHovered() and C.red or C.btn) end
    close.DoClick = function() Picker:Remove() end
    Picker.Paint = function(_, w, h)
        draw.RoundedBox(S(10), 0, 0, w, h, C.bg)
        draw.RoundedBoxEx(S(10), 0, 0, w, head, C.head, true, true, false, false)
        draw.SimpleText(FitText("Add a map: " .. g.title, "VS_Lbl", w - close:GetWide() - S(40)), "VS_Lbl", S(14), head / 2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local box = vgui.Create("DTextEntry", Picker)
    box:Dock(TOP)
    box:SetTall(S(34))
    box:DockMargin(0, 0, 0, S(8))
    box:SetFont("VS_Txt")
    box:SetPlaceholderText("Search by name or file name...")
    local list = vgui.Create("DScrollPanel", Picker)
    list:Dock(FILL)

    local function Line(text, col)
        local l = vgui.Create("DPanel", list)
        l:Dock(TOP)
        l:DockMargin(0, S(4), S(4), S(4))
        l:SetTall(H("VS_Bdg") + S(4))
        l.Paint = function(_, w, h) draw.SimpleText(FitText(text, "VS_Bdg", w - S(8)), "VS_Bdg", S(4), h / 2, col or C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
    end

    -- a row: the picture, the real name and under it the file name, and on the right whether it is in the list
    local RH = math.max(S(60), H("VS_Lbl") + S(2) + H("VS_Bdg") + S(16))
    local PH = RH - S(12)
    local PW = math.floor(PH * 4 / 3)
    local function MapButton(m)
        local added = MapEntry(scope, m) ~= nil
        local b = vgui.Create("DButton", list)
        b:Dock(TOP)
        b:DockMargin(0, 0, S(4), S(4))
        b:SetTall(RH)
        b:SetText("")
        b.Paint = function(s, w, h)
            draw.RoundedBox(S(6), 0, 0, w, h, (not added and s:IsHovered()) and C.rowHover or C.row)
            if added then surface.SetAlphaMultiplier(0.45) end
            DrawMapPicture(m, S(6), S(6), PW, PH)
            surface.SetAlphaMultiplier(1)
            local tag, col = nil, C.sub
            if added then
                tag = "in the list"
            elseif Data.running == scope and Data.map == m then
                tag, col = "● PLAYING NOW", C.green
            end
            local tx = S(6) + PW + S(12)
            local textW = w - tx - (tag and (TextW("VS_Bdg", tag) + S(20)) or S(10))
            local y1 = math.floor((h - H("VS_Lbl") - S(2) - H("VS_Bdg")) / 2)
            draw.SimpleText(FitText(MapTitle(m), "VS_Lbl", textW), "VS_Lbl", tx, y1, added and C.dim or C.text)
            draw.SimpleText(FitText(m, "VS_Bdg", textW), "VS_Bdg", tx, y1 + H("VS_Lbl") + S(2), added and C.dim or C.sub)
            if tag then draw.SimpleText(tag, "VS_Bdg", w - S(10), h / 2, col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER) end
        end
        b.DoClick = function()
            if added then return end
            Click()
            AddMap(scope, m)
            Picker:Remove()
        end
    end

    local shownFor -- the map list Fill showed (to fill again when the server's list arrives)
    local function Fill()
        list:Clear()
        shownFor = MapList
        if not MapList then
            Line("Asking the server for its maps...")
            return
        end
        local q = string.lower(string.Trim(box:GetValue() or ""))
        local pattern = isstring(g.maps) and g.maps or ""
        local own, other = {}, {}
        for _, e in ipairs(MapList) do
            local m = e.n
            if isstring(m) and MapMatches(m, q) then
                local mine = false
                if pattern ~= "" then
                    local ok, found = pcall(string.find, m, pattern)
                    mine = ok and found ~= nil
                end
                if mine then own[#own + 1] = m else other[#other + 1] = m end
            end
        end
        local shown, total = 0, #own + #other
        if #own > 0 then Line(g.title .. " maps (" .. #own .. ")", C.accent) end
        for _, m in ipairs(own) do
            if shown < PICKER_MAX then
                MapButton(m)
                shown = shown + 1
            end
        end
        if #other > 0 and shown < PICKER_MAX then Line(((#own > 0) and "Other maps (" or "Maps (") .. #other .. ")", C.accent) end
        for _, m in ipairs(other) do
            if shown < PICKER_MAX then
                MapButton(m)
                shown = shown + 1
            end
        end
        if total == 0 then
            Line((#MapList == 0) and "The server sent no maps." or "No map with that name.")
        elseif shown < total then
            Line("Showing " .. shown .. " of " .. total .. " maps - type in the search box to find the others.")
        end
    end
    box.OnChange = Fill
    list.Think = function()
        if shownFor ~= MapList then Fill() end -- the server's list arrived
    end
    Fill()
    box:RequestFocus()
end

-- The "Ranges per map" box under Quick ranges: one card per map, rebuilt when the list changes
local MAPS_INTRO = "A map in this list uses its own two distances in this gamemode, instead of the ones above. Everything else in the profile stays the same. Good for maps that are much smaller or bigger than most."

local function MapSection(parent, scope)
    local box = vgui.Create("DPanel", parent)
    box:Dock(TOP)
    box:DockMargin(0, 0, 0, S(8))
    box:SetTall(S(90))
    box.cards, box.lines = {}, {}
    local addMap = Button(box, "+ ADD MAP", nil, S(34))
    addMap:SetTooltip("Pick one of the server's maps")
    addMap.DoClick = function()
        Click()
        OpenMapPicker(scope)
    end
    local addThis = Button(box, "+ THIS MAP", nil, S(34))
    addThis.DoClick = function()
        Click()
        AddMap(scope, Data.map)
    end
    box.Think = function(s)
        -- "+ THIS MAP" for the running gamemode while its map isn't in the list
        local canAdd = Data.running == scope and isstring(Data.map) and Data.map ~= "" and MapEntry(scope, Data.map) == nil
        if addThis:IsVisible() ~= canAdd then addThis:SetVisible(canAdd) end
        if canAdd and s.tipMap ~= Data.map then
            s.tipMap = Data.map
            addThis:SetTooltip("Add the map that is played now: " .. Data.map)
        end
        local names = {}
        for _, e in ipairs(Get(scope, "maps") or {}) do names[#names + 1] = e.map end
        local sig = table.concat(names, ",")
        if sig == s.sig then return end
        s.sig = sig
        for _, c in ipairs(s.cards) do
            if IsValid(c) then c:Remove() end
        end
        s.cards = {}
        for _, n in ipairs(names) do s.cards[#s.cards + 1] = MapCard(s, scope, n) end
        s:InvalidateLayout()
    end
    local function Top() return S(12) + H("VS_Lbl") + S(4) end
    box.PerformLayout = function(s, w, h)
        local buttonsW = addMap:GetWide() + S(8) + addThis:GetWide() + S(16)
        s.lines = Wrap(MAPS_INTRO, "VS_Txt", math.max(S(120), w - buttonsW - S(40)))
        addMap:SetPos(w - addMap:GetWide() - S(16), S(12))
        addThis:SetPos(w - addMap:GetWide() - S(16) - S(8) - addThis:GetWide(), S(12))
        local y = math.max(S(12) + S(34) + S(12), Top() + #s.lines * LineH("VS_Txt") + S(12))
        for _, c in ipairs(s.cards) do
            if IsValid(c) then
                c:SetPos(S(12), y)
                c:SetSize(w - S(24), CardH())
                y = y + CardH() + S(6)
            end
        end
        local want = y + ((#s.cards > 0) and S(6) or 0)
        if h ~= want then
            s:SetTall(want)
            local scroll = IsValid(s:GetParent()) and s:GetParent():GetParent()
            if IsValid(scroll) then scroll:InvalidateLayout() end
        end
    end
    box.Paint = function(s, w, h)
        draw.RoundedBox(S(8), 0, 0, w, h, C.row)
        if State.search ~= "" and Matches(State.search, "Ranges per map", MAPS_INTRO) then
            draw.RoundedBoxEx(S(8), 0, 0, S(4), h, C.accent, true, false, true, false)
        end
        draw.SimpleText("Ranges per map" .. ((#s.cards > 0) and ("  (" .. #s.cards .. ")") or ""), "VS_Lbl", S(18), S(12), C.text)
        local top = Top()
        for i, l in ipairs(s.lines) do
            draw.SimpleText(l, "VS_Txt", S(18), top + (i - 1) * LineH("VS_Txt"), C.sub)
        end
    end
    box:Think() -- the cards right away, not one frame later
    return box
end

-- (1.27.0) The line under "Whisper reaches" / "Shout reaches": its two distances in this gamemode (key: the setting)
local function ModeReach(scope, key)
    local p = (tonumber(Get(scope, key)) or 100) / 100
    local full, silent = tonumber(Get(scope, "fullRange")), tonumber(Get(scope, "silentRange"))
    if not full or not silent then return "" end
    return "With " .. Num(full) .. " / " .. Num(silent) .. " m: fade starts at " .. Num(math.Round(full * p, 1)) ..
        " m, silent at " .. Num(math.Round(silent * p, 1)) .. " m (" .. math.Round(p * 100) .. " %)."
end

--------------------------------------------------------------------------------
-- (1.26.4) THE PAGES IN SECTIONS (the owner: "put them nicely so the things belong to the things"). A section: its
-- title (none for the first one, the page's main switches), a short line under the title or none, and its rows in
-- order. A row is a setting's key (sh_config.lua), { key, under = "other" } for a setting that only does something
-- while the one right above it is on (SettingRow's opts.under; (1.26.5) when = the value of a choice that counts as on),
-- or one of the rows that aren't settings: "quickRanges" and "mapRanges" (under the two distances; (1.27.0) the chart of
-- how loud at each distance is the sound preview now, SoundPreview; (1.27.2) preview = true: it moves down with you
-- through that section) and "iconBlock" (under
-- "Players pick their own icon, for everyone"). A key a page doesn't have is skipped (TTT has no "Teammates hear each
-- other everywhere"), a title with no rows on a page is left out, and a setting this list doesn't name yet (a newer
-- sh_config.lua uploaded during a map) comes at the end under MORE, so none ever goes missing. sh_config.lua's lists keep
-- their order: the console's lists. (1.27.0) HOW VOICES SOUND right under the distances, then WHISPER AND SHOUT.
--------------------------------------------------------------------------------
local LAYOUT = {
    general = {
        { rows = { "enabled", "language", "christmas" } },
        { title = "AUTOMATIC FIXES", rows = { "fixSilent3D", "autoFix" } },
        { title = "SCOREBOARD BUTTON", rows = { "tabButton", { "fixButton", under = "tabButton" } } },
        { title = "ICONS ABOVE HEADS", intro = "How they look and who picks them. All gamemodes (or a gamemode's own page) turns them on or off, and whether they show through windows.",
          rows = { "iconsDim", "talkIcon", "typingIcon", "ownIcons", "iconBlock" } },
        { title = "KEYS AND OPEN MIC", rows = { "modeKey", "openMic", { "openMicKey", under = "openMic" }, "radioKey" } },
        { title = "ADMIN TOOLS", rows = { "spamLimit", { "spamMute", under = "spamLimit" }, "broadcast", { "broadcastKey", under = "broadcast" }, "adminTips" } }
    },
    profile = {
        { rows = { "enabled", "roundOnly" } },
        -- (1.27.2) preview: the sound preview moves down with you through these (SoundPreview)
        { title = "HOW FAR VOICES REACH", preview = true, rows = { "fullRange", "silentRange", "quickRanges", "mapRanges" } },
        { title = "HOW VOICES SOUND", preview = true, rows = { "sound", "walls", { "wallVolume", under = "walls" }, "waterVolume" } },
        { title = "WHISPER AND SHOUT", preview = true, rows = { "modes", { "whisperRange", under = "modes" }, { "shoutRange", under = "modes" } } },
        { title = "WHO HEARS WHOM", rows = { "traitorTeamGlobal", "teamVoice", "deadTalk", "deadHear", "npcHear" } },
        { title = "RADIO", rows = { "radio", { "radioLocked", under = "radio" }, { "radioNames", under = "radio" } } },
        -- (1.27.2) "Icons through windows and fences" here (1.26.4 - 1.27.1: in General)
        { title = "ON SCREEN AND IN THE CHAT", intro = "How the icons look: see General.", rows = { "talkIcons", "typingIcons", "iconsWindows", "voiceList", "textRange" } }
    }
}

-- The page's settings in LAYOUT's sections. notes: a gamemode page's notes by key (ProfileInfo). (1.27.2) before: called
-- with each section (its LAYOUT entry; MORE: { title = "MORE" }) right before it is made, where it has rows (the sound
-- preview's spot and stop, ShowScope). Gives back the keys it made a row for.
local function BuildSettings(right, scope, notes, before)
    local defs = {}
    for _, def in ipairs(VS.SettingsFor(scope)) do defs[def.key] = def end
    -- the rows that aren't settings, once each, where the settings they belong to are on this page ((1.28.0) the ranges
    -- per map are each gamemode's own: not on All gamemodes' page)
    local extra = { quickRanges = defs.silentRange ~= nil, mapRanges = defs.silentRange ~= nil and scope ~= VS.BASE, iconBlock = defs.ownIcons ~= nil }
    local done, first = {}, true
    local function Section(title, intro, list, sec)
        local rows = {}
        for _, r in ipairs(list) do
            local key = istable(r) and r[1] or r
            if (defs[key] and not done[key]) or extra[key] then
                local under = istable(r) and defs[r.under] and r.under or nil
                rows[#rows + 1] = { key = key, under = under, when = under and r.when or nil }
                if defs[key] then done[key] = true else extra[key] = false end
            end
        end
        if #rows == 0 then return end
        if before then before(sec or { title = title }) end
        if title then SectionTitle(right, title, intro, first) end
        first = false
        for i, r in ipairs(rows) do
            local nxt = rows[i + 1]
            if r.key == "quickRanges" then
                PresetRow(right, scope)
            elseif r.key == "mapRanges" then
                MapSection(right, scope)
            elseif r.key == "iconBlock" then
                BlockRow(right)
            else
                -- (1.27.0) whisper and shout: their two distances in this gamemode, as they change (ModeReach)
                local note = notes and notes[r.key]
                if r.key == "whisperRange" or r.key == "shoutRange" then
                    local key = r.key
                    note = { function() return ModeReach(scope, key) end, C.accent }
                end
                -- (1.29.0) "Christmas look" shows what it is about
                local pic = (r.key == "christmas") and { w = S(92), h = S(78), draw = VS.Xmas.Picture } or nil
                SettingRow(right, scope, defs[r.key], { under = r.under, when = r.when, note = note, pic = pic,
                    next = nxt ~= nil and nxt.under ~= nil and (nxt.under == r.key or nxt.under == r.under) })
            end
        end
    end
    for _, sec in ipairs((scope == "general") and LAYOUT.general or LAYOUT.profile) do Section(sec.title, sec.intro, sec.rows, sec) end
    local rest = {}
    for _, def in ipairs(VS.SettingsFor(scope)) do
        if not done[def.key] then rest[#rest + 1] = def.key end
    end
    Section("MORE", nil, rest)
    return done
end

-- ((1.28.0) COPY TO is gone: All gamemodes does its job. ALL GAMEMODES IN THE MENU above.)

local function SortedGamemodes()
    -- the running gamemode first, then the installed ones, then the rest (all by name)
    local gms = table.Copy(Data.gamemodes or {})
    table.sort(gms, function(a, b)
        local ra, rb = a.name == Data.running, b.name == Data.running
        if ra ~= rb then return ra end
        if a.installed ~= b.installed then return a.installed end
        return string.lower(a.title) < string.lower(b.title)
    end)
    return gms
end

--------------------------------------------------------------------------------
-- (1.28.1) OWN VALUES. The owner, after trying 1.28.0: the orange lines under All gamemodes' settings ("Own value in 6
-- gamemodes: Among Us ON, ...") looked "poor and cheap"; they wanted a panel, opened with a button, that shows which
-- gamemodes have their own value, where each one can be changed. A click on a setting's amber button (OwnChip) slides
-- this panel in over the settings, a dark layer behind it (a click there closes it):
--   OWN VALUE: the gamemodes with their own value in the setting, each with the setting's own control (a change there is
--     its value, as on its page), SAME AS ALL (its own value goes, the server's "follow") and an arrow that opens its
--     page at this setting (OV.OpenPage: the row there flashes); at the bottom MAKE ALL N THE SAME ("follow_all", asked
--     first).
--   SAME AS ALL: the others; a change there makes it that gamemode's own value.
-- A row stays where it is while the panel is open (a slider being moved is never taken away); its line says what it is
-- now. At the top of All gamemodes' page a line says how many gamemodes are the same in everything (OV.Overview); a click
-- (SEE WHICH) opens the panel with the gamemodes that have own values, each with those settings (a click opens that
-- setting's panel at its row), SAME AS ALL GAMEMODES ("follow" "*", asked first) and the arrow to its page; at the bottom
-- MAKE ALL N THE SAME ("follow_all" "*", asked first). The panel's state and parts are one table, OV: this file is near
-- Lua's limit of 200 locals. (1.29.0: "the same as All gamemodes" instead of "follow", see ALL GAMEMODES IN THE MENU.)
--------------------------------------------------------------------------------
-- The panel's gamemodes, in the list's order: with their own value in the setting, and the others that have the setting.
-- def nil: the ones that have own values, and the ones that are the same as All gamemodes in everything.
OV.Lists = function(def)
    local own, follow = {}, {}
    for _, g in ipairs(SortedGamemodes()) do
        if Holder(g.name) then
            if not def then
                if VS.MenuOwnCount(g.name) > 0 then own[#own + 1] = g else follow[#follow + 1] = g end
            elseif HasSetting(g.name, def.key) then
                if VS.MenuOwn(g.name, def.key) then own[#own + 1] = g else follow[#follow + 1] = g end
            end
        end
    end
    return own, follow
end

-- How many in each list, worked out again only after a change of the settings (VS.MenuOwnVersion)
OV.Counts = function()
    if OV.cVer ~= VS.MenuOwnVersion or OV.cDef ~= OV.def or OV.cMode ~= OV.mode then
        local own, follow = OV.Lists((OV.mode == "setting") and OV.def or nil)
        OV.cVer, OV.cDef, OV.cMode, OV.nOwn, OV.nFollow = VS.MenuOwnVersion, OV.def, OV.mode, #own, #follow
    end
    return OV.nOwn, OV.nFollow
end

-- A changed setting as the overview's small buttons and the questions name it: "Proximity voice ON", "Distances 10 - 30 m"
OV.ChipText = function(def, scope)
    if def.key == "fullRange" or def.key == "silentRange" then return "Distances " .. ValueText(def, scope) end
    local label = string.Trim((string.gsub(tostring(def.label), "%s*%b()", "")))
    return label .. ((def.kind == "choice" or def.kind == "names") and ": " or " ") .. ValueText(def, scope)
end

OV.Close = function()
    if IsValid(OV.dim) then OV.dim:Remove() end
    if IsValid(OV.panel) then OV.panel:Remove() end
    OV.dim, OV.panel, OV.list = nil, nil, nil
end

-- (the review of 1.28.1) The open panel as it is, for OV.Open's keep (nil: none open). ShowScope opens it again after
-- making its page again: a warning that came or went with a change made in the panel, a change for every gamemode, A- / A+.
OV.Keep = function()
    if not IsValid(OV.panel) then return nil end
    local vbar = IsValid(OV.list) and OV.list:GetVBar()
    return { mode = OV.mode, def = OV.def, tab = OV.tab, query = OV.query, typed = OV.typed, scroll = IsValid(vbar) and vbar:GetScroll() or 0 }
end

-- mode "setting" (def: the setting; flash: the name of a gamemode whose row flashes, from the overview) or "overview";
-- keep (OV.Keep): the same panel again as it was (its tab, search and scroll), without the slide
OV.Open = function(mode, def, flash, keep)
    local host = OV.host
    if not (Data and IsValid(host)) or (mode == "setting" and not def) then return end
    local again = keep ~= nil or IsValid(OV.panel) -- from one panel to the next, or the same again: no slide
    OV.Close()
    OV.mode, OV.def, OV.flash = mode, def, flash
    OV.tab, OV.query, OV.typed = keep and keep.tab or "own", keep and keep.query or "", keep and keep.typed or ""
    local dim = vgui.Create("DButton", host)
    dim:SetText("")
    dim.vsDim = true
    -- (the review of 1.28.1) over the settings: their scroll panel has ZPos 1 (BuildGamemodesPage), and siblings are in
    -- the order of their ZPos (MoveToFront only moves a panel among those with the same one). With 0 the settings were
    -- drawn over the panel and took its clicks.
    dim:SetZPos(10)
    dim.Paint = function(_, w, h) draw.RoundedBox(S(8), 0, 0, w, h, Color(6, 8, 12, 165)) end
    dim.DoClick = function() OV.Close() end
    local p = vgui.Create("DPanel", host)
    p:SetZPos(11)
    p:DockPadding(S(18), S(14), S(14), S(14))
    p.vsSlide = again and 1 or 0
    p.Paint = function(_, w, h)
        draw.RoundedBox(S(10), 0, 0, w, h, C.panel)
        draw.RoundedBoxEx(S(10), 0, 0, S(4), h, C.amber, true, false, true, false)
    end
    -- the right part of the settings side, as tall as it; it slides in from the right (and follows the window's size)
    local function Place()
        local w, h = host:GetSize()
        if dim:GetWide() ~= w or dim:GetTall() ~= h then dim:SetSize(w, h) end
        local pw = math.max(math.min(S(480), w), math.min(w - S(30), math.floor(w * 0.66)))
        if p:GetWide() ~= pw or p:GetTall() ~= h then p:SetSize(pw, h) end
        local x = w - math.floor(pw * (1 - (1 - p.vsSlide) ^ 3))
        if p:GetPos() ~= x then p:SetPos(x, 0) end
    end
    p.Think = function(s)
        if s.vsSlide < 1 then s.vsSlide = math.min(1, s.vsSlide + RealFrameTime() * 6) end
        Place()
    end
    OV.dim, OV.panel = dim, p
    Place()
    OV.Build(p)
    OV.Fill()
    -- (kept: its list scrolled as it was, once the rows have their places at the end of the frame)
    if keep and (tonumber(keep.scroll) or 0) > 0 then
        local list = OV.list
        timer.Simple(0.05, function()
            local vbar = IsValid(list) and list:GetVBar()
            if IsValid(vbar) then vbar:SetScroll(keep.scroll) end
        end)
    end
end

-- The panel's head (what it shows, All gamemodes' value, the cross), the two lists' tabs, the search, the bottom line
-- with its button, and the list
OV.Build = function(p)
    local def, overview = OV.def, OV.mode == "overview"
    local pair = def ~= nil and (def.key == "fullRange" or def.key == "silentRange")
    local title = overview and "Gamemodes with their own values" or (pair and "Fade starts at  ·  Silent at" or def.label)
    local head = vgui.Create("DPanel", p)
    head:Dock(TOP)
    head:DockMargin(0, 0, 0, S(10))
    head:SetTall(H("VS_Bdg") + S(4) + H("VS_Big") + S(6) + H("VS_Txt"))
    -- (1.29.2) The owner: "make the 'x' maybe more visible" (a small grey cross with nothing behind it until the mouse was on
    -- it). A button at any time now, bigger, its cross white and thick; red under the mouse, as the window's CLOSE.
    local close = vgui.Create("DButton", head)
    close:SetText("")
    close:SetSize(S(40), S(40))
    close:SetTooltip("Close")
    close.Paint = function(s, w, h)
        draw.RoundedBox(S(6), 0, 0, w, h, s:IsHovered() and C.red or C.btnHover)
        Cross(math.floor(w / 2), math.floor(h / 2), math.max(4, math.floor(w * 0.22)), C.text)
    end
    close.DoClick = function()
        Click()
        OV.Close()
    end
    head.PerformLayout = function(_, w) close:SetPos(w - close:GetWide(), 0) end
    head.Paint = function(_, w)
        local y = H("VS_Bdg") + S(4)
        draw.SimpleText(overview and "OVERVIEW" or "OWN VALUES", "VS_Bdg", 0, 0, C.amber)
        draw.SimpleText(FitText(title, "VS_Big", w - close:GetWide() - S(12)), "VS_Big", 0, y, C.text)
        y = y + H("VS_Big") + S(6)
        local nOwn, nFollow = OV.Counts()
        if overview then
            draw.SimpleText(FitText(nFollow .. " of " .. (nOwn + nFollow) .. " gamemodes are the same as All gamemodes in everything", "VS_Txt", w), "VS_Txt", 0, y, C.sub)
            return
        end
        local lead = "All gamemodes: "
        local value = ValueText(def, VS.BASE)
        draw.SimpleText(lead, "VS_Txt", 0, y, C.sub)
        local x = TextW("VS_Txt", lead)
        draw.SimpleText(value, "VS_Txt", x, y, C.accent)
        x = x + TextW("VS_Txt", value)
        draw.SimpleText(FitText("   ·   " .. nFollow .. ((nFollow == 1) and " is" or " are") .. " the same", "VS_Txt", math.max(S(40), w - x)), "VS_Txt", x, y, C.sub)
    end

    if not overview then
        local tabs = vgui.Create("DPanel", p)
        tabs:Dock(TOP)
        tabs:SetTall(S(34))
        tabs:DockMargin(0, 0, 0, S(8))
        tabs.Paint = function() end
        local list = {}
        for i, t in ipairs({ { "own", "OWN VALUE", C.amber, "The gamemodes with their own value in this setting" },
                { "follow", "SAME AS ALL", C.accent, "The gamemodes that have All gamemodes' value in this setting" } }) do
            local b = vgui.Create("DButton", tabs)
            b:SetText("")
            b:SetTooltip(t[4])
            b.vsTab = t[1]
            b.Paint = function(s, w, h)
                local nOwn, nFollow = OV.Counts()
                local on, col = OV.tab == t[1], t[3]
                draw.RoundedBox(S(6), 0, 0, w, h, on and Color(col.r, col.g, col.b, 46) or (s:IsHovered() and C.rowHover or C.row))
                if on then draw.RoundedBox(S(2), S(10), h - S(3), w - S(20), S(3), col) end
                draw.SimpleText(FitText(t[2] .. "  ·  " .. ((t[1] == "own") and nOwn or nFollow), "VS_Bdg", w - S(12)), "VS_Bdg", w / 2, h / 2,
                    on and col or C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            b.DoClick = function()
                if OV.tab == t[1] then return end
                Click()
                OV.tab = t[1]
                OV.Fill()
            end
            list[i] = b
        end
        tabs.PerformLayout = function(_, w, h)
            local gap = S(6)
            local bw = math.floor((w - gap) / 2)
            for i, b in ipairs(list) do
                b:SetSize(bw, h)
                b:SetPos((i - 1) * (bw + gap), 0)
            end
        end
    end

    local search = vgui.Create("DTextEntry", p)
    search:Dock(TOP)
    search:SetTall(S(34))
    search:DockMargin(0, 0, 0, S(8))
    search:SetFont("VS_Txt")
    search:SetPlaceholderText("Find a gamemode...")
    search:SetText(OV.typed or "") -- (kept: OV.Keep; before OnChange)
    search.OnChange = function(s)
        OV.typed = s:GetValue() or ""
        OV.query = string.lower(string.Trim(OV.typed))
        -- (the review of 1.28.1) the list again after a short pause, not at every key (each row has its own controls)
        timer.Create("VoiceStudio_OVSearch", 0.15, 1, function()
            if IsValid(OV.list) then OV.Fill() end
        end)
    end

    -- the bottom line (made before the list: the list takes the room that is left)
    local foot = vgui.Create("DPanel", p)
    foot:Dock(BOTTOM)
    foot:DockMargin(0, S(10), 0, 0)
    foot:SetTall(S(48))
    foot.vsKey, foot.vsText, foot.vsLines = "", "", {}
    local all = Button(foot, "MAKE ALL THE SAME", nil, S(36))
    all.DoClick = function()
        Click()
        if overview then OV.AskAllFollow() else OV.AskSettingFollow() end
    end
    foot.Think = function(s)
        local key = VS.MenuOwnVersion .. "/" .. tostring(OV.tab)
        if s.vsKey == key then return end
        s.vsKey = key
        local nOwn = OV.Counts()
        local text, label
        local same = (nOwn == 1) and "MAKE IT THE SAME" or ("MAKE ALL " .. nOwn .. " THE SAME")
        if overview then
            text = (nOwn > 0) and "Team voice, TTT's traitor team voice and the ranges per map stay on each gamemode's page." or "Every gamemode is the same as All gamemodes in everything."
            label = same
        elseif OV.tab == "own" then
            text = (nOwn > 0) and ((nOwn == 1 and "Its own value goes: it takes" or "Their own values go: they take") .. " All gamemodes' " .. ValueText(def, VS.BASE) .. ".") or
                "Every gamemode is the same as All gamemodes in this setting."
            label = same
        else
            text = "A change here becomes that gamemode's own value: then All gamemodes doesn't change it any more."
        end
        s.vsText = text
        all:SetVisible(label ~= nil and nOwn > 0)
        if label then
            all:SetText(label)
            all:SetWide(TextW("VS_Bdg", label) + S(28))
        end
        s:InvalidateLayout()
    end
    foot.PerformLayout = function(s, w, h)
        local bw = all:IsVisible() and (all:GetWide() + S(14)) or 0
        s.vsLines = Wrap(s.vsText, "VS_Bdg", math.max(S(80), w - bw))
        local want = math.max(all:IsVisible() and all:GetTall() or 0, #s.vsLines * LineH("VS_Bdg")) + S(12)
        if h ~= want then s:SetTall(want) end
        all:SetPos(w - all:GetWide(), S(12) + math.floor((want - S(12) - all:GetTall()) / 2))
    end
    foot.Paint = function(s, w, h)
        surface.SetDrawColor(C.line.r, C.line.g, C.line.b, 255)
        surface.DrawRect(0, 0, w, 1)
        local y = S(12) + math.floor((h - S(12) - #s.vsLines * LineH("VS_Bdg")) / 2)
        for i, l in ipairs(s.vsLines) do draw.SimpleText(l, "VS_Bdg", 0, y + (i - 1) * LineH("VS_Bdg"), C.sub) end
    end
    foot:Think()

    local list = vgui.Create("DScrollPanel", p)
    list:Dock(FILL)
    OV.list = list
end

-- The list again: the tab's gamemodes that match the search
OV.Fill = function()
    local list = OV.list
    if not IsValid(list) then return end
    list:Clear()
    -- (the review of 1.28.1) the old rows' controls out of Controls (made again below; a search made them again at every key)
    for i = #Controls, 1, -1 do
        local c = Controls[i]
        if not IsValid(c) or c.vsOV == true then table.remove(Controls, i) end
    end
    local overview = OV.mode == "overview"
    local own, follow = OV.Lists((not overview) and OV.def or nil)
    local rows = (overview or OV.tab == "own") and own or follow
    local shown, flashRow = 0, nil
    for _, g in ipairs(rows) do
        if Matches(OV.query or "", g.title, g.name) then
            local r = overview and OV.GamemodeRow(list, g) or OV.SettingRowFor(list, g)
            shown = shown + 1
            if OV.flash == g.name then
                r.vsFlash = RealTime() + 2
                flashRow = r
            end
        end
    end
    OV.flash = nil
    if shown == 0 then
        local text
        if #rows > 0 then
            text = "No gamemode with that name."
        elseif overview then
            text = "Every gamemode is the same as All gamemodes in everything."
        elseif OV.tab == "own" then
            text = "Every gamemode is the same as All gamemodes in this setting."
        else
            text = "No gamemode is the same as All gamemodes in this setting: each one has its own value."
        end
        OV.Empty(list, text)
    end
    -- (the rows get their places at the end of the frame)
    if flashRow then
        timer.Simple(0.05, function()
            if IsValid(list) and IsValid(flashRow) then list:ScrollToChild(flashRow) end
        end)
    end
end

OV.Empty = function(list, text)
    local l = vgui.Create("DPanel", list)
    l:Dock(TOP)
    l:DockMargin(0, S(4), S(4), 0)
    l.vsLines = {}
    l.PerformLayout = function(s, w, h)
        s.vsLines = Wrap(text, "VS_Txt", math.max(S(80), w - S(24)))
        local want = #s.vsLines * LineH("VS_Txt") + S(20)
        if h ~= want then s:SetTall(want) end
    end
    l.Paint = function(s, w, h)
        draw.RoundedBox(S(8), 0, 0, w, h, C.row)
        for i, t in ipairs(s.vsLines) do draw.SimpleText(t, "VS_Txt", S(12), S(10) + (i - 1) * LineH("VS_Txt"), C.sub) end
    end
end

-- An amber pill with the round arrow: SAME AS ALL (one setting) or SAME AS ALL GAMEMODES (in everything)
OV.FollowButton = function(parent, label, tip)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b:SetSize(TextW("VS_Bdg", label) + S(44), S(30))
    b:SetTooltip(tip)
    b.vsLabel = label
    b.Paint = function(s, w, h)
        local col = s:IsHovered() and C.accent or C.amber
        draw.RoundedBox(math.floor(h / 2), 0, 0, w, h, Color(col.r, col.g, col.b, s:IsHovered() and 70 or 38))
        RoundArrow(S(16), h / 2, math.max(3, math.floor(h * 0.24)), col)
        draw.SimpleText(label, "VS_Bdg", S(30), h / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    return b
end

-- The arrow that opens a gamemode's page
OV.OpenButton = function(parent, tip, fn)
    local b = vgui.Create("DButton", parent)
    b:SetText("")
    b:SetSize(S(30), S(30))
    b:SetTooltip(tip)
    b.vsOpen = true
    b.Paint = function(s, w, h)
        draw.RoundedBox(S(6), 0, 0, w, h, s:IsHovered() and C.btnHover or C.btn)
        Chevron(math.floor(w / 2) + S(1), math.floor(h / 2), math.max(3, math.floor(h * 0.2)), s:IsHovered() and C.text or C.sub)
    end
    b.DoClick = function()
        Click()
        fn()
    end
    return b
end

-- (a row in the panel that a click elsewhere opened: an amber frame that fades in 2 s)
OV.Flash = function(s, w, h)
    local left = (tonumber(s.vsFlash) or 0) - RealTime()
    if left <= 0 then return end
    surface.SetDrawColor(C.amber.r, C.amber.g, C.amber.b, math.floor(255 * math.min(1, left)))
    surface.DrawOutlinedRect(0, 0, w, h, math.max(2, S(2)))
end

-- The title and the line under it of a gamemode's row; extra: after the folder name, col: that line's colour
OV.DrawName = function(g, x, y, tw, extra, col)
    draw.SimpleText(FitText(g.title, "VS_Lbl", tw), "VS_Lbl", x, y, (g.installed ~= false) and C.text or C.dim)
    local sub = g.name
    if Data.running == g.name then
        sub, col = sub .. "   running now", col or C.green
    elseif g.installed == false then
        sub = sub .. "   not installed"
    end
    draw.SimpleText(FitText(sub .. (extra or ""), "VS_Bdg", tw), "VS_Bdg", x, y + H("VS_Lbl") + S(2), col or C.sub)
end

-- A gamemode in a setting's panel: icon, name, the setting's own control(s) in this gamemode (the two distances: both),
-- SAME AS ALL while it has its own value, the arrow to its page. A number that isn't All gamemodes' is amber.
OV.SettingRowFor = function(list, g)
    local def = OV.def
    local pair = def.key == "fullRange" or def.key == "silentRange"
    local r = vgui.Create("DPanel", list)
    r:Dock(TOP)
    r:DockMargin(0, 0, S(4), S(6))
    r.vsGamemode, r.vsFlash, r.vsTextW = g.name, 0, S(200)
    local ICON = S(36)
    local ctrls, sliders = {}, {}
    for i, k in ipairs(pair and { "fullRange", "silentRange" } or { def.key }) do
        local d = pair and VS.ProfileDef(k) or def
        local c = MakeControl(r, g.name, d)
        if d.min then sliders[#sliders + 1] = { c, k } end -- (only a slider's setting has min and max)
        ctrls[i] = c
        c.vsOV = true -- (out of Controls again when the list is made again: OV.Fill)
    end
    local inline = #ctrls == 1 and def.kind == "bool" -- a switch on the name's line; sliders and lists under it
    local labels = pair and { "Fade starts at", "Silent at" } or {}
    local follow = OV.FollowButton(r, "SAME AS ALL", "The same as All gamemodes in this setting: " .. g.title .. "'s own value goes")
    follow:SetVisible(VS.MenuOwn(g.name, def.key))
    follow.DoClick = function()
        Click()
        Send("follow", function()
            net.WriteString(g.name)
            net.WriteString(def.key)
        end)
        FollowHere({ g.name }, def.key)
        OV.Fill()
    end
    local open = OV.OpenButton(r, "Open " .. g.title .. "'s page at this setting", function() OV.OpenPage(g.name, def.key) end)
    local function TopH() return math.max(ICON, H("VS_Lbl") + S(2) + H("VS_Bdg")) end
    r.PerformLayout = function(s, w, h)
        local top, tx = TopH(), S(10) + ICON + S(10)
        local x = w - S(10) - open:GetWide()
        open:SetPos(x, S(10) + math.floor((top - open:GetTall()) / 2))
        if follow:IsVisible() then
            x = x - S(8) - follow:GetWide()
            follow:SetPos(x, S(10) + math.floor((top - follow:GetTall()) / 2))
        end
        local want
        if inline then
            local c = ctrls[1]
            x = x - S(12) - c:GetWide()
            c:SetPos(x, S(10) + math.floor((top - c:GetTall()) / 2))
            want = S(10) + top + S(10)
        else
            local lw = 0
            for _, l in ipairs(labels) do lw = math.max(lw, TextW("VS_Bdg", l) + S(12)) end
            local y = S(10) + top + S(8)
            for _, c in ipairs(ctrls) do
                local room = w - S(12) - tx - lw
                c:SetWide(math.max(S(120), (def.kind == "choice") and math.min(S(320), room) or room))
                if def.kind == "names" then c:SetTall(c.vsHigh(c:GetWide())) end -- (1.31.0)
                c:SetPos(tx + lw, y)
                y = y + c:GetTall() + S(4)
            end
            want = y + S(6)
        end
        s.vsTextW = math.max(S(60), x - tx - S(10))
        if h ~= want then
            s:SetTall(want)
            local scroll = IsValid(s:GetParent()) and s:GetParent():GetParent()
            if IsValid(scroll) then scroll:InvalidateLayout() end
        end
    end
    r.Think = function(s)
        local own = VS.MenuOwn(g.name, def.key)
        if follow:IsVisible() ~= own then
            follow:SetVisible(own)
            s:InvalidateLayout()
        end
        for _, sl in ipairs(sliders) do
            local diff = Get(g.name, sl[2]) ~= Get(VS.BASE, sl[2])
            if sl[3] ~= diff then
                sl[3] = diff
                sl[1].TextArea:SetTextColor(diff and C.amber or C.text)
            end
        end
    end
    r.Paint = function(s, w, h)
        local own = VS.MenuOwn(g.name, def.key)
        local top, tx = TopH(), S(10) + ICON + S(10)
        draw.RoundedBox(S(8), 0, 0, w, h, C.row)
        if own then draw.RoundedBoxEx(S(8), 0, 0, S(4), h, C.amber, true, false, true, false) end
        OV.Flash(s, w, h)
        DrawGamemodeIcon(g, S(10), S(10) + math.floor((top - ICON) / 2), ICON)
        local extra, col
        if OV.tab == "follow" and own then
            extra, col = "   ·   own value now", C.amber
        elseif OV.tab == "own" and not own then
            extra = "   ·   the same as All gamemodes now"
        end
        OV.DrawName(g, tx, S(10) + math.floor((top - H("VS_Lbl") - S(2) - H("VS_Bdg")) / 2), s.vsTextW, extra, col)
        for i, l in ipairs(labels) do
            local c = ctrls[i]
            local _, cy = c:GetPos()
            draw.SimpleText(l, "VS_Bdg", tx, cy + math.floor(c:GetTall() / 2), C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end
    r:Think()
    return r
end

-- A gamemode in the overview: icon, name, how many own values it has, a small button for each (a click opens that
-- setting's panel at its row), SAME AS ALL GAMEMODES, the arrow to its page
OV.GamemodeRow = function(list, g)
    local r = vgui.Create("DPanel", list)
    r:Dock(TOP)
    r:DockMargin(0, 0, S(4), S(6))
    r.vsGamemode, r.vsFlash, r.vsTextW = g.name, 0, S(200)
    local ICON = S(36)
    local chips = {}
    for _, d in ipairs(VS.SettingsFor(g.name)) do
        if VS.IsBaseKey(d.key) and d.key ~= "silentRange" and VS.MenuOwn(g.name, d.key) then
            local text = OV.ChipText(d, g.name)
            local c = vgui.Create("DButton", r)
            c:SetText("")
            c.vsW = TextW("VS_Bdg", text) + S(22) -- (its whole width: PerformLayout makes it narrower where the row is)
            c:SetSize(c.vsW, H("VS_Bdg") + S(10))
            c:SetTooltip("Every gamemode's value in \"" .. ((d.key == "fullRange") and "Fade starts at / Silent at" or d.label) .. "\"")
            c.vsChip = text
            c.Paint = function(s, w, h)
                local hov = s:IsHovered()
                draw.RoundedBox(math.floor(h / 2), 0, 0, w, h, Color(C.amber.r, C.amber.g, C.amber.b, hov and 70 or 30))
                draw.SimpleText(FitText(text, "VS_Bdg", w - S(16)), "VS_Bdg", w / 2, h / 2, hov and C.text or C.amber, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            c.DoClick = function()
                Click()
                OV.Open("setting", d, g.name)
            end
            chips[#chips + 1] = c
        end
    end
    local follow = OV.FollowButton(r, "SAME AS ALL GAMEMODES", "The same as All gamemodes in every setting: " .. g.title .. "'s own values go. Team voice, TTT's traitor team voice and the ranges per map stay.")
    follow.DoClick = function()
        Click()
        OV.AskGamemodeFollow(g)
    end
    local open = OV.OpenButton(r, "Open " .. g.title .. "'s page", function() OV.OpenPage(g.name) end)
    local function TopH() return math.max(ICON, H("VS_Lbl") + S(2) + H("VS_Bdg")) end
    r.PerformLayout = function(s, w, h)
        local top, tx = TopH(), S(10) + ICON + S(10)
        local x = w - S(10) - open:GetWide()
        open:SetPos(x, S(10) + math.floor((top - open:GetTall()) / 2))
        s.vsTextW = math.max(S(60), x - tx - S(10))
        -- under the name: its own values in lines, SAME AS ALL GAMEMODES on their right ((the review of 1.28.1) on the
        -- name's line it left a long title and "N own values" too little room); the first line in the middle of its height
        local y0, fh = S(10) + top + S(8), follow:GetTall()
        local fx = w - S(10) - follow:GetWide()
        follow:SetPos(fx, y0)
        local cx, cy, lineH, maxX = tx, y0, fh, fx - S(10)
        for _, c in ipairs(chips) do
            local cw = math.min(tonumber(c.vsW) or c:GetWide(), math.max(S(40), maxX - tx))
            if cx > tx and cx + cw > maxX then cx, cy, lineH = tx, cy + lineH + S(6), 0 end
            c:SetWide(cw)
            c:SetPos(cx, (cy == y0) and (y0 + math.floor((fh - c:GetTall()) / 2)) or cy)
            cx = cx + cw + S(6)
            lineH = math.max(lineH, c:GetTall())
        end
        local want = cy + lineH + S(10)
        if h ~= want then
            s:SetTall(want)
            local scroll = IsValid(s:GetParent()) and s:GetParent():GetParent()
            if IsValid(scroll) then scroll:InvalidateLayout() end
        end
    end
    r.Paint = function(s, w, h)
        local top, tx = TopH(), S(10) + ICON + S(10)
        draw.RoundedBox(S(8), 0, 0, w, h, C.row)
        draw.RoundedBoxEx(S(8), 0, 0, S(4), h, C.amber, true, false, true, false)
        OV.Flash(s, w, h)
        DrawGamemodeIcon(g, S(10), S(10) + math.floor((top - ICON) / 2), ICON)
        local n = VS.MenuOwnCount(g.name)
        OV.DrawName(g, tx, S(10) + math.floor((top - H("VS_Lbl") - S(2) - H("VS_Bdg")) / 2), s.vsTextW,
            (n > 0) and ("   ·   " .. n .. ((n == 1) and " own value" or " own values")) or "   ·   the same as All gamemodes now")
    end
    return r
end

-- Every gamemode is the same as All gamemodes in this setting (MAKE ALL N THE SAME): asked first
OV.AskSettingFollow = function()
    local def = OV.def
    if not def then return end
    local own = OV.Lists(def)
    if #own == 0 then return end
    local pair = def.key == "fullRange" or def.key == "silentRange"
    local names = {}
    for i, g in ipairs(own) do
        if i > 8 then
            names[#names + 1] = "and " .. (#own - 8) .. " more"
            break
        end
        names[#names + 1] = g.title .. " " .. ValueText(def, g.name)
    end
    local one = #own == 1
    Derma_Query("Make " .. #own .. " gamemode" .. (one and "" or "s") .. " the same as All gamemodes in \"" .. (pair and "Fade starts at / Silent at" or def.label) ..
        "\" (" .. ValueText(def, VS.BASE) .. ")?\n" .. (one and "Its own value goes" or "Their own values go") .. ":\n" .. OV.Join(names) .. "." .. (pair and "\nBoth distances: they go together." or ""),
        "Voice Studio", one and "Make it the same" or "Make them the same", function()
            Send("follow_all", function() net.WriteString(def.key) end)
            local names2 = {}
            for name in pairs(Data.own or {}) do names2[#names2 + 1] = name end
            FollowHere(names2, def.key)
            if IsValid(OV.panel) and OV.def == def then OV.Fill() end
        end, "Cancel")
end

-- Every gamemode is the same as All gamemodes in everything (the overview's MAKE ALL N THE SAME): asked first
OV.AskAllFollow = function()
    local own = OV.Lists(nil)
    if #own == 0 then return end
    local names = {}
    for i, g in ipairs(own) do
        if i > 8 then
            names[#names + 1] = "and " .. (#own - 8) .. " more"
            break
        end
        names[#names + 1] = g.title .. " (" .. VS.MenuOwnCount(g.name) .. ")"
    end
    Derma_Query("Make every gamemode the same as All gamemodes in everything?\n" .. #own .. " gamemode" .. ((#own == 1) and " loses its" or "s lose their") ..
        " own values (how many):\n" .. OV.Join(names) .. ".\n\"Teammates hear each other everywhere\", TTT's traitor team voice and the ranges per map stay.",
        "Voice Studio", (#own == 1) and "Make it the same" or "Make them the same", function()
            Send("follow_all", function() net.WriteString("*") end)
            local names2 = {}
            for name in pairs(Data.own or {}) do names2[#names2 + 1] = name end
            FollowHere(names2, nil)
            if IsValid(OV.panel) then OV.Fill() end
        end, "Cancel")
end

-- This gamemode is the same as All gamemodes in everything (SAME AS ALL GAMEMODES on its page and in the overview): asked
-- first, naming what it loses
OV.AskGamemodeFollow = function(g)
    local list = {}
    for _, def in ipairs(VS.SettingsFor(g.name)) do
        if def.key ~= "silentRange" and VS.MenuOwn(g.name, def.key) then list[#list + 1] = OV.ChipText(def, g.name) end
    end
    if #list == 0 then
        Status = { text = "✔ " .. g.title .. " is the same as All gamemodes in everything already", color = C.accent }
        return
    end
    local shown = {}
    for i = 1, math.min(#list, 8) do shown[i] = list[i] end
    if #list > 8 then shown[#shown + 1] = "and " .. (#list - 8) .. " more" end
    Derma_Query("Make " .. g.title .. " the same as All gamemodes in everything?\nIts own values go:\n" .. OV.Join(shown) .. ".\n\"Teammates hear each other everywhere\", TTT's traitor team voice and the ranges per map stay.",
        "Voice Studio", "Make it the same", function()
            Send("follow", function()
                net.WriteString(g.name)
                net.WriteString("*")
            end)
            FollowHere({ g.name }, nil)
            if IsValid(OV.panel) then OV.Fill() end
        end, "Cancel")
end

-- The arrow in a row: that gamemode's page, at the setting (key) when there is one; its row there flashes
OV.OpenPage = function(name, key)
    OV.Close()
    if not Holder(name) then return end
    ShowScope(name)
    if not key then return end
    -- (a page just made gets its places at the end of the frame)
    timer.Simple(0.05, function()
        local right = OV.right
        if not IsValid(right) or State.selected ~= name then return end
        local canvas = right:GetCanvas()
        local first
        for _, row in ipairs(IsValid(canvas) and canvas:GetChildren() or {}) do
            local k = row.vsKey
            if k == key or ((key == "fullRange" or key == "silentRange") and (k == "fullRange" or k == "silentRange")) then
                row.vsFlash = RealTime() + 2
                first = first or row
            end
        end
        if not first then return end
        -- the row in the middle (as DScrollPanel:ScrollToChild); (the review of 1.28.1) where the sound preview moves with
        -- the settings ("Moves with you") and would lie over it there: right under the preview
        right:InvalidateLayout(true) -- (as ScrollToChild: the settings' height now)
        local _, ry = first:GetPos()
        local rh = first:GetTall()
        local t = ry + math.floor(rh / 2) - math.floor(right:GetTall() / 2)
        local preview = OV.preview
        if IsValid(preview) and preview.Over then
            local top, bottom = preview:Over(math.max(0, t))
            if top and top < ry + rh and bottom > ry then t = ry - (bottom - top) - S(4) end
        end
        right.vsScrollTo = math.max(0, t)
        local vbar = right:GetVBar()
        if IsValid(vbar) then vbar:AnimateTo(right.vsScrollTo, 0.5, 0, 0.5) end
    end)
end

-- (1.28.1) At the top of All gamemodes' page: how many gamemodes are the same as here in everything, how many have own
-- values (up to four of their icons); a click opens the overview (SEE WHICH)
OV.Overview = function(parent)
    local b = vgui.Create("DButton", parent)
    b:Dock(TOP)
    b:DockMargin(0, 0, 0, S(12))
    b:SetText("")
    b:SetTall(math.max(S(36), H("VS_Lbl") + S(2) + H("VS_Bdg")) + S(20))
    b.vsVer, b.vsOwn, b.vsAll = -1, {}, 0
    b.vsOverview = true
    b.Think = function(s)
        if s.vsVer == VS.MenuOwnVersion then return end
        s.vsVer = VS.MenuOwnVersion
        local own, follow = OV.Lists(nil)
        s.vsOwn, s.vsAll = own, #own + #follow
        s:SetTooltip((#own > 0) and "See which gamemodes have their own values, and in what" or false)
    end
    b.Paint = function(s, w, h)
        local n, all = #s.vsOwn, s.vsAll
        local hov = s:IsHovered() and n > 0
        draw.RoundedBox(S(8), 0, 0, w, h, hov and C.rowHover or C.row)
        if n > 0 then draw.RoundedBoxEx(S(8), 0, 0, S(4), h, C.amber, true, false, true, false) end
        local ic = h - S(20)
        local iy = math.floor((h - ic) / 2)
        local x = S(16)
        if n > 0 then
            x = x + IconStack(s.vsOwn, x, iy, ic, 4) + S(14)
        else
            DrawBadge("all gamemodes", "All gamemodes", x, iy, ic)
            x = x + ic + S(14)
        end
        local label = "SEE WHICH"
        local bw, bh = TextW("VS_Bdg", label) + S(42), H("VS_Bdg") + S(14)
        local tw = w - x - ((n > 0) and (bw + S(28)) or S(14))
        local y1 = math.floor((h - H("VS_Lbl") - S(2) - H("VS_Bdg")) / 2)
        local line1 = (n == 0) and ("All " .. all .. " gamemodes are the same as here") or ((all - n) .. " of " .. all .. " gamemodes are the same as here")
        local line2 = (n == 0) and "No gamemode has its own value in anything" or
            (n .. ((n == 1) and " has its own value in something" or " have their own value in something"))
        draw.SimpleText(FitText(line1, "VS_Lbl", tw), "VS_Lbl", x, y1, C.text)
        draw.SimpleText(FitText(line2, "VS_Bdg", tw), "VS_Bdg", x, y1 + H("VS_Lbl") + S(2), (n > 0) and C.amber or C.sub)
        if n == 0 then return end
        local bx, by = w - S(14) - bw, math.floor((h - bh) / 2)
        draw.RoundedBox(S(6), bx, by, bw, bh, Color(C.amber.r, C.amber.g, C.amber.b, hov and 80 or 40))
        draw.SimpleText(label, "VS_Bdg", bx + S(12), h / 2, hov and C.text or C.amber, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        Chevron(bx + bw - S(15), math.floor(h / 2), math.max(3, math.floor(bh * 0.2)), hov and C.text or C.amber)
    end
    b.DoClick = function(s)
        if #s.vsOwn == 0 then return end
        Click()
        OV.Open("overview")
    end
    b:Think()
    return b
end

local FILTERS = { { "all", "ALL" }, { "on", "ON" }, { "off", "OFF" } }

local function PassesFilter(g)
    if State.filter == "all" then return true end
    return (State.filter == "on") == (Get(g.name, "enabled") == true)
end

-- (1.29.0) The settings page a tab shows: ONE GAMEMODE the gamemode it showed last, else the running one, else the first
-- one that has a page
OV.ScopeOf = function(tab)
    if tab == "all" and Data.all then return VS.BASE end
    if tab ~= "gamemodes" then return "general" end
    if State.gm and Holder(State.gm) then return State.gm end
    for _, g in ipairs(SortedGamemodes()) do -- (the running one comes first)
        if Holder(g.name) then return g.name end
    end
    return "general"
end
-- is this one of the three tabs over the settings page?
OV.IsPageTab = function(tab) return tab == "general" or tab == "all" or tab == "gamemodes" end

-- The one page of GENERAL, ALL GAMEMODES and ONE GAMEMODE. (1.29.0) The list of gamemodes is there only in ONE GAMEMODE;
-- the other two have the whole width (page.PerformLayout places the two sides by hand, as the list comes and goes).
local function BuildGamemodesPage(page)
    local ICON = S(38)
    local side = vgui.Create("DPanel", page)
    side:SetWide(S(350))
    side:DockPadding(S(8), S(8), S(8), S(8))
    side.Paint = function(_, w, h) draw.RoundedBox(S(8), 0, 0, w, h, C.panel) end

    -- ALL / ON / OFF with how many gamemodes each has (like MapVote Studio's AutoCommands)
    local chips = vgui.Create("DPanel", side)
    chips:Dock(TOP)
    chips:SetTall(S(34))
    chips:DockMargin(0, 0, 0, S(8))
    chips.Paint = function() end
    local chipButtons = {}
    for i, f in ipairs(FILTERS) do
        local b = vgui.Create("DButton", chips)
        b:SetText("")
        b.Paint = function(s, w, h)
            local n = 0
            for _, g in ipairs(Data.gamemodes or {}) do
                if f[1] == "all" or (f[1] == "on") == (Get(g.name, "enabled") == true) then n = n + 1 end
            end
            local col = (f[1] == "on" and C.green) or (f[1] == "off" and C.sub) or C.accent
            local active = State.filter == f[1]
            if active then
                draw.RoundedBox(S(6), 0, 0, w, h, col)
            else
                draw.RoundedBox(S(6), 0, 0, w, h, s:IsHovered() and C.rowHover or C.row)
                surface.SetDrawColor(col.r, col.g, col.b, 150)
                surface.DrawOutlinedRect(0, 0, w, h, 1)
            end
            draw.SimpleText(f[2] .. "   " .. n, "VS_Bdg", w / 2, h / 2, active and Color(10, 14, 20) or col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        b.DoClick = function()
            Click()
            State.filter = f[1]
            RebuildList()
        end
        chipButtons[i] = b
    end
    chips.PerformLayout = function(_, w, h)
        local gap = S(6)
        local bw = math.floor((w - gap * (#chipButtons - 1)) / #chipButtons)
        for i, b in ipairs(chipButtons) do
            b:SetSize(bw, h)
            b:SetPos((i - 1) * (bw + gap), 0)
        end
    end

    local search = vgui.Create("DTextEntry", side)
    search:Dock(TOP)
    search:SetTall(S(34))
    search:DockMargin(0, 0, 0, S(8))
    search:SetFont("VS_Txt")
    search:SetPlaceholderText("Search gamemodes and settings...")
    search:SetText(State.search)
    search.OnChange = function(s)
        State.search = string.lower(string.Trim(s:GetValue() or ""))
        RebuildList()
    end

    local list = vgui.Create("DScrollPanel", side)
    list:Dock(FILL)

    -- (1.27.0) the right side: the page's title stays at the top, the settings scroll under it. (1.27.2) The sound preview
    -- moves down with the settings from its spot, or is pinned between the title and the settings (SoundPreview); the
    -- order they are docked in: the title, the pinned preview, the settings.
    local rightSide = vgui.Create("DPanel", page)
    rightSide.Paint = function() end
    page.PerformLayout = function(_, w, h)
        local x = 0
        if side:IsVisible() then
            side:SetSize(S(350), h)
            x = S(350) + S(12)
        end
        rightSide:SetPos(x, 0)
        rightSide:SetSize(math.max(S(100), w - x), h)
    end
    local headHolder = vgui.Create("DPanel", rightSide)
    headHolder:Dock(TOP)
    headHolder:SetZPos(-1)
    headHolder.Paint = function() end
    local right = vgui.Create("DScrollPanel", rightSide)
    right:Dock(FILL)
    right:SetZPos(1)
    OV.host, OV.right = rightSide, right -- (1.28.1) the own values panel lies over this side
    local preview = SoundPreview(rightSide, right)
    OV.preview = preview -- (the review of 1.28.1: OV.OpenPage keeps a row out from under it)
    -- (1.27.2) the preview follows at once when the settings scroll (GMod's DScrollPanel:OnVScroll moves their canvas)
    local baseVScroll = right.OnVScroll
    right.OnVScroll = function(s, offset)
        if baseVScroll then baseVScroll(s, offset) end
        if IsValid(preview) then preview:Follow() end
    end

    -- One gamemode: its icon and name, whether proximity voice is on, and under the name what matters most: "running now",
    -- how many own values it has, "not installed", else its folder name. (1.29.0; 1.28.1 put all of it in one line, which was cut)
    local function ListItem(g)
        local scope = g.name
        local b = vgui.Create("DButton", list)
        b:Dock(TOP)
        b:DockMargin(0, 0, S(4), S(4))
        b:SetTall(math.max(ICON + S(12), H("VS_Lbl") + H("VS_Bdg") + S(16)))
        b:SetText("")
        b.vsScope = scope
        -- (its line, worked out again only after a change)
        b.vsLineV, b.vsLineW, b.vsLine = false, false, ""
        local function Line(s, room)
            if s.vsLineV == VS.MenuOwnVersion and s.vsLineW == room then return s.vsLine end
            local n = VS.MenuOwnCount(g.name)
            local own = (n > 0) and (n .. ((n == 1) and " own value" or " own values")) or nil
            local first = (Data.running == g.name and "running now") or (not g.installed and "not installed") or nil
            local text = first or own or g.name
            if first and own and TextW("VS_Bdg", first .. "  ·  " .. own) <= room then text = first .. "  ·  " .. own end
            s.vsLineV, s.vsLineW, s.vsLine = VS.MenuOwnVersion, room, FitText(text, "VS_Bdg", room)
            return s.vsLine
        end
        b.Paint = function(s, w, h)
            local sel = State.selected == scope
            draw.RoundedBox(S(6), 0, 0, w, h, (sel and C.selected) or (s:IsHovered() and C.rowHover) or C.row)
            if sel then draw.RoundedBoxEx(S(6), 0, 0, S(4), h, C.accent, true, false, true, false) end
            local on = Get(scope, "enabled") == true
            local tx = S(12) + ICON + S(10)
            local badgeW, badgeH = S(48), H("VS_Bdg") + S(4)
            local textW = w - tx - badgeW - S(24)
            -- the name and the line under it, together in the middle of the row
            local y1 = math.floor((h - H("VS_Lbl") - S(2) - H("VS_Bdg")) / 2)
            local y2 = y1 + H("VS_Lbl") + S(2)
            DrawGamemodeIcon(g, S(12), math.floor((h - ICON) / 2), ICON)
            draw.SimpleText(FitText(g.title, "VS_Lbl", textW), "VS_Lbl", tx, y1, g.installed and C.text or C.dim)
            draw.SimpleText(Line(s, textW), "VS_Bdg", tx, y2, (Data.running == g.name) and C.green or C.sub)
            draw.RoundedBox(S(4), w - badgeW - S(12), math.floor((h - badgeH) / 2), badgeW, badgeH, on and C.green or C.line)
            draw.SimpleText(on and "ON" or "OFF", "VS_Bdg", w - S(12) - badgeW / 2, h / 2, on and Color(255, 255, 255) or C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        b.DoClick = function()
            Click()
            ShowScope(scope)
        end
    end

    local function Note(text)
        local l = vgui.Create("DPanel", list)
        l:Dock(TOP)
        l:DockMargin(0, S(2), S(4), S(6))
        l:SetTall(H("VS_Bdg") + S(6))
        l.Paint = function(_, w, h) draw.SimpleText(FitText(text, "VS_Bdg", w - S(8)), "VS_Bdg", S(4), h / 2, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
    end

    RebuildList = function()
        list:Clear()
        local gms = SortedGamemodes()
        local shown = 0
        for _, g in ipairs(gms) do
            if PassesFilter(g) and Matches(State.search, g.title, g.name) then
                ListItem(g)
                shown = shown + 1
            end
        end
        if shown > 0 then return end
        -- Nothing matches: a search for a setting (show the gamemodes, the matching settings are marked)
        local any = false
        for _, g in ipairs(gms) do
            if PassesFilter(g) then
                if not any then Note("No gamemode with that name - matching settings are marked") end
                any = true
                ListItem(g)
            end
        end
        if not any then Note((State.filter == "on") and "No gamemode has proximity voice on yet." or "Every gamemode has proximity voice on.") end
    end

    -- keep: (the review of 1.28.1) the page only made again (a warning came or went, a change for every gamemode, A- /
    -- A+): the own values panel opens again as it was
    ShowScope = function(scope, keep)
        if scope ~= "general" and not Holder(scope) then scope = "general" end
        local was = (keep == true and scope == State.selected) and OV.Keep() or nil
        State.selected = scope
        -- (1.29.0) the tab this page belongs to, while one of the three is open (a change from the server never takes the
        -- admin away from LIVE CHECK and the others), and the list only in ONE GAMEMODE
        local one = scope ~= "general" and scope ~= VS.BASE
        if one then State.gm = scope end
        if OV.IsPageTab(State.tab) then State.tab = one and "gamemodes" or ((scope == VS.BASE) and "all" or "general") end
        if side:IsVisible() ~= one then
            side:SetVisible(one)
            page:InvalidateLayout()
        end
        OV.Close() -- (1.28.1)
        preview:SetSpot(nil, nil) -- (1.27.2) out of the settings before they are removed
        right:Clear()
        headHolder:Clear()
        Controls = {}
        preview:SetScope(scope) -- (1.27.0)

        for _, w in ipairs(Data.warnings or {}) do NoteBox(right, "WARNING\n" .. w, C.amber) end
        if scope == VS.BASE then OV.Overview(right) end -- (1.28.1) how many are the same as here: SEE WHICH

        local g = GamemodeInfo(scope)
        local head = vgui.Create("DPanel", headHolder)
        head:Dock(TOP)
        head:DockMargin(0, 0, 0, S(8))
        local ICON = S(44)
        local ROW = math.max(ICON + S(16), H("VS_Big") + S(2) + H("VS_Bdg") + S(20)) -- the title's row
        head:SetTall(ROW)
        headHolder:SetTall(ROW + S(8))
        local BH = S(36)
        local reset, copy, find
        local function ButtonsW()
            return (IsValid(reset) and reset:GetWide() or 0) + (IsValid(copy) and (copy:GetWide() + S(10)) or 0) +
                (IsValid(find) and (find:GetWide() + S(10)) or 0) + S(24)
        end
        -- the room the title needs: General's two lines whole; a gamemode's title is shortened, but not below ~160 px
        -- ((1.28.0) All gamemodes: its title whole, the line under it shortened)
        local BASE_LINE = "Every gamemode uses these, unless it has its own value"
        local function TitleNeed()
            local tx = S(14) + ICON + S(12)
            if scope == "general" then return tx + math.max(TextW("VS_Big", "General"), TextW("VS_Bdg", "Keys, icons, admin tools")) + S(10) end
            if scope == VS.BASE then return tx + math.max(TextW("VS_Big", "All gamemodes"), S(160)) + S(10) end
            return tx + S(160)
        end
        head.Paint = function(s, w, h)
            draw.RoundedBox(S(8), 0, 0, w, h, C.head)
            -- in a narrow window (or with big text) the buttons are in a second row under the title (PerformLayout)
            local tx = S(14) + ICON + S(12)
            local textW = w - tx - ((s.vsTwoRows == true) and S(14) or (ButtonsW() + S(10)))
            local y1 = math.floor((ROW - H("VS_Big") - S(2) - H("VS_Bdg")) / 2)
            local y2 = y1 + H("VS_Big") + S(2)
            local iy = math.floor((ROW - ICON) / 2)
            if scope == "general" then
                DrawBadge("voicestudio", "Voice Studio", S(14), iy, ICON)
                draw.SimpleText("General", "VS_Big", tx, y1, C.text)
                draw.SimpleText("Keys, icons, admin tools", "VS_Bdg", tx, y2, C.sub)
            elseif scope == VS.BASE then -- (1.28.0)
                DrawBadge("all gamemodes", "All gamemodes", S(14), iy, ICON)
                draw.SimpleText(FitText("All gamemodes", "VS_Big", textW), "VS_Big", tx, y1, C.text)
                draw.SimpleText(FitText(BASE_LINE, "VS_Bdg", textW), "VS_Bdg", tx, y2, C.sub)
            else
                DrawGamemodeIcon(g, S(14), iy, ICON)
                draw.SimpleText(FitText(g.title, "VS_Big", textW), "VS_Big", tx, y1, C.text)
                local small, col = g.name .. "   not running now", C.sub
                if Data.running == scope then
                    small, col = g.name .. "   ● RUNNING NOW: changes work at once", C.green
                elseif not g.installed then
                    small = g.name .. "   not installed"
                end
                draw.SimpleText(FitText(small, "VS_Bdg", textW), "VS_Bdg", tx, y2, col)
            end
        end
        reset = Button(head, "RESET TO DEFAULTS", nil, BH, true)
        reset.DoClick = function()
            local question
            if scope == "general" then
                question = "Put the general settings back to the defaults?"
            elseif scope == VS.BASE then
                -- (1.28.0) a reset never switches proximity voice on or off in every gamemode
                question = "Put All gamemodes back to the defaults?\nEvery gamemode without its own value in a setting changes with it. Proximity voice stays " ..
                    ((Get(VS.BASE, "enabled") == true) and "ON" or "OFF") .. "."
            else
                -- (1.28.0) as the gamemode starts: Voice Studio's own presets for it, the rest from All gamemodes
                question = "Put " .. g.title .. " back to how it starts?\nIt is the same as All gamemodes again (except Voice Studio's own starting values for it, like TTT's range), and \"Teammates hear each other everywhere\" goes off."
                local n = #(Get(scope, "maps") or {})
                if n > 0 then question = question .. "\nIts ranges for " .. n .. " map" .. (n == 1 and "" or "s") .. " are removed too." end
            end
            Derma_Query(question, "Voice Studio", "Reset", function()
                Send("reset", function() net.WriteString(scope) end)
            end, "Cancel")
        end
        -- (1.29.2) All gamemodes has only RESET here. The owner about EVERY GAMEMODE (1.19.0 on General, 1.28.0 here): "I think we
        -- may not need it anymore? Doesn't it that we have it already inside the 'all gamemodes'?" It is: proximity voice on or
        -- off everywhere = the Proximity voice switch, then MAKE ALL N THE SAME behind the amber button under it for the
        -- gamemodes with their own on / off; everything the same = MAKE ALL N THE SAME behind SEE WHICH. (The console:
        -- voice_studio_on all / voice_studio_off all.)
        if scope ~= "general" and scope ~= VS.BASE then
            -- (1.28.0, COPY TO's place) this gamemode is the same as All gamemodes in everything: its own values go
            copy = Button(head, "SAME AS ALL GAMEMODES", nil, BH)
            copy:SetTooltip("This gamemode takes All gamemodes' value in every setting (its own values go). Team voice, TTT's traitor team voice and the ranges per map stay.")
            -- (1.28.1: the same question as the overview's button; the two distances as one pair)
            copy.DoClick = function() OV.AskGamemodeFollow(g) end
        elseif scope == "general" then
            copy = Button(head, "OTHER SERVERS ▼", nil, BH)
            copy:SetTooltip("Copy all settings to another server: export them as a text and import it there")
            copy.DoClick = function()
                local menu = DermaMenu()
                menu:AddOption("To another server: export all settings...", ExportWindow)
                menu:AddOption("From another server: import settings...", ImportWindow)
                menu:Open()
            end
        end
        if not one then
            -- (1.29.0) the search over ONE GAMEMODE's list isn't here: General and All gamemodes have their own, it marks
            -- the settings that match
            find = vgui.Create("DTextEntry", head)
            find:SetSize(S(200), BH)
            find:SetFont("VS_Txt")
            find:SetPlaceholderText("Find a setting...")
            find:SetText(State.find)
            find.OnChange = function(s) State.find = string.lower(string.Trim(s:GetValue() or "")) end
        end
        head.PerformLayout = function(s, w, h)
            local twoRows = w < TitleNeed() + ButtonsW()
            s.vsTwoRows = twoRows
            local want = twoRows and (ROW + BH + S(10)) or ROW
            if s:GetTall() ~= want then s:SetTall(want) end
            if headHolder:GetTall() ~= want + S(8) then headHolder:SetTall(want + S(8)) end -- (1.27.0, pinned)
            local y = twoRows and ROW or math.floor((ROW - BH) / 2)
            local x = w - S(12) - reset:GetWide()
            reset:SetPos(x, y)
            if IsValid(copy) then
                x = x - S(10) - copy:GetWide()
                copy:SetPos(x, y)
            end
            if IsValid(find) then
                x = x - S(10) - find:GetWide()
                find:SetPos(x, y)
            end
        end

        -- (1.26.4) the settings in sections (LAYOUT, BuildSettings): under the two distances the quick ranges and the
        -- ranges per map ((1.27.0) the chart is the sound preview above); (1.23.0) on General the icons players can pick, right
        -- under "Players pick their own icon, for everyone". A gamemode's info lines go under the settings they are about.
        local notes, box
        if scope == VS.BASE then
            -- (1.28.0) ALL GAMEMODES
            notes, box = {}, { "Every gamemode uses these settings, unless it has its own value. The amber button under a setting shows which gamemodes have their own value in it, and SEE WHICH at the top every gamemode with own values. Team voice, TTT's traitor team voice and the ranges per map are on each gamemode's page.",
                "A gamemode installed later starts the same as All gamemodes too. Voice Studio's own starting values stay that gamemode's: TTT ON with 8 / 19 m, Prop Hunt and Guess Who without the icons above heads, Z-City OFF." }
        elseif scope ~= "general" then
            notes, box = ProfileInfo(scope)
            box[#box + 1] = "A setting you change here becomes this gamemode's own value. Then you see what All gamemodes has next to it, and USE IT puts that back. The rest is the same as All gamemodes and changes with it."
        end
        -- (1.27.2) the sound preview's spot before the first of its sections, its stop before the first section after them
        local spot, stop
        local done = BuildSettings(right, scope, notes, function(sec)
            if scope == "general" then return end
            if sec.preview then
                if not spot then spot = PreviewSpot(right) end
            elseif spot and not stop then
                stop = PreviewSpot(right)
            end
        end)
        if spot and not stop then stop = PreviewSpot(right) end

        SectionTitle(right, "GOOD TO KNOW")
        if scope == "general" then
            NoteBox(right, "Permissions: " .. VS.Privilege .. " (this menu), " .. VS.BroadcastPrivilege ..
                " (admin broadcast, giving the floor) and " .. VS.RadioPrivilege .. " (locked radio channels). Admins have all three by default; give them to other groups in ULX / SAM." ..
                "\nText size: A- / A+ at the top (80 - 150 %, kept on this PC; console: voice_studio_textsize). Players have the same in !voice." ..
                "\nSettings: data/voice_studio/settings.json on the server (the copy from the last start: settings_backup.json)." ..
                "\nConsole: voice_studio opens this menu, voice_studio_check shows the live check and who can't hear whom." ..
                "\nEvery player: !voice sets their own volume for each player and mutes, voice_studio_debug shows what their game does with each voice, voice_studio_reset puts every player's voice volume back to 100 %.", C.sub)
        else
            -- a note whose setting isn't on this page stays in the box
            for _, key in ipairs(NOTE_KEYS) do
                if notes[key] and not done[key] then box[#box + 1] = notes[key][1] end
            end
            NoteBox(right, table.concat(box, "\n"), C.sub)
        end
        preview:SetSpot(spot, stop) -- (1.27.2) last: on the canvas over the rows made above
        if was then OV.Open(was.mode, was.def, nil, was) end
    end
end

--------------------------------------------------------------------------------
-- THE WINDOW
--------------------------------------------------------------------------------
-- old: (1.27.0) the window this one replaces (Rescale): the new one goes where it is, and keeps the LIVE CHECK's numbers.
-- centre: (1.29.3, a new screen size) it opens in the middle all the same: the old place is the old screen's.
local function OpenMenu(old, centre)
    if not Data then return end
    if IsValid(Frame) then
        RebuildList()
        ShowScope(State.selected or "general", true)
        return
    end
    if not State.selected or (State.selected ~= "general" and not Holder(State.selected)) then
        State.selected = Holder(Data.running) and Data.running or "general"
    end
    old = IsValid(old) and old or nil
    if not old then
        Status = nil
        VS.MenuPages.Check = nil
    end

    local HEAD = S(14) + H("VS_Hdr") + S(4) + H("VS_Bdg") + S(12)
    local BH = S(38)
    local fw, fh = math.min(ScrW() - 40, S(1240)), math.min(ScrH() - 40, S(820))
    local minW, minH = math.min(S(940), fw), math.min(S(560), fh)
    fw, fh = VS.UI.KeptSize("voice_studio_menu", fw, fh, minW, minH) -- (1.22.1) the size from its corner last time
    Frame = vgui.Create("DFrame")
    Frame:SetSkin("VoiceStudio")
    Frame:SetSize(fw, fh)
    Frame:SetTitle("")
    Frame:ShowCloseButton(false)
    Frame:SetSizable(true)
    Frame:SetMinWidth(minW)
    Frame:SetMinHeight(minH)
    Frame:DockPadding(S(14), HEAD + S(12), S(14), S(14))
    Frame:MakePopup()
    VS.UI.KeepSize(Frame, "voice_studio_menu")
    Frame.OnRemove = function(s)
        -- made again for a new text size: the server keeps sending changes
        if not s.vsRemake then Send("close") end
        if IsValid(Picker) then Picker:Remove() end
    end

    local close = Button(Frame, "CLOSE", nil, BH)
    close.Paint = function(s, w, h) draw.RoundedBox(S(6), 0, 0, w, h, s:IsHovered() and C.red or C.btn) end
    close.DoClick = function() Frame:Close() end

    -- The players' own menu, the way they see it (cl_players.lua)
    local playersBtn = Button(Frame, "PLAYER VOLUMES (!voice)", nil, BH)
    playersBtn:SetTooltip("Close the studio and open !voice: each player's own volume for the others, and mute")
    playersBtn.Paint = function(s, w, h) draw.RoundedBox(S(6), 0, 0, w, h, s:IsHovered() and Color(185, 110, 250) or Color(150, 70, 225)) end
    playersBtn.DoClick = function()
        Frame:Close()
        LocalPlayer():ConCommand("voice_studio_players")
    end

    local size = TextSizeControl(Frame, BH, "Smaller text (this PC only)", "Bigger text (this PC only)")
    local sounds = MenuSoundsButton(Frame, BH, "Sounds of this menu ON / OFF (this PC only)")
    local flake = VS.Xmas.Button(Frame, BH, "Christmas look (snow, lights, hat) ON / OFF (this PC only)") -- (1.29.0)

    Frame.Paint = function(s, w, h)
        draw.RoundedBox(S(10), 0, 0, w, h, C.bg)
        draw.RoundedBoxEx(S(10), 0, 0, w, HEAD, C.head, true, true, false, false)
        local flakeW = VS.Xmas.Room(s, flake) -- (1.29.0) THE CHRISTMAS LOOK: the lights in the gap under the head
        if VS.Xmas.On() then VS.Xmas.Lights(w, HEAD) end
        local buttonsW = close:GetWide() + playersBtn:GetWide() + size:GetWide() + sounds:GetWide() + flakeW + s.vsSizeGap + S(14 + 10 + 16 + 10 + 30)
        local room = w - buttonsW - S(18)
        local title, version = "VOICE STUDIO  (!voiceconfig)", "v" .. tostring(Data and Data.version or VS.Version or "?")
        -- (1.29.3) where the buttons leave little room, without its "(!voiceconfig)" and the version, before they cover it; no
        -- title at all rather than "VOI..."
        if TextW("VS_Hdr", title) + S(10) + TextW("VS_Bdg", version) > room then title, version = VS.UI.Whole("VS_Hdr", room + S(12), "VOICE STUDIO"), "" end
        local ty = S(14)
        draw.SimpleText(title, "VS_Hdr", S(18), ty, C.text)
        draw.SimpleText(version, "VS_Bdg", S(18) + TextW("VS_Hdr", title) + S(10), ty + H("VS_Hdr") - H("VS_Bdg") - S(2), C.sub)
        local st = Status and FitText(Status.text, "VS_Bdg", room) or VS.UI.Whole("VS_Bdg", room, "Changes work at once and are saved on the server.", "Changes work at once.")
        draw.SimpleText(st, "VS_Bdg", S(18), ty + H("VS_Hdr") + S(4), Status and Status.color or C.sub)
        -- resize grip in the bottom-right corner
        surface.SetDrawColor(130, 145, 168, 210)
        for i = 0, 3 do
            local o = S(4) + i * S(4)
            surface.DrawLine(w - o, h - S(3), w - S(3), h - o)
        end
    end
    -- (1.29.0) the snow, in front of everything near the top; on ICON STUDIO only down to the tabs, not over the icon
    -- being made
    Frame.PaintOver = function(_, w, h)
        if not VS.Xmas.On() then return end
        VS.Xmas.Snow(w, math.min(h, (State.tab == "icons") and (HEAD + S(12) + BH + S(10)) or S(230)))
    end

    Frame.vsSizeGap = 0 -- (1.29.3) free room right of A- / A+ (VS.UI.PlaceLike)
    local baseLayout = baseclass.Get("DFrame").PerformLayout
    Frame.PerformLayout = function(s, w, h)
        if baseLayout then baseLayout(s, w, h) end
        local y = math.floor((HEAD - BH) / 2)
        local x = w - S(14) - close:GetWide()
        close:SetPos(x, y)
        x = x - S(10) - playersBtn:GetWide()
        playersBtn:SetPos(x, y)
        x = x - S(16) - s.vsSizeGap - size:GetWide()
        size:SetPos(x, y)
        x = x - S(10) - sounds:GetWide()
        sounds:SetPos(x, y)
        if flake:IsVisible() then flake:SetPos(x - S(10) - flake:GetWide(), y) end
    end
    -- (1.29.3) made again: where the old one is, A- / A+ still under the mouse
    local give = { { b = playersBtn, pad = S(18), texts = { "PLAYER VOLUMES (!voice)", "PLAYER VOLUMES", "!voice" } } }
    if not VS.UI.PlaceLike(Frame, not centre and old or nil, size, minW, minH, give) then Frame:Center() end

    local tabs = vgui.Create("DPanel", Frame)
    tabs:Dock(TOP)
    tabs:SetTall(BH)
    tabs:DockMargin(0, 0, 0, S(10))
    tabs.Paint = function() end
    -- (not the window's own Think: DFrame uses it for dragging and resizing)
    tabs.Think = function()
        if State.tab == "check" and RealTime() >= NextCheck then
            NextCheck = RealTime() + 1
            Send("check")
        end
        if State.tab == "log" and RealTime() >= NextLog then
            NextLog = RealTime() + 2
            Send("log")
        end
    end

    -- (1.29.0) FIXED TABS. The owner about General and All gamemodes in the list of gamemodes: "I have been thinking about
    -- makking special tabs for 'General' and 'All gamemodes' I think it look a little bit confusing ... and I want the to
    -- stay all the time somehow". GENERAL and ALL GAMEMODES (each with its ON / OFF) and ONE GAMEMODE are one page
    -- ("gamemodes": BuildGamemodesPage), filled by ShowScope; a little apart from them the other three.
    local pages, list = {}, {}
    local function ShowTab(id)
        State.tab = id
        for k, p in pairs(pages) do p:SetVisible(k == (OV.IsPageTab(id) and "gamemodes" or id)) end
        if id == "check" then NextCheck = 0 end
        if id == "log" then NextLog = 0 end
    end
    local function Page(id)
        local page = vgui.Create("DPanel", Frame)
        page:Dock(FILL)
        page.Paint = function() end
        pages[id] = page
        return page
    end
    -- scope: the page whose "enabled" the tab shows as ON / OFF; apart: a wider gap before it
    local function Tab(id, text, scope, apart)
        local b = vgui.Create("DButton", tabs)
        b:SetText("")
        b.vsTab, b.vsLabel, b.vsApart = id, text, apart == true
        local badgeW = scope and S(38) or 0
        local side = scope and (S(8) + badgeW) or 0
        b.vsNeed = math.max(S(120), TextW("VS_Bdg", text) + S(40) + side)
        b.vsFitW, b.vsFit = false, text
        b.Paint = function(s, w, h)
            local open = State.tab == id
            draw.RoundedBox(S(6), 0, 0, w, h, (open and C.accent) or (s:IsHovered() and C.btnHover) or C.btn)
            if s.vsFitW ~= w then s.vsFitW, s.vsFit = w, FitText(text, "VS_Bdg", w - side - S(12)) end
            local tw = TextW("VS_Bdg", s.vsFit)
            local x = math.floor((w - tw - side) / 2)
            draw.SimpleText(s.vsFit, "VS_Bdg", x, h / 2, open and Color(10, 14, 20) or C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if not scope then return end
            local on, bh = Get(scope, "enabled") == true, H("VS_Bdg") + S(4)
            x = x + tw + S(8)
            draw.RoundedBox(S(4), x, math.floor((h - bh) / 2), badgeW, bh, on and C.on or C.off)
            draw.SimpleText(on and "ON" or "OFF", "VS_Bdg", x + badgeW / 2, h / 2, on and Color(255, 255, 255) or C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        b.DoClick = function()
            Click()
            if State.tab == id then
                OV.Close() -- (the own values panel, back to the page)
                return
            end
            ShowTab(id)
            -- (the page that is still there from before stays as it was, with its scroll)
            if OV.IsPageTab(id) and State.selected ~= OV.ScopeOf(id) then
                ShowScope(OV.ScopeOf(id))
                -- (its review) another page starts at its top: the three tabs share one scroll panel, which keeps its place
                local vbar = OV.right:GetVBar()
                if IsValid(vbar) then vbar:SetScroll(0) end
            end
        end
        list[#list + 1] = b
    end
    tabs.PerformLayout = function(_, w, h)
        local gap, apart = S(8), S(14)
        local need, room = 0, w - gap * (#list - 1)
        for _, b in ipairs(list) do
            need = need + b.vsNeed
            if b.vsApart then room = room - apart end
        end
        local k, x = math.min(1, room / math.max(1, need)), 0 -- (k: a narrow window makes all of them narrower)
        for _, b in ipairs(list) do
            if b.vsApart then x = x + apart end
            local bw = math.floor(b.vsNeed * k)
            b:SetSize(bw, h)
            b:SetPos(x, 0)
            x = x + bw + gap
        end
    end
    Tab("general", "GENERAL", "general")
    if Data.all then Tab("all", "ALL GAMEMODES", VS.BASE) end
    Tab("gamemodes", "ONE GAMEMODE")
    Tab("check", "LIVE CHECK", nil, true)
    Tab("log", "VOICE LOG")
    Tab("icons", "ICON STUDIO")
    BuildGamemodesPage(Page("gamemodes"))
    for id, make in pairs({ check = "BuildCheck", log = "BuildLog" }) do -- (1.31.0: in cl_players.lua)
        local page = Page(id)
        if VS.MenuPages[make] then
            VS.MenuPages[make](page)
        else -- (for a moment while an upload is on its way: this file comes before that one)
            NoteBox(page, "Voice Studio is being updated right now. Close this menu and open it again.", C.sub)
        end
    end
    VS.StudioMenu.Build(Page("icons")) -- (1.22.0, cl_studio_menu.lua)

    RebuildList()
    ShowScope(State.selected, true) -- (A- / A+: the own values panel of the old window, if one is open)
    ShowTab(State.tab) -- ((1.29.0) last: ShowScope may have changed the tab to the page's)
    AskMaps() -- the map names and pictures for Ranges per map
end

-- A new text size (A- / A+) or screen size: new fonts, and the open windows again with the new sizes. (1.27.0) The new
-- window is made where the old one is, before the old one goes: for a moment with no window the game took the mouse back
-- and put it in the middle of the screen, and the window jumped to the middle too.
-- screen: true for a new screen size (the setting's callback gives its name): (1.29.3) the windows open in the middle then.
local function Rescale(screen)
    local centre = screen == true
    BuildFonts()
    if IsValid(Picker) then Picker:Remove() end
    if IsValid(Frame) then
        local old = Frame
        timer.Simple(0, function()
            if not IsValid(old) or Frame ~= old then return end
            Frame = nil
            OpenMenu(old, centre)
            -- (the review of 1.27.0) marked only now: removed some other way meanwhile, it still tells the server
            old.vsRemake = true
            old:Remove()
        end)
    end
    hook.Run("VoiceStudio_Rescale", centre) -- !voice (cl_players.lua)
end
hook.Add("OnScreenSizeChanged", "VoiceStudio_Fonts", function() Rescale(true) end)
cvars.AddChangeCallback("voice_studio_textsize", Rescale, "VoiceStudio_Menu")

--------------------------------------------------------------------------------
-- FROM THE SERVER
--------------------------------------------------------------------------------
net.Receive(VS.NET_DATA, function()
    local kind = net.ReadString()
    local len = net.ReadUInt(32)
    local raw = (len > 0) and net.ReadData(len) or ""
    local tbl = util.JSONToTable(util.Decompress(raw) or "") or {}

    if kind == "all" then
        Data = tbl
        Data.general = Data.general or {}
        Data.profiles = Data.profiles or {}
        Data.own = Data.own or {} -- (1.28.0; Data.all: All gamemodes, nil from an older server)
        VS.MenuOwnVersion = (VS.MenuOwnVersion or 0) + 1
        Data.ranges = VS.CleanRanges(Data.ranges) -- (1.29.0) your own quick ranges
        VS.MenuRangesVersion = (VS.MenuRangesVersion or 0) + 1
        -- (1.22.0) "Your pictures" came with it (an import adds links): the Icon Studio's picture tiles are made again
        VS.StudioPicturesVersion = (VS.StudioPicturesVersion or 0) + 1
        if isstring(tbl.msg) then Status = { text = "✔ " .. tbl.msg, color = C.accent } end
        if tbl.open or IsValid(Frame) then OpenMenu() end
    elseif kind == "profile" and Data and isstring(tbl.scope) and istable(tbl.values) then
        if tbl.scope == "general" then
            Data.general = tbl.values
        elseif tbl.scope == VS.BASE then
            -- (1.28.0) All gamemodes: with it every gamemode's values and own settings (a change can reach them all)
            Data.all = tbl.values
            if istable(tbl.profiles) then Data.profiles = tbl.profiles end
            if istable(tbl.own) then Data.own = tbl.own end
        else
            Data.profiles[tbl.scope] = tbl.values
            if istable(tbl.own) then -- (1.28.0) its own settings
                Data.own = Data.own or {}
                Data.own[tbl.scope] = tbl.own
            end
        end
        VS.MenuOwnVersion = (VS.MenuOwnVersion or 0) + 1
        -- the texts, not their number: a switch can change one warning's text (3D Proximity Chat taken out / back)
        local hadWarnings = table.concat(Data.warnings or {}, "\0")
        Data.warnings = tbl.warnings or Data.warnings
        local mine = IsValid(LocalPlayer()) and tbl.byId == LocalPlayer():UserID()
        Status = {
            text = (mine and "✔ Saved on the server (" or ("✔ Changed by " .. tostring(tbl.by) .. " (")) .. tostring(tbl.at) .. ")",
            color = mine and C.green or C.accent
        }
        if IsValid(Frame) then
            -- a warning came, went or changed: rebuild the right side, else just show the new values
            if table.concat(Data.warnings or {}, "\0") ~= hadWarnings then
                ShowScope(State.selected, true)
            else
                for _, c in ipairs(Controls) do
                    if IsValid(c) and c.Sync then c:Sync() end
                end
            end
        end
    elseif kind == "note" and isstring(tbl.msg) then
        -- the server refused something (an icon that couldn't be saved or was already removed, a picture link)
        Status = { text = "✕ " .. tbl.msg, color = C.red }
        -- (1.22.0) a refused Save names its icon ("ref"): that icon stops waiting and says why
        if isstring(tbl.ref) and VS.StudioMenu and VS.StudioMenu.Refused then VS.StudioMenu.Refused(tbl) end
    elseif kind == "studio_saved" then
        -- (1.22.0) the Icon Studio's Save reached the server: the icon's id (a new icon's new one)
        Status = { text = "✔ Icon saved on the server", color = C.green }
        if VS.StudioMenu and VS.StudioMenu.Saved then VS.StudioMenu.Saved(tbl) end
    elseif kind == "pictures" and Data and istable(tbl.list) then
        -- (1.22.0) "Your pictures" changed (here or by another admin)
        Data.pictures = VS.Studio.CleanPictures(tbl.list)
        VS.StudioPicturesVersion = (VS.StudioPicturesVersion or 0) + 1
    elseif kind == "ranges" and Data and istable(tbl.ranges) then
        -- (1.29.0) your own quick ranges changed (here or by another admin): PresetRow makes its buttons again
        Data.ranges = VS.CleanRanges(tbl.ranges)
        VS.MenuRangesVersion = (VS.MenuRangesVersion or 0) + 1
        if isstring(tbl.text) then Status = { text = "✔ " .. tbl.text, color = C.green } end
    elseif kind == "check" then
        VS.MenuPages.Check = tbl
    elseif kind == "log" then
        VS.MenuPages.Log = tbl
    elseif kind == "maps" then
        MapList, MapIndex, TitleCache = {}, {}, {}
        for _, e in ipairs(istable(tbl.list) and tbl.list or {}) do
            if istable(e) and isstring(e.n) then
                MapList[#MapList + 1] = e
                MapIndex[e.n] = e
            end
        end
    end
end)

-- voice_studio opens the menu; voice_studio help and voice_studio_help list every command (sh_config.lua), like ulx help
local function PrintHelp()
    for _, line in ipairs(VS.HelpLines()) do print(line) end
end
concommand.Add("voice_studio", function(_, _, args)
    if string.lower(tostring(args and args[1] or "")) == "help" then
        PrintHelp()
    else
        Send("open")
    end
end, function(cmd) return { cmd .. " help" } end, "Voice Studio: the admin menu; voice_studio help lists every command")
concommand.Add("voice_studio_help", PrintHelp, nil, "Voice Studio: every command")


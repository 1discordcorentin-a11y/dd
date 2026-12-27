-- oink.industries
-- lua source: lua/voice_studio/cl_players.lua
-- Voice Studio (client): !voice (or voice_studio_players in the console) - every player's own volume for each
-- other player, and mute. The volume is saved on this PC (cl_voice.lua) and the distance fade works on top
-- of it. The game allows 0-100 % per player, so a quiet microphone can't be made louder here.
-- Two tabs: PLAYERS (the list) and SETTINGS (everything else, in rows under titles).
-- Every text is in the player's language (VS.L, cl_lang.lua). Every size is for a 1080p screen and grows with
-- the screen and the text size (VS.UI.S, A- / A+ at the top; cl_menu.lua).

-- (1.22.0) New files uploaded during a map: this file runs again, but sh_studio.lua (new in 1.22.0) never ran, so the
-- new cl_hud.lua doesn't run either, and this copy needs it (VS.StyleLines). Then the old copy stays whole until the
-- next map. (On a normal start the loader runs sh_studio.lua before this file.)
if not (VoiceStudio and VoiceStudio.Studio and VoiceStudio.Studio.FromCustom) then return end

local VS = VoiceStudio
local L = VS.L

local Frame
local ShownTab = "players" -- kept when the window is made again for a new language or text size

-- A title above some rows on the SETTINGS tab
local function Section(parent, UI, text)
    local S = UI.S
    local title = vgui.Create("DPanel", parent)
    title:Dock(TOP)
    title:DockMargin(0, S(6), S(4), S(6))
    title:SetTall(UI.H("VS_Lbl"))
    title.Paint = function() draw.SimpleText(text, "VS_Lbl", S(2), 0, UI.C.accent) end
end

-- (1.29.4) Texts on as many lines as their room needs. The rows of this window showed one line of each and cut the rest
-- with "...": most of the small lines in a narrow window, and two of the German and Russian ones in the usual one.
-- Lines: a text in lines of at most w pixels (kept: this is asked in every frame); High: how high they are; Draw: at
-- x, y; gives the y under them.
local function Texts(UI)
    local H, LineH = UI.H, UI.LineH
    local T, kept, n = {}, {}, 0
    function T.Lines(text, font, w)
        w = math.max(UI.S(40), math.floor(w)) -- (a window that isn't laid out yet has no room at all)
        local k = w .. font .. text
        local l = kept[k]
        if not l then
            if n >= 60 then kept, n = {}, 0 end -- (many widths while the window's corner is dragged)
            -- "0 %" stays on one line: wrapped without its space, which comes back afterwards (room for one of them in a
            -- line, or for more where a line has more)
            local packed, many = string.gsub(text, "(%d) %%", "%1%%")
            local spaces, fits = math.min(many, 1), false
            local space = many > 0 and UI.TextW(font, "0 %") - UI.TextW(font, "0%") or 0
            repeat
                l, fits = UI.Wrap(packed, font, w - spaces * space), true
                for i = 1, #l do
                    if many > 0 then l[i] = string.gsub(l[i], "(%d)%%", "%1 %%") end
                    fits = fits and (spaces >= many or UI.TextW(font, l[i]) <= w)
                end
                spaces = spaces + 1
            until fits
            for i = 1, #l do l[i] = UI.FitText(l[i], font, w) end -- (a single word longer than the room)
            kept[k], n = l, n + 1
        end
        return l
    end
    function T.High(text, font, w) return H(font) + (#T.Lines(text, font, w) - 1) * LineH(font) end
    function T.Draw(text, font, x, y, w, col)
        for i, l in ipairs(T.Lines(text, font, w)) do draw.SimpleText(l, font, x, y + (i - 1) * LineH(font), col) end
        return y + T.High(text, font, w)
    end
    return T
end

-- A row with text in it, as high as the text needs. The caller docks it. col: the text's colour (default grey).
local function TextBox(parent, UI, text, col)
    local C, S = UI.C, UI.S
    local T = Texts(UI)
    local box = vgui.Create("DPanel", parent)
    box.lines = {}
    box.PerformLayout = function(s, w, h)
        s.lines = T.Lines(text, "VS_Txt", w - S(24))
        local want = S(14) + #s.lines * UI.LineH("VS_Txt")
        if h ~= want then
            s:SetTall(want)
            s:InvalidateParent()
        end
    end
    box.Paint = function(s, w, h)
        draw.RoundedBox(S(8), 0, 0, w, h, C.row)
        for i, l in ipairs(s.lines) do draw.SimpleText(l, "VS_Txt", S(12), S(7) + (i - 1) * UI.LineH("VS_Txt"), col or C.sub) end
    end
    return box
end

-- (1.29.4) Makes a row as high as its texts need: name (nil = none) and the line under it, in the room beside the row's
-- buttons. o: room(w) = the texts' width in a row w wide, x(w) = where they begin, sub() = the line under the name and its
-- colour, gap = the room between the two, least = the row's height at least, pad = the free room above and under the texts
-- together (20), place(w, h) = puts the row's buttons, all = every text sub can give (then the row keeps its height while
-- they change, and the texts begin where the highest of them does: the name stays where it is). Gives draw(w, h, nameCol).
local function FitRow(row, UI, name, o)
    local S = UI.S
    local T = Texts(UI)
    local shown -- the line under the name the height was made for
    local most = 0 -- the highest one of that line and o.all
    local function NameHigh(room) return name and T.High(name, "VS_Lbl", room) + o.gap or 0 end
    row.PerformLayout = function(s, w, h)
        local room = o.room(w)
        shown = o.sub()
        most = T.High(shown, "VS_Bdg", room)
        for _, t in ipairs(o.all or {}) do most = math.max(most, T.High(t, "VS_Bdg", room)) end
        local want = math.max(o.least, S(o.pad or 20) + NameHigh(room) + most)
        if h ~= want then
            s:SetTall(want)
            s:InvalidateParent()
        end
        if o.place then o.place(w, want) end
    end
    return function(w, h, nameCol)
        local room, x = o.room(w), o.x(w)
        local text, col = o.sub()
        local high = T.High(text, "VS_Bdg", room)
        if text ~= shown and (not o.all or high > most) then row:InvalidateLayout() end
        local y = math.floor((h - NameHigh(room) - (o.all and math.max(most, high) or high)) / 2)
        if name then y = T.Draw(name, "VS_Lbl", x, y, room, nameCol) + o.gap end
        T.Draw(text, "VS_Bdg", x, y, room, col)
    end
end

-- (1.30.1; the owner: "can you avoid that I can check for example 'also above my own head' outside the text and maybe on the
-- text?") A switch: only the switch itself can be clicked, as in !voiceconfig. Up to 1.30.0 its whole row was the button, and a
-- click anywhere in it, even in its empty part, turned the setting on or off. w, h: the switch; get(): on or off; click(): what
-- a click does; dead(), if given: nothing to click now (an admin turned that off for all).
local function SwitchButton(row, UI, w, h, get, click, dead)
    local C, S = UI.C, UI.S
    local b = vgui.Create("DButton", row)
    b:SetText("")
    b:SetSize(w, h)
    b.Paint = function(s, sw, sh)
        local on, can = get(), not (dead and dead())
        local over = can and s:IsHovered()
        draw.RoundedBox(math.floor(sh / 2), 0, 0, sw, sh, on and C.green or (over and C.link or C.line))
        local m = S(3)
        local k = sh - m * 2
        draw.RoundedBox(math.floor(k / 2), m + (on and (sw - k - m * 2) or 0), m, k, k, over and Color(255, 255, 255) or Color(208, 217, 230))
    end
    b.DoClick = function()
        if dead and dead() then return end
        UI.Click()
        click()
    end
    return b
end

-- A row with a name, a line under it and a key on the right (click it, then press a key;
-- right-click = the server's key). getOwn / setOwn: this player's own key (0 = none), serverKey: the global
-- int with the server's key, hint(): the line under the name and its colour.
local function KeyRow(parent, UI, title, getOwn, setOwn, serverKey, hint)
    local C, S, H = UI.C, UI.S, UI.H
    local row = vgui.Create("DPanel", parent)
    row:Dock(TOP)
    row:DockMargin(0, 0, S(4), S(8))
    row:SetTall(S(10) + H("VS_Lbl") + S(2) + H("VS_Bdg") + S(10))
    local bw = S(170)
    local binder
    local Draw = FitRow(row, UI, title, {
        room = function(w) return w - bw - S(36) end,
        x = function() return S(12) end,
        sub = hint, gap = S(2), least = 0,
        place = function(w, h) if binder then binder:SetPos(w - bw - S(12), math.floor((h - binder:GetTall()) / 2)) end end
    })
    row.Paint = function(_, w, h)
        draw.RoundedBox(S(8), 0, 0, w, h, C.row)
        Draw(w, h, C.text)
    end
    binder = vgui.Create("DBinder", row)
    binder:SetSize(bw, S(34))
    binder:SetFont("VS_Bdg")
    binder:SetTextColor(C.text)
    -- 0 = no key of your own: show the server's
    binder.UpdateText = function(s)
        local own = tonumber(s:GetSelectedNumber()) or 0
        if own > 0 then
            s:SetText(VS.KeyName(own))
        else
            s:SetText(L("key_server", VS.KeyName(GetGlobalInt(serverKey, 0))))
        end
    end
    binder.Paint = function(s, w, h)
        draw.RoundedBox(S(6), 0, 0, w, h, (s.Trapping and C.accent) or (s:IsHovered() and C.btnHover) or C.btn)
    end
    binder:SetValue(getOwn())
    binder.OnChange = function(_, num) setOwn(num) end -- set after SetValue, so opening doesn't send it
    return row
end

-- The icons above heads (cl_hud.lua, saved on this PC): a size slider 0 - 200 % (0 = none) with the icon at
-- that size next to it (as big as for a player near you, at most as high as the row), and two switches: your
-- own icon in third person, and (1.23.4) the icons also through windows and see-through fences
local function IconRow(parent, UI)
    local C, S, H = UI.C, UI.S, UI.H
    local SWITCH_H, GAP = S(22), S(4)
    local row = vgui.Create("DPanel", parent)
    row:Dock(TOP)
    row:DockMargin(0, 0, S(4), S(8))
    row:SetTall(math.max(S(64), S(10) + H("VS_Lbl") + GAP + SWITCH_H + GAP + SWITCH_H + S(10)))
    local room = S(84) -- for the icon, left of the slider
    -- the slider's width: (1.30.1) shorter in a narrow window, where a long word beside a switch was cut (Turkish)
    local function SliderW(w) return math.Clamp(w - S(420), S(170), S(220)) end
    local slider = vgui.Create("DNumSlider", row)
    slider:SetSize(S(220), S(34))
    slider:SetMin(0)
    slider:SetMax(200)
    slider:SetDecimals(0)
    slider.Label:SetVisible(false)
    slider.PerformLayout = function(p) p.Label:SetWide(0) end
    -- a typed size counts at Enter or when the box is left (a cleared box no longer turns the icons off); after a drag
    -- the box shows the size that is saved (the game's own text cut 149.6 to 149)
    local showKept
    if UI.TypedOnEnter then showKept = UI.TypedOnEnter(slider, 0, "200", 1, S(48)) else slider.TextArea:SetWide(S(48)) end
    slider.TextArea:SetFont("VS_Lbl")
    slider.TextArea:SetTextColor(C.text)
    slider.Slider.Knob:SetSize(S(16), S(16))
    slider:SetValue(math.Clamp(VS.CvarIconSize:GetInt(), 0, 200))
    slider.OnValueChanged = function(_, v)
        v = math.Clamp(math.Round(tonumber(v) or 100), 0, 200)
        if v ~= VS.CvarIconSize:GetInt() then VS.CvarIconSize:SetInt(v) end
        if showKept then showKept(v) end
    end
    -- (1.29.4) the name and the switches' texts on as many lines as they need (Texts): how wide each of them is in a row
    -- w wide, and how high
    local T = Texts(UI)
    local TW = S(38) -- a switch
    local function Room(w) return math.max(S(60), w - SliderW(w) - room - S(36)) end
    local function SwitchHigh(key, w) return math.max(SWITCH_H, T.High(L(key), "VS_Bdg", Room(w) - TW - S(10))) end
    local function NameHigh(w) return T.High(L("icon_size_title"), "VS_Lbl", Room(w)) end
    -- a small switch, its text beside it (drawn by the row), under the name: "also above my own head" and (1.23.4) "also
    -- through windows"
    local function Switch(cvar, key)
        local b = SwitchButton(row, UI, TW, SWITCH_H, function() return cvar:GetBool() end, function() cvar:SetBool(not cvar:GetBool()) end)
        b.key = key
        return b
    end
    local own = Switch(VS.CvarOwnIcon, "icon_own")
    local windows = Switch(VS.CvarIconWindows, "icon_windows")
    -- the name and the switches shown ("icon_size_off" when none is), in the middle of the row
    local function AllHigh(w)
        if not own:IsVisible() then return NameHigh(w) + GAP + math.max(SWITCH_H, T.High(L("icon_size_off"), "VS_Bdg", Room(w))) end
        return NameHigh(w) + GAP + SwitchHigh("icon_own", w) + (windows:IsVisible() and GAP + SwitchHigh("icon_windows", w) or 0)
    end
    row.PerformLayout = function(s, w, h)
        -- (as high as with both switches, also while one of them is hidden)
        local want = math.max(S(64), S(20) + NameHigh(w) + GAP + SwitchHigh("icon_own", w) + GAP + SwitchHigh("icon_windows", w))
        if h ~= want then
            s:SetTall(want)
            s:InvalidateParent()
        end
        slider:SetWide(SliderW(w))
        slider:SetPos(w - SliderW(w) - S(12), math.floor((want - slider:GetTall()) / 2))
        local y = math.floor((want - AllHigh(w)) / 2) + NameHigh(w) + GAP
        for _, b in ipairs({ own, windows }) do
            b.top, b.high = y, SwitchHigh(b.key, w) -- (its text's part of the row, with the switch in the middle of it)
            b:SetPos(S(12), y + math.floor((b.high - SWITCH_H) / 2))
            y = y + b.high + GAP
        end
    end
    -- the switches only while this gamemode has icons; (1.26.4) "through windows" only while the server allows it
    -- ("Icons through windows and fences", (1.27.2) on this gamemode's page): off there, nobody sees icons through windows
    row.Think = function(s)
        local on = GetGlobalBool("VoiceStudio_Icons", false) or GetGlobalBool("VoiceStudio_Typing", false)
        local glass = on and GetGlobalBool("VoiceStudio_IconsWindows", true)
        if own:IsVisible() ~= on or windows:IsVisible() ~= glass then
            own:SetVisible(on)
            windows:SetVisible(glass)
            s:InvalidateLayout()
        end
    end
    row.Paint = function(_, w, h)
        draw.RoundedBox(S(8), 0, 0, w, h, C.row)
        local y = T.Draw(L("icon_size_title"), "VS_Lbl", S(12), math.floor((h - AllHigh(w)) / 2), Room(w), C.text) + GAP
        if not own:IsVisible() then
            local high = T.High(L("icon_size_off"), "VS_Bdg", Room(w))
            T.Draw(L("icon_size_off"), "VS_Bdg", S(12), y + math.max(0, math.floor((SWITCH_H - high) / 2)), Room(w), C.dim)
        end
        for _, b in ipairs({ own, windows }) do
            if b:IsVisible() and b.top then
                local textW = Room(w) - TW - S(10)
                T.Draw(L(b.key), "VS_Bdg", S(12) + TW + S(8), b.top + math.floor((b.high - T.High(L(b.key), "VS_Bdg", textW)) / 2), textW, C.sub)
            end
        end
        -- the talking icon as it looks (the style picked below), at most as big as its room: with your own voice
        -- while you talk (the microphone test), else it moves like a voice
        local size = VS.TalkIconSize()
        if size > 0 then
            local style = VS.TalkStyle()
            local high, wide = VS.IconStyleHeight("talk", style, 100) / 100, VS.IconStyleWidth("talk", style, 100) / 100
            size = math.max(8, math.min(size, math.floor((h - S(8)) / high), math.floor((room - S(8)) / wide)))
            local loud = VS.MeTalking() and VS.MyLoud() or (0.5 + 0.5 * math.sin(RealTime() * 2.5))
            VS.DrawTalkStyle(style, w - SliderW(w) - S(12) - room / 2, math.floor((h + VS.IconStyleHeight("talk", style, size)) / 2), size, loud, nil, nil, LocalPlayer(), row:LocalToScreen(0, 0))
        end
    end
    return row
end

-- The microphone test: the button leaves the keyboard to the game for 20 seconds (like TTT's shop), so the
-- player's own voice key works with this window open, and the server lets nobody hear them meanwhile (MicTest in
-- sv_core.lua), so the test disturbs nobody. It must not start the voice itself:
-- permissions.EnableVoiceChat asks for a permission in the game's main menu, and a player who held a button
-- then got stuck. A bar shows how loud you are and how many sound lines others would see above your head.
-- You can't hear yourself here: the game blocks voice_loopback for addons (its own Options -> Voice has a test).
local function SendMicTest(on)
    net.Start(VS.NET_ADMIN)
    net.WriteString("mictest")
    net.WriteBool(on)
    net.SendToServer()
end

local function MicRow(parent, UI)
    local C, S, H = UI.C, UI.S, UI.H
    local row = vgui.Create("DPanel", parent)
    row:Dock(TOP)
    row:DockMargin(0, 0, S(4), S(8))
    row:SetTall(math.max(S(64), S(10) + H("VS_Lbl") + S(4) + H("VS_Bdg") + S(10)))
    local testing, endsAt, quietFor, lowFor = false, 0, 0, 0
    local test = UI.Button(row, L("mic_start"), nil, S(36))
    test:SetWide(math.max(test:GetWide(), UI.TextW("VS_Bdg", L("mic_stop")) + S(28)))
    test:SetTooltip(L("mic_tip"))
    local function Stop()
        testing = false
        SendMicTest(false)
        if IsValid(test) then test:SetText(L("mic_start")) end
        if IsValid(Frame) then Frame:SetKeyboardInputEnabled(true) end
    end
    row.StopTest = function()
        if testing then Stop() end
    end
    row.OnRemove = row.StopTest -- the window closed during the test
    test.DoClick = function()
        UI.Click()
        if testing then
            Stop()
            return
        end
        testing, endsAt, quietFor, lowFor = true, RealTime() + VS.MIC_TEST_TIME, 0, 0
        SendMicTest(true)
        test:SetText(L("mic_stop"))
        -- the search box must not keep the keyboard
        local focus = vgui.GetKeyboardFocus()
        if IsValid(focus) then focus:KillFocus() end
        Frame:SetKeyboardInputEnabled(false)
    end
    test.Paint = function(s, w, h)
        draw.RoundedBox(S(6), 0, 0, w, h, testing and C.green or (s:IsHovered() and C.btnHover or C.btn))
    end
    row.Think = function()
        if testing and RealTime() > endsAt then Stop() end
    end
    -- (1.29.4: shorter in a narrow window, and never so that a wider row leaves less room for its texts: one that is higher
    -- without the scroll bar than with it would turn that bar on and off all the time)
    local function BarW(w) return math.Clamp(w - S(470), S(110), S(170)) end
    local talkKey = input.LookupBinding("+voicerecord")
    local hint, col = L("mic_hint"), C.sub
    local Draw = FitRow(row, UI, L("mic_title"), {
        room = function(w) return w - test:GetWide() - BarW(w) - S(48) end,
        x = function() return S(12) end,
        sub = function() return hint, col end, gap = S(4), least = S(64),
        place = function(w, h) test:SetPos(w - test:GetWide() - S(12), math.floor((h - test:GetTall()) / 2)) end,
        -- (every line it can show: the row keeps its height during a test)
        all = { L("mic_hint"), L("mic_quiet"), L("mic_low"), L("mic_lines_of", 5, 5), L("check_mic"), talkKey and L("mic_press", string.upper(talkKey)) or L("mic_nokey") }
    })
    row.Paint = function(_, w, h)
        draw.RoundedBox(S(8), 0, 0, w, h, C.row)
        local loud, barW = VS.MyLoud(), BarW(w)
        local talking = VS.MeTalking()
        -- talking, but nothing heard for 2 seconds: the microphone may be off in the game's settings
        if talking and loud < 0.02 then quietFor = quietFor + RealFrameTime() else quietFor = 0 end
        -- talking, but never loud for 3 seconds: others will hardly hear this player
        if talking and loud < 0.2 then lowFor = lowFor + RealFrameTime() else lowFor = 0 end
        hint, col = L("mic_hint"), C.sub
        if talking and quietFor > 2 then
            hint, col = L("mic_quiet"), C.amber
        elseif talking and lowFor > 3 then
            hint, col = L("mic_low"), C.amber
        elseif talking then
            -- the sound lines only where others see some: talking icons on, and the style they see above this player
            -- has lines (the server's, or this player's own pick while players pick their icon for everyone)
            local style = GetGlobalBool("VoiceStudio_OwnIcons", false) and VS.TalkStyle() or VS.ServerTalkStyle()
            local shown, total = VS.StyleLines(style, loud)
            if GetGlobalBool("VoiceStudio_Icons", false) and shown then
                -- (1.22.0) "2 of 5": an Icon Studio icon can have more or fewer than 3 lines. A new phrase, as an
                -- older !voice still running after an upload during a map fills mic_lines with one number.
                hint = L("mic_lines_of", shown, total)
            else
                hint = L("check_mic")
            end
            col = C.green
        elseif testing then
            local key = input.LookupBinding("+voicerecord")
            if key then
                hint, col = L("mic_press", string.upper(key)), C.accent
            else
                hint, col = L("mic_nokey"), C.amber
            end
        end
        Draw(w, h, C.text)
        -- the level bar, with marks where the 1st, 2nd and 3rd sound line begin
        local bx, bh = w - test:GetWide() - S(24) - barW, S(10)
        local by = math.floor((h - bh) / 2)
        draw.RoundedBox(math.floor(bh / 2), bx, by, barW, bh, C.line)
        if loud > 0.01 then
            draw.RoundedBox(math.floor(bh / 2), bx, by, math.max(bh, barW * loud), bh, (VS.SoundLines(loud) >= 3) and C.amber or C.green)
        end
        surface.SetDrawColor(16, 19, 26, 255)
        for _, at in ipairs({ 0.12, 0.34, 0.58 }) do
            surface.DrawRect(bx + math.floor(barW * at), by, math.max(1, S(2)), bh)
        end
    end
    return row
end

-- The radio channel: a button for OFF and one for each channel (saved on this PC, cl_hud.lua). (1.30.0) While a channel is
-- on, everyone on it is shown under the buttons (VS.RadioPeople): you first, each with their Steam picture, green while they
-- talk on the radio. The row grows downwards, so nothing moves under the mouse at a click on a channel. (1.30.1; the owner: "if
-- there is gonna be a lot of players on the server to have scroll slider possibilities?") At most 4 lines of them show, more
-- scroll inside it: with 60 players on one channel the row was taller than the window. (1.31.0) A channel with a name
-- ("Channel names" in !voiceconfig) shows it instead of its number, which its tooltip has then; the buttons go under the
-- texts, on as many lines as they need, where they don't fit beside them.
local function ChannelRow(parent, UI)
    local C, S, H = UI.C, UI.S, UI.H
    local row = vgui.Create("DPanel", parent)
    row:Dock(TOP)
    row:DockMargin(0, 0, S(4), S(8))
    row:SetTall(S(10) + H("VS_Lbl") + S(2) + H("VS_Bdg") + S(10))
    local Look -- who is on your channel (below)
    local buttons, gap = {}, S(4)
    local allW = 0 -- all buttons beside each other
    -- (1.31.0) VS.RadioName: an older cl_hud.lua doesn't have it, while the new files are uploaded
    local function NameOf(ch) return ch > 0 and VS.RadioName and VS.RadioName(ch) or nil end
    for ch = 0, VS.RADIO_CHANNELS do
        local b = vgui.Create("DButton", row)
        b:SetText("")
        b.ch = ch
        b.Paint = function(s, w, h)
            local open = VS.RadioChannelOpen(ch)
            local on = open and VS.GetRadioChannel() == ch
            draw.RoundedBox(S(6), 0, 0, w, h, (on and C.accent) or (open and s:IsHovered() and C.btnHover) or C.btn)
            draw.SimpleText(s.vsText, "VS_Bdg", w / 2, h / 2, (on and C.dark) or (open and C.text) or C.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            -- a locked channel: a small mark in the corner
            if VS.RadioChannelLocked(ch) then draw.RoundedBox(S(2), w - S(8), S(3), S(5), S(5), C.amber) end
        end
        b.DoClick = function()
            if not VS.RadioChannelOpen(ch) then return end
            UI.Click()
            VS.SetRadioChannel(ch)
            Look()
        end
        buttons[#buttons + 1] = b
    end
    -- (1.31.0) What the buttons say, looked at again with the players below (Look): a name an admin changes shows at once
    local labels
    local function Label()
        local now = {}
        for i, b in ipairs(buttons) do now[i] = (b.ch == 0) and L("radio_off") or NameOf(b.ch) or tostring(b.ch) end
        local all = table.concat(now, "\n") .. GetGlobalInt("VoiceStudio_RadioLocked", 0)
        if all == labels then return end
        labels, allW = all, -gap
        for i, b in ipairs(buttons) do
            local tip = NameOf(b.ch) and L("radio_nr", b.ch) or ""
            if VS.RadioChannelLocked(b.ch) then tip = tip .. ((tip ~= "") and "\n" or "") .. L("radio_locked") end
            b:SetTooltip((tip ~= "") and tip or nil)
            b.vsLabel, b.vsText, b.vsFull = now[i], now[i], math.max(S(34), UI.TextW("VS_Bdg", now[i]) + S(16))
            b:SetSize(b.vsFull, S(34))
            allW = allW + b.vsFull + gap
        end
        row:InvalidateLayout()
    end
    Label()
    -- (1.29.4) the texts beside the buttons, on as many lines as they need; in a narrow window the buttons go under them
    local T = Texts(UI)
    local function Under(w) return w - allW - S(36) < S(240) end
    -- (1.31.0) puts the buttons from x, y in lines of at most room pixels; gives how high all of them are (y nil: only that)
    local function PlaceButtons(x, y, room)
        local bx, by = 0, 0
        for _, b in ipairs(buttons) do
            local bw = math.min(b.vsFull, room)
            if bx > 0 and bx + bw > room then bx, by = 0, by + S(34) + gap end
            if y then
                b:SetSize(bw, S(34))
                b:SetPos(x + bx, y + by)
                b.vsText = (bw < b.vsFull) and UI.FitText(b.vsLabel, "VS_Bdg", bw - S(8)) or b.vsLabel
            end
            bx = bx + bw + gap
        end
        return by + S(34)
    end
    local function Room(w) return Under(w) and w - S(24) or w - allW - S(36) end
    local function TextHigh(w)
        local room = Room(w)
        return T.High(L("radio_title"), "VS_Lbl", room) + S(2) + T.High(L("radio_hint"), "VS_Bdg", room)
    end
    -- the texts and the buttons, with the room above and under them
    local function TopHigh(w) return S(20) + TextHigh(w) + (Under(w) and S(8) + PlaceButtons(0, nil, w - S(24)) or 0) end

    -- (1.30.0) who is on your channel, looked up twice a second while this shows, and at once after your own pick. Yourself
    -- from your own pick, not from the server's answer to it, which comes later.
    local CHIP, PIC = S(32), S(24)
    local MOST = 4 * CHIP + 3 * S(6) -- (1.30.1) four lines
    local chips, shown, nextLook = {}, "", 0
    local list = vgui.Create("DScrollPanel", row) -- (the mouse wheel goes on to the page at its end)
    list:SetVisible(false)
    local function Chip(ply)
        local c = vgui.Create("DPanel", list)
        local name = UI.FitText(ply:Nick(), "VS_Bdg", S(170))
        local tx = S(4) + PIC + S(8)
        c:SetSize(tx + UI.TextW("VS_Bdg", name) + S(12), CHIP)
        c.ply = ply
        c.Paint = function(_, w, h)
            local talks = VS.RadioTalks and VS.RadioTalks(ply)
            draw.RoundedBox(S(6), 0, 0, w, h, talks and C.green or C.btn)
            draw.SimpleText(name, "VS_Bdg", tx, h / 2, talks and C.dark or C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        local pic = vgui.Create("AvatarImage", c)
        pic:SetPos(S(4), math.floor((CHIP - PIC) / 2))
        pic:SetSize(PIC, PIC)
        pic:SetPlayer(ply, 32)
        return c
    end
    Look = function()
        nextLook = RealTime() + 0.5
        Label()
        local ch, me, people = VS.GetRadioChannel(), LocalPlayer(), {}
        if ch > 0 and VS.RadioChannelOpen(ch) and IsValid(me) and VS.RadioPeople then
            people = VS.RadioPeople(ch)
            table.insert(people, 1, me)
        end
        local ids = {}
        for i, p in ipairs(people) do ids[i] = p:EntIndex() .. " " .. p:Nick() end
        local now = table.concat(ids, "\n")
        if now == shown then return end
        shown = now
        for _, c in ipairs(chips) do c:Remove() end
        chips = {}
        for i, p in ipairs(people) do chips[i] = Chip(p) end
        list:SetVisible(chips[1] ~= nil)
        row:InvalidateLayout()
    end
    -- puts them in lines of at most room pixels; gives how high all of them are
    local function PlaceChips(room)
        local cx, cy = 0, 0
        for _, c in ipairs(chips) do
            if cx > 0 and cx + c:GetWide() > room then cx, cy = 0, cy + CHIP + S(6) end
            c:SetPos(cx, cy)
            cx = cx + c:GetWide() + S(6)
        end
        return cy + CHIP
    end
    row.Think = function()
        if RealTime() >= nextLook then Look() end
    end
    if ShownTab == "settings" then Look() end -- (the window made again for A- / A+: no row that grows a frame later)

    row.PerformLayout = function(s, w, h)
        local under, want = Under(w), TopHigh(w)
        PlaceButtons(under and S(12) or w - S(12) - allW, under and S(18) + TextHigh(w) or math.floor((want - S(34)) / 2), under and w - S(24) or allW)
        if chips[1] then
            local room = w - S(24)
            local high = PlaceChips(room)
            if high > MOST then high = PlaceChips(room - S(18)) end -- (they scroll: room for the bar on the right)
            local y = want + H("VS_Bdg") + S(6)
            list:SetPos(S(12), y)
            list:SetSize(room, math.min(high, MOST))
            list:InvalidateLayout()
            want = y + math.min(high, MOST) + S(12)
        end
        if h ~= want then
            s:SetTall(want)
            s:InvalidateParent()
        end
    end
    row.Paint = function(_, w, h)
        draw.RoundedBox(S(8), 0, 0, w, h, C.row)
        local room, top = Room(w), TopHigh(w)
        local y = Under(w) and S(10) or math.floor((top - TextHigh(w)) / 2)
        y = T.Draw(L("radio_title"), "VS_Lbl", S(12), y, room, C.text) + S(2)
        T.Draw(L("radio_hint"), "VS_Bdg", S(12), y, room, C.sub)
        if chips[1] then draw.SimpleText(L("radio_count", #chips), "VS_Bdg", S(12), top, C.text) end
    end
    return row
end

-- (1.30.0) GIVE THE FLOOR (sv_core.lua), for the players who may use the admin broadcast: a list of everyone here with the one
-- everybody hears, "Nobody" first, and an amber edge while someone has it. The box shows what the server says; after a pick it
-- shows the pick, and what the server says again a moment later (it may refuse: a muted player; a chat line says why).
-- (1.30.1) The list is 12 lines high at most and scrolls (the game's own lists fill 90 % of the screen first).
local function FloorRow(parent, UI)
    local C, S, H = UI.C, UI.S, UI.H
    local row = vgui.Create("DPanel", parent)
    row:Dock(TOP)
    row:DockMargin(0, 0, S(4), S(8))
    row:SetTall(S(10) + H("VS_Lbl") + S(2) + H("VS_Bdg") + S(10))
    local bw = S(200)
    local box
    local Draw = FitRow(row, UI, L("floor_row"), {
        room = function(w) return w - bw - S(36) end,
        x = function() return S(12) end,
        sub = function() return L("floor_hint"), C.sub end, gap = S(2), least = 0,
        place = function(w, h) if box then box:SetPos(w - bw - S(12), math.floor((h - box:GetTall()) / 2)) end end
    })
    box = vgui.Create("DComboBox", row)
    box:SetSize(bw, S(34))
    box:SetFont("VS_Bdg")
    box:SetSortItems(false)
    local shown, keep, filling = nil, 0, false -- the UserID the box shows (0 = nobody), and until when it keeps a pick
    local function Has()
        local ply = VS.FloorPlayer and VS.FloorPlayer()
        return ply and ply:UserID() or 0
    end
    -- (the game cuts a long name only at the box's end, under the arrow: 28 = its room left of the text and for the arrow)
    local function Name(text) box:SetText(UI.FitText(text, "VS_Bdg", bw - 28)) end
    local function Fill(id)
        filling = true
        box:Clear()
        box:AddChoice(L("floor_nobody"), 0, true)
        local players = {}
        for i, p in ipairs(player.GetHumans()) do players[i] = p end
        table.sort(players, function(a, b) return string.lower(a:Nick()) < string.lower(b:Nick()) end)
        for _, p in ipairs(players) do box:AddChoice(p:Nick(), p:UserID(), p:UserID() == id) end
        filling, shown = false, id
        Name(box:GetSelected() or "")
    end
    Fill(Has())
    -- everyone who is here now, each time it opens
    local open = box.OpenMenu
    box.OpenMenu = function(s, ...)
        Fill(shown)
        return open(s, ...)
    end
    box.OnMenuOpened = function(s, menu) if UI.ListLook then UI.ListLook(s, menu, 12) end end
    box.OnSelect = function(_, _, text, id)
        if filling or id == nil then return end
        UI.Click()
        Name(text)
        shown, keep = id, RealTime() + 1.5
        net.Start(VS.NET_ADMIN)
        net.WriteString("floor")
        net.WriteUInt(id, 32)
        net.SendToServer()
    end
    row.Think = function()
        if Has() ~= shown and RealTime() > keep and not box:IsMenuOpen() then Fill(Has()) end
    end
    row.Paint = function(_, w, h)
        draw.RoundedBox(S(8), 0, 0, w, h, C.row)
        if shown ~= 0 then draw.RoundedBoxEx(S(8), 0, 0, S(4), h, C.amber, true, false, true, false) end
        Draw(w, h, C.text)
    end
    return row
end

-- "Same in both ears": 3D sound off for this player (the server plays them every voice flat)
local function FlatRow(parent, UI)
    local C, S, H = UI.C, UI.S, UI.H
    local row = vgui.Create("DPanel", parent)
    row:Dock(TOP)
    row:DockMargin(0, 0, S(4), S(8))
    row:SetTall(H("VS_Lbl") + S(2) + H("VS_Bdg") + S(22))
    local switch = SwitchButton(row, UI, S(46), S(24), VS.GetFlat, function() VS.SetFlat(not VS.GetFlat()) end)
    local Draw = FitRow(row, UI, L("flat_title"), {
        room = function(w) return w - S(12 + 46 + 12 + 12) end,
        x = function() return S(12) + S(46) + S(12) end,
        sub = function() return L("flat_hint"), C.sub end, gap = S(2), least = H("VS_Lbl") + S(2) + H("VS_Bdg") + S(22),
        place = function(_, h) switch:SetPos(S(12), math.floor((h - S(24)) / 2)) end
    })
    row.Paint = function(_, w, h)
        draw.RoundedBox(S(8), 0, 0, w, h, C.row)
        Draw(w, h, C.text)
    end
end

-- How the icons above heads look on this player's screen (cl_hud.lua): "Server's choice" or one of the styles (and the
-- owner's custom icons), as tiles that show each style moving. kind "talk" / "type"; kept in voice_studio_talk_icon /
-- voice_studio_typing_icon. While the server lets players pick for everyone (General), the same pick is the icon
-- everyone sees above this player's head, and the row says so. (1.23.0) An icon the admins blocked for players has no
-- tile; a pick of one counts as Server's choice (VS.OwnTalkStyle), so that tile shows as picked.
local function StyleRow(parent, UI, kind)
    local C, S, H = UI.C, UI.S, UI.H
    local cvar = (kind == "talk") and VS.CvarTalkStyle or VS.CvarTypingStyle
    local own = (kind == "talk") and VS.OwnTalkStyle or VS.OwnTypingStyle
    local row = vgui.Create("DPanel", parent)
    row:Dock(TOP)
    row:DockMargin(0, 0, S(4), S(8))
    row:SetTall(S(150))
    local picker = VS.IconStylePicker(row, {
        kind = kind,
        server = true,
        hideBlocked = true,
        get = own,
        set = function(id) cvar:SetString(VS.PickValue(id)) end, -- (a custom icon with its picture, see VS.PickValue)
        raw = function() return cvar:GetString() end,
        names = function(id) return L("style_" .. ((id == "") and "server" or id)) end
    })
    row.picker = picker
    -- (1.29.4) the two texts above the tiles, on as many lines as they need
    local T = Texts(UI)
    local shownFor
    local function Said()
        local forAll = GetGlobalBool("VoiceStudio_OwnIcons", false)
        local talk = kind == "talk"
        local title = forAll and (talk and "icon_my_talk_title" or "icon_my_type_title") or (talk and "icon_talk_title" or "icon_type_title")
        return L(title), L(forAll and "icon_my_hint" or "icon_style_hint"), forAll
    end
    local function Top(w)
        local title, hint = Said()
        return S(10) + T.High(title, "VS_Lbl", w - S(24)) + S(2) + T.High(hint, "VS_Bdg", w - S(24)) + S(8)
    end
    row.PerformLayout = function(s, w, h)
        shownFor = select(3, Said())
        picker:SetPos(S(12), Top(w))
        picker:SetWide(w - S(24))
        picker:InvalidateLayout(true)
        local want = Top(w) + picker:GetTall() + S(12)
        if h ~= want then
            s:SetTall(want)
            local scroll = IsValid(s:GetParent()) and s:GetParent():GetParent()
            if IsValid(scroll) then scroll:InvalidateLayout() end
        end
    end
    row.Paint = function(_, w, h)
        draw.RoundedBox(S(8), 0, 0, w, h, C.row)
        local title, hint, forAll = Said()
        if forAll ~= shownFor then row:InvalidateLayout() end -- (an admin turned "pick for everyone" on or off)
        local y = T.Draw(title, "VS_Lbl", S(12), S(10), w - S(24), forAll and C.accent or C.text) + S(2)
        T.Draw(hint, "VS_Bdg", S(12), y, w - S(24), C.sub)
    end
    return row
end

-- (1.29.4) A row with a switch and one text beside it, on as many lines as it needs. sub(): the text and its colour; get,
-- click, dead: the switch's (SwitchButton)
local function SwitchRow(parent, UI, sub, get, click, dead)
    local C, S, H = UI.C, UI.S, UI.H
    local row = vgui.Create("DPanel", parent)
    row:Dock(TOP)
    row:DockMargin(0, 0, S(4), S(8))
    row:SetTall(H("VS_Bdg") + S(22))
    local switch = SwitchButton(row, UI, S(46), S(24), get, click, dead)
    local Draw = FitRow(row, UI, nil, {
        room = function(w) return w - S(46) - S(36) end,
        x = function() return S(12) + S(46) + S(12) end,
        sub = sub, gap = 0, least = H("VS_Bdg") + S(22),
        place = function(_, h) switch:SetPos(S(12), math.floor((h - S(24)) / 2)) end
    })
    row.Paint = function(_, w, h)
        draw.RoundedBox(S(8), 0, 0, w, h, C.row)
        Draw(w, h)
    end
    return row
end

-- Each player can hide the scoreboard button (cookie on their PC); the admins can turn it off for all
local function TabRow(parent, UI)
    local C = UI.C
    local function ServerOff() return GetGlobalString("VoiceStudio_TabButton", "bottom") == "off" end
    local function Mine() return cookie.GetNumber("voice_studio_tab_button", 1) ~= 0 end
    SwitchRow(parent, UI, function()
        local off = ServerOff()
        return L(off and "tab_off" or "tab_on"), off and C.dim or C.text
    end, function() return not ServerOff() and Mine() end, function()
        cookie.Set("voice_studio_tab_button", Mine() and "0" or "1")
    end, ServerOff)
end

-- The amber "Voice problem?" part of that button: each player can hide it (cookie on their PC), the admins for all
-- (!voiceconfig -> General). FIX VOICE stays on the PLAYERS tab, and !fixvoice still works. Dim while the button
-- itself isn't shown.
local function FixRow(parent, UI)
    local C = UI.C
    local function ServerOff() return not GetGlobalBool("VoiceStudio_FixButton", true) end
    -- the two cookies, read at most twice a second (one never set is read from the disk at every call)
    local cache = { at = -1 }
    local function Cookies()
        if RealTime() - cache.at > 0.5 then
            cache.at = RealTime()
            cache.tab = cookie.GetNumber("voice_studio_tab_button", 1) ~= 0
            cache.fix = cookie.GetNumber("voice_studio_fix_button", 1) ~= 0
        end
        return cache.tab, cache.fix
    end
    SwitchRow(parent, UI, function()
        local serverOff = ServerOff()
        local tabShown = GetGlobalString("VoiceStudio_TabButton", "bottom") ~= "off" and (Cookies())
        return L(serverOff and "fixpill_off" or "fixpill_on"), (serverOff or not tabShown) and C.dim or C.text
    end, function() return not ServerOff() and select(2, Cookies()) end, function()
        cookie.Set("voice_studio_fix_button", (cookie.GetNumber("voice_studio_fix_button", 1) ~= 0) and "0" or "1")
        cache.at = -1
    end, ServerOff)
end

-- (1.29.0) The small sign on the screen while you whisper or shout (cl_hud.lua, THE MODE DISPLAY), where voice modes are
-- on. Its tooltip: how the key works.
local function SignRow(parent, UI)
    SwitchRow(parent, UI, function() return L("mode_sign_on"), UI.C.text end, function() return VS.CvarModeSign:GetBool() end, function()
        RunConsoleCommand("voice_studio_mode_sign", VS.CvarModeSign:GetBool() and "0" or "1")
    end):SetTooltip(L("mode_sign_hint"))
end

-- remake: (1.27.0) made again for A- / A+ or a new language: where the open window is, (1.29.3) A- / A+ still under the
-- mouse. The old window goes only after the new one is up: for a moment with no window the game took the mouse back and
-- put it in the middle of the screen.
local function OpenPlayers(remake)
    local UI = VS.UI
    if not UI then return end
    local C, S, H = UI.C, UI.S, UI.H
    cookie.Set("voice_studio_opened", "1") -- the scoreboard button stops glowing
    local old = IsValid(Frame) and Frame or nil
    local search = ""
    local shownKey, nextLook = nil, 0 -- the player list shown, and when to look for joins / leaves again

    local HEAD = S(14) + H("VS_Hdr") + S(14)
    local BH = S(36)
    local fw, fh = math.min(ScrW() - 40, S(780)), math.min(ScrH() - 40, S(900))
    -- (1.29.0: a little wider while the snowflake button is there, so the title keeps its room)
    -- (1.29.4: at least 480 high, was 440: the bar "Problems with voice" has two lines in a narrow window)
    local minW, minH = math.min(S(VS.Xmas.Season() and 636 or 580), fw), math.min(S(480), fh)
    -- (1.22.1) the size from its corner last time (cl_menu.lua; not there in an older copy still running)
    if isfunction(UI.KeptSize) then fw, fh = UI.KeptSize("voice_studio_players", fw, fh, minW, minH) end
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
    if isfunction(UI.KeepSize) then UI.KeepSize(Frame, "voice_studio_players") end

    local close = UI.Button(Frame, L("close"), nil, BH)
    close.Paint = function(s, w, h) draw.RoundedBox(S(6), 0, 0, w, h, s:IsHovered() and C.red or C.btn) end
    close.DoClick = function() Frame:Close() end

    local size = UI.TextSize(Frame, BH, L("text_smaller"), L("text_bigger"))
    local sounds = UI.MenuSounds(Frame, BH, L("menu_sounds_tip"))
    local flake = VS.Xmas.Button(Frame, BH, L("xmas_tip")) -- (1.29.0) THE CHRISTMAS LOOK (cl_menu.lua)

    -- The language box: only while the server lets each player choose (!voiceconfig -> General: "Automatic")
    local lang
    if GetGlobalString("VoiceStudio_Lang", "auto") == "auto" then
        lang = vgui.Create("DComboBox", Frame)
        lang:SetSize(S(130), BH)
        lang:SetFont("VS_Bdg")
        lang:SetSortItems(false)
        lang:SetTooltip(L("lang_tip"))
        local own = VS.GetOwnLanguage()
        lang:AddChoice(L("lang_auto"), "", own == "")
        for _, l in ipairs(VS.Languages) do lang:AddChoice(l[2], l[1], own == l[1]) end
        -- set after the choices, so showing the current one doesn't count as a pick
        lang.OnSelect = function(_, _, _, value)
            if value == VS.GetOwnLanguage() then return end
            UI.Click()
            VS.SetOwnLanguage(value)
            -- the window again, in the new language
            timer.Simple(0, function()
                if IsValid(Frame) then OpenPlayers(true) end
            end)
        end
    end

    Frame.Paint = function(s, w, h)
        draw.RoundedBox(S(10), 0, 0, w, h, C.bg)
        draw.RoundedBoxEx(S(10), 0, 0, w, HEAD, C.head, true, true, false, false)
        local flakeW = VS.Xmas.Room(s, flake)
        if VS.Xmas.On() then VS.Xmas.Lights(w, HEAD) end
        local right = close:GetWide() + size:GetWide() + sounds:GetWide() + flakeW + s.vsSizeGap + (IsValid(lang) and (lang:GetWide() + S(10)) or 0) + S(14 + 10 + 10 + 20)
        -- (1.29.0) in a narrow window the title without its "(!voice)", before it gets cut
        local title, room = L("voice_title"), w - right - S(18)
        if UI.TextW("VS_Hdr", title) > room then title, room = string.match(title, "^(.-)%s*%(") or title, room + S(12) end
        if UI.TextW("VS_Hdr", title) > room then title = "" end -- (1.29.3) no title at all rather than "V..."
        draw.SimpleText(title, "VS_Hdr", S(18), HEAD / 2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        surface.SetDrawColor(130, 145, 168, 210)
        for i = 0, 3 do
            local o = S(4) + i * S(4)
            surface.DrawLine(w - o, h - S(3), w - S(3), h - o)
        end
    end
    Frame.PaintOver = function(_, w, h)
        if VS.Xmas.On() then VS.Xmas.Snow(w, math.min(h, S(230))) end
    end

    Frame.vsSizeGap = 0 -- (1.29.3) free room right of A- / A+ (VS.UI.PlaceLike)
    local baseLayout = baseclass.Get("DFrame").PerformLayout
    Frame.PerformLayout = function(s, w, h)
        if baseLayout then baseLayout(s, w, h) end
        local y = math.floor((HEAD - BH) / 2)
        local x = w - S(14) - close:GetWide()
        close:SetPos(x, y)
        if IsValid(lang) then
            x = x - S(10) - lang:GetWide()
            lang:SetPos(x, y)
        end
        x = x - S(10) - s.vsSizeGap - size:GetWide()
        size:SetPos(x, y)
        -- (1.29.3) the small buttons left of A- / A+; one with no room there (the smallest window at the screen's left edge)
        -- goes in the free room right of them
        local right, last = x + size:GetWide() + S(10), x + size:GetWide() + s.vsSizeGap
        for _, b in ipairs({ sounds, flake }) do
            if b:IsVisible() then
                local bx = x - S(10) - b:GetWide()
                if bx < S(8) and right + b:GetWide() <= last then
                    b:SetPos(right, y)
                    right = right + b:GetWide() + S(10)
                else
                    b:SetPos(bx, y)
                    x = bx
                end
            end
        end
    end
    -- (1.29.3) made again: where the open one is, A- / A+ still under the mouse (cl_menu.lua; not there in an older copy).
    -- At the right edge of the screen the language box gives the room for it ("PL" for "Polski"), then CLOSE. (The box's 28:
    -- the game's own room left of its text and for its arrow, the same at every text size.)
    local give = { { b = close, pad = S(12), texts = { L("close"), "X" } } }
    if IsValid(lang) then
        local own = VS.GetOwnLanguage()
        table.insert(give, 1, { b = lang, pad = S(8) + 28, texts = { tostring(lang:GetText() or ""), own ~= "" and string.upper(own) or "Auto" } })
    end
    local placed = isfunction(UI.PlaceLike) and UI.PlaceLike(Frame, remake == true and old or nil, size, minW, minH, give)
    if not placed then Frame:Center() end
    if old then old:Remove() end -- (1.27.0: after the new one is up)

    -- The two tabs, each half of the window wide
    local tabs = vgui.Create("DPanel", Frame)
    tabs:Dock(TOP)
    tabs:SetTall(S(42))
    tabs:DockMargin(0, 0, 0, S(10))
    tabs.Paint = function() end
    local pages, buttons = {}, {}
    tabs.PerformLayout = function(_, w, h)
        local bw = math.floor((w - S(8)) / 2)
        for i, b in ipairs(buttons) do
            b:SetPos((i - 1) * (bw + S(8)), 0)
            b:SetSize(bw, h)
        end
    end
    local mic
    local function ShowTab(id)
        ShownTab = id
        for k, p in pairs(pages) do p:SetVisible(k == id) end
    end
    local function Tab(id, text)
        local b = vgui.Create("DButton", tabs)
        b:SetText("")
        b.Paint = function(s, w, h)
            local on = ShownTab == id
            draw.RoundedBox(S(6), 0, 0, w, h, (on and C.accent) or (s:IsHovered() and C.btnHover) or C.btn)
            draw.SimpleText(text, "VS_Lbl", w / 2, h / 2, on and C.dark or C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        b.DoClick = function()
            if ShownTab == id then return end
            UI.Click()
            mic.StopTest() -- it keeps the keyboard from this window, and the search box needs it
            ShowTab(id)
        end
        buttons[#buttons + 1] = b
        local page = vgui.Create("DPanel", Frame)
        page:Dock(FILL)
        page.Paint = function() end
        pages[id] = page
        return page
    end
    local playersPage = Tab("players", L("page_players"))
    local settings = vgui.Create("DScrollPanel", Tab("settings", L("page_settings")))
    settings:Dock(FILL)

    -- The note in two parts: how the volume works (SETTINGS), and what to do when you can't hear someone (PLAYERS)
    local about, help = unpack(string.Explode("\n", L("note")))

    Section(settings, UI, L("sec_voice"))

    -- Press a button, then hold your voice key and talk: how loud your microphone is
    mic = MicRow(settings, UI)

    -- Your own whisper / normal / shout key (cl_hud.lua)
    KeyRow(settings, UI, L("key_title"), VS.GetModeKey, VS.SetModeKey, "VoiceStudio_ModeKey", function()
        if GetGlobalBool("VoiceStudio_Modes", false) then return L("key_hint"), C.sub end
        return L("key_off"), C.dim
    end)
    if GetGlobalBool("VoiceStudio_Modes", false) then SignRow(settings, UI) end -- (1.29.0) its sign on the screen

    -- Your own open mic key (cl_hud.lua), while open mic is on
    if GetGlobalBool("VoiceStudio_OpenMic", false) then
        KeyRow(settings, UI, L("openmic_title"), VS.GetOpenMicKey, VS.SetOpenMicKey, "VoiceStudio_OpenMicKey", function()
            return L("openmic_hint"), C.sub
        end)
    end

    -- Admins, while admin broadcast is on: their own broadcast key (cl_hud.lua), and (1.30.0) who has the floor
    local me = LocalPlayer()
    if GetGlobalBool("VoiceStudio_Broadcast", false) and IsValid(me) and me:GetNWBool("VoiceStudio_CanBroadcast", false) then
        Section(settings, UI, L("sec_admin"))
        KeyRow(settings, UI, L("bc_key_title"), VS.GetBroadcastKey, VS.SetBroadcastKey, "VoiceStudio_BroadcastKey", function()
            return L("bc_key_hint"), C.sub
        end)
        FloorRow(settings, UI)
    end

    -- The radio: only in gamemodes that have it (cl_hud.lua)
    if GetGlobalBool("VoiceStudio_Radio", false) then
        Section(settings, UI, L("sec_radio"))
        ChannelRow(settings, UI)
        KeyRow(settings, UI, L("radio_key_title"), VS.GetRadioKey, VS.SetRadioKey, "VoiceStudio_RadioKey", function()
            return L("radio_key_hint"), C.sub
        end)
    end

    -- Only where voices are 3D here
    if GetGlobalBool("VoiceStudio_3D", false) then
        Section(settings, UI, L("sec_hear"))
        FlatRow(settings, UI)
    end

    Section(settings, UI, L("sec_screen"))

    -- How big the talking icons above heads are for you, and how they look
    IconRow(settings, UI)
    StyleRow(settings, UI, "talk")
    StyleRow(settings, UI, "type")

    TabRow(settings, UI)
    FixRow(settings, UI)

    Section(settings, UI, L("sec_help"))
    local aboutBox = TextBox(settings, UI, L("voice_sub") .. " " .. about)
    aboutBox:Dock(TOP)
    aboutBox:DockMargin(0, 0, S(4), S(8))

    local bar = vgui.Create("DPanel", playersPage)
    bar:Dock(TOP)
    bar:SetTall(S(36))
    bar:DockMargin(0, 0, 0, S(10))
    bar.Paint = function() end

    local resetAll = UI.Button(bar, L("all_100"), nil, S(36))
    resetAll:Dock(RIGHT)
    resetAll:DockMargin(S(8), 0, 0, 0)
    resetAll:SetTooltip(L("all_100_tip"))

    -- MUTE ALL, and while it is on UNMUTE ALL in red (cl_voice.lua)
    local function MuteAllText() return L(VS.GetMuteAll() and "unmute_all" or "mute_all") end
    local muteAll = UI.Button(bar, MuteAllText(), math.max(UI.TextW("VS_Bdg", L("mute_all")), UI.TextW("VS_Bdg", L("unmute_all"))) + S(28), S(36))
    muteAll:Dock(RIGHT)
    muteAll:DockMargin(S(8), 0, 0, 0)
    muteAll:SetTooltip(L("mute_all_tip"))
    muteAll.Paint = function(s, w, h)
        local col
        if VS.GetMuteAll() then
            col = s:IsHovered() and Color(232, 70, 70) or Color(185, 50, 55)
        else
            col = s:IsHovered() and C.btnHover or C.btn
        end
        draw.RoundedBox(S(6), 0, 0, w, h, col)
    end
    muteAll.DoClick = function(s)
        UI.Click()
        VS.SetMuteAll(not VS.GetMuteAll())
        s:SetText(MuteAllText())
    end

    local box = vgui.Create("DTextEntry", bar)
    box:Dock(FILL)
    box:SetFont("VS_Txt")
    box:SetPlaceholderText(L("search"))
    box.OnChange = function(s)
        search = string.lower(string.Trim(s:GetValue() or ""))
        nextLook = 0
    end

    local quiet = L("quiet_tip") .. (GetGlobalBool("VoiceStudio_3D", false) and (" " .. L("quiet_flat")) or "")
    local helpBox = TextBox(playersPage, UI, (help and (help .. "\n") or "") .. quiet)
    helpBox:Dock(BOTTOM)
    helpBox:DockMargin(0, S(10), 0, 0)

    -- Problems in the game's own options. Only the player can change them: the game blocks these for addons.
    -- With voice off they hear nobody, and all voices turned down is often why someone stays too quiet at 100 %.
    local function IsOff(name)
        local cv = GetConVar(name)
        return cv ~= nil and not cv:GetBool()
    end
    local receive = GetConVar("voice_scale")
    local warning
    if IsOff("voice_enable") or IsOff("voice_modenable") then
        warning = L("voice_off")
    elseif receive and receive:GetFloat() < 0.995 then
        warning = L("voice_low", math.Round(receive:GetFloat() * 100))
    end
    if warning then
        local warnBox = TextBox(playersPage, UI, warning, C.amber)
        warnBox:Dock(BOTTOM)
        warnBox:DockMargin(0, S(10), 0, 0)
    end

    -- A stuck voice repaired without a restart (cl_hud.lua, STUCK VOICE). On this tab because it is the one that opens,
    -- and with words, because a player with this problem isn't looking for a button. The window closes, so the keyboard
    -- is free for the voice key, and the voice check takes over.
    local fixBar = vgui.Create("DPanel", playersPage)
    fixBar:Dock(BOTTOM)
    fixBar:DockMargin(0, S(10), 0, 0)
    fixBar:SetTall(math.max(S(52), S(8) + H("VS_Lbl") + S(2) + H("VS_Bdg") + S(8)))
    local fix = UI.Button(fixBar, L("fix_btn"), UI.TextW("VS_Bdg", L("fix_btn")) + S(36), S(36))
    fix:SetTextColor(C.dark)
    fix:SetTooltip(L("fix_tip"))
    fix.Paint = function(s, w, h)
        draw.RoundedBox(S(6), 0, 0, w, h, s:IsHovered() and Color(252, 190, 70) or C.amber)
    end
    fix.DoClick = function()
        UI.Click()
        Frame:Close()
        VS.RepairVoice()
    end
    local DrawFix = FitRow(fixBar, UI, L("fix_title"), {
        room = function(w) return w - fix:GetWide() - S(36) end,
        x = function() return S(12) end,
        sub = function() return L("fix_sub"), C.sub end, gap = S(2), least = S(52), pad = 16,
        place = function(w, h) fix:SetPos(w - fix:GetWide() - S(12), math.floor((h - fix:GetTall()) / 2)) end
    })
    fixBar.Paint = function(_, w, h)
        draw.RoundedBox(S(8), 0, 0, w, h, C.row)
        DrawFix(w, h, C.text)
    end

    local list = vgui.Create("DScrollPanel", playersPage)
    list:Dock(FILL)

    local muteW = math.max(S(90), UI.TextW("VS_Bdg", L("mute")) + S(24), UI.TextW("VS_Bdg", L("muted")) + S(24))
    local AV = S(40)
    local sliders = {}
    local function Row(ply)
        local row = vgui.Create("DPanel", list)
        row:Dock(TOP)
        row:DockMargin(0, 0, S(4), S(6))
        row:SetTall(math.max(AV + S(16), H("VS_Lbl") + S(2) + H("VS_Bdg") + S(16)))
        row.ply = ply

        local av = vgui.Create("AvatarImage", row)
        av:SetSize(AV, AV)
        av:SetPlayer(ply, 64)

        local mute = vgui.Create("DButton", row)
        mute:SetText("")
        mute:SetSize(muteW, S(34))
        mute.Paint = function(s, w, h)
            local muted = IsValid(ply) and ply:IsMuted()
            local col
            if muted then
                col = s:IsHovered() and Color(232, 70, 70) or Color(185, 50, 55)
            else
                col = s:IsHovered() and C.btnHover or C.btn
            end
            draw.RoundedBox(S(6), 0, 0, w, h, col)
            draw.SimpleText(muted and L("muted") or L("mute"), "VS_Bdg", w / 2, h / 2, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        mute.DoClick = function()
            if not IsValid(ply) then return end
            UI.Click()
            ply:SetMuted(not ply:IsMuted())
        end

        local s = vgui.Create("DNumSlider", row)
        s:SetSize(S(250), S(34))
        s:SetMin(0)
        s:SetMax(100)
        s:SetDecimals(0)
        s.Label:SetVisible(false)
        s.PerformLayout = function(p) p.Label:SetWide(0) end
        -- a typed volume counts at Enter or when the box is left: a cleared box no longer makes them silent, and
        -- typing 20 over 100 no longer plays them at 2 % first. After a drag the box shows the volume that is saved
        -- (the game's own text cut 42.7 to 42 while 43 % was saved).
        local showKept
        if UI.TypedOnEnter then showKept = UI.TypedOnEnter(s, 0, "100", 1, S(48)) else s.TextArea:SetWide(S(48)) end
        s.TextArea:SetFont("VS_Lbl")
        s.TextArea:SetTextColor(C.text)
        s.Slider.Knob:SetSize(S(16), S(16))
        s.syncing = true
        s:SetValue(math.Round(VS.GetPersonalVolume(ply) * 100))
        s.syncing = false
        s.OnValueChanged = function(p, v)
            if p.syncing or not IsValid(ply) then return end
            local pct = math.Clamp(math.Round(tonumber(v) or 100), 0, 100)
            VS.SetPersonalVolume(ply, pct / 100)
            if showKept then showKept(pct) end
        end
        local loud = 0 -- how loud their voice is now, smoothed like the sound lines above heads
        s.Sync = function(p)
            if p:IsEditing() or not IsValid(ply) then return end
            local v = math.Round(VS.GetPersonalVolume(ply) * 100)
            if math.abs((tonumber(p:GetValue()) or 0) - v) < 0.5 then return end
            p.syncing = true
            p:SetValue(v)
            p.syncing = false
        end
        sliders[#sliders + 1] = s

        row.PerformLayout = function(_, w, h)
            s:SetWide((w < S(640)) and S(170) or S(250)) -- (1.29.4: shorter in a narrow window, the name had no room there)
            av:SetPos(S(10), math.floor((h - AV) / 2))
            mute:SetPos(w - muteW - S(12), math.floor((h - mute:GetTall()) / 2))
            s:SetPos(w - muteW - S(24) - s:GetWide(), math.floor((h - s:GetTall()) / 2))
        end
        row.Paint = function(_, w, h)
            draw.RoundedBox(S(8), 0, 0, w, h, C.row)
            if not IsValid(ply) then return end
            local tx = S(10) + AV + S(12)
            local nameW = w - tx - muteW - S(24) - s:GetWide() - S(16)
            local y1 = math.floor((h - H("VS_Lbl") - S(2) - H("VS_Bdg")) / 2)
            draw.SimpleText(UI.FitText(ply:Nick(), "VS_Lbl", nameW), "VS_Lbl", tx, y1, C.text)
            local sub, col = "", C.sub
            local talking = false
            if ply:IsMuted() or VS.GetMuteAll() then
                sub, col = L("muted_by_you"), C.red
            elseif ply:IsSpeaking() then
                sub, col, talking = L("talking"), C.green, true
            elseif VS.GetPersonalVolume(ply) < 1 then
                sub = L("your_volume", math.Round(VS.GetPersonalVolume(ply) * 100))
            end
            local y2 = y1 + H("VS_Lbl") + S(2)
            draw.SimpleText(UI.FitText(sub, "VS_Bdg", nameW), "VS_Bdg", tx, y2, col)
            -- the level bar while they talk: a quiet microphone stays low here
            local want = talking and math.Clamp(ply:VoiceVolume() * 3, 0, 1) or 0
            loud = Lerp(math.min(1, RealFrameTime() * ((want > loud) and 20 or 6)), loud, want)
            local bx = tx + UI.TextW("VS_Bdg", sub) + S(10)
            local bw, bh = math.min(S(110), tx + nameW - bx), S(8)
            if talking and bw > S(30) then
                local by = y2 + math.floor((H("VS_Bdg") - bh) / 2)
                draw.RoundedBox(math.floor(bh / 2), bx, by, bw, bh, C.line)
                if loud > 0.01 then
                    draw.RoundedBox(math.floor(bh / 2), bx, by, math.max(bh, bw * loud), bh, (VS.SoundLines(loud) >= 3) and C.amber or C.green)
                end
            end
        end
        return row
    end

    -- Rebuilt when someone joins or leaves, or the search changes (checked twice a second)
    bar.Think = function()
        if RealTime() < nextLook then return end
        nextLook = RealTime() + 0.5
        local ids, players = {}, {}
        for _, p in ipairs(player.GetAll()) do
            if p ~= LocalPlayer() and not p:IsBot() and UI.Matches(search, p:Nick()) then
                players[#players + 1] = p
                ids[#ids + 1] = p:EntIndex()
            end
        end
        local key = table.concat(ids, ",") .. "|" .. search
        if key == shownKey then return end
        -- not while a volume is being typed in one of the rows (it counts at Enter or when the box is left): the
        -- list is made again after that
        local typing = vgui.GetKeyboardFocus()
        if IsValid(typing) and typing:HasParent(list) then return end
        shownKey = key
        list:Clear()
        sliders = {}
        table.sort(players, function(a, b) return string.lower(a:Nick()) < string.lower(b:Nick()) end)
        for _, p in ipairs(players) do Row(p) end
        if #players == 0 then
            local l = vgui.Create("DPanel", list)
            l:Dock(TOP)
            l:SetTall(H("VS_Txt") + S(20))
            l.Paint = function(_, w, h)
                draw.SimpleText((search ~= "") and L("no_match") or L("no_players"), "VS_Txt", S(8), h / 2, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
    end

    resetAll.DoClick = function()
        UI.Click()
        VS.ResetAllVolumes()
        for _, sl in ipairs(sliders) do
            if IsValid(sl) then sl:Sync() end
        end
    end

    ShowTab(ShownTab)
end

-- A player opening it always gets the list
local function OpenOnPlayers()
    ShownTab = "players"
    OpenPlayers()
end

concommand.Add("voice_studio_players", OpenOnPlayers)
VS.OpenPlayerMenu = OpenOnPlayers

-- A new text size (A- / A+) or screen size: the open window again with the new sizes, (1.27.0) where it was, made
-- before the old one goes (OpenPlayers): no jump of the mouse or the window. centre: (1.29.3) a new screen size, in the
-- middle of it.
hook.Add("VoiceStudio_Rescale", "VoiceStudio_Players", function(centre)
    if IsValid(Frame) then
        timer.Simple(0, function()
            if IsValid(Frame) then OpenPlayers(centre ~= true) end
        end)
    end
end)

--------------------------------------------------------------------------------
-- THE SCOREBOARD BUTTON: while TAB is held, a big bright "Player volumes & mute" button right under the
-- scoreboard (or over it, !voiceconfig -> General), because that is where players look. It works next to any
-- gamemode's scoreboard: it only looks at where that is and never changes it. It takes clicks only when the
-- scoreboard already shows the mouse (TTT, Sandbox), and never turns the mouse on by itself; without the mouse
-- it just says to type !voice. Until a player has opened !voice once, a soft glow breathes around it. Each
-- player can hide it in !voice. Its right part is FIX VOICE in amber (cl_hud.lua, STUCK VOICE): one click and a stuck
-- voice is repaired, because a player with this problem presses TAB but doesn't think of !voice.
--------------------------------------------------------------------------------
local Pill
local Found -- a scoreboard found by NewBigPanel, while TAB is held
local PILL_PAD = 10 -- the room around the button for its glow
local PILL_ICON = 50 -- the talking bubble on it (VS.DrawTalkIcon, 1.3 times this wide)
local PILL_SIDES = PILL_PAD * 2 + 14 + PILL_ICON * 1.3 + 14 + 16 + 11 + 18 -- all of its width but the text
local PILL_FIX_SIDES = 18 + 18 -- the same for the FIX VOICE part
local PILL_GAP = 8 -- between the two parts
local PILL_HOVER, PILL_DOWN = Color(125, 214, 252), Color(30, 160, 222)
local PILL_FIX_HOVER, PILL_FIX_DOWN = Color(252, 190, 70), Color(214, 136, 8)
local PILL_TEXT, PILL_SUB = Color(8, 16, 26), Color(10, 38, 56)
local PILL_EDGE = Color(0, 0, 0, 120)

-- The scoreboard's own volume control, when Voice Studio knows it
local function ScoreboardTip()
    if TTT2 then return L("tip_base") end -- TTT2's scoreboard has the mouse wheel too
    if engine.ActiveGamemode() == "terrortown" then return L("tip_ttt") end
    if IsValid(g_Scoreboard) then return L("tip_base") end -- base / Sandbox scoreboard
    return nil
end

-- Any other scoreboard: the biggest panel that opened after TAB was pressed (ShowPill marks what was already
-- open). Not one that fills the screen: it leaves no room, and the real scoreboard may be a part of it.
local function NewBigPanel()
    local screen = ScrW() * ScrH()
    local best, bestArea = nil, screen * 0.1
    for _, p in ipairs(vgui.GetWorldPanel():GetChildren()) do
        if not p.VoiceStudio_WasOpen and p:IsVisible() then
            local w, h = p:GetSize()
            if w * h > bestArea and w * h < screen * 0.8 then best, bestArea = p, w * h end
        end
    end
    return best
end

-- The open scoreboard, when Voice Studio can find it: TTT (and others) tell it with GM:GetScoreboardPanel(),
-- Sandbox and other base scoreboards keep it in g_Scoreboard. One drawn on the HUD has no panel to find.
local function ScoreboardPanel()
    local p
    if GAMEMODE and isfunction(GAMEMODE.GetScoreboardPanel) then
        local ok, res = pcall(GAMEMODE.GetScoreboardPanel, GAMEMODE)
        if ok then p = res end
    end
    if not (ispanel(p) and IsValid(p)) then p = g_Scoreboard end
    if ispanel(p) and IsValid(p) and p:IsVisible() then return p end
    if not (IsValid(Found) and Found:IsVisible()) then Found = NewBigPanel() end
    return Found
end

-- Where the scoreboard is on the screen. The base / Sandbox one is a tall see-through panel: it ends under the
-- last player.
local function BoardRect(sb)
    local x, y = sb:LocalToScreen(0, 0)
    local w, h = sb:GetSize()
    if sb == g_Scoreboard and IsValid(sb.Header) and IsValid(sb.Scores) and isfunction(sb.Scores.GetCanvas) then
        h = math.min(h, sb.Header:GetTall() + sb.Scores:GetCanvas():GetTall())
    end
    return x, y, w, h
end

-- The button's width for its two lines of text
local function PillWidth(main, sub, mainFont, subFont)
    local UI = VS.UI
    return math.max(UI.TextW(mainFont, main), UI.TextW(subFont, sub)) + UI.S(PILL_SIDES)
end

-- The FIX VOICE part's width, with the gap before it
local function FixWidth(main, sub, mainFont, subFont)
    local UI = VS.UI
    return math.max(UI.TextW(mainFont, main), UI.TextW(subFont, sub)) + UI.S(PILL_FIX_SIDES + PILL_GAP)
end

-- Where the button goes: x, y and whether it is the short one, or nil when there is no room.
-- Its place is right under the scoreboard (or over it), in the middle. With no room there (a full TTT server
-- gets a tall scoreboard) it goes to the scoreboard's other side, else the short button goes beside it, else it
-- isn't shown that time. A scoreboard Voice Studio can't find: the bottom (or top) of the screen.
local function Place(where, h, fullW, shortW)
    local S = VS.UI.S
    local sw, sh, edge = ScrW(), ScrH(), S(8)
    local sb = ScoreboardPanel()
    if not sb then return math.floor((sw - fullW) / 2), (where == "top") and S(16) or (sh - h - S(22)), false end
    local bx, by, bw, bh = BoardRect(sb)
    local below, above = by + bh, by - h
    local belowOK, aboveOK = below + h <= sh - edge, above >= edge
    local ny
    if where == "top" then
        ny = (aboveOK and above) or (belowOK and below) or nil
    else
        ny = (belowOK and below) or (aboveOK and above) or nil
    end
    if ny then return math.Clamp(bx + math.floor((bw - fullW) / 2), edge, sw - fullW - edge), ny, false end
    local sy = math.Clamp((where == "top") and by or (by + bh - h), edge, sh - h - edge)
    if bx + bw + shortW <= sw - edge then return bx + bw, sy, true end
    if bx - shortW >= edge then return bx - shortW, sy, true end
    return nil
end

local function HidePill()
    if IsValid(Pill) then Pill:Remove() end
    Pill = nil
end

local function ShowPill()
    HidePill()
    local where = GetGlobalString("VoiceStudio_TabButton", "bottom")
    if where == "off" or cookie.GetNumber("voice_studio_tab_button", 1) == 0 or not VS.UI then return end
    local C, S, H = VS.UI.C, VS.UI.S, VS.UI.H
    -- This hook runs before the gamemode opens its scoreboard, so what is open now isn't it
    Found = nil
    for _, p in ipairs(vgui.GetWorldPanel():GetChildren()) do p.VoiceStudio_WasOpen = p:IsVisible() end
    local pad, size = S(PILL_PAD), S(PILL_ICON)
    local b = vgui.Create("DButton")
    b:SetText("")
    b:SetSize(S(10), pad + S(10) + H("VS_Hdr") + S(2) + H("VS_Lbl") + S(10) + pad)
    b.born = RealTime()
    b.calm = cookie.GetNumber("voice_studio_opened", 0) ~= 0
    b.overFix, b.fixedAt = false, -10
    -- this player's switch for "Voice problem?" (!voice), read once: it can only change there, and the button is made
    -- again at each TAB press (a cookie that was never set is read from the disk at every call)
    b.fixOwn = cookie.GetNumber("voice_studio_fix_button", 1) ~= 0
    b.Think = function(s)
        -- The scoreboard turns the mouse on in its own ScoreboardShow, which runs after this hook
        if not s.clickable and vgui.CursorVisible() then
            s.clickable = true
            s:MakePopup()
            s:SetKeyboardInputEnabled(false)
            local tip = ScoreboardTip()
            if tip then s:SetTooltip(tip) end
        end
        local fullMain, fullSub = L("pill_main"), s.clickable and L("pill_click") or L("pill_type")
        local shortMain, shortSub = L("pill_short"), s.clickable and L("pill_short_click") or L("pill_short_type")
        local fixMain = L("pill_fix")
        local fixAsk = s.clickable and L("pill_fix_click") or L("pill_fix_type")
        local fixSub = (RealTime() - s.fixedAt < 3) and L("fix_ok") or fixAsk
        -- "Voice problem?" can be hidden by the admins (General) and by each player (!voice): then no amber part
        local showFix = s.fixOwn and GetGlobalBool("VoiceStudio_FixButton", true)
        -- (1.29.4) as wide as the wider of its two lines needs, so nothing moves under the mouse after a click
        local fixFull = showFix and math.max(FixWidth(fixMain, fixAsk, "VS_Big", "VS_Lbl"), FixWidth(fixMain, L("fix_ok"), "VS_Big", "VS_Lbl")) or 0
        local fixShort = showFix and math.max(FixWidth(fixMain, fixAsk, "VS_Lbl", "VS_Txt"), FixWidth(fixMain, L("fix_ok"), "VS_Lbl", "VS_Txt")) or 0
        local fullW = PillWidth(fullMain, fullSub, "VS_Hdr", "VS_Lbl") + fixFull
        local shortW = PillWidth(shortMain, shortSub, "VS_Big", "VS_Txt") + fixShort
        local x, y, short = Place(where, s:GetTall(), fullW, shortW)
        s.hidden = (x == nil)
        s:SetMouseInputEnabled(not s.hidden)
        if s.hidden then return end
        s.main, s.sub = short and shortMain or fullMain, short and shortSub or fullSub
        s.mainFont, s.subFont = short and "VS_Big" or "VS_Hdr", short and "VS_Txt" or "VS_Lbl"
        s.fixMain, s.fixSub, s.fixW = fixMain, fixSub, short and fixShort or fixFull
        s.fixMainFont, s.fixSubFont = short and "VS_Lbl" or "VS_Big", short and "VS_Txt" or "VS_Lbl"
        local w = short and shortW or fullW
        if s:GetWide() ~= w then s:SetWide(w) end
        s:SetPos(x, y)
        -- which part the mouse is on: one panel, so both parts take clicks over the scoreboard the same way
        local over = s.fixW > 0 and s:IsHovered() and (s:CursorPos()) >= w - s.fixW - pad
        if over ~= s.overFix then
            s.overFix = over
            s:SetTooltip(over and L("fix_tip") or ScoreboardTip() or false)
        end
    end
    b.Paint = function(s, w, h)
        if s.hidden or not s.main then return end
        local mainW = w - s.fixW -- this button's part; FIX VOICE is to the right of it
        local bw, bh, r = mainW - pad * 2, h - pad * 2, S(12)
        local onMain = s:IsHovered() and not s.overFix
        surface.SetAlphaMultiplier(math.Clamp((RealTime() - s.born) / 0.2, 0, 1)) -- a short fade in
        if not s.calm then
            local wave = 0.5 + 0.5 * math.sin(RealTime() * 3)
            local g = math.ceil(pad * (0.5 + 0.5 * wave))
            draw.RoundedBox(r + g, pad - g, pad - g, bw + g * 2, bh + g * 2, ColorAlpha(C.accent, 50 + 70 * wave))
        end
        local e = S(2) -- a dark edge, so it stands out on a bright map too
        draw.RoundedBox(r + e, pad - e, pad - e, bw + e * 2, bh + e * 2, PILL_EDGE)
        draw.RoundedBox(r, pad, pad, bw, bh, (onMain and s:IsDown() and PILL_DOWN) or (onMain and PILL_HOVER) or C.accent)
        -- the same bubble players see above someone talking, its sound lines coming and going like a voice
        local loud = 0.5 + 0.5 * math.sin(RealTime() * 2.5)
        VS.DrawTalkIcon(pad + S(14) + S(PILL_ICON * 1.3) / 2, math.floor((h + VS.TalkIconHeight(size)) / 2), size, loud)
        local tx = pad + S(14) + S(PILL_ICON * 1.3) + S(14)
        local y1 = math.floor((h - H(s.mainFont) - S(2) - H(s.subFont)) / 2)
        draw.SimpleText(s.main, s.mainFont, tx, y1, PILL_TEXT)
        draw.SimpleText(s.sub, s.subFont, tx, y1 + H(s.mainFont) + S(2), PILL_SUB)
        if s.clickable then
            local ax, ay = mainW - pad - S(18 + 11) + (onMain and S(4) or 0), math.floor(h / 2)
            draw.NoTexture()
            surface.SetDrawColor(PILL_TEXT)
            surface.DrawPoly({ { x = ax, y = ay - S(10) }, { x = ax + S(11), y = ay }, { x = ax, y = ay + S(10) } })
        end
        -- FIX VOICE (unless it is hidden)
        if s.fixW > 0 then
            local fx, fw = mainW - pad + S(PILL_GAP), s.fixW - S(PILL_GAP)
            draw.RoundedBox(r + e, fx - e, pad - e, fw + e * 2, bh + e * 2, PILL_EDGE)
            draw.RoundedBox(r, fx, pad, fw, bh, (s.overFix and s:IsDown() and PILL_FIX_DOWN) or (s.overFix and PILL_FIX_HOVER) or C.amber)
            local fy = math.floor((h - H(s.fixMainFont) - S(2) - H(s.fixSubFont)) / 2)
            draw.SimpleText(s.fixMain, s.fixMainFont, fx + fw / 2, fy, PILL_TEXT, TEXT_ALIGN_CENTER)
            draw.SimpleText(s.fixSub, s.fixSubFont, fx + fw / 2, fy + H(s.fixMainFont) + S(2), PILL_SUB, TEXT_ALIGN_CENTER)
        end
        surface.SetAlphaMultiplier(1)
    end
    b.DoClick = function(s)
        VS.UI.Click()
        if s.overFix then
            s.fixedAt = RealTime()
            VS.RepairVoice()
            return
        end
        HidePill()
        OpenOnPlayers()
    end
    Pill = b
end

-- Both return nothing, so the gamemode's own scoreboard still opens and closes as always
hook.Add("ScoreboardShow", "VoiceStudio_TabButton", function() ShowPill() end)
hook.Add("ScoreboardHide", "VoiceStudio_TabButton", function() HidePill() end)

-- A hook of another addon can stop those two before they get here (a scoreboard drawn on the HUD returns false
-- from them, like Advanced Killfeed's), so the TAB key itself is watched too
local TabHeld = false
hook.Add("Think", "VoiceStudio_TabButton", function()
    local me = LocalPlayer()
    local held = IsValid(me) and me:KeyDown(IN_SCORE)
    if held == TabHeld then return end
    TabHeld = held
    if not held then
        HidePill()
    elseif not IsValid(Pill) then
        ShowPill()
    end
end)

--------------------------------------------------------------------------------
-- (1.31.0) TWO TABS OF THE ADMIN MENU, LIVE CHECK and VOICE LOG, are here and not in cl_menu.lua: the game sends no Lua file
-- to players that is over 64 KB packed ("Refusing to send file", then !voiceconfig would be gone), and cl_menu.lua was at
-- 62.7 of them. cl_menu.lua makes the two pages (P.BuildCheck, P.BuildLog) and puts the server's answers in P.Check and
-- P.Log; they stay when this file runs again during a map.
--------------------------------------------------------------------------------
VS.MenuPages = VS.MenuPages or {}
do
    local P = VS.MenuPages
    -- cl_menu.lua's helpers, looked up each time the menu makes its pages (that file makes them again when it runs again)
    local C, S, H, TextW, FitText, Wrap, Num, Button, Click, Send
    local function Helpers()
        local UI = VS.UI
        C, S, H, TextW, FitText, Wrap = UI.C, UI.S, UI.H, UI.TextW, UI.FitText, UI.Wrap
        Num, Button, Click, Send = UI.Num, UI.Button, UI.Click, UI.Send
    end
    -- a gamemode's name as the menu shows it
    local function Title(name)
        for _, g in ipairs((VS.UI.Data() or {}).gamemodes or {}) do
            if g.name == name then return g.title end
        end
        return tostring(name)
    end
    -- Text broken into lines of at most maxW pixels, nothing cut. With sep (the "   |   " between the parts of an info
    -- line) a line breaks there first, so every part stays whole where it can; a part longer than a line breaks at its
    -- spaces. Only a single word longer than a whole line is shortened with "...".
    local function WrapAt(text, font, maxW, sep)
        text = tostring(text or "")
        surface.SetFont(font)
        if surface.GetTextSize(text) <= maxW then return { text } end
        local lines, line = {}, ""
        for _, part in ipairs(sep and string.Explode(sep, text) or { text }) do
            local try = (line == "") and part or (line .. sep .. part)
            surface.SetFont(font)
            if surface.GetTextSize(try) <= maxW then
                line = try
            else
                if line ~= "" then lines[#lines + 1] = line end
                local pieces = Wrap(part, font, maxW)
                for k = 1, #pieces - 1 do lines[#lines + 1] = pieces[k] end
                line = pieces[#pieces] or ""
            end
        end
        if line ~= "" or #lines == 0 then lines[#lines + 1] = line end
        for k, l in ipairs(lines) do lines[k] = FitText(l, font, maxW) end
        return lines
    end

    --------------------------------------------------------------------------------
    -- LIVE CHECK TAB (asks the server once a second while it is open)
    --------------------------------------------------------------------------------
    local STATE_TEXT = {
        off = { "proximity voice off", "dim" },
        round = { "no round running: everyone hears everyone", "dim" },
        blocked = { "too far: blocked", "red" },
        team = { "teammates: no range", "green" },
        flat = { "flat", "text" },
        ["3d"] = { "3D", "accent" },
        flat_pvs = { "flat (out of view, 3D paused; as loud as in 3D)", "amber" },
        flat_unsent = { "flat (not sent to their game: a closed door, 3D paused; as loud as in 3D)", "amber" }, -- (1.27.0)
        flat_own = { "flat: a player picked \"Same in both ears\"", "text" },
        broadcast = { "admin broadcast: heard everywhere", "amber" },
        floor = { "has the floor (named above): heard everywhere", "amber" }, -- (1.30.0)
        hook = { "another addon's radio: full volume at any distance", "accent" },
        hook_fails = { "a voice rule fails (named above): heard at any distance", "amber" }, -- (1.29.4)
        zcity = { "Z-City's own channel (walkie-talkie, between rounds, dead players): full volume", "accent" }, -- (1.23.2)
        radio = { "radio: heard on the channel, anywhere", "accent" }
    }

    -- " (whisper)" / " (shout)" after a name; nothing for normal
    local function ModeTag(mode)
        if mode == "whisper" or mode == "shout" then return " (" .. mode .. ")" end
        return ""
    end

    -- What HEAR EACH OTHER says for a row, and its colour
    local function HearText(r)
        if r.ab == nil then return "hidden while you play a TTT round", C.dim end
        if r.dead then
            if r.ab then return r.a .. " hears " .. r.b, C.green end
            return r.a .. " can't hear " .. r.b .. " (" .. tostring(r.whyAB) .. ")", C.amber
        end
        if r.ab and r.ba then return "both ways", C.green end
        if r.ab then return r.b .. " can't hear " .. r.a .. " (" .. tostring(r.whyBA) .. ")", C.amber end
        if r.ba then return r.a .. " can't hear " .. r.b .. " (" .. tostring(r.whyAB) .. ")", C.amber end
        return "neither (" .. tostring(r.whyAB) .. ")", C.red
    end

    -- The lines of one cell, the block centred in the height of its row
    local function TextBlock(lines, font, x, top, rh, col)
        local step = H(font) + S(2)
        local y = top + (rh - H(font) - (#lines - 1) * step) / 2 + H(font) / 2
        for k, l in ipairs(lines) do
            draw.SimpleText(l, font, x, math.floor(y + (k - 1) * step), col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    -- between the parts of a line in the info boxes: a long line breaks here first
    local INFO_SEP = "   |   "

    function P.BuildCheck(page)
        Helpers()
        -- THE INFO BOX: the title line, then the lines under it. A line too long for the box goes on in the next line,
        -- and the box grows with it. The lines are made again only when the server's answer or the width changes.
        local TOP_H = S(10) + H("VS_Lbl") + S(6)
        local LINE = H("VS_Txt") + S(5)
        local infoCache = {}
        local function InfoLines(w)
            if infoCache.check == P.Check and infoCache.w == w then return infoCache.lines end
            local lines, tw = {}, w - S(36)
            local function Add(text, col)
                for _, l in ipairs(WrapAt(text, "VS_Txt", tw, INFO_SEP)) do lines[#lines + 1] = { l, col } end
            end
            if P.Check and tw > 0 then
                -- (1.26.5, 1.27.0) in 3D: that a volume is about what that player hears (LOUDER 3D VOICES in sv_core.lua)
                Add(P.Check.on and ("Fade starts at " .. Num(P.Check.full) .. " m, silent at " .. Num(P.Check.silent) .. " m" ..
                    (P.Check.mapRange and (" (the own range of " .. tostring(P.Check.map) .. ")") or "") .. ", sound: " .. (P.Check.sound == "3d" and "3D" or "flat") ..
                    ((P.Check.sound == "3d") and (INFO_SEP .. "the volumes are about what each player hears, with the game's own 3D fade and wall part (first person, the talker in front)") or ""))
                    -- (1.28.0) the page that can turn it on: General when Voice Studio itself is off; All gamemodes only
                    -- where this gamemode has no own on / off
                    or (P.Check.vsOff and "Voice Studio itself is off: turn it on in the GENERAL tab."
                        or not isnumber(P.Check.ownCount) and "This gamemode has no page in this menu."
                        or P.Check.follows and "Turn it on in the ALL GAMEMODES tab, or for this gamemode in ONE GAMEMODE."
                        or "Turn it on in the ONE GAMEMODE tab (this gamemode has its own on / off)."), C.sub)
                -- (1.28.0) where this gamemode's values come from (ALL GAMEMODES)
                if isnumber(P.Check.ownCount) then
                    Add("Settings: " .. ((P.Check.ownCount > 0) and (P.Check.ownCount .. ((P.Check.ownCount == 1) and " own value" or " own values") .. ", the rest from All gamemodes") or "all from All gamemodes") ..
                        INFO_SEP .. "proximity voice on / off: " .. (P.Check.follows and "All gamemodes'" or "its own"), C.sub)
                end
                -- (1.27.0) OLD WAY (cl_voice.lua)
                if #(P.Check.oldWay or {}) > 0 then
                    Add("Hearing it the old way (as before 1.26.5): " .. table.concat(P.Check.oldWay, ", "), C.amber)
                end
                local round = "Round info: " .. (P.Check.roundInfo or "not found, so proximity voice is always on")
                if P.Check.roundInfo then
                    round = round .. INFO_SEP .. "round running now: " .. (P.Check.roundRunning and "yes" or "no")
                    if not P.Check.roundOnly then round = round .. " (\"Only during a round\" is off)" end
                end
                Add(round, C.sub)
                local others = (#(P.Check.others or {}) > 0) and table.concat(P.Check.others, ", ") or "none"
                Add("Dead players / spectators: " .. tostring(P.Check.dead or "gamemode rules") .. INFO_SEP .. "now: " .. others, C.sub)
                local hooks = (#(P.Check.hooks or {}) > 0) and table.concat(P.Check.hooks, ", ") or "none"
                Add("Voice hooks of other addons: " .. hooks .. INFO_SEP .. "sv_alltalk " .. tostring(P.Check.alltalk or "-") ..
                    INFO_SEP .. "ttt_locational_voice " .. tostring(P.Check.locational or "-"), C.sub)
                if isstring(P.Check.failed) then -- (1.29.4: VS.VoiceHookFailed in sv_core.lua)
                    Add("A voice rule failed on this map: " .. P.Check.failed .. INFO_SEP .. "the game lets the players it fails for hear each other at any distance, the dead too", C.amber)
                end
                local notReady = P.Check.notReady or {}
                Add("Not loaded Voice Studio yet (no fade for them): " .. ((#notReady > 0) and table.concat(notReady, ", ") or "nobody"),
                    (#notReady > 0) and C.amber or C.sub)
                if isstring(P.Check.extras) then Add(P.Check.extras, C.sub) end
            end
            infoCache.check, infoCache.w, infoCache.lines = P.Check, w, lines
            return lines
        end
        local info = vgui.Create("DPanel", page)
        info:Dock(TOP)
        info:DockMargin(0, 0, 0, S(8))
        info:SetTall(TOP_H + 6 * LINE + S(6))
        -- as tall as its lines (room for 6 while the server's first answer is on its way)
        info.Think = function(s)
            local w = s:GetWide()
            if not P.Check or w <= 0 then return end
            local want = TOP_H + math.max(1, #InfoLines(w)) * LINE + S(6)
            if s:GetTall() ~= want then s:SetTall(want) end
        end
        info.Paint = function(_, w, h)
            draw.RoundedBox(S(8), 0, 0, w, h, C.row)
            local x = S(18)
            if not P.Check then
                draw.SimpleText("Asking the server...", "VS_Txt", x, S(14), C.sub)
                return
            end
            local badge = P.Check.on and "PROXIMITY VOICE ON" or "PROXIMITY VOICE OFF"
            draw.SimpleText(FitText("Running: " .. Title(P.Check.running) .. " (" .. tostring(P.Check.running) .. ")", "VS_Lbl", w - 2 * x - TextW("VS_Bdg", badge) - S(16)),
                "VS_Lbl", x, S(10), C.text)
            draw.SimpleText(badge, "VS_Bdg", w - x, S(10) + S(2), P.Check.on and C.green or C.dim, TEXT_ALIGN_RIGHT)
            for k, l in ipairs(InfoLines(w)) do
                draw.SimpleText(l[1], "VS_Txt", x, TOP_H + (k - 1) * LINE, l[2])
            end
        end

        -- !fixvoice in every player's game: the fault can be in the game of whoever can't hear, not only the talker's
        local bar = vgui.Create("DPanel", page)
        bar:Dock(TOP)
        bar:SetTall(S(34))
        bar:DockMargin(0, 0, 0, S(8))
        bar.Paint = function() end
        local fixAll = Button(bar, "REPAIR EVERYONE'S VOICE", nil, S(34))
        fixAll:Dock(RIGHT)
        fixAll:SetTextColor(C.dark)
        fixAll:SetTooltip("Someone talks but nobody hears them?\nThis does !fixvoice in every player's game, with no restart.\nIt stops the sounds playing there at that moment, once.")
        fixAll.Paint = function(s, w, h)
            draw.RoundedBox(S(6), 0, 0, w, h, s:IsHovered() and Color(252, 190, 70) or C.amber)
        end
        fixAll.DoClick = function()
            Click()
            Send("fixall")
        end
        -- (1.27.0) OLD WAY (cl_voice.lua): this game hears voices as before 1.26.5, to compare, until the next map
        local OLD_ON, OLD_OFF = "HEAR IT THE OLD WAY: ON", "HEAR IT THE OLD WAY: OFF"
        local old = Button(bar, OLD_OFF, nil, S(34))
        old:Dock(LEFT)
        old:SetTooltip("Only in your own game, until the next map (console: voice_studio_oldway).\nOn: voices sound as before 1.26.5. In 3D the game's own fade and wall part come on top of Voice Studio's,\nand voices out of view are louder than in view. Turn it on and off while someone talks to hear the difference.")
        old.Think = function(s)
            local text = VS.OldWay and OLD_ON or OLD_OFF
            if s:GetText() ~= text then
                s:SetText(text)
                s:SetTextColor(VS.OldWay and C.dark or C.text)
            end
        end
        old.Paint = function(s, w, h)
            draw.RoundedBox(S(6), 0, 0, w, h, VS.OldWay and (s:IsHovered() and Color(252, 190, 70) or C.amber) or (s:IsHovered() and C.btnHover or C.btn))
        end
        old.DoClick = function()
            Click()
            if VS.SetOldWay then VS.SetOldWay(not VS.OldWay) end
        end

        -- THE TABLE: a cell too long for its column goes on in more lines, and a row is as tall as its tallest cell.
        -- Made again only when the server's answer or the width changes.
        local ROW = H("VS_Txt") + S(14) -- a row of one line
        local function Columns(w)
            return S(18), math.floor(w * 0.28), math.floor(w * 0.36), math.floor(w * 0.53), math.floor(w * 0.70)
        end
        local function RowH(n, font)
            return math.max(ROW, S(14) + H(font) + (n - 1) * (H(font) + S(2)))
        end
        -- a header with a note in brackets: the note goes under it when the column is too narrow for both
        local function HeadCell(main, note, maxW)
            if TextW("VS_Bdg", main .. " " .. note) <= maxW then return { main .. " " .. note } end
            local lines = { FitText(main, "VS_Bdg", maxW) }
            for _, l in ipairs(WrapAt(note, "VS_Bdg", maxW)) do lines[#lines + 1] = l end
            return lines
        end
        local tableCache = {}
        local function TableLayout(w)
            if tableCache.check == P.Check and tableCache.w == w then return tableCache end
            local cA, cD, cV, cS, cH = Columns(w)
            local t = { check = P.Check, w = w, rows = {} }
            t.head = {
                { { "PLAYERS" }, cA },
                { { "DISTANCE" }, cD },
                { HeadCell("VOLUME", "(1st hears 2nd / 2nd hears 1st)", cS - cV - S(8)), cV },
                { { "SOUND" }, cS },
                { HeadCell("HEAR EACH OTHER", "(what the game really sends)", w - cH - S(12)), cH }
            }
            local most = 1
            for _, c in ipairs(t.head) do most = math.max(most, #c[1]) end
            t.headH = RowH(most, "VS_Bdg")
            local y = t.headH
            for i, r in ipairs(P.Check and P.Check.rows or {}) do
                -- a dead player / spectator row ("Only near their camera") is one way: how loud the dead one hears the living one
                local names = r.dead and (r.a .. " (dead)  hears  " .. r.b .. ModeTag(r.mb)) or (r.a .. ModeTag(r.ma) .. "  -  " .. r.b .. ModeTag(r.mb))
                local st = STATE_TEXT[r.state] or { tostring(r.state), "text" }
                local hear, col = HearText(r)
                local cells = {
                    { WrapAt(names, "VS_Txt", cD - cA - S(12)), cA, r.dead and C.sub or C.text },
                    -- (1.29.4: a closed door counts as a wall, and it said "behind a wall" for one)
                    { WrapAt(st[1] .. (r.wall and ", behind a wall or a closed door" or "") .. (r.water and ", under water" or ""), "VS_Txt", cH - cS - S(12)), cS, C[st[2]] },
                    { WrapAt(hear, "VS_Txt", w - cH - S(12)), cH, col }
                }
                most = 1
                for _, c in ipairs(cells) do most = math.max(most, #c[1]) end
                local rh = RowH(most, "VS_Txt")
                t.rows[i] = { r = r, top = y, h = rh, cells = cells }
                y = y + rh
            end
            t.total = y
            tableCache = t
            return t
        end

        local scroll = vgui.Create("DScrollPanel", page)
        scroll:Dock(FILL)
        local canvas = vgui.Create("DPanel", scroll)
        canvas:Dock(TOP)
        canvas.Think = function(s)
            local w = s:GetWide()
            if w <= 0 then return end
            local t = TableLayout(w)
            local want = (#t.rows == 0) and (t.headH + ROW) or (t.total + S(8))
            if s:GetTall() ~= want then s:SetTall(want) end
        end
        canvas.Paint = function(_, w, h)
            draw.RoundedBox(S(8), 0, 0, w, h, C.row)
            local t = TableLayout(w)
            local cA, cD, cV, cS = Columns(w)
            for _, c in ipairs(t.head) do TextBlock(c[1], "VS_Bdg", c[2], 0, t.headH, C.sub) end
            if #t.rows == 0 then
                draw.SimpleText("Needs at least two living players.", "VS_Txt", cA, t.headH + math.floor(ROW / 2), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                return
            end
            local barH, barGap = S(5), S(7)
            -- two thin bars: how loud the first player hears the second, and the other way round
            local barW = math.max(S(30), cS - cV - TextW("VS_Bdg", "100 / 100%") - S(16))
            for i, row in ipairs(t.rows) do
                local r = row.r
                local y = row.top + math.floor(row.h / 2)
                if i % 2 == 0 then draw.RoundedBox(0, S(6), row.top, w - S(12), row.h, Color(31, 37, 49)) end
                for _, c in ipairs(row.cells) do TextBlock(c[1], "VS_Txt", c[2], row.top, row.h, c[3]) end
                draw.SimpleText(Num(r.m) .. " m", "VS_Txt", cD, y, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                local vols = r.dead and { tonumber(r.vol) or 0 } or { tonumber(r.vol) or 0, tonumber(r.volBA) or tonumber(r.vol) or 0 }
                for k, v in ipairs(vols) do
                    local by = r.dead and math.floor(y - barH / 2) or math.floor(y - barGap + (k - 1) * barGap)
                    draw.RoundedBox(S(2), cV, by, barW, barH, C.line)
                    if v > 0 then draw.RoundedBox(S(2), cV, by, math.max(S(3), barW * v / 100), barH, v >= 100 and C.green or C.accent) end
                end
                draw.SimpleText(table.concat(vols, " / ") .. "%", "VS_Bdg", cV + barW + S(8), y, C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
    end

    --------------------------------------------------------------------------------
    -- VOICE LOG TAB (asks the server every 2 seconds while it is open): the timed mutes, the talks going on now, then
    -- who talked when (the last 200 on this map), and who was muted. Click a row to mute that player for some minutes.
    --------------------------------------------------------------------------------
    local MUTE_TIMES = { { 5, "5 minutes" }, { 15, "15 minutes" }, { 30, "30 minutes" }, { 60, "1 hour" }, { 1440, "1 day" } }

    local function SendMute(e, minutes)
        Send("mute", function()
            net.WriteString(e.s)
            net.WriteString(tostring(e.n or "?"))
            net.WriteUInt(minutes, 12)
        end)
    end

    local function IsMutedNow(sid)
        for _, m in ipairs(P.Log and P.Log.muted or {}) do
            if m.s == sid then return true end
        end
        return false
    end

    local function MuteMenu(e)
        local menu = DermaMenu()
        for _, t in ipairs(MUTE_TIMES) do
            menu:AddOption("Mute " .. tostring(e.n) .. " for " .. t[2], function() SendMute(e, t[1]) end)
        end
        if IsMutedNow(e.s) then
            menu:AddSpacer()
            menu:AddOption("Take the mute back", function() SendMute(e, 0) end)
        end
        menu:Open()
    end

    local function TimeLeft(seconds)
        local m = math.ceil((tonumber(seconds) or 0) / 60)
        if m >= 120 then return math.ceil(m / 60) .. " h left" end
        return m .. " min left"
    end

    -- Every row of the list: { the entry, "mute", "live" or "done" }
    local function LogRows()
        local rows = {}
        for _, e in ipairs(P.Log and P.Log.muted or {}) do rows[#rows + 1] = { e, "mute" } end
        for _, e in ipairs(P.Log and P.Log.live or {}) do rows[#rows + 1] = { e, "live" } end
        for _, e in ipairs(P.Log and P.Log.done or {}) do rows[#rows + 1] = { e, "done" } end
        return rows
    end

    -- What the last columns of a row say: how long, the note and its colour
    local function LogNote(e, kind)
        if kind == "mute" then return TimeLeft(e.left), "muted by " .. tostring(e.by), C.red end
        if e.x then return "", tostring(e.x), C.amber end
        local long = tostring(e.d or 0) .. " s" .. ((kind == "live") and " so far" or "")
        if e.a then return long, (kind == "live") and "MUTED NOW: by an admin" or "muted by an admin", C.red end
        if e.m then return long, (kind == "live") and "MUTED NOW: mic spam" or "muted: mic spam", C.red end
        if kind == "live" then return long, "● talking now", C.green end
        return long, "", C.sub
    end

    function P.BuildLog(page)
        Helpers()
        -- THE INFO BOX: a line too long for the box goes on in the next line, and the box grows with it
        local TITLE = "Who talked when: the last 200 talks on this map. Click a row to mute that player for some minutes, or type !voicemute <name> <minutes>."
        local infoCache = {}
        local function InfoLines(w)
            local line = "Asking the server..."
            if P.Log then
                local limit = tonumber(P.Log.limit) or 0
                line = (limit > 0) and ("Mic spam limit: " .. limit .. " s without a pause, then nobody hears that player for " .. tostring(P.Log.mute) .. " s (General).")
                    or "Mic spam limit: off (General -> Mic spam limit)."
                if P.Log.hidden then line = line .. INFO_SEP .. "The talks of this round are hidden while you play it." end
            end
            if infoCache.line ~= line or infoCache.w ~= w then
                infoCache = { line = line, w = w, title = WrapAt(TITLE, "VS_Lbl", w - S(36)), lines = WrapAt(line, "VS_Txt", w - S(36), INFO_SEP) }
            end
            return infoCache
        end
        -- where the line under the title starts, and how tall the box is
        local function TextTop(c) return S(12) + #c.title * H("VS_Lbl") + (#c.title - 1) * S(2) + S(6) end
        local function BoxH(c) return TextTop(c) + #c.lines * H("VS_Txt") + (#c.lines - 1) * S(5) + S(12) end
        local info = vgui.Create("DPanel", page)
        info:Dock(TOP)
        info:DockMargin(0, 0, 0, S(8))
        info:SetTall(S(12) + H("VS_Lbl") + S(6) + H("VS_Txt") + S(12))
        info.Think = function(s)
            local w = s:GetWide()
            if w <= 0 then return end
            local want = BoxH(InfoLines(w))
            if s:GetTall() ~= want then s:SetTall(want) end
        end
        info.Paint = function(_, w, h)
            draw.RoundedBox(S(8), 0, 0, w, h, C.row)
            local c = InfoLines(w)
            for k, l in ipairs(c.title) do
                draw.SimpleText(l, "VS_Lbl", S(18), S(12) + (k - 1) * (H("VS_Lbl") + S(2)), C.text)
            end
            local ty = TextTop(c)
            for k, l in ipairs(c.lines) do
                draw.SimpleText(l, "VS_Txt", S(18), ty + (k - 1) * (H("VS_Txt") + S(5)), C.sub)
            end
        end

        local ROW = H("VS_Txt") + S(14)
        local scroll = vgui.Create("DScrollPanel", page)
        scroll:Dock(FILL)
        local canvas = vgui.Create("DPanel", scroll)
        canvas:Dock(TOP)
        canvas.Think = function(s)
            local n = P.Log and (#(P.Log.muted or {}) + #(P.Log.live or {}) + #(P.Log.done or {})) or 0
            local want = math.max(ROW * 2, (n + 1) * ROW + S(8))
            if s:GetTall() ~= want then s:SetTall(want) end
        end
        canvas.OnMousePressed = function(s)
            local _, y = s:CursorPos()
            local r = LogRows()[math.floor(y / ROW)]
            if r and isstring(r[1].s) then
                Click()
                MuteMenu(r[1])
            end
        end
        canvas.Paint = function(s, w, h)
            draw.RoundedBox(S(8), 0, 0, w, h, C.row)
            local cT, cN, cD, cS = S(18), math.floor(w * 0.16), math.floor(w * 0.55), math.floor(w * 0.68)
            local muteText = "MUTE ▼"
            local muteW = TextW("VS_Bdg", muteText) + S(16)
            local hy = math.floor(ROW / 2)
            draw.SimpleText("STARTED", "VS_Bdg", cT, hy, C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("PLAYER", "VS_Bdg", cN, hy, C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("HOW LONG", "VS_Bdg", cD, hy, C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("NOTE", "VS_Bdg", cS, hy, C.sub, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            local rows = LogRows()
            if #rows == 0 then
                draw.SimpleText(P.Log and "Nobody has talked yet on this map." or "Asking the server...", "VS_Txt", cT, ROW + hy, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                return
            end
            local hover = -1
            if s:IsHovered() then
                local _, my = s:CursorPos()
                hover = math.floor(my / ROW)
            end
            for i, r in ipairs(rows) do
                local e, kind = r[1], r[2]
                local y = i * ROW + hy
                local canMute = isstring(e.s)
                if i == hover and canMute then
                    draw.RoundedBox(0, S(6), i * ROW, w - S(12), ROW, C.rowHover)
                elseif i % 2 == 0 then
                    draw.RoundedBox(0, S(6), i * ROW, w - S(12), ROW, Color(31, 37, 49))
                end
                draw.SimpleText((kind == "mute") and "MUTED" or tostring(e.t or ""), "VS_Txt", cT, y, (kind == "mute") and C.red or C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(FitText(tostring(e.n or ""), "VS_Txt", cD - cN - S(12)), "VS_Txt", cN, y, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                local long, note, col = LogNote(e, kind)
                draw.SimpleText(long, "VS_Txt", cD, y, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(FitText(note, "VS_Txt", w - cS - muteW - S(12)), "VS_Txt", cS, y, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                if canMute then
                    draw.SimpleText(muteText, "VS_Bdg", w - S(14), y, (i == hover) and C.accent or C.dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                end
            end
        end
    end
end


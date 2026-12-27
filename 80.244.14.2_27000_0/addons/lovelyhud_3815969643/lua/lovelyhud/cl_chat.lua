-- oink.industries
-- lua source: addons/lovelyhud_3815969643/lua/lovelyhud/cl_chat.lua
--[[
    lovelyHud – Chat

    Replaces GMod's chat box with one in the look of the HUD. It shows everything that goes
    through chat.AddText (player chat, DarkRP's OOC, PMs, adverts, …) and the server's own
    messages (joins, leaves), and runs the hooks other addons rely on (StartChat, FinishChat,
    ChatTextChanged, OnChatTab). What you type goes through the server's normal chat, so chat
    commands keep working. Superadmins pick icons per rank and job in the editor (Chat tab).
]]

local D = LovelyHud.Draw
local S = D.S
local K = LovelyHud.Kit

local cvEnabled = GetConVar("lovelyhud_enabled")
local cvDrawHud = GetConVar("cl_drawhud")

local MAX_MESSAGES = 150
local SHOW_TIME, FADE_TIME = 10, 2 -- closed: messages stay this long, then fade out
local SHOW_CLOSED = 8              -- closed: at most this many messages
local MAX_LENGTH = 126             -- characters per message, like GMod's chat
local FONT = "LovelyHud_Chat"
local WHITE = Color(255, 255, 255)

local messages = {}          -- oldest first
local panel, history, entry  -- the chat (made once), its messages, its text field
local isOpen, teamChat = false, false
local sent, sentIndex = {}, 0 -- what you sent, for arrow up/down
local pendingSender           -- OnPlayerChat tells who talks, right before DarkRP adds the message

LovelyHud.ChatConfig = LovelyHud.ChatConfig or LovelyHud.SanitizeChatConfig()

local function Active()
    return LovelyHud.Config.Chat ~= false and LovelyHud.IsSupported() and cvEnabled:GetBool()
end

------------------------------------------------------------------------
-- Messages
------------------------------------------------------------------------

local materials = {}
local function Icon(path)
    materials[path] = materials[path] or Material(path, "smooth")
    return materials[path]
end

-- Icons (and the rank tag) in front of a player's name, as the superadmins set them up
local function SenderParts(ply, parts)
    local config = LovelyHud.ChatConfig
    local rank = ply:GetUserGroup()
    local rankIcon, jobIcon = config.ranks[rank], config.jobs[team.GetName(ply:Team())]
    if rankIcon then parts[#parts + 1] = { icon = Icon(rankIcon) } end
    if jobIcon then parts[#parts + 1] = { icon = Icon(jobIcon) } end
    if config.tags and rank ~= "" and rank ~= "user" then
        -- "vip" becomes "VIP", "admin" becomes "Admin"
        parts[#parts + 1] = { tag = #rank <= 3 and D.Upper(rank) or (string.gsub(rank, "^%l", string.upper)) }
    end
end

-- A new message at the bottom (with the time in front, if the superadmins turned that on)
local function Push(parts)
    if LovelyHud.ChatConfig.timestamps then table.insert(parts, 1, { text = os.date("%H:%M") .. "  ", dim = true }) end
    messages[#messages + 1] = { parts = parts, time = RealTime(), anim = 0 }
    if #messages > MAX_MESSAGES then table.remove(messages, 1) end
end

-- Turns what chat.AddText gets (colors, text, players) into parts of a message
local function AddMessage(...)
    local args, count = { ... }, select("#", ...)

    local sender = pendingSender and pendingSender.frame == FrameNumber() and pendingSender.ply
    pendingSender = nil

    -- the sender's icons go right before their name, or in front of everything (DarkRP passes the name as text)
    local playerAt
    for i = 1, count do
        if isentity(args[i]) and IsValid(args[i]) and args[i]:IsPlayer() then playerAt = i break end
    end

    local parts, color = {}, WHITE
    if not playerAt and IsValid(sender) then SenderParts(sender, parts) end

    for i = 1, count do
        local v = args[i]
        if istable(v) and v.r and v.g and v.b then
            color = Color(v.r, v.g, v.b)
        elseif isentity(v) then
            if IsValid(v) and v:IsPlayer() then
                if i == playerAt then SenderParts(v, parts) end
                parts[#parts + 1] = { text = v:Nick(), color = team.GetColor(v:Team()) }
            end
        elseif v ~= nil then
            local text = tostring(v)
            -- "#Some_Token" is a phrase from GMod's language files, like in its own chat
            local token = string.match(text, "^#([%w_%.]+)$")
            if token then text = language.GetPhrase(token) end
            if text ~= "" then parts[#parts + 1] = { text = text, color = color } end
        end
    end

    local hasText = false
    for _, part in ipairs(parts) do
        if part.text and not part.dim then hasText = true end
    end
    if hasText then Push(parts) end
end

-- Lines that fit into width, cached until the width changes. Words wrap, very long ones get cut.
local function Layout(m, width)
    if m.layoutW == width and m.layoutScale == D.GetScale() then return m.lines end

    surface.SetFont(FONT)
    local lineH = D.FontHeight(FONT)
    local iconSize = math.min(S(16), lineH)
    local lines = { { w = 0 } }

    local function Put(item, w)
        local line = lines[#lines]
        if line.w > 0 and line.w + w > width then
            line = { w = 0 }
            lines[#lines + 1] = line
        end
        -- words of the same color on one line are drawn as one piece
        local last = line[#line]
        if item.text and last and last.text and last.color == item.color and last.dim == item.dim then
            last.text = last.text .. item.text
        else
            item.x = line.w
            line[#line + 1] = item
        end
        line.w = line.w + w
    end

    local function PutText(text, part)
        local w = surface.GetTextSize(text)
        if w <= width then
            Put({ text = text, color = part.color, dim = part.dim }, w)
            return
        end
        local piece = ""
        for _, code in utf8.codes(text) do
            local char = utf8.char(code)
            if piece ~= "" and surface.GetTextSize(piece .. char) > width then
                Put({ text = piece, color = part.color, dim = part.dim }, surface.GetTextSize(piece))
                piece = ""
            end
            piece = piece .. char
        end
        if piece ~= "" then Put({ text = piece, color = part.color, dim = part.dim }, surface.GetTextSize(piece)) end
    end

    for _, part in ipairs(m.parts) do
        if part.icon then
            Put({ icon = part.icon, size = iconSize }, iconSize + S(5))
        elseif part.tag then
            local w = D.TextWidth(part.tag, "LovelyHud_Caption") + S(12)
            surface.SetFont(FONT)
            Put({ tag = part.tag, w = w }, w + S(6))
        else
            local first = true
            for segment in string.gmatch(part.text .. "\n", "(.-)\n") do
                if not first then lines[#lines + 1] = { w = 0 } end
                first = false
                for word, space in string.gmatch(segment, "(%S*)(%s*)") do
                    if word ~= "" or space ~= "" then PutText(word .. space, part) end
                end
            end
        end
    end

    m.width = 0
    for _, line in ipairs(lines) do m.width = math.max(m.width, line.w) end
    m.lines, m.layoutW, m.layoutScale = lines, width, D.GetScale()
    return lines
end

-- How visible a line is near the edges of the chat (top, bottom): it fades out there instead of being cut off
local function EdgeFade(center, top, bottom)
    return math.Clamp((center - top) / S(16), 0, 1) * math.Clamp((bottom - S(2) - center) / S(14), 0, 1)
end

local function DrawMessage(m, x, y, alpha, c, top, bottom)
    local lineH = D.FontHeight(FONT)
    local baseAlpha = alpha
    for i, line in ipairs(m.lines) do
        local ly = y + (i - 1) * lineH
        alpha = baseAlpha * EdgeFade(ly + lineH * 0.5, top, bottom)
        for _, item in ipairs(line) do
            if item.icon then
                surface.SetMaterial(item.icon)
                surface.SetDrawColor(255, 255, 255, 255 * alpha)
                surface.DrawTexturedRect(x + item.x, ly + math.floor((lineH - item.size) / 2), item.size, item.size)
            elseif item.tag then
                local th = S(18)
                D.Badge(x + item.x, ly + math.floor((lineH - th) / 2), item.w, th, K.Tint(c.Accent, 55 * alpha))
                D.Text(item.tag, "LovelyHud_Caption", x + item.x + item.w / 2, ly + lineH / 2, K.Tint(c.Accent, 255 * alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            else
                local color = item.dim and c.TextDim or item.color
                D.Text(item.text, FONT, x + item.x, ly, K.Tint(color, 255 * alpha))
            end
        end
    end
end

------------------------------------------------------------------------
-- The chat box
------------------------------------------------------------------------

-- The chat's colors, once per frame. It stays dark even with a light theme: messages from
-- addons are made for dark backgrounds.
local palette, paletteFrame = nil, -1
local function Colors()
    if paletteFrame == FrameNumber() then return palette end
    paletteFrame = FrameNumber()

    local c = LovelyHud.GetTheme(LovelyHud.GetSettings()).Colors
    local bg = c.Background
    if bg.r * 0.3 + bg.g * 0.59 + bg.b * 0.11 < 140 then
        palette = { Text = c.Text, TextDim = c.TextDim, Accent = c.Accent, Background = Color(bg.r, bg.g, bg.b, 235) }
    else
        palette = { Text = Color(240, 240, 245), TextDim = Color(165, 165, 178), Accent = c.Accent, Background = Color(22, 20, 28, 235) }
    end
    return palette
end

local function Length(text)
    return utf8.len(text) or #text -- (invalid UTF-8: count bytes)
end

-- Bottom left, above the HUD boxes there. When they grow or shrink, the chat glides along.
local placeY, placeFrame
local function Place()
    local w, barH, historyH = S(560), S(42), S(280)
    local h = historyH + S(8) + barH
    if placeFrame ~= FrameNumber() then
        placeFrame = FrameNumber()
        local bottom = ScrH() - S(24)
        for _, box in ipairs(LovelyHud.Boxes or {}) do
            local boxY = box.homeY or box.y -- where it sits outside of vehicles (it moves up in one)
            if box.x < S(24) + w and boxY + box.h > ScrH() / 2 then bottom = math.min(bottom, boxY - S(16)) end
        end
        local y = math.max(bottom - h, S(24))
        placeY = placeY and math.abs(placeY - y) < S(400) and K.Approach(placeY, y, 10) or y
        LovelyHud.ChatTop = math.Round(placeY) -- the HUD keeps boxes above it (cl_hud.lua)
    end
    return S(24), math.Round(placeY), w, h, barH
end

local function Close()
    if not isOpen then return end
    isOpen = false
    if IsValid(panel) then
        panel:SetMouseInputEnabled(false)
        panel:SetKeyboardInputEnabled(false)
    end
    hook.Run("FinishChat")
    hook.Run("ChatTextChanged", "")
end

-- Through the server's normal chat (Player:Say), so chat commands and logs work as usual
local function Send(text)
    table.insert(sent, 1, text)
    if #sent > 30 then table.remove(sent) end

    if util.NetworkStringToID("lovelyhud_say") == 0 then -- server without lovelyHud's part
        RunConsoleCommand(teamChat and "say_team" or "say", text)
        return
    end
    net.Start("lovelyhud_say")
    net.WriteString(text)
    net.WriteBool(teamChat)
    net.SendToServer()
end

local function Build()
    panel = vgui.Create("EditablePanel")
    panel:SetMouseInputEnabled(false)
    panel:SetKeyboardInputEnabled(false)
    panel.open = 0

    -- the messages: scroll with the mouse wheel while the chat is open
    history = vgui.Create("EditablePanel", panel)
    history.scroll, history.target, history.maxScroll = 0, 0, 0
    history.OnMouseWheeled = function(self, delta)
        self.target = math.Clamp(self.target + delta * S(54), 0, self.maxScroll)
        return true
    end

    local bar = vgui.Create("EditablePanel", panel)
    panel.bar = bar
    entry = vgui.Create("DTextEntry", bar)
    entry:SetFont(FONT)
    entry:SetDrawLanguageID(false)
    entry:SetTabbingDisabled(true)
    entry:SetHistoryEnabled(false)

    -- the × in the top right corner closes the chat. Escape is left to GMod: blocking its game
    -- menu again and again makes GMod warn the player (top left) how to get around that.
    local look = {}
    local close = K.CloseButton(look, panel, S(28), Close)
    close:SetVisible(false)

    panel.Think = function(self)
        if isOpen and not Active() then Close() end
        self.open = K.Approach(self.open, isOpen and 1 or 0, isOpen and 14 or 18)
        if not isOpen then history.target = 0 end
        history.scroll = K.Approach(history.scroll, history.target, 16)

        local x, y, w, h, barH = Place()
        self:SetPos(x, y)
        self:SetSize(w, h)

        -- open, the messages make room for the × above them (they're anchored at the bottom, so nothing jumps)
        local pad, closeSize = S(8), S(28)
        local top = math.Round((closeSize + S(6)) * self.open)
        history:SetPos(0, top)
        history:SetSize(w, h - barH - pad * 2 - top)

        -- the text field fades in and slides up a little
        bar:SetPos(pad, h - barH - pad + math.Round((1 - self.open) * S(10)))
        bar:SetSize(w - pad * 2, barH)
        bar:SetAlpha(math.Round(255 * self.open))
        bar:SetVisible(self.open > 0.01)

        look.c = Colors()
        close:SetSize(closeSize, closeSize)
        close:SetPos(w - closeSize - S(6), S(6))
        close:SetAlpha(math.Round(255 * self.open))
        close:SetVisible(self.open > 0.01)

        -- Escape opened the game menu and the chat waited behind it: back from there, typing goes on
        local menuOpen = gui.IsGameUIVisible()
        if isOpen and self.menuWasOpen and not menuOpen then entry:RequestFocus() end
        self.menuWasOpen = menuOpen
    end

    -- open: the box behind it all
    panel.Paint = function(self, w, h)
        if self.open < 0.01 or not Active() then return end
        surface.SetAlphaMultiplier(surface.GetAlphaMultiplier() * self.open)
        D.Panel(0, 0, w, h, S(12), Colors().Background, Colors().Accent)
        surface.SetAlphaMultiplier(surface.GetAlphaMultiplier() / self.open)
    end

    history.Paint = function(self, w, h)
        if not Active() then return end
        local open = panel.open
        local hidden = not isOpen and (not cvDrawHud:GetBool() or hook.Run("HUDShouldDraw", "LovelyHud_Chat") == false)
        if hidden then return end

        local c = Colors()
        local bg = c.Background
        local padX, gap = S(14), S(6)
        local lineH = D.FontHeight(FONT)
        local now = RealTime()
        local vehicleFade = LovelyHud.VehicleFade("chat")
        local y = h - S(6) + math.Round(self.scroll)
        local total, shown = 0, 0

        -- newest at the bottom, older ones above
        for i = #messages, 1, -1 do
            local m = messages[i]
            local lines = Layout(m, w - padX * 2)
            local mh = #lines * lineH
            total = total + mh + gap
            y = y - mh - gap

            if y + mh > 0 and y < h then
                -- closed: only the newest few, fading out after a while
                local age = now - m.time
                local closed = shown < SHOW_CLOSED and math.Clamp((SHOW_TIME + FADE_TIME - age) / FADE_TIME, 0, 1) or 0
                closed = closed * vehicleFade -- can hide while you're in a vehicle (opened, it always shows)
                local alpha = Lerp(open, closed, 1)
                m.anim = K.Approach(m.anim, 1, 9)
                alpha = alpha * m.anim

                if alpha > 0.01 then
                    -- slides in from the left; while closed, a dark pill keeps it readable anywhere
                    local x = padX - math.Round((1 - m.anim) * S(24))
                    if open < 0.99 then
                        local fade = EdgeFade(y + lineH * 0.5, 0, h)
                        D.Badge(x - S(8), y - S(2), m.width + S(16), mh + S(4), K.Tint(bg, 200 * alpha * (1 - open) * fade), S(8))
                    end
                    DrawMessage(m, x, y, alpha, c, 0, h)
                end
            end
            shown = shown + 1
        end

        self.maxScroll = math.max(total - h + S(12), 0)

        -- open with more than fits: a thin bar on the right shows where you are
        if self.maxScroll > 0 and open > 0.01 then
            local trackH = h - S(16)
            local thumbH = math.max(math.Round(trackH * h / (total + S(12))), S(24))
            local thumbY = S(8) + math.Round((trackH - thumbH) * (1 - math.Clamp(self.scroll / self.maxScroll, 0, 1)))
            D.RoundedBox(S(2), w - S(8), thumbY, S(4), thumbH, K.Tint(c.Text, 45 * open))
        end
    end

    -- the text field: "Say" or "Team" in front, characters left when it gets long
    bar.Paint = function(_, w, h)
        local c = Colors()
        D.Badge(0, 0, w, h, K.Tint(c.Text, 16), S(12))
        local label = D.Case(LovelyHud.L(teamChat and "Team" or "Say"))
        local pw, ph = D.TextWidth(label, "LovelyHud_Caption") + S(18), S(24)
        D.Badge(S(9), math.floor((h - ph) / 2), pw, ph, K.Tint(c.Accent, teamChat and 255 or 60))
        D.Text(label, "LovelyHud_Caption", S(9) + pw / 2, h / 2, teamChat and K.Tint(c.Background, 255) or c.Accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        local left = MAX_LENGTH - Length(entry:GetText())
        if left <= 25 then
            D.Text(tostring(left), "LovelyHud_Caption", w - S(14), h / 2, left < 0 and K.DANGER or c.TextDim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end
    bar.PerformLayout = function(_, w, h)
        local label = D.Case(LovelyHud.L(teamChat and "Team" or "Say"))
        local left = S(9) + D.TextWidth(label, "LovelyHud_Caption") + S(18) + S(10)
        entry:SetPos(left, 0)
        entry:SetSize(w - left - S(44), h)
    end

    entry.Paint = function(self)
        local c = Colors()
        self:DrawTextEntryText(c.Text, K.Tint(c.Accent, 110), c.Text)
    end

    entry.OnChange = function(self)
        local text = self:GetText()
        if Length(text) > MAX_LENGTH then
            local cut = utf8.offset(text, MAX_LENGTH + 1)
            text = string.sub(text, 1, (cut or MAX_LENGTH + 1) - 1)
            self:SetText(text)
            self:SetCaretPos(#text)
        end
        hook.Run("ChatTextChanged", text)
    end

    entry.OnEnter = function(self)
        local text = string.Trim(self:GetText())
        if text ~= "" then Send(text) end
        Close()
    end

    local base = vgui.GetControlTable("DTextEntry")
    entry.OnKeyCodeTyped = function(self, code)
        if code == KEY_TAB then
            -- finishes player names (or whatever the gamemode completes)
            local completed = hook.Run("OnChatTab", self:GetText())
            if isstring(completed) then
                self:SetText(completed)
                self:SetCaretPos(#completed)
            end
            return true
        elseif code == KEY_UP or code == KEY_DOWN then
            -- your last messages
            sentIndex = math.Clamp(sentIndex + (code == KEY_UP and 1 or -1), 0, #sent)
            local text = sent[sentIndex] or ""
            self:SetText(text)
            self:SetCaretPos(#text)
            return true
        end
        if base and base.OnKeyCodeTyped then return base.OnKeyCodeTyped(self, code) end
    end
end

local function Open(team)
    if not IsValid(panel) then
        Build()
        LovelyHud.ChatPanel = panel
    end
    isOpen, teamChat, sentIndex = true, team == true, 0

    panel:MakePopup()
    panel:SetMouseInputEnabled(true)
    panel:SetKeyboardInputEnabled(true)
    panel.bar:InvalidateLayout(true) -- "Say" or "Team" in front
    entry:SetText("")
    entry:RequestFocus()

    hook.Run("StartChat", teamChat)
end

------------------------------------------------------------------------
-- Taking over from GMod's chat
------------------------------------------------------------------------

-- GMod's own functions, kept across Lua refreshes so a reload doesn't wrap our own versions
local original = LovelyHud.ChatOriginal or {
    AddText = chat.AddText, Open = chat.Open, Close = chat.Close,
    GetChatBoxPos = chat.GetChatBoxPos, GetChatBoxSize = chat.GetChatBoxSize,
}
LovelyHud.ChatOriginal = original

local function TakeOver()
    -- every message still goes to GMod as well (console, logs), its chat box just stays hidden
    function chat.AddText(...)
        if Active() then AddMessage(...) end
        return original.AddText(...)
    end

    function chat.Open(mode)
        if not Active() then return original.Open(mode) end
        Open(mode ~= 1)
    end

    function chat.Close()
        if isOpen then Close() end
        return original.Close()
    end

    -- DarkRP shows "No one can hear you" right above the chat box
    function chat.GetChatBoxPos()
        if not Active() then return original.GetChatBoxPos() end
        local x, y = Place()
        return x, y
    end

    function chat.GetChatBoxSize()
        if not Active() then return original.GetChatBoxSize() end
        local _, _, w, h = Place()
        return w, h
    end
end
TakeOver()

-- after a Lua refresh the old chat box goes away and a new one takes its place
if IsValid(LovelyHud.ChatPanel) then LovelyHud.ChatPanel:Remove() end
local function Ensure()
    if not IsValid(panel) then
        Build()
        LovelyHud.ChatPanel = panel
    end
end
if IsValid(LocalPlayer()) then Ensure() end
hook.Add("InitPostEntity", "LovelyHud_Chat", Ensure)

hook.Add("HUDShouldDraw", "LovelyHud_Chat", function(name)
    if name == "CHudChat" and Active() then return false end
end)

-- Y and U (or whatever is bound to messagemode / messagemode2) open this chat instead
hook.Add("PlayerBindPress", "LovelyHud_Chat", function(_, bind, pressed)
    if not pressed or not Active() then return end
    bind = string.lower(bind)
    if string.find(bind, "messagemode2", 1, true) then
        Open(true)
        return true
    elseif string.find(bind, "messagemode", 1, true) then
        Open(false)
        return true
    end
end)

-- remembers who talks, so DarkRP's messages (which only carry the name as text) get their icons
hook.Add("OnPlayerChat", "LovelyHud_Chat", function(ply)
    if IsValid(ply) then pendingSender = { ply = ply, frame = FrameNumber() } end
end)

-- What the server prints itself: joins and leaves (dimmed), Player:ChatPrint, PrintMessage, …
-- (DarkRP's and players' messages come through chat.AddText already.)
local DIMMED = { joinleave = true, namechange = true, teamchange = true, servermsg = true }
hook.Add("ChatText", "LovelyHud_Chat", function(_, _, text, kind)
    if not Active() or kind == "darkrp" or kind == "chat" then return end
    if not isstring(text) or string.Trim(text) == "" then return end
    Push({ DIMMED[kind] and { text = text, dim = true } or { text = text, color = WHITE } })
end)

------------------------------------------------------------------------
-- DarkRP: who can hear you, in a card above the chat (while you type or use your microphone)
------------------------------------------------------------------------

local GOOD = Color(48, 209, 88)
local MAX_NAMES = 8 -- names shown, the rest as "+3"

-- DarkRP keeps its chat commands and who hears them (/ooc, /w, /y, …) to itself, so they're
-- caught here as DarkRP adds them. This runs once DarkRP has loaded, right before it adds its own.
local receivers = LovelyHud.ChatReceivers or {}
LovelyHud.ChatReceivers = receivers

hook.Add("DarkRPFinishedLoading", "LovelyHud_Chat", function()
    if not DarkRP or not DarkRP.addChatReceiver or LovelyHud.ChatReceiversCaught then return end
    LovelyHud.ChatReceiversCaught = true

    local add, remove = DarkRP.addChatReceiver, DarkRP.removeChatReceiver
    function DarkRP.addChatReceiver(prefix, text, hearFunc)
        receivers[prefix] = { text = text, hearFunc = hearFunc }
        return add(prefix, text, hearFunc)
    end
    function DarkRP.removeChatReceiver(prefix)
        receivers[prefix] = nil
        return remove(prefix)
    end
end)

-- Only with the commands caught: otherwise DarkRP keeps showing its own red and green text
local function ShowsHearing()
    return Active() and DarkRP ~= nil and next(receivers) ~= nil
end

hook.Add("HUDShouldDraw", "LovelyHud_ChatHearing", function(name)
    if name == "DarkRP_ChatReceivers" and ShowsHearing() then return false end
end)

-- Who would hear you right now, worked out like DarkRP does: the command you're typing decides,
-- or "speak" while your microphone is on. Returns nothing when there's nothing to show.
local function Hearing()
    local config, words
    if isOpen and IsValid(entry) then
        words = string.Explode(" ", entry:GetText())
        config = receivers[string.lower(words[1] or "")] or receivers[""]
    elseif LocalPlayer().DRPIsTalking then
        words, config = {}, receivers.speak
    end
    if not config then return end

    local list = {}
    for _, ply in ipairs(player.GetAll()) do
        if ply ~= LocalPlayer() and not ply:GetNoDraw() and not hook.Run("chatHideRecipient", ply) then
            local hears = config.hearFunc(ply, words)
            if hears == nil then return end -- the command wants nothing shown for now
            if hears == true then list[#list + 1] = ply end
        end
    end
    return config, list
end

local function Phrase(name, fallback, ...)
    return DarkRP.getPhrase and DarkRP.getPhrase(name, ...) or string.format(fallback, ...)
end

local card = { anim = 0 } -- what the card says, kept while it fades out

hook.Add("HUDPaint", "LovelyHud_ChatHearing", function()
    if not ShowsHearing() then
        card.anim = 0
        return
    end

    local config, list = Hearing()
    if config then
        -- nobody (red), everybody (green) or exactly who
        local nobody, everybody = #list == 0, #list >= player.GetCount() - 1
        card.color = nobody and K.DANGER or GOOD
        card.text = nobody and Phrase("hear_noone", "No-one can hear you %s!", config.text)
            or everybody and Phrase("hear_everyone", "Everyone can hear you!")
            or (string.gsub(Phrase("hear_certain_persons", "Players who can hear you %s: ", config.text), "[:%s]+$", ""))
        card.names = {}
        if not nobody and not everybody then
            for i, ply in ipairs(list) do
                if i == MAX_NAMES and #list > MAX_NAMES then
                    card.names[i] = "+" .. (#list - MAX_NAMES + 1)
                    break
                end
                card.names[i] = ply:Nick()
            end
        end
    end

    -- fades in and rises a little; fades out with what it said last
    card.anim = K.Approach(card.anim, config and 1 or 0, config and 14 or 18)
    if card.anim < 0.01 or not card.text then return end

    local c = Colors()
    local font, chipFont = "LovelyHud_Small", "LovelyHud_Caption"
    local padX, padY, dot, gap = S(12), S(9), S(8), S(4)
    local lineH, chipH = D.FontHeight(font), D.FontHeight(chipFont) + S(8)
    local chatX, chatY, chatW = Place()
    local innerW = chatW - padX * 2
    local text = D.FitText(card.text, font, innerW - dot - S(8))

    -- the names as small chips, in as many rows as they need
    local chips, rowW, rows, widest = {}, 0, 1, 0
    for _, name in ipairs(card.names) do
        local w = math.min(D.TextWidth(name, chipFont) + S(14), innerW)
        if rowW > 0 and rowW + w > innerW then rows, rowW = rows + 1, 0 end
        chips[#chips + 1] = { text = name, x = rowW, row = rows, w = w }
        rowW = rowW + w + gap
        widest = math.max(widest, rowW - gap)
    end

    local w = math.max(dot + S(8) + D.TextWidth(text, font), widest) + padX * 2
    local h = padY * 2 + lineH + (#chips > 0 and S(8) + rows * chipH + (rows - 1) * gap or 0)
    local x, y = chatX, chatY - S(8) - h + math.Round((1 - card.anim) * S(8))

    surface.SetAlphaMultiplier(card.anim)
    D.Panel(x, y, w, h, S(10), c.Background, nil, true)
    D.Dot(x + padX, y + padY + math.floor((lineH - dot) / 2), dot, card.color)
    D.Text(text, font, x + padX + dot + S(8), y + padY, c.Text)
    for _, chip in ipairs(chips) do
        local cx, cy = x + padX + chip.x, y + padY + lineH + S(8) + (chip.row - 1) * (chipH + gap)
        D.Badge(cx, cy, chip.w, chipH, K.Tint(c.Text, 18))
        D.Text(D.FitText(chip.text, chipFont, chip.w - S(14)), chipFont, cx + chip.w / 2, cy + chipH / 2, c.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    surface.SetAlphaMultiplier(1)
end)

------------------------------------------------------------------------
-- Icons per rank and job (the server sends them, superadmins change them in the editor)
------------------------------------------------------------------------

net.Receive("lovelyhud_chat", function()
    LovelyHud.ChatConfig = LovelyHud.SanitizeChatConfig(util.JSONToTable(net.ReadString()))
    for _, m in ipairs(messages) do m.layoutW = nil end
end)

-- Superadmins only (the server checks again)
function LovelyHud.SendChatConfig(config)
    net.Start("lovelyhud_setchat")
    net.WriteString(util.TableToJSON(LovelyHud.SanitizeChatConfig(config)))
    net.SendToServer()
end


-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/chat/cl_chat.lua
-- Chat in HTML (markup in cl_chat_markup.lua). Replaces the default chat box:
-- T = Global, Y = Équipe, Tab while typing = next channel: Global, Équipe, Escouade (only with a squad).
-- Messages go through "say" / "say_team", squad ones through the net message JailBreak:ChatSquad.
JailBreak.UI:CloseMenus() -- Lua refresh: close cleanly before this file forgets its panel (!lib/cl_ui.lua)
local panel, ready, isOpen = nil, false, false
JailBreak.ChatHistory = JailBreak.ChatHistory or {}
local history = JailBreak.ChatHistory -- last messages, replayed if the panel is rebuilt (resolution change, Lua refresh)

JailBreak.AddHook("HUDShouldDraw", function(self, name)
    if name == "CHudChat" then return false end
end, "Chat_HideDefault")

local function Emit(event, data)
    if ready and IsValid(panel) then JailBreak.UI:Push(panel, event, data) end
end

local function Add(msg)
    msg.at = RealTime()
    history[#history + 1] = msg
    if #history > JailBreak.ChatConfig.history then table.remove(history, 1) end
    Emit("msg", msg)
end

local function Badge(ply)
    if ply:IsAdmin() then return "STAFF" end
    if ply:GetUserGroup() == "vip" then return "VIP" end
end

local function Players()
    local list = {}
    for _, p in ipairs(player.GetAll()) do
        if p ~= LocalPlayer() then list[#list + 1] = { n = p:Nick(), r = JailBreak:TeamThemeKey(p:Team()) } end
    end
    return list
end

-- Slash commands proposed while typing (list in sh_chat.lua)
local function Commands()
    local list = {}
    for i, c in ipairs(JailBreak:ChatCommandsOf(LocalPlayer())) do list[i] = { c = "/" .. c.cmd, d = c.desc, a = c.arg, n = c.after } end
    return list
end

local function Close()
    if not isOpen then return end
    isOpen = false
    if IsValid(panel) then
        panel:SetKeyboardInputEnabled(false)
        panel:SetMouseInputEnabled(false)
        panel:KillFocus()
    end
    Emit("close", {})
    hook.Run("FinishChat")
end

local function InMenu() return JailBreak.Intro ~= nil and JailBreak.Intro.Active == true end

local function Open(teamChat)
    if not ready or not IsValid(panel) then return end
    if InMenu() then return end -- join menu (intro/cl_intro.lua): no chat until "Jouer"
    isOpen = true
    panel:MakePopup()
    panel:SetKeyboardInputEnabled(true)
    panel:SetMouseInputEnabled(true)
    panel:RequestFocus()
    local ply = LocalPlayer()
    local squad = JailBreak:SquadId(ply) ~= 0 and math.Clamp(ply:GetNW2Int("jb_squad_slot", 1), 1, 3) or 0
    Emit("open", { team = teamChat, squad = squad, role = JailBreak:TeamThemeKey(ply:Team()), me = ply:Nick(), players = Players(), cmds = Commands() })
    hook.Run("StartChat", teamChat)
end

local function Create()
    if IsValid(panel) then panel:Remove() end
    ready, isOpen = false, false

    local h = ScrH()
    -- Full screen page: the chat box can be dragged and resized anywhere (layout kept in a cookie)
    panel = vgui.Create("DHTML")
    JailBreak.UI:Track("chat", panel, Close, true)
    panel:SetPos(0, 0)
    panel:SetSize(ScrW(), h)
    panel:SetAllowLua(false)
    panel:SetKeyboardInputEnabled(false)
    panel:SetMouseInputEnabled(false)
    panel.OnDocumentReady = function(self)
        self:AddFunction("jb", "send", function(text, channel) -- "all", "team" or "squad"
            text = string.sub(string.Trim(tostring(text or "")), 1, JailBreak.ChatConfig.maxLength)
            if text ~= "" then
                if channel == "squad" then
                    net.Start("JailBreak:ChatSquad")
                    net.WriteString(text)
                    net.SendToServer()
                else
                    RunConsoleCommand(channel == "team" and "say_team" or "say", text)
                end
            end
            Close()
        end)
        self:AddFunction("jb", "close", Close)
        self:AddFunction("jb", "copy", function(text) SetClipboardText(string.sub(tostring(text or ""), 1, 2000)) end)
        -- Only web links; gui.OpenURL shows the Steam overlay and asks the player first
        self:AddFunction("jb", "openurl", function(url)
            url = tostring(url or "")
            if string.match(url, "^https?://[%w%.%-]+") and #url < 512 then gui.OpenURL(url) end
        end)
        self:AddFunction("jb", "layout", function(json) cookie.Set("jb_chat_layout", tostring(json or "")) end)
        ready = true
        local cfg = JailBreak.ChatConfig
        Emit("setup", { layout = util.JSONToTable(cookie.GetString("jb_chat_layout", "") or "") or false, me = LocalPlayer():Nick(), scale = h / 1080, fade = cfg.fade, history = cfg.history, maxLength = cfg.maxLength })
        for _, msg in ipairs(history) do msg.replay = true Emit("msg", msg) msg.replay = nil end
    end
    local m = JailBreak.ChatMarkup
    panel:SetHTML(JailBreak.UI:Document(m.body, m.css, m.js))
end

JailBreak.AddHook("InitPostEntity", Create, "Chat_Create")
JailBreak.AddHook("OnScreenSizeChanged", Create, "Chat_Resize")
JailBreak.UI:Rebuild("chat", Create) -- Lua refresh
concommand.Add("jb_chat_reload", Create)

-- T / Y open our chat instead of the default one
JailBreak.AddHook("PlayerBindPress", function(self, ply, bind, pressed)
    if not pressed then return end
    bind = string.lower(bind)
    if bind == "messagemode" or bind == "messagemode2" then
        Open(bind == "messagemode2")
        return true
    end
end, "Chat_Open")

-- Join menu: the chat is hidden (and the server sends it nothing, intro/sv_intro.lua)
JailBreak.AddHook("Think", function(self)
    if not IsValid(panel) then return end
    local show = not InMenu()
    if panel:IsVisible() ~= show then
        if not show then Close() end
        panel:SetVisible(show)
    end
end, "Chat_IntroHide")

-- Escape closes the chat instead of opening the game menu
JailBreak.AddHook("OnPauseMenuShow", function()
    if isOpen then Close() return false end
end, "Chat_Escape")

-- Line written by a player. squad = his place in the squad (its color), only for squad messages
local function AddSay(ply, text, teamChat, dead, squad)
    if ply:IsMuted() then return end
    if ply ~= LocalPlayer() and string.find(string.lower(text), "@" .. string.lower(LocalPlayer():Nick()), 1, true) then
        surface.PlaySound("buttons/blip1.wav") -- mentioned
    end
    Add({
        kind = "say", name = ply:Nick(), role = JailBreak:TeamThemeKey(ply:Team()), team = teamChat, squad = squad, dead = dead,
        badge = Badge(ply), text = text, self = ply == LocalPlayer(),
    })
end

-- Player messages (from the engine, after every PlayerSay hook)
JailBreak.AddHook("OnPlayerChat", function(self, ply, text, teamChat, dead)
    if not IsValid(ply) then
        Add({ kind = "raw", segs = { { t = "Console : " .. text, c = "ink-muted" } } })
        return true
    end
    AddSay(ply, text, teamChat, dead)
    return true
end, "Chat_PlayerMessage")

net.Receive("JailBreak:ChatSquad", function()
    local ply, slot, dead, text = net.ReadEntity(), net.ReadUInt(2), net.ReadBool(), net.ReadString()
    if IsValid(ply) and ply:IsPlayer() then AddSay(ply, text, false, dead, slot) end
end)

-- Engine messages (join / leave, ChatPrint, server messages)
JailBreak.AddHook("ChatText", function(self, index, name, text, kind)
    Add({ kind = kind == "joinleave" and "sys" or "raw", parts = { { t = text } }, color = "ink-muted", segs = { { t = text } } })
    return true
end, "Chat_EngineText")

net.Receive("JailBreak:ChatSys", function()
    local d = util.JSONToTable(net.ReadString()) or {}
    Add({ kind = "sys", parts = d.parts or {}, color = d.color })
end)
net.Receive("JailBreak:ChatMe", function()
    local d = util.JSONToTable(net.ReadString()) or {}
    Add({ kind = "me", name = d.name, role = d.role, text = d.text })
end)
net.Receive("JailBreak:ChatPM", function()
    local d = util.JSONToTable(net.ReadString()) or {}
    Add({ kind = "pm", dir = d.dir, other = d.other, text = d.text })
    if d.dir == "from" then surface.PlaySound("buttons/blip1.wav") end
end)

-- Messages other addons write with chat.AddText also land in our chat (colors kept)
JailBreak.DefaultAddText = JailBreak.DefaultAddText or chat.AddText
function chat.AddText(...)
    local segs, color, plain = {}, nil, {}
    for _, v in ipairs({ ... }) do
        if IsColor(v) or (istable(v) and v.r and v.g and v.b) then
            color = string.format("#%02X%02X%02X", v.r, v.g, v.b)
        elseif isentity(v) and IsValid(v) and v:IsPlayer() then
            local tc = team.GetColor(v:Team())
            segs[#segs + 1] = { t = v:Nick(), c = string.format("#%02X%02X%02X", tc.r, tc.g, tc.b) }
            plain[#plain + 1] = v:Nick()
        else
            segs[#segs + 1] = { t = tostring(v), c = color }
            plain[#plain + 1] = tostring(v)
        end
    end
    Add({ kind = "raw", segs = segs })
    MsgN(table.concat(plain)) -- still logged in the console
end


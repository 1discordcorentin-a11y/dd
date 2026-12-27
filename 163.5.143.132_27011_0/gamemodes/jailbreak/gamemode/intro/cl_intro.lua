-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/intro/cl_intro.lua
-- Join menu + intro camera, client side (user 2026-12-20).
-- On join: a main menu (cl_intro_menu_markup.lua) over the intro shots playing in a loop behind it.
-- "Jouer" puts the player in the game (the server moves him to his spawn), then the F4 menu opens: side, then class
-- (user 2026-12-27). Nothing to skip, no Space key.
-- The map edit mode also uses this file to preview shots (cl_intro_markup.lua, cinema bars, Space stops).
-- On the client cl_ files load before sh_ files (alphabetical): load the shared part first.
JailBreak.UI:CloseMenus() -- Lua refresh: close cleanly before this file forgets its panel (!lib/cl_ui.lua)
if not (JailBreak.Intro and JailBreak.Intro.Compile) then include("sh_intro.lua") end
local IN = JailBreak.Intro

local OP_REQUEST, OP_START, OP_END, OP_PREVIEW, OP_PREVIEW_END = 1, 2, 3, 4, 5
local OP_DATA, OP_STOP = 1, 2

IN.Active = false -- true while the menu or a preview is shown (read by the HUD and the map edit mode)

local run = nil          -- { paths, idx, start, opts, ending }
local panel, ready = nil, false
local clearUntil = 0     -- black clearing after the end
local pendingShot = nil  -- shot event waiting for the page to load

local function Send(op)
    net.Start(IN.NET)
    net.WriteUInt(op, 3)
    net.SendToServer()
end

---------------------------------------------------------------------------
-- Page: the join menu or the preview overlay
---------------------------------------------------------------------------
local function ClosePanel()
    if IsValid(panel) then panel:Remove() end
    panel, ready, pendingShot = nil, false, nil
end

local function TeamCounts()
    local out = { prisoner = 0, guard = 0, escaped = 0, total = player.GetCount(), max = game.MaxPlayers() }
    for _, ply in ipairs(player.GetAll()) do
        if ply ~= LocalPlayer() then
            local key = JailBreak:TeamThemeKey(ply:Team())
            out[key] = out[key] + 1
        end
    end
    return out
end

local function OpenPanel(info, menu)
    ClosePanel()
    panel = vgui.Create("DHTML")
    JailBreak.UI:Track("intro", panel, function()
        -- join menu closed by a Lua refresh: same as "Jouer", or the server would keep the player frozen
        if run and not run.ending and run.opts.onPlay then run.opts.onPlay() end
        IN:Stop(true)
    end)
    panel:SetPos(0, 0)
    panel:SetSize(ScrW(), ScrH())
    panel:SetAllowLua(false)
    if menu then
        panel:MakePopup()                     -- mouse on the menu
        panel:SetKeyboardInputEnabled(false)  -- keys still reach the game: chat, console, scoreboard
    else
        panel:SetMouseInputEnabled(false)
        panel:SetKeyboardInputEnabled(false)
    end
    panel.OnDocumentReady = function(s)
        ready = true
        if menu then
            s:AddFunction("jb", "play", function() IN:Stop() end)
        end
        JailBreak.UI:Push(s, "start", info)
        if menu then JailBreak.UI:Push(s, "players", TeamCounts()) end
        if pendingShot then JailBreak.UI:Push(s, "shot", pendingShot) pendingShot = nil end
    end
    local m = menu and JailBreak.IntroMenuMarkup or JailBreak.IntroMarkup
    panel:SetHTML(JailBreak.UI:Document(m.body, m.css, m.js))
end

local function PushShot()
    if not run or #run.paths == 0 then return end
    local path = run.paths[run.idx]
    local data = { i = run.idx, n = #run.paths, name = path.name, dur = path.dur }
    if ready and IsValid(panel) then JailBreak.UI:Push(panel, "shot", data) else pendingShot = data end
end

---------------------------------------------------------------------------
-- Playback
---------------------------------------------------------------------------
-- paths: compiled shots (IN:Compile), may be empty for the menu.
-- opts: { menu = bool, preview = bool, loop = bool, onPlay = function, onEnd = function }
function IN:Play(paths, opts)
    opts = opts or {}
    paths = paths or {}
    if #paths == 0 and not opts.menu then return false end
    run = { paths = paths, idx = 1, start = RealTime(), opts = opts }
    self.Active = true
    OpenPanel({ preview = opts.preview and true or false, host = GetHostName(), map = game.GetMap(), cams = #paths > 0 }, opts.menu)
    PushShot()
    return true
end

-- now = true: no fade (forced by the server or the editor)
function IN:Stop(now)
    if not run then return end
    if not now and not run.ending then
        run.ending = RealTime() -- fade to black, then stop (see the camera hook)
        if run.opts.onPlay then run.opts.onPlay() end -- the server moves the player while the screen is black
        if IsValid(panel) then panel:SetMouseInputEnabled(false) end
        return
    end
    local opts, clicked = run.opts, run.ending ~= nil
    run = nil
    self.Active = false
    clearUntil = RealTime() + self.Config.endFade
    ClosePanel()
    if opts.onEnd then opts.onEnd(clicked) end
end

-- Black fade over the picture: in at the start of a shot, out at its end, and while ending
local function FadeAlpha()
    local now = RealTime()
    if not run then
        if now < clearUntil then return (clearUntil - now) / IN.Config.endFade end
        return 0
    end
    local fade = IN.Config.fade
    if run.ending then return math.Clamp((now - run.ending) / (fade * 0.7), 0, 1) end
    local path = run.paths[run.idx]
    if not path then return 0 end
    local t = now - run.start
    local a = 0
    if t < fade then a = 1 - t / fade end
    if t > path.dur - fade then a = math.max(a, (t - (path.dur - fade)) / fade) end
    return math.Clamp(a, 0, 1)
end

-- Advances to the next shot when the current one is over. Returns false when it is over.
local function Advance()
    local now = RealTime()
    if run.ending then
        if now - run.ending >= IN.Config.fade * 0.7 then IN:Stop(true) return false end
        return true
    end
    local path = run.paths[run.idx]
    if not path then return true end
    if now - run.start < path.dur then return true end
    if run.idx < #run.paths then
        run.idx = run.idx + 1
    elseif run.opts.loop then
        run.idx = 1
    else
        IN:Stop(true)
        return false
    end
    run.start = now
    PushShot()
    return true
end

JailBreak.AddHook("CalcView", function(self, ply, origin, angles, fov)
    if not run then return end
    if not Advance() then return end
    local path = run.paths[run.idx]
    if not path then return end -- no shot made yet: the menu sits over the player's own view
    local pos, ang = path:Eval(path:Progress(RealTime() - run.start))
    return { origin = pos, angles = ang, fov = path.fov, drawviewer = false, znear = 3 }
end, "Intro_View")

JailBreak.AddHook("RenderScreenspaceEffects", function(self)
    local a = FadeAlpha()
    if a <= 0 then return end
    cam.Start2D()
        surface.SetDrawColor(0, 0, 0, math.floor(a * 255))
        surface.DrawRect(0, 0, ScrW(), ScrH())
    cam.End2D()
end, "Intro_Fade")

JailBreak.AddHook("PreDrawViewModel", function(self)
    if run then return true end
end, "Intro_NoViewModel")

-- Every HUD element (and so every HUDPaint: markers, damage numbers) is hidden behind the menu
JailBreak.AddHook("HUDShouldDraw", function(self, name)
    if run then return false end
end, "Intro_HideHUD")

-- Only the console and the game menu (Escape) work on the join menu: no chat, voice, scoreboard or game action.
-- (The server enforces the same rules on its side: see intro/sv_intro.lua. This part is only comfort.)
-- An editor preview keeps the chat and the scoreboard; Space stops it.
local ALLOWED = { toggleconsole = true, cancelselect = true }
local PREVIEW_ALLOWED = { messagemode = true, messagemode2 = true, ["+showscores"] = true, ["-showscores"] = true }
JailBreak.AddHook("PlayerBindPress", function(self, ply, bind, pressed)
    if not run then return end
    bind = string.lower(bind)
    if run.opts.preview and pressed and bind:find("+jump", 1, true) then
        IN:Stop()
        return true
    end
    if ALLOWED[bind] or (run.opts.preview and PREVIEW_ALLOWED[bind]) then return end
    return true
end, "Intro_Binds")

JailBreak.AddHook("ScoreboardShow", function(self)
    if run and run.opts.menu then return true end
end, "Intro_NoScoreboard")

JailBreak.AddHook("CreateMove", function(self, cmd)
    if not run then return end
    cmd:ClearMovement()
    cmd:ClearButtons()
end, "Intro_NoMove")

JailBreak.AddHook("OnScreenSizeChanged", function(self)
    if not run or not IsValid(panel) then return end
    panel:SetSize(ScrW(), ScrH())
end, "Intro_Resize")

-- Player counts on the menu
timer.Create("JailBreak:IntroPlayers", 2, 0, function()
    if run and run.opts.menu and ready and IsValid(panel) then JailBreak.UI:Push(panel, "players", TeamCounts()) end
end)

---------------------------------------------------------------------------
-- Join
---------------------------------------------------------------------------
local function OpenMenu(intro)
    if LocalPlayer():GetNW2Bool("jb_editing") then return end
    Send(OP_START) -- the server keeps me frozen, hidden and safe until "Jouer"
    IN:Play(IN:CompileAll(intro), {
        menu = true,
        loop = true,
        onPlay = function() Send(OP_END) end,
        onEnd = function(clicked) -- not after a Lua refresh or a stop by the server
            if not clicked then return end
            timer.Simple(0, function() -- we are inside CalcView here
                local ply = LocalPlayer()
                if JailBreak.OpenTeamMenu and not (JailBreak.OnDuty and JailBreak:OnDuty(ply)) then JailBreak:OpenTeamMenu() end
            end)
        end,
    })
end

net.Receive(IN.NET, function()
    local op = net.ReadUInt(3)
    if op == OP_DATA then
        local len = net.ReadUInt(32)
        local raw = util.Decompress(net.ReadData(len) or "")
        local intro = raw and util.JSONToTable(raw)
        OpenMenu(istable(intro) and intro or { shots = {} })
    elseif op == OP_STOP then
        if run and not run.opts.preview then IN:Stop(true) end
    end
end)

JailBreak.AddHook("InitPostEntity", function(self)
    timer.Simple(0.5, function() Send(OP_REQUEST) end)
end, "Intro_Request")

---------------------------------------------------------------------------
-- Preview from the map edit mode (working copy, nothing saved)
---------------------------------------------------------------------------
function IN:Preview(shots, onEnd)
    local paths = {}
    for _, shot in ipairs(shots or {}) do
        local path = self:Compile(shot)
        if path then paths[#paths + 1] = path end
    end
    if #paths == 0 then return false end
    Send(OP_PREVIEW) -- the server adds the shots to my PVS
    return self:Play(paths, { preview = true, onEnd = function()
        Send(OP_PREVIEW_END)
        if onEnd then onEnd() end
    end })
end


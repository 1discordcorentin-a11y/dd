-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/moderation/cl_duty.lua
-- Staff duty mode, client side: the page (status bar, tickets, context menu), the mouse and the keys.
-- What is drawn in the world (labels, chams, watching) is in cl_duty_esp.lua.
-- On the client cl_ files load before sh_ files: sh_duty.lua is only read inside functions.
JailBreak.UI:CloseMenus() -- Lua refresh: close cleanly before this file forgets its panel (!lib/cl_ui.lua)

-- Kept in a table that survives a Lua refresh
JailBreak.DutyC = JailBreak.DutyC or { on = false, tickets = {}, waiting = 0, far = {}, lines = {} }
local D = JailBreak.DutyC
D.cursor, D.menu, D.frozen, D.held, D.typing = false, nil, nil, false, false
if D.clicker then gui.EnableScreenClicker(false) D.clicker = nil end -- left by the version that worked off duty

local mouseVar = CreateClientConVar("jb_mouse_key", "c", true, false, "Touche a maintenir pour sortir la souris (staff)")
local keyVar = CreateClientConVar("jb_chams_key", "b", true, false, "Touche pour afficher ou cacher les chams en service")
local chamsVar = CreateClientConVar("jb_chams", "1", true, false, "Chams en service (1 / 0)")

local panel, ready = nil, false

local function Push(event, data)
    if ready and IsValid(panel) then JailBreak.UI:Push(panel, event, data) end
end

local function Request(data)
    net.Start("JailBreak:Admin_Request")
    net.WriteString(util.TableToJSON(data))
    net.SendToServer()
end

local function Player_(uid)
    uid = tonumber(uid) or 0
    if uid <= 0 then return end
    local p = Player(uid)
    if IsValid(p) then return p end
end

---------------------------------------------------------------------------
-- Mouse
---------------------------------------------------------------------------
-- While the mouse is out, the labels stop following the players (user 2026-12-21: nothing must move under the
-- mouse): cl_duty_esp.lua keeps the screen position each label had when the mouse came out.
local function SetCursor(on)
    if D.cursor == on then return end
    D.cursor = on
    D.frozen = on and {} or nil
    if not on then D.typing = false end
    if IsValid(panel) then
        if on then panel:MakePopup() end -- above the chat and the HUD only while it is used
        panel:SetMouseInputEnabled(on)
        panel:SetKeyboardInputEnabled(false)
    end
    Push("cursor", { on = on })
end

function JailBreak:DutyCloseMenu()
    D.menu = nil
    Push("menuclose")
end

-- Opens the context menu of a player. x, y: fractions of the screen. It never moves afterwards.
function JailBreak:DutyOpenMenu(ply, x, y)
    if not IsValid(ply) then return end
    SetCursor(true)
    D.menu = ply:UserID()
    Push("menuopen", { uid = D.menu, n = ply:Nick(), role = self:TeamThemeKey(ply:Team()), x = x, y = y })
    Request({ what = "dutyinfo", uid = D.menu })
    surface.PlaySound("buttons/lightswitch2.wav")
end

---------------------------------------------------------------------------
-- Page
---------------------------------------------------------------------------
local function State()
    local s = table.Copy(D.state or {})
    s.on = D.on
    s.chams = chamsVar:GetBool()
    s.key = string.upper(keyVar:GetString())
    if s.since then s.since = s.since + math.floor(RealTime() - (D.stateAt or RealTime())) end -- pushed again later
    return s
end

local function PushAll()
    Push("duty", State())
    local list, late = table.Copy(D.tickets), math.floor(RealTime() - (D.ticketsAt or RealTime()))
    for _, t in ipairs(list) do t.age = (t.age or 0) + late end
    Push("tickets", { on = D.on, list = list, count = D.waiting })
    Push("cursor", { on = D.cursor })
end

-- Menu closed: the mouse only stays if C is still held
local function AfterMenu()
    if not D.held then SetCursor(false) end
end

-- What the page may ask. Everything is checked again by the server.
local LOCAL = {}
LOCAL.pick = function(a) -- click outside the panels: the player under the mouse, if any
    if not D.on then return end
    local x, y = (tonumber(a.x) or 0) * ScrW(), (tonumber(a.y) or 0) * ScrH()
    local ply = JailBreak:DutyPlayerAt(x, y)
    if ply then
        JailBreak:DutyOpenMenu(ply, a.x, a.y)
    elseif D.menu then
        JailBreak:DutyCloseMenu()
        AfterMenu()
    else
        SetCursor(false)
    end
end
LOCAL.open = function(a) JailBreak:DutyOpenMenu(Player_(a.uid), a.x, a.y) end
LOCAL.menuclosed = function() D.menu = nil AfterMenu() end
LOCAL.cursoroff = function() JailBreak:DutyCloseMenu() SetCursor(false) end
LOCAL.keyboard = function(a)
    D.typing = a.on == true and D.cursor
    if IsValid(panel) then panel:SetKeyboardInputEnabled(D.typing) end
end
LOCAL.chams = function() RunConsoleCommand("jb_chams", chamsVar:GetBool() and "0" or "1") end
LOCAL.copy = function(a) SetClipboardText(string.sub(tostring(a.text or ""), 1, 200)) end
LOCAL.profile = function(a) local p = Player_(a.uid) if p then p:ShowProfile() end end

local REMOTE = { act = true, dutyinfo = true, dutywatch = true, dutycloak = true, dutyfly = true, dutyphys = true }

local function Close()
    if IsValid(panel) then panel:Remove() end
    panel, ready = nil, false
end

local function Create()
    SetCursor(false) -- the new page starts without the mouse
    D.held = false
    Close()
    panel = vgui.Create("DHTML")
    JailBreak.UI:Track("duty", panel, function() D.cursor, D.menu, D.frozen, D.held, D.typing = false, nil, nil, false, false end)
    panel:SetPos(0, 0)
    panel:SetSize(ScrW(), ScrH())
    panel:SetAllowLua(false)
    panel:SetMouseInputEnabled(false)
    panel:SetKeyboardInputEnabled(false)
    D.cursor, D.frozen = false, nil
    panel.OnDocumentReady = function(s)
        s:AddFunction("jb", "req", function(json)
            local a = util.JSONToTable(tostring(json or "{}"))
            if not istable(a) then return end
            if LOCAL[a.what] then LOCAL[a.what](a) elseif REMOTE[a.what] then Request(a) end
        end)
        ready = true
        PushAll()
    end
    local m = JailBreak.DutyMarkup
    panel:SetHTML(JailBreak.UI:Document(m.body, m.css, m.js))
end

-- The page only exists on duty, or while tickets are waiting (small reminder for the staff who plays)
local function Refresh()
    local want = D.on or D.waiting > 0
    if want and not IsValid(panel) then Create()
    elseif not want and IsValid(panel) then Close()
    else PushAll() end
end

JailBreak.AddHook("OnScreenSizeChanged", function() if IsValid(panel) then Create() end end, "Duty_Resize")

-- Lua refresh: this file has forgotten its panel, ask the server where we are
if IsValid(LocalPlayer()) then
    timer.Create("JailBreak:Duty_Rebuild", 0.5, 1, function() Request({ what = "dutystate" }) end)
end

---------------------------------------------------------------------------
-- From the server
---------------------------------------------------------------------------
local IN = {}

IN.duty = function(d)
    local was = D.on
    D.on = d.on == true
    D.state, D.stateAt = d, RealTime()
    D.watch = D.on and (tonumber(d.watch) or 0) > 0 and d.watch or nil
    if not D.watch then D.third = false end
    if was and not D.on then
        D.menu, D.far, D.lines, D.tickets = nil, {}, {}, {}
        SetCursor(false)
    end
    if was ~= D.on then surface.PlaySound(D.on and "buttons/button9.wav" or "buttons/button19.wav") end
    Refresh()
end

IN.tickets = function(d)
    D.tickets = istable(d.list) and d.list or {}
    D.ticketsAt = RealTime()
    D.waiting = tonumber(d.count) or 0
    D.reported = {} -- userid -> reason, for the labels
    for _, t in ipairs(D.tickets) do if (t.uid or 0) > 0 and not t.help then D.reported[t.uid] = t.reason end end
    Refresh()
end

IN.ticketnew = function(d)
    surface.PlaySound("buttons/blip1.wav")
    Push("ticketnew", d)
end

IN.info = function(d) if D.menu == d.uid then Push("info", d) end end
IN.gone = function(d) if D.menu == d.uid then Push("gone", d) end end
IN.toast = function(d) Push("toast", d) end

IN.tk = function(d)
    if not D.on then return end
    D.lines[#D.lines + 1] = { a = Vector(d.ap[1], d.ap[2], d.ap[3]), v = Vector(d.vp[1], d.vp[2], d.vp[3]),
        an = d.an, vn = d.vn, till = RealTime() + JailBreak.DutyConfig.alertLife }
    surface.PlaySound("buttons/button17.wav")
    Push("tk", d)
end

net.Receive("JailBreak:Duty", function()
    local raw = util.Decompress(net.ReadData(net.ReadUInt(16)) or "")
    local msg = raw and util.JSONToTable(raw)
    if istable(msg) and IN[msg.kind] then IN[msg.kind](istable(msg.data) and msg.data or {}) end
end)

---------------------------------------------------------------------------
-- Keys on duty: C held = mouse, left click = menu of the aimed player, E = repair the aimed obstacle, B = chams, V = noclip, 1 = hands, 2 = physgun
---------------------------------------------------------------------------
local function Active()
    return D.on and IsValid(LocalPlayer()) and not LocalPlayer():GetNW2Bool("jb_editing")
end
JailBreak.DutyActive = Active

local function Holding() return JailBreak:DutyPhysgun(LocalPlayer()) end

local nextSwitch = 0
local function TakePhysgun(on)
    if RealTime() < nextSwitch or Holding() == on then return end
    nextSwitch = RealTime() + 0.15
    Request({ what = "dutyphys", on = on })
end

JailBreak.AddHook("PlayerBindPress", function(self, ply, bind, pressed)
    if not pressed or not Active() then return end
    bind = string.lower(bind)
    if string.find(bind, "+menu_context", 1, true) then return true end -- read in Think below
    if string.find(bind, "noclip", 1, true) then
        Request({ what = "dutyfly" })
        return true
    end
    if D.cursor then
        if string.find(bind, "+attack", 1, true) then return true end
        return
    end

    if string.find(bind, "+use", 1, true) then
        if not D.watch then Request({ what = "act", a = "duty_repair" }) end
        return true
    end

    local physgun = Holding()
    if string.find(bind, "+attack2", 1, true) then
        if D.watch then D.third = not D.third return true end -- his eyes / behind him
        if physgun then return end -- freeze the held player
        return true
    end
    if string.find(bind, "+attack", 1, true) then
        if physgun and not D.watch then return end -- the physgun grabs, no menu
        local target = D.watch and Player_(D.watch) or D.aim
        if IsValid(target) then self:DutyOpenMenu(target, 0.5, 0.5) end
        return true
    end
    if D.watch and string.find(bind, "+jump", 1, true) then
        Request({ what = "dutywatch", uid = 0 })
        return true
    end

    -- Two "weapons" only: hands and physgun
    if bind == "invnext" or bind == "invprev" then
        if physgun and ply:KeyDown(IN_ATTACK) then return end -- the wheel moves the held player closer or further
        TakePhysgun(not physgun)
        return true
    end
    if string.match(bind, "^slot%d+$") then
        if bind == "slot1" then TakePhysgun(false) elseif bind == "slot2" then TakePhysgun(true) end
        return true
    end
    if string.find(bind, "impulse 100", 1, true) then return true end
end, "Duty_Binds")

-- Somebody is typing: a key is a letter, not a command
local function Typing()
    if D.typing or LocalPlayer():IsTyping() then return true end
    local focus = vgui.GetKeyboardFocus()
    if not IsValid(focus) then return false end
    return not (IsValid(panel) and (focus == panel or focus:HasParent(panel)))
end

hook.Add("PlayerButtonDown", "JailBreak:Duty_ChamsKey", function(ply, btn)
    if not IsFirstTimePredicted() or ply ~= LocalPlayer() or not Active() then return end
    if btn ~= input.GetKeyCode(keyVar:GetString()) then return end
    if gui.IsGameUIVisible() or Typing() then return end
    LOCAL.chams()
end)
cvars.AddChangeCallback("jb_chams", function() timer.Simple(0, function() Push("duty", State()) end) end, "JailBreak:Duty")

-- C held = mouse, only for an admin ON DUTY (user 2026-12-22). Off duty C does nothing here: it stays free for ArcCW.
-- The keyboard is read directly, like JB Edit does: waiting for
-- the "+menu_context" command does nothing for a player whose C key is not bound to it.
-- Released: the mouse goes away, except while the menu of a player is open.
local function MouseKeyDown()
    local code = input.GetKeyCode(mouseVar:GetString())
    if code and code > 0 and input.IsKeyDown(code) then return true end
    local bind = input.LookupBinding("+menu_context")
    code = bind and input.GetKeyCode(bind)
    return code ~= nil and code > 0 and input.IsKeyDown(code)
end

-- D.on only comes from the server, which checks the jb_duty permission
local function MouseAllowed()
    return Active() and not (JailBreak.Intro ~= nil and JailBreak.Intro.Active == true)
end

local wasDown = false
JailBreak.AddHook("Think", function(self)
    if not IsValid(LocalPlayer()) then return end
    if IsValid(panel) then
        -- under JB Edit and the join menu this page would be in the way
        local show = not LocalPlayer():GetNW2Bool("jb_editing") and not (self.Intro ~= nil and self.Intro.Active == true)
        if panel:IsVisible() ~= show then
            if not show then D.held = false SetCursor(false) end
            panel:SetVisible(show)
        end
    end

    local down = MouseKeyDown() and not gui.IsGameUIVisible()
    if down and not wasDown and not Typing() and MouseAllowed() then
        if D.menu then
            self:DutyCloseMenu()
            SetCursor(false)
        else
            D.held = true
            SetCursor(true)
        end
    elseif not down and D.held then
        D.held = false
        if not D.menu then SetCursor(false) end
    end
    wasDown = down
end, "Duty_Mouse")

JailBreak.AddHook("OnPauseMenuShow", function(self)
    if not D.cursor then return end
    if D.menu then self:DutyCloseMenu() else SetCursor(false) end
    return false
end, "Duty_Escape")

-- Live numbers of the open menu and of the watched player
timer.Create("JailBreak:Duty_Live", 0.25, 0, function()
    -- Waiting tickets while he plays: the pill sits above the quest tracker, which moves down a little
    local shift = not D.on and D.waiting > 0 and IsValid(panel)
    local gen = JailBreak.HUDGeneration or 0
    if (shift ~= D.shift or gen ~= D.shiftGen) and JailBreak.HUDEmit then
        D.shift, D.shiftGen = shift, gen
        JailBreak:HUDEmit("qshift", { on = shift })
    end
    if not D.on or not ready then return end
    for _, k in ipairs({ "menu", "watch" }) do
        local p = Player_(D[k])
        if p then
            local s = JailBreak:DutyStateOf(p)
            local wep = not p:IsDormant() and p:GetActiveWeapon() or nil
            Push("live", { on = k, uid = p:UserID(), n = p:Nick(), hp = s.hp, ar = s.ar, alive = s.alive, role = s.role, dist = s.dist,
                w = IsValid(wep) and language.GetPhrase(((wep:GetPrintName() or ""):gsub("^#", ""))) or "" })
        elseif k == "menu" and D.menu then
            Push("gone", { uid = D.menu })
        end
    end
end)

-- The default death notices are drawn where the tickets are
JailBreak.AddHook("DrawDeathNotice", function() if Active() then return true end end, "Duty_NoDeathNotice")

-- Second safety for the physgun beam of an invisible admin (sv_duty_physgun.lua hides it on the server)
JailBreak.AddHook("DrawPhysgunBeam", function(self, ply)
    if ply ~= LocalPlayer() and (ply:IsDormant() or ply:GetNoDraw()) then return false end
end, "Duty_NoBeam")


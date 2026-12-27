-- oink.industries
-- lua source: addons/lovelyhud_3815969643/lua/lovelyhud/cl_adminmenu.lua
--[[
    lovelyHud – Admin menu

    The admin mod's player actions in the look of the HUD. Every button runs the admin
    mod's own command, so its permissions, immunity and logs keep working as before.
    Works with SAM, ULX, sAdmin, Lyn and FAdmin (comes with DarkRP). Whatever the server's
    admin mod can't do, FAdmin does on DarkRP (spectate, job changes, …) if it allows it.
    Opens from the scoreboard, or with "lovelyhud_admin" in the console.
]]

local D = LovelyHud.Draw
local S = D.S
local K = LovelyHud.Kit
local L = LovelyHud.L

local DANGER, WHITE, BLACK = K.DANGER, K.WHITE, K.BLACK
local Approach, Tint, Mix, Flow, ThinScrollbar, Avatar = K.Approach, K.Tint, K.Mix, K.Flow, K.ThinScrollbar, K.Avatar
local PING_GOOD, PING_OK, PING_BAD = Color(90, 210, 120), Color(240, 190, 70), Color(240, 80, 80)

local window -- the open menu

------------------------------------------------------------------------
-- What the menu offers
------------------------------------------------------------------------

-- Sections in the order they show up (titles and labels below are translated where they're shown)
local SECTIONS = {
    { title = "Teleport",   ids = { "go", "bring", "aim", "back", "spectate" } },
    { title = "Player",     ids = { "freeze", "jail", "god", "cloak", "ignite", "strip", "slap", "slay", "health", "armor", "job" } },
    { title = "Moderation", ids = { "chatmute", "voicemute", "kick", "ban", "rank" } },
}

-- others = not offered for yourself, undo = label of the way back, sheet = asks for more first.
-- Each tile shows the icon named like its action (materials/lovelyhud), or `icon`.
local ACTIONS = {
    go        = { label = "Go to", others = true },
    bring     = { label = "Bring", others = true },
    aim       = { label = "To crosshair" },
    back      = { label = "Return", icon = "undo" },
    spectate  = { label = "Spectate", others = true },
    freeze    = { label = "Freeze", undo = "Unfreeze" },
    jail      = { label = "Jail", undo = "Unjail" },
    god       = { label = "God mode", undo = "Remove god" },
    cloak     = { label = "Cloak", undo = "Uncloak" },
    ignite    = { label = "Ignite", undo = "Extinguish" },
    strip     = { label = "Strip weapons" },
    slap      = { label = "Slap" },
    slay      = { label = "Slay" },
    health    = { label = "Set health", sheet = "amount" },
    armor     = { label = "Set armor", sheet = "amount" },
    job       = { label = "Change job", sheet = "job" },
    chatmute  = { label = "Mute chat", undo = "Unmute chat" },
    voicemute = { label = "Mute voice", undo = "Unmute voice" },
    kick      = { label = "Kick", sheet = "kick", danger = true, others = true },
    ban       = { label = "Ban", sheet = "ban", danger = true, others = true },
    rank      = { label = "Set rank", sheet = "rank" },
}

-- How long a jail, freeze or mute lasts (seconds, 0 = until it's undone)
local TIMES = { { 0, "Until undone" }, { 60, "1 minute" }, { 300, "5 minutes" }, { 600, "10 minutes" }, { 1800, "30 minutes" } }

-- Ban lengths (minutes, 0 = permanent)
local BAN_TIMES = { { 60, "1 hour" }, { 1440, "1 day" }, { 10080, "1 week" }, { 43200, "30 days" }, { 0, "Permanent" } }

local AMOUNTS = { health = { 1, 25, 50, 100, 200 }, armor = { 0, 25, 50, 100, 200 } }

------------------------------------------------------------------------
-- Admin mods: who may do what, and the command for it
------------------------------------------------------------------------

local function FAdminRun(...)
    RunConsoleCommand("_FAdmin", ...)
end

-- anyone = FAdmin checks this privilege without looking at the target
local function FAdminCan(privilege, anyone)
    return function(ply)
        return FAdmin.Access.PlayerHasPrivilege(LocalPlayer(), privilege, not anyone and ply or nil) == true
    end
end

local function FAdminCommand(privilege, command, anyone)
    return {
        can = FAdminCan(privilege, anyone),
        run = function(ply) FAdminRun(command, ply:UserID()) end,
    }
end

-- Something that is on or off (FAdmin tells the client which). timed = it can last a while.
local function FAdminToggle(privilege, flag, on, off, timed, anyone)
    return {
        can = FAdminCan(privilege, anyone),
        state = function(ply) return ply:FAdmin_GetGlobal(flag) == true end,
        run = function(ply, seconds)
            if timed then FAdminRun(on, ply:UserID(), seconds or 0) else FAdminRun(on, ply:UserID()) end
        end,
        undo = function(ply) FAdminRun(off, ply:UserID()) end,
        timed = timed,
    }
end

-- DarkRP's spectate (FAdmin's spectate button) asks CAMI for permission
local function CanSpectate()
    if not FSpectate or not CAMI then return false end
    local allowed = false
    CAMI.PlayerHasAccess(LocalPlayer(), "FSpectate", function(yes) allowed = yes end)
    return allowed == true
end

-- FAdmin reads these words as steps of its own kick window, not as a reason
local KICK_STEPS = { start = true, cancel = true, update = true, execute = true }

local function FAdminGroups()
    local groups = {}
    for name, info in pairs(FAdmin.Access.Groups or {}) do
        groups[#groups + 1] = { name = name, level = tonumber(info.ADMIN) or 0 }
    end
    table.sort(groups, function(a, b)
        if a.level ~= b.level then return a.level > b.level end
        return a.name < b.name
    end)
    for i, group in ipairs(groups) do groups[i] = group.name end
    return groups
end

local FADMIN = {
    name = "FAdmin",
    actions = {
        go        = FAdminCommand("Teleport", "goto", true),
        bring     = FAdminCommand("Teleport", "bring", true),
        aim       = FAdminCommand("Teleport", "teleport", true),
        spectate  = { can = CanSpectate, run = function(ply) RunConsoleCommand("FSpectate", ply:UserID()) end },
        freeze    = FAdminToggle("Freeze", "FAdmin_frozen", "freeze", "unfreeze", true),
        jail      = {
            can = FAdminCan("Jail"),
            state = function(ply) return ply:FAdmin_GetGlobal("fadmin_jailed") == true end,
            run = function(ply, seconds) FAdminRun("jail", ply:UserID(), 2, seconds or 0) end, -- 2 = the normal sized jail
            undo = function(ply) FAdminRun("unjail", ply:UserID()) end,
            timed = true,
        },
        god       = FAdminToggle("God", "FAdmin_godded", "god", "ungod", false, true),
        cloak     = FAdminToggle("Cloak", "FAdmin_cloaked", "cloak", "uncloak"),
        ignite    = FAdminToggle("Ignite", "FAdmin_ignited", "ignite", "unignite"),
        strip     = FAdminCommand("StripWeapons", "stripweapons"),
        slap      = FAdminCommand("Slap", "slap"),
        slay      = FAdminCommand("Slay", "slay"),
        health    = { can = FAdminCan("SetHealth"), run = function(ply, amount) FAdminRun("sethealth", ply:UserID(), amount) end },
        job       = {
            can = function(ply) return DarkRP ~= nil and FAdminCan("SetTeam")(ply) end,
            run = function(ply, index) FAdminRun("setteam", ply:UserID(), index) end,
        },
        chatmute  = FAdminToggle("Chatmute", "FAdmin_chatmuted", "chatmute", "unchatmute", true),
        voicemute = FAdminToggle("Voicemute", "FAdmin_voicemuted", "voicemute", "unvoicemute", true),
        kick      = {
            can = FAdminCan("Kick"),
            run = function(ply, reason)
                if KICK_STEPS[string.lower(reason)] then reason = reason .. "." end
                FAdminRun("kick", ply:UserID(), reason)
            end,
        },
        ban       = { can = FAdminCan("Ban"), run = function(ply, minutes, reason) FAdminRun("ban", ply:UserID(), minutes, reason) end },
        rank      = {
            can = function() return FAdmin.Access.PlayerHasPrivilege(LocalPlayer(), "SetAccess") == true or LocalPlayer():IsSuperAdmin() end,
            run = function(ply, group) FAdminRun("setaccess", ply:UserID(), group) end,
            groups = FAdminGroups,
        },
    },
}

-- ULX: "$" + UserID targets exactly that player, whatever their name is
local function ULXTarget(ply)
    return "$" .. ply:UserID()
end

local function ULXCan(command)
    return function() return ULib.ucl.query(LocalPlayer(), "ulx " .. command, true) == true end
end

local function ULXRun(command)
    return function(ply, ...) RunConsoleCommand("ulx", command, ULXTarget(ply), ...) end
end

local function ULXCommand(command)
    return { can = ULXCan(command), run = ULXRun(command) }
end

-- ULX doesn't tell the client whether someone is frozen etc., so these get a button each way
local function ULXPair(on, off, timed)
    return { can = ULXCan(on), run = ULXRun(on), undo = ULXRun(off), timed = timed }
end

local function ULXGroups()
    local groups = {}
    for name in pairs(ULib.ucl.groups or {}) do groups[#groups + 1] = name end
    table.sort(groups)
    return groups
end

local ULX = {
    name = "ULX",
    menu = function() RunConsoleCommand("ulx", "menu") end,
    actions = {
        go        = ULXCommand("goto"),
        bring     = ULXCommand("bring"),
        aim       = ULXCommand("teleport"),
        back      = ULXCommand("return"),
        spectate  = ULXCommand("spectate"),
        freeze    = ULXPair("freeze", "unfreeze"),
        jail      = ULXPair("jail", "unjail", true),
        god       = ULXPair("god", "ungod"),
        cloak     = ULXPair("cloak", "uncloak"),
        ignite    = ULXPair("ignite", "unignite"),
        strip     = ULXCommand("strip"),
        slap      = ULXCommand("slap"),
        slay      = ULXCommand("slay"),
        health    = ULXCommand("hp"),
        armor     = ULXCommand("armor"),
        chatmute  = ULXPair("mute", "unmute"),
        voicemute = ULXPair("gag", "ungag"),
        kick      = ULXCommand("kick"),
        ban       = ULXCommand("ban"),
        rank      = { can = ULXCan("adduser"), run = ULXRun("adduser"), groups = ULXGroups },
    },
}

-- Sends commands one after another, at most one per cooldown (the rest wait their turn)
local function Queue(cooldown, send)
    local free = 0
    return function(...)
        local now = SysTime()
        if now >= free then
            free = now + cooldown
            send(...)
            return
        end
        local args, n = { ... }, select("#", ...)
        timer.Simple(free - now, function() send(unpack(args, 1, n)) end)
        free = free + cooldown
    end
end

-- SAM ignores commands that come quicker than every 0.7 seconds. Players are targeted with
-- "#" + entity index, every command has a permission of the same name, lengths are in minutes.
local samSend = Queue(0.7, function(...) RunConsoleCommand("sam", ...) end)

local function SAMTarget(ply)
    return "#" .. ply:EntIndex()
end

local function SAMCan(permission)
    return function() return LocalPlayer():HasPermission(permission) == true end
end

local function SAMCommand(command)
    return {
        can = SAMCan(command),
        run = function(ply, ...) samSend(command, SAMTarget(ply), ...) end,
    }
end

-- SAM doesn't tell the client whether someone is frozen etc., so these get a button each way
local function SAMPair(on, off, timed)
    return {
        can = SAMCan(on),
        run = function(ply, seconds)
            if timed then samSend(on, SAMTarget(ply), math.ceil((seconds or 0) / 60)) else samSend(on, SAMTarget(ply)) end
        end,
        undo = function(ply) samSend(off, SAMTarget(ply)) end,
        timed = timed,
    }
end

local function SAMRanks()
    local ranks = {}
    for name in pairs(sam.ranks.get_ranks()) do ranks[#ranks + 1] = name end
    table.sort(ranks)
    return ranks
end

local SAM = {
    name = "SAM",
    menu = function() RunConsoleCommand("sam", "menu") end,
    actions = {
        go        = SAMCommand("goto"),
        bring     = SAMCommand("bring"),
        back      = SAMCommand("return"),
        freeze    = SAMPair("freeze", "unfreeze"),
        jail      = SAMPair("jail", "unjail", true),
        god       = SAMPair("god", "ungod"),
        cloak     = SAMPair("cloak", "uncloak"),
        ignite    = SAMPair("ignite", "unignite"),
        strip     = SAMCommand("strip"),
        slap      = SAMCommand("slap"),
        slay      = SAMCommand("slay"),
        health    = SAMCommand("hp"),
        armor     = SAMCommand("armor"),
        chatmute  = SAMPair("mute", "unmute", true),
        voicemute = SAMPair("gag", "ungag", true),
        kick      = SAMCommand("kick"),
        ban       = SAMCommand("ban"),
        rank      = { can = SAMCan("setrank"), run = function(ply, rank) samSend("setrank", SAMTarget(ply), rank) end, groups = SAMRanks },
    },
}

-- sAdmin and Lyn: only the commands that are known for sure, FAdmin fills in the rest on DarkRP.
-- Both target players by SteamID64 and take ban lengths in seconds.
local function SAdminCan(permission)
    return function() return sAdmin.hasPermission(LocalPlayer(), permission) == true end
end

local function SAdminCommand(command)
    return { can = SAdminCan(command), run = function(ply, ...) RunConsoleCommand("sa", command, ply:SteamID64(), ...) end }
end

local SADMIN = {
    name = "sAdmin",
    actions = {
        go     = SAdminCommand("goto"),
        bring  = SAdminCommand("bring"),
        back   = SAdminCommand("return"),
        freeze = {
            can = SAdminCan("freeze"),
            run = function(ply) RunConsoleCommand("sa", "freeze", ply:SteamID64()) end,
            undo = function(ply) RunConsoleCommand("sa", "unfreeze", ply:SteamID64()) end,
        },
        kick   = SAdminCommand("kick"),
        ban    = {
            can = SAdminCan("banid"),
            run = function(ply, minutes, reason) RunConsoleCommand("sa", "banid", ply:SteamID64(), minutes * 60, reason) end,
        },
    },
}

local function LynCan(permission)
    return function() return LocalPlayer():HasPermission(permission) == true end
end

local function LynCommand(command)
    return { can = LynCan(command), run = function(ply, ...) Lyn.Command.Execute(command, ply, ...) end }
end

local LYN = {
    name = "Lyn",
    actions = {
        go     = LynCommand("goto"),
        bring  = LynCommand("bring"),
        back   = LynCommand("return"),
        freeze = {
            can = LynCan("freeze"),
            run = function(ply) Lyn.Command.Execute("freeze", ply) end,
            undo = function(ply) Lyn.Command.Execute("unfreeze", ply) end,
        },
        kick   = LynCommand("kick"),
        ban    = {
            can = LynCan("banid"),
            run = function(ply, minutes, reason) Lyn.Command.Execute("banid", ply:SteamID64(), minutes * 60, reason) end,
        },
    },
}

-- The server's admin mod. FAdmin comes last: DarkRP always has it, even next to another one.
local function Backend()
    if sam and sam.ranks then return SAM end
    if sAdmin and sAdmin.hasPermission then return SADMIN end
    if Lyn and Lyn.Command then return LYN end
    if ulx and ULib and ULib.ucl then return ULX end
    if FAdmin and FAdmin.Access and FAdmin.Access.PlayerHasPrivilege then return FADMIN end
end

-- How the admin mod does this action. What it can't do, FAdmin does on DarkRP (if it allows it).
local function Resolve(backend, id)
    local action = backend.actions[id]
    if not action and backend ~= FADMIN and FAdmin and FAdmin.Access then action = FADMIN.actions[id] end
    return action
end

-- Admin mods differ between versions, so a failing check just hides the button
local function Allowed(action, ply)
    local ok, yes = pcall(action.can, ply)
    return ok and yes == true
end

local function IsOn(action, ply)
    if not action.state then return false end
    local ok, on = pcall(action.state, ply)
    return ok and on == true
end

------------------------------------------------------------------------
-- Small helpers
------------------------------------------------------------------------

local function PingColor(ping)
    return ping < 80 and PING_GOOD or ping < 150 and PING_OK or PING_BAD
end

local function Capitalize(text)
    return (string.gsub(text, "^%l", string.upper))
end

-- Reasons end up in a console command: no quotes, semicolons or line breaks
local function Clean(text)
    return string.Trim((string.gsub(text or "", "[\";\r\n]", "")))
end

-- Shows the new state on a switch right away. The admin mod confirms it a moment later (or it flips back).
local function Expect(tile, on)
    tile.expect, tile.expectUntil = on, RealTime() + 2
end

-- What the admin mod currently does to a player, for the note in the list
local function Status(ply, darkrp)
    if ply.FAdmin_GetGlobal then
        if ply:FAdmin_GetGlobal("fadmin_jailed") then return L"Jailed" end
        if ply:FAdmin_GetGlobal("FAdmin_frozen") then return L"Frozen" end
        if ply:FAdmin_GetGlobal("FAdmin_chatmuted") or ply:FAdmin_GetGlobal("FAdmin_voicemuted") then return L"Muted" end
    end
    if darkrp and ply.getDarkRPVar then
        if ply:getDarkRPVar("Arrested") then return L"Arrested" end
        if ply:getDarkRPVar("wanted") then return L"Wanted" end
    end
end

local function Job(ply)
    return tostring(ply.getDarkRPVar and ply:getDarkRPVar("job") or team.GetName(ply:Team()))
end

------------------------------------------------------------------------
-- The window
------------------------------------------------------------------------

local function Build(backend, target)
    local p = K.Palette()
    local c, solid, raised, line, marked, switchOff = p.c, p.solid, p.raised, p.line, p.marked, p.switchOff
    local darkrp = LovelyHud.Gamemode() == "darkrp"

    local W, H = math.min(S(1040), ScrW() - S(40)), math.min(S(660), ScrH() - S(40))
    local pad, headH, leftW = S(K.PAD), S(K.HEAD), S(270)
    local rowH, tileH, gap, columns = S(50), S(38), S(8), 4
    local detailX = pad + leftW + S(34)
    local detailW, detailH = W - detailX - pad, H - headH - pad

    local rows, selectedPly, query = {}, nil, ""
    local content, portrait, sheet, dim
    local RefreshList, Filter, Select, ShowPlayer, OpenSheet, CloseSheet, Use

    local nextRefresh = 0
    local frame = K.Window(p, {
        w = W, h = H,
        title = L"Admin menu",
        subtitle = function()
            local count = player.GetCount()
            return L(count == 1 and "{1}  ·  {2} player online" or "{1}  ·  {2} players online", backend.name, count)
        end,
        -- line between the player list and the player page
        paint = function(_, h)
            surface.SetDrawColor(line)
            surface.DrawRect(pad + leftW + S(17), headH, 1, h - headH - pad)
        end,
        -- the list follows who joins and leaves
        think = function()
            if RealTime() < nextRefresh then return end
            nextRefresh = RealTime() + 1
            RefreshList()
        end,
    })
    window = frame

    --------------------------------------------------------------------
    -- Controls in the colors of this window

    local function Field(parent, hint) return K.Field(p, parent, hint) end
    local function Link(parent, text, onClick) return K.Link(p, parent, text, onClick) end
    local function Chip(parent, text, opts) return K.Chip(p, parent, text, opts) end
    local function Button(parent, text, danger, onClick) return K.Button(p, parent, text, danger and "danger", onClick) end
    local function CloseButton(parent, size, onClick) return K.CloseButton(p, parent, size, onClick) end

    --------------------------------------------------------------------
    -- Right half: the selected player

    local detail = vgui.Create("EditablePanel", frame)
    detail:SetPos(detailX, headH)
    detail:SetSize(detailW, detailH)
    detail.Paint = function(_, w, h)
        if IsValid(content) then return end
        D.Icon(D.Mat.Heart, w / 2, h / 2 - S(28), S(44), c.TextDim, 60)
        local text = selectedPly and L"This player left the server" or L"Pick a player on the left"
        D.Text(text, "LovelyHud_Value", w / 2, h / 2 + S(6), c.TextDim, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end
    detail.Think = function()
        if selectedPly ~= nil and not IsValid(selectedPly) and IsValid(content) then ShowPlayer(nil) end
    end

    --------------------------------------------------------------------
    -- Sheets: slide up from the bottom when an action needs more (a reason, a time, …)

    CloseSheet = function(instant)
        if not IsValid(sheet) then return end
        if instant then
            sheet:Remove()
            if IsValid(dim) then dim:Remove() end
            sheet, dim = nil, nil
        else
            sheet.closing = true
        end
    end

    -- build(panel, x, y, w) places the controls and returns the y below them
    OpenSheet = function(title, name, build)
        CloseSheet(true)

        local shade = vgui.Create("EditablePanel", detail)
        shade:SetSize(detailW, detailH)
        shade:SetZPos(20)
        shade:SetMouseInputEnabled(true)
        shade.OnMousePressed = function() CloseSheet() end

        local panel = vgui.Create("EditablePanel", detail)
        panel:SetZPos(21)
        panel:SetWide(detailW)
        panel.anim = 0

        local x = S(22)
        local bottom = build(panel, x, S(20) + D.FontHeight("LovelyHud_Title") + S(16), detailW - x * 2)
        local h = bottom + S(22)
        panel:SetTall(h)
        panel:SetPos(0, detailH)

        local close = CloseButton(panel, S(34), function() CloseSheet() end)
        close:SetPos(detailW - S(12) - close:GetWide(), S(12))

        shade.Paint = function(_, w, hh)
            D.RoundedBox(S(12), 0, 0, w, hh, Tint(BLACK, 120 * panel.anim))
        end

        panel.Think = function(self)
            self.anim = Approach(self.anim, self.closing and 0 or 1, self.closing and 16 or 12)
            self:SetPos(0, math.Round(detailH - h * self.anim))
            if self.closing and self.anim < 0.03 then
                self:Remove()
                shade:Remove()
                if sheet == self then sheet, dim = nil, nil end
            end
        end

        panel.Paint = function(_, w, hh)
            D.RoundedBox(S(16), 0, 0, w, hh, raised)
            local titleW = D.Text(title, "LovelyHud_Title", x, S(20), c.Text)
            if name then
                local nameX = x + titleW + S(8)
                D.Text(D.FitText(name, "LovelyHud_Title", w - nameX - S(56)), "LovelyHud_Title", nameX, S(20), c.Accent)
            end
        end

        sheet, dim = panel, shade
        return panel
    end

    -- Cancel and the red confirm button on the right. Returns the y below them.
    local function SheetButtons(panel, x, y, w, text, onConfirm)
        local confirm = Button(panel, text, true, onConfirm)
        local cancel = Button(panel, L"Cancel", false, function() CloseSheet() end)
        confirm:SetPos(x + w - confirm:GetWide(), y)
        cancel:SetPos(x + w - confirm:GetWide() - S(10) - cancel:GetWide(), y)
        return y + confirm:GetTall()
    end

    -- Many chips (jobs, ranks) scroll once they get too tall
    local function ChipList(panel, x, y, w, items)
        local scroll = vgui.Create("DScrollPanel", panel)
        ThinScrollbar(scroll, c.Track)

        local chips = {}
        for _, item in ipairs(items) do chips[#chips + 1] = Chip(scroll, item.text, item) end
        local h = math.min(Flow(chips, 0, 0, w - S(12), gap), math.floor(detailH * 0.5))

        scroll:SetPos(x, y)
        scroll:SetSize(w, h)
        return y + h
    end

    local function TimeSheet(ply, meta, action, tile)
        OpenSheet(L(meta.label), ply:Nick(), function(panel, x, y, w)
            local chips = {}
            for _, time in ipairs(TIMES) do
                chips[#chips + 1] = Chip(panel, L(time[2]), { click = function()
                    if IsValid(ply) then
                        action.run(ply, time[1])
                        if action.state then Expect(tile, true) else tile.flash = 1 end
                    end
                    CloseSheet()
                end })
            end
            return Flow(chips, x, y, w, gap)
        end)
    end

    local function AmountSheet(ply, meta, action, tile, id)
        OpenSheet(L(meta.label), ply:Nick(), function(panel, x, y, w)
            local chips = {}
            for _, amount in ipairs(AMOUNTS[id]) do
                chips[#chips + 1] = Chip(panel, tostring(amount), { click = function()
                    if IsValid(ply) then
                        action.run(ply, amount)
                        tile.flash = 1
                    end
                    CloseSheet()
                end })
            end
            return Flow(chips, x, y, w, gap)
        end)
    end

    local function KickSheet(ply, meta, action)
        local entry
        local function Confirm()
            if IsValid(ply) then
                local reason = Clean(entry:GetText())
                action.run(ply, reason ~= "" and reason or L"No reason given")
            end
            CloseSheet()
        end

        OpenSheet(L(meta.label), ply:Nick(), function(panel, x, y, w)
            local box
            box, entry = Field(panel, L"Reason")
            box:SetPos(x, y)
            box:SetSize(w, S(40))
            entry.OnEnter = Confirm
            return SheetButtons(panel, x, y + S(40) + S(16), w, L(meta.label), Confirm)
        end)
        entry:RequestFocus()
    end

    local function BanSheet(ply, meta, action)
        local minutes, entry = BAN_TIMES[1][1], nil
        local function Confirm()
            if IsValid(ply) then
                local reason = Clean(entry:GetText())
                action.run(ply, minutes, reason ~= "" and reason or L"No reason given")
            end
            CloseSheet()
        end

        OpenSheet(L(meta.label), ply:Nick(), function(panel, x, y, w)
            local chips = {}
            for _, time in ipairs(BAN_TIMES) do
                chips[#chips + 1] = Chip(panel, L(time[2]), {
                    selected = function() return minutes == time[1] end,
                    click = function() minutes = time[1] end,
                })
            end
            y = Flow(chips, x, y, w, gap) + S(14)

            local box
            box, entry = Field(panel, L"Reason")
            box:SetPos(x, y)
            box:SetSize(w, S(40))
            entry.OnEnter = Confirm
            return SheetButtons(panel, x, y + S(40) + S(16), w, L(meta.label), Confirm)
        end)
        entry:RequestFocus()
    end

    local function JobSheet(ply, meta, action)
        OpenSheet(L(meta.label), ply:Nick(), function(panel, x, y, w)
            local jobs = {}
            for index, info in pairs(team.GetAllTeams()) do
                if index > 0 and index < 1000 then jobs[#jobs + 1] = { index = index, name = info.Name, color = info.Color } end
            end
            table.sort(jobs, function(a, b) return a.name < b.name end)

            local items = {}
            for _, job in ipairs(jobs) do
                items[#items + 1] = {
                    text = job.name,
                    dot = job.color,
                    selected = function() return IsValid(ply) and ply:Team() == job.index end,
                    click = function()
                        if IsValid(ply) and ply:Team() ~= job.index then action.run(ply, job.index) end
                        CloseSheet()
                    end,
                }
            end
            return ChipList(panel, x, y, w, items)
        end)
    end

    local function RankSheet(ply, meta, action)
        OpenSheet(L(meta.label), ply:Nick(), function(panel, x, y, w)
            local items = {}
            for _, group in ipairs(action.groups()) do
                items[#items + 1] = {
                    text = Capitalize(group),
                    selected = function() return IsValid(ply) and ply:GetUserGroup() == group end,
                    click = function()
                        if IsValid(ply) and ply:GetUserGroup() ~= group then action.run(ply, group) end
                        CloseSheet()
                    end,
                }
            end
            return ChipList(panel, x, y, w, items)
        end)
    end

    local SHEETS = { amount = AmountSheet, kick = KickSheet, ban = BanSheet, job = JobSheet, rank = RankSheet, time = TimeSheet }

    -- Clicking an action: switch it off if it's on, ask for more if needed, or just do it
    Use = function(ply, id, action, tile)
        if not IsValid(ply) then return end
        local meta = ACTIONS[id]

        if IsOn(action, ply) then
            action.undo(ply)
            Expect(tile, false)
            return
        end

        local sheetFor = SHEETS[meta.sheet or action.timed and "time"]
        if sheetFor then
            sheetFor(ply, meta, action, tile, id)
            return
        end

        action.run(ply)
        if action.state then Expect(tile, true) else tile.flash = 1 end
    end

    --------------------------------------------------------------------
    -- Action tiles

    -- spec: label, icon, click(tile), danger, state() for a small switch that shows whether it's on
    local function Tile(parent, spec)
        local tile = vgui.Create("DButton", parent)
        tile:SetText("")
        tile.hover, tile.flash, tile.on = 0, 0, 0
        tile.Paint = function(self, w, h)
            self.hover = Approach(self.hover, self:IsHovered() and 1 or 0, 14)
            self.flash = Approach(self.flash, 0, 5)

            local on = spec.state ~= nil and spec.state()
            if self.expect ~= nil then
                if on == self.expect or RealTime() > self.expectUntil then self.expect = nil else on = self.expect end
            end
            self.on = Approach(self.on, on and 1 or 0, 12)

            local r = S(10)
            D.RoundedBox(r, 0, 0, w, h, c.Track)
            local glow = math.max(34 * self.on, 90 * self.flash)
            if glow > 1 then D.RoundedBox(r, 0, 0, w, h, Tint(spec.danger and DANGER or c.Accent, glow)) end
            if self.hover > 0.01 then D.RoundedBox(r, 0, 0, w, h, Tint(c.Text, 10 * self.hover)) end
            if self:IsDown() then D.RoundedBox(r, 0, 0, w, h, Tint(BLACK, 30)) end

            local right = S(12)
            if spec.state then
                local sw, sh = S(28), S(16)
                local sx, sy = w - S(10) - sw, math.floor((h - sh) / 2)
                D.RoundedBox(math.floor(sh / 2), sx, sy, sw, sh, Mix(self.on, switchOff, c.Accent))
                local knob = sh - S(4)
                D.RoundedBox(math.floor(knob / 2), sx + S(2) + math.Round((sw - knob - S(4)) * self.on), sy + S(2), knob, knob, WHITE)
                right = S(10) + sw + S(8)
            end

            -- the icon lights up while it's on
            local textX = S(12)
            if spec.icon then
                local size = S(16)
                D.Icon(spec.icon, textX + size / 2, h / 2, size, spec.danger and DANGER or Mix(self.on, c.TextDim, c.Accent))
                textX = textX + size + S(8)
            end

            local font = "LovelyHud_Small"
            D.Text(D.FitText(spec.label, font, w - textX - right), font, textX, h / 2, spec.danger and DANGER or c.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        tile.DoClick = function(self) spec.click(self) end
        return tile
    end

    local function AddSection(scroll, title, specs)
        local caption = vgui.Create("EditablePanel", scroll)
        caption:Dock(TOP)
        caption:SetTall(S(24))
        caption.Paint = function(_, _, h)
            D.Text(D.Upper(L(title)), "LovelyHud_Caption", S(2), h / 2, c.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local grid = vgui.Create("EditablePanel", scroll)
        grid:Dock(TOP)
        grid:DockMargin(0, 0, 0, S(14))
        local lines = math.ceil(#specs / columns)
        grid:SetTall(lines * tileH + (lines - 1) * gap)

        local tiles = {}
        for i, spec in ipairs(specs) do tiles[i] = Tile(grid, spec) end
        grid.PerformLayout = function(_, w)
            local tw = math.floor((w - gap * (columns - 1)) / columns)
            for i, tile in ipairs(tiles) do
                local col, lineIndex = (i - 1) % columns, math.floor((i - 1) / columns)
                tile:SetPos(col * (tw + gap), lineIndex * (tileH + gap))
                tile:SetSize(tw, tileH)
            end
        end
    end

    --------------------------------------------------------------------
    -- The player page: picture and name, a few numbers, then everything you can do

    local function BuildProfile(parent, ply)
        local pic, round = S(72), S(14)
        local profile = vgui.Create("EditablePanel", parent)
        profile:Dock(TOP)
        profile:SetTall(pic)

        if darkrp then
            -- the job's look on a soft tile, rounded like the avatars
            local back = vgui.Create("EditablePanel", profile)
            back:SetSize(pic, pic)
            back:SetMouseInputEnabled(false)
            back.Paint = function(_, w, h) D.RoundedBox(round, 0, 0, w, h, c.Track) end
            portrait = LovelyHud.ModelPortrait(back, ply, pic, round)
        else
            Avatar(profile, ply, pic, round)
        end

        local infoX = pic + S(18)
        local nameFont, smallFont = "LovelyHud_Big", "LovelyHud_Small"
        local steamID = ply:IsBot() and "Bot" or ply:SteamID()
        local rankFill = Color(c.Accent.r, c.Accent.g, c.Accent.b, 40)

        local copy, steamProfile
        if not ply:IsBot() then
            copy = Link(profile, L"Copy", function(self)
                SetClipboardText(steamID)
                self.label = L"Copied"
                timer.Simple(1.5, function() if IsValid(self) then self.label = L"Copy" end end)
            end)
            -- wide enough for both words
            copy:SetWide(math.max(D.TextWidth(L"Copy", "LovelyHud_Caption"), D.TextWidth(L"Copied", "LovelyHud_Caption")) + S(20))
            steamProfile = Link(profile, L"Steam profile", function() if IsValid(ply) then ply:ShowProfile() end end)
        end

        profile.PerformLayout = function(_, _, h)
            if not copy then return end
            local x = infoX + D.TextWidth(steamID, smallFont) + S(10)
            copy:SetPos(x, h - copy:GetTall())
            steamProfile:SetPos(x + copy:GetWide() + S(6), h - steamProfile:GetTall())
        end

        profile.Paint = function(_, w, h)
            if not IsValid(ply) then return end
            D.Text(D.FitText(ply:Nick(), nameFont, w - infoX), nameFont, infoX, 0, c.Text)

            -- rank, and the job on DarkRP
            local y = D.FontHeight(nameFont) + S(3)
            local rank = Capitalize(ply:GetUserGroup())
            local pillH = D.FontHeight(smallFont) + S(4)
            local pillW = D.TextWidth(rank, smallFont) + S(16)
            D.RoundedBox(math.floor(pillH / 2), infoX, y, pillW, pillH, rankFill)
            D.Text(rank, smallFont, infoX + pillW / 2, y + pillH / 2, c.Accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            if darkrp then
                local x, dot = infoX + pillW + S(12), S(8)
                D.RoundedBox(dot / 2, x, y + (pillH - dot) / 2, dot, dot, team.GetColor(ply:Team()))
                D.Text(D.FitText(Job(ply), smallFont, w - x - dot - S(8)), smallFont, x + dot + S(8), y + pillH / 2, c.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end

            D.Text(steamID, smallFont, infoX, h - S(11), c.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    local function BuildStats(parent, ply)
        local stats = vgui.Create("EditablePanel", parent)
        stats:Dock(TOP)
        stats:DockMargin(0, S(18), 0, 0)
        stats:SetTall(S(58))
        stats.hp, stats.armor = ply:Health(), ply:Armor()

        stats.Paint = function(self, w, h)
            if not IsValid(ply) then return end
            self.hp = Approach(self.hp, ply:Health(), 8)
            self.armor = Approach(self.armor, ply:Armor(), 8)

            -- { caption, value, color, bar fill }
            local tiles = { { L"Health", tostring(math.Round(self.hp)), c.Health, self.hp / math.max(ply:GetMaxHealth(), 1) } }
            if ply:Armor() > 0 or self.armor > 0.5 then
                local maxArmor = ply.GetMaxArmor and ply:GetMaxArmor() or 100
                tiles[#tiles + 1] = { L"Armor", tostring(math.Round(self.armor)), c.Armor, self.armor / math.max(maxArmor, 1) }
            end
            if darkrp and ply.getDarkRPVar and DarkRP then
                tiles[#tiles + 1] = { L"Money", DarkRP.formatMoney(ply:getDarkRPVar("money") or 0), c.Money }
            else
                tiles[#tiles + 1] = { L"Kills / deaths", ply:Frags() .. " / " .. ply:Deaths(), c.Text }
            end
            if ply:IsBot() then
                tiles[#tiles + 1] = { L"Ping", "BOT", c.TextDim }
            else
                tiles[#tiles + 1] = { L"Ping", tostring(ply:Ping()), PingColor(ply:Ping()) }
            end

            local captionY = S(9)
            local valueY = captionY + D.FontHeight("LovelyHud_Caption") + S(2)
            local tileW = (w - gap * (#tiles - 1)) / #tiles
            for i, t in ipairs(tiles) do
                local x, tw = math.floor((i - 1) * (tileW + gap)), math.floor(tileW)
                D.RoundedBox(S(12), x, 0, tw, h, c.Track)
                D.Text(D.Upper(t[1]), "LovelyHud_Caption", x + S(14), captionY, c.TextDim)
                D.Text(D.FitText(t[2], "LovelyHud_Title", tw - S(28)), "LovelyHud_Title", x + S(14), valueY, t[3])
                if t[4] then
                    local bw = tw - S(28)
                    D.Pill(x + S(14), h - S(10), bw, S(3), c.Track)
                    D.Pill(x + S(14), h - S(10), math.Round(bw * math.Clamp(t[4], 0, 1)), S(3), t[3])
                end
            end
        end
    end

    local function BuildActions(parent, ply)
        local scroll = vgui.Create("DScrollPanel", parent)
        scroll:Dock(FILL)
        scroll:DockMargin(0, S(18), 0, 0)
        ThinScrollbar(scroll, c.Track)

        local count = 0
        for _, section in ipairs(SECTIONS) do
            local specs = {}
            for _, id in ipairs(section.ids) do
                local action, meta = Resolve(backend, id), ACTIONS[id]
                if action and not (meta.others and ply == LocalPlayer()) and Allowed(action, ply) then
                    local spec = { label = L(meta.label), icon = D.Icons[meta.icon or id], danger = meta.danger }
                    spec.click = function(tile) Use(ply, id, action, tile) end
                    if action.state then spec.state = function() return IsOn(action, ply) end end
                    specs[#specs + 1] = spec

                    if action.undo and not action.state then
                        specs[#specs + 1] = { label = L(meta.undo), icon = D.Icons.undo, click = function(tile)
                            if not IsValid(ply) then return end
                            action.undo(ply)
                            tile.flash = 1
                        end }
                    end
                end
            end

            if #specs > 0 then
                AddSection(scroll, section.title, specs)
                count = count + #specs
            end
        end

        if count == 0 then
            scroll.Paint = function(_, w)
                D.Text(L"Your rank can't do anything to this player", "LovelyHud_Small", w / 2, S(24), c.TextDim, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            end
        end
    end

    ShowPlayer = function(ply)
        CloseSheet(true)
        if IsValid(content) then content:Remove() end
        content, portrait = nil, nil
        if not IsValid(ply) then return end

        -- the page slides in a little from the right while it fades in
        content = vgui.Create("EditablePanel", detail)
        content:SetSize(detailW, detailH)
        content:SetAlpha(0)
        content.anim = 0
        content.Think = function(self)
            self.anim = Approach(self.anim, 1, 10)
            if self.anim > 0.995 then self.anim = 1 end
            self:SetPos(math.Round((1 - self.anim) * S(16)), 0)
            self:SetAlpha(math.Round(255 * self.anim))
            -- 3D models don't fade with their parents. Whole numbers only: GMod cuts 254.9 down
            -- to 254, and anything under 255 draws the model see-through.
            if IsValid(portrait) then portrait:SetAlpha(math.Round(frame:GetAlpha() * self.anim)) end
        end

        BuildProfile(content, ply)
        BuildStats(content, ply)
        BuildActions(content, ply)
    end

    Select = function(ply)
        if ply == selectedPly and IsValid(content) then return end
        selectedPly = ply
        ShowPlayer(ply)
    end
    frame.Select = Select

    --------------------------------------------------------------------
    -- Left half: search and the player list

    local searchBox, search = Field(frame, L"Search players")
    searchBox:SetPos(pad, headH)
    searchBox:SetSize(leftW, S(38))
    search.OnChange = function(self) Filter(self:GetText()) end

    local list = vgui.Create("DScrollPanel", frame)
    list:SetPos(pad, headH + S(48))
    list:SetSize(leftW, H - pad - headH - S(48))
    ThinScrollbar(list, c.Track)

    list.Paint = function(_, w)
        for _, row in pairs(rows) do
            if IsValid(row) and row:IsVisible() then return end
        end
        D.Text(L"No player found", "LovelyHud_Small", w / 2, S(24), c.TextDim, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end

    -- the highlight glides to the selected player
    local markY
    list:GetCanvas().Paint = function(_, w)
        local row = selectedPly and rows[selectedPly]
        if not IsValid(row) or not row:IsVisible() then markY = nil return end
        local _, y = row:GetPos()
        markY = markY and Approach(markY, y, 16) or y
        local h = row:GetTall()
        D.RoundedBox(S(10), 0, markY, w, h, marked)
        D.RoundedBox(S(2), 0, markY + S(14), S(3), h - S(28), c.Accent)
    end

    local function Matches(ply)
        if query == "" then return true end
        local text = ply:Nick() .. " " .. ply:SteamID() .. " " .. ply:GetUserGroup() .. (darkrp and " " .. Job(ply) or "")
        return string.find(string.lower(text), query, 1, true) ~= nil
    end

    local function AddRow(ply, delay)
        local row = vgui.Create("DButton", list)
        row:SetText("")
        row:Dock(TOP)
        row:DockMargin(0, 0, 0, S(2))
        row:SetTall(rowH)
        row.hover, row.born = 0, RealTime() + delay
        row:SetAlpha(0)

        local avatarSize = S(34)
        local avatar = Avatar(row, ply, avatarSize, S(10))
        avatar:SetPos(S(10), math.floor((rowH - avatarSize) / 2))

        -- rows fade in one after another when the menu opens
        row.Think = function(self)
            if self.shown then return end
            local t = math.Clamp((RealTime() - self.born) / 0.25, 0, 1)
            self:SetAlpha(math.Round(255 * t))
            self.shown = t >= 1
        end

        row.Paint = function(self, w, h)
            if not IsValid(ply) then return end
            self.hover = Approach(self.hover, self:IsHovered() and selectedPly ~= ply and 1 or 0, 14)
            if self.hover > 0.01 then D.RoundedBox(S(10), 0, 0, w, h, Tint(c.Text, 10 * self.hover)) end

            local right = w - S(12)
            local status = Status(ply, darkrp)
            if status then
                local sw, sh = D.TextWidth(status, "LovelyHud_Caption") + S(14), S(20)
                D.RoundedBox(math.floor(sh / 2), right - sw, math.floor((h - sh) / 2), sw, sh, Tint(DANGER, 40))
                D.Text(status, "LovelyHud_Caption", right - sw / 2, h / 2, DANGER, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                right = right - sw - S(8)
            end

            local x = S(10) + avatarSize + S(12)
            local nameFont, smallFont = "LovelyHud_Value", "LovelyHud_Small"
            local nameH = D.FontHeight(nameFont)
            local y = math.floor((h - nameH - D.FontHeight(smallFont)) / 2)
            D.Text(D.FitText(ply:Nick(), nameFont, right - x), nameFont, x, y, c.Text)

            local sub = darkrp and Job(ply) or Capitalize(ply:GetUserGroup())
            if ply == LocalPlayer() then sub = L("You  ·  {1}", sub) end
            D.Text(D.FitText(sub, smallFont, right - x), smallFont, x, y + nameH, c.TextDim)
        end

        row.DoClick = function() Select(ply) end
        rows[ply] = row
        return row
    end

    Filter = function(text)
        query = string.lower(string.Trim(text))
        for ply, row in pairs(rows) do
            if IsValid(row) then row:SetVisible(IsValid(ply) and Matches(ply)) end
        end
        list:GetCanvas():InvalidateLayout()
        list:InvalidateLayout()
    end

    -- the list follows who is on the server, sorted by name
    local order
    RefreshList = function()
        local players = player.GetAll()
        table.sort(players, function(a, b) return string.lower(a:Nick()) < string.lower(b:Nick()) end)

        local key = {}
        for i, ply in ipairs(players) do key[i] = ply:UserID() end
        key = table.concat(key, ",")
        if key == order then return end
        local first = order == nil
        order = key

        for ply, row in pairs(rows) do
            if not IsValid(ply) then
                if IsValid(row) then row:Remove() end
                rows[ply] = nil
            end
        end

        for i, ply in ipairs(players) do
            local row = rows[ply]
            if not IsValid(row) then
                row = AddRow(ply, first and (i - 1) * 0.035 or 0)
                row:SetVisible(Matches(ply))
            end
            row:SetZPos(i)
        end

        list:GetCanvas():InvalidateLayout()
        list:InvalidateLayout()
    end

    --------------------------------------------------------------------
    -- The admin mod's own menu, for everything this one doesn't do (ban lists, ranks, settings, …)

    if backend.menu then
        local native = Link(frame, L("{1} menu", backend.name), function()
            frame.Close()
            backend.menu()
        end)
        native:SetPos(frame.headerRight - native:GetWide(), frame.headerY)
    end

    RefreshList()

    -- start with the player it was opened for, or the first one that isn't you
    if not IsValid(target) then
        for _, ply in ipairs(player.GetAll()) do
            if ply ~= LocalPlayer() and (not IsValid(target) or string.lower(ply:Nick()) < string.lower(target:Nick())) then target = ply end
        end
    end
    Select(IsValid(target) and target or LocalPlayer())
end

------------------------------------------------------------------------
-- Opening and closing
------------------------------------------------------------------------

-- Whether this player gets lovelyHud's admin menu (players without any admin rights get nothing)
function LovelyHud.HasAdminMenu()
    if LovelyHud.Config.AdminMenu == false or not LovelyHud.IsSupported() then return false end

    local backend = Backend()
    if not backend then return false end

    for id in pairs(ACTIONS) do
        local action = Resolve(backend, id)
        if action and Allowed(action) then return true end
    end
    return false
end

-- target: the player to show first (optional)
function LovelyHud.OpenAdminMenu(target)
    if not LovelyHud.HasAdminMenu() then return end -- no hint for players who may not use it

    if IsValid(window) and not window.closing then
        window:MoveToFront()
        if IsValid(target) then window.Select(target) end
        return
    end
    if IsValid(window) then window:Remove() end

    Build(Backend(), target)
end

function LovelyHud.CloseAdminMenu()
    if IsValid(window) then window.Close() end
end

-- opens the menu, or closes it when it's open (handy for a key bind)
concommand.Add("lovelyhud_admin", function()
    if IsValid(window) and not window.closing then
        LovelyHud.CloseAdminMenu()
    else
        LovelyHud.OpenAdminMenu()
    end
end)


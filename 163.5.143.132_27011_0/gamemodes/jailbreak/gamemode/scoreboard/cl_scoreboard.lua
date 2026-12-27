-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/scoreboard/cl_scoreboard.lua
-- Scoreboard (TAB) in HTML. The page is built once and only hidden/shown, so opening it is instant.
-- While it is open, data is refreshed REFRESH times per second (only if something changed).
JailBreak.UI:CloseMenus() -- Lua refresh: close cleanly before this file forgets its panel (!lib/cl_ui.lua)
local REFRESH = 2

-- Discord button of the TAB. Paste the invite between the quotes, e.g. "https://discord.gg/xxxxxxx".
-- Empty (or not a Discord invite) = no button.
JailBreak.DiscordURL = "https://discord.gg/DAkzN2qneC"

local function DiscordURL()
    local url = string.Trim(JailBreak.DiscordURL or "")
    if url:match("^https://discord%.gg/[%w%-_]+$") or url:match("^https://discord%.com/invite/[%w%-_]+$") then return url end
end

local panel, ready, lastJSON, nextPush = nil, false, nil, 0

-- Badges (badges/): shown ones for the column, all owned ones for the hover bubble and the profile
local function Ids(ply, key)
    return JailBreak:BadgeSplit(ply:GetNW2String(key, ""))
end

-- Class (classes/): the title he shows, and the icon of the class from its second step
local function ClassInfo(ply)
    local id, title = JailBreak:GetClass(ply), JailBreak:TitleOf(ply)
    local icon = id ~= "" and ply:GetNW2Int("jb_class_tier", 0) >= 2 and id or nil
    if id == "" and not title then return nil end
    return { id = icon, title = title, level = id ~= "" and ply:GetNW2Int("jb_class_level", 1) or nil }
end

local function PlayerRow(ply, statKey)
    local avatar = ply:GetNW2String("jb_avatar", "")
    return {
        uid = ply:UserID(),
        name = ply:Nick(),
        me = ply == LocalPlayer(),
        status = ply:Alive() and "alive" or "dead",
        avatar = avatar ~= "" and avatar or nil,
        a = statKey and ply:GetNW2Int(statKey, 0) or ply:Frags(),
        b = ply:Deaths(),
        level = not ply:IsBot() and ply:GetNW2Int("jb_level", 1) or nil,
        ping = ply:IsBot() and 0 or ply:Ping(),
        badges = Ids(ply, "jb_bdg_show"),
        owned = Ids(ply, "jb_bdg"),
        slots = ply:GetNW2Int("jb_bdg_slots", 1),
        muted = ply:IsMuted(),
        class = ClassInfo(ply),
        reb = JailBreak:Rebirths(ply), -- of the side he plays now (classes/sh_classes.lua)
    }
end

local function TeamRows(teamid, statKey)
    local rows = {}
    for _, ply in ipairs(team.GetPlayers(teamid)) do
        rows[#rows + 1] = PlayerRow(ply, statKey)
    end
    -- alive first, then best stat, then name
    table.sort(rows, function(x, y)
        if (x.status == "dead") ~= (y.status == "dead") then return x.status ~= "dead" end
        if x.a ~= y.a then return x.a > y.a end
        return x.name:lower() < y.name:lower()
    end)
    return rows
end

function JailBreak:GetScoreboardData()
    local round = self.Round or {}
    local roundText = "--:--"
    if round.active and round.endsAt then
        roundText = string.FormattedTime(math.max(0, round.endsAt - CurTime()), "%02i:%02i")
    end

    return {
        server = GetHostName(),
        map = game.GetMap(),
        round = roundText,
        count = player.GetCount() .. " / " .. game.MaxPlayers(),
        escapes = team.NumPlayers(TEAM_ESCAPED),
        discord = DiscordURL() ~= nil,
        guards = TeamRows(TEAM_GUARD, "jb_arrests"),
        escaped = TeamRows(TEAM_ESCAPED, "jb_freed"),
        prisoners = TeamRows(TEAM_PRISONER, nil),
    }
end

net.Receive("JailBreak:ReportResult", function()
    local ok = net.ReadBool()
    notification.AddLegacy(net.ReadString(), ok and NOTIFY_GENERIC or NOTIFY_ERROR, 4)
end)

local function FindByUserID(uid)
    for _, ply in ipairs(player.GetAll()) do
        if ply:UserID() == uid then return ply end
    end
end

local function Push(force)
    if not ready or not IsValid(panel) then return end
    local json = util.TableToJSON(JailBreak:GetScoreboardData())
    if not force and json == lastJSON then return end
    lastJSON = json
    panel:QueueJavascript("JB.emit('scoreboard'," .. json .. ")")
end

-- Badge list and catalogs for the page (profile: categories, rarities, stat names)
local function PushDefs()
    if not ready or not IsValid(panel) then return end
    JailBreak.UI:Push(panel, "badgedefs", { list = JailBreak.BadgeDefs or {}, groups = JailBreak.BadgeGroups,
        rarities = JailBreak.BadgeRarities, stats = JailBreak.BadgeStats })
end

JailBreak.AddHook("JailBreak:BadgeDefsChanged", function() PushDefs() lastJSON = nil end, "Scoreboard_BadgeDefs")
JailBreak.AddHook("JailBreak:MyBadgeStats", function(self, stats)
    if ready and IsValid(panel) then JailBreak.UI:Push(panel, "mystats", stats) end
end, "Scoreboard_MyBadgeStats")

local function CreateScoreboard()
    if IsValid(panel) then panel:Remove() end
    ready, lastJSON = false, nil

    panel = vgui.Create("DHTML")
    JailBreak.UI:Track("scoreboard", panel, function() if IsValid(panel) then panel:SetVisible(false) end end, true)
    panel:SetPos(0, 0)
    panel:SetSize(ScrW(), ScrH())
    panel:SetAllowLua(false)
    panel:SetVisible(false)
    panel.OnDocumentReady = function(self)
        -- JS -> Lua: click = Steam profile, right click = mute / unmute
        self:AddFunction("jb", "profile", function(uid)
            local ply = FindByUserID(tonumber(uid))
            if IsValid(ply) then ply:ShowProfile() end
        end)
        self:AddFunction("jb", "report", function(uid)
            local ply = FindByUserID(tonumber(uid))
            if not IsValid(ply) or ply == LocalPlayer() then return end
            JailBreak:OpenReport(ply) -- reason and details, then a staff ticket (moderation/cl_report.lua)
        end)
        -- The page never sends the address: only the configured one can be opened
        self:AddFunction("jb", "discord", function()
            local url = DiscordURL()
            if not url then return end
            self:SetVisible(false) -- the TAB must not cover the game's "open this link?" window
            gui.OpenURL(url)
        end)
        self:AddFunction("jb", "mute", function(uid)
            local ply = FindByUserID(tonumber(uid))
            if IsValid(ply) and ply ~= LocalPlayer() then
                ply:SetMuted(not ply:IsMuted())
                Push(true)
            end
        end)
        -- profile: my stats for the progress bars, my choice of shown badges
        self:AddFunction("jb", "mystats", function() JailBreak:RequestMyBadgeStats() end)
        self:AddFunction("jb", "setbadges", function(json)
            JailBreak:SetShownBadges(util.JSONToTable(tostring(json or "[]")) or {})
        end)
        ready = true
        PushDefs()
        if self:IsVisible() then Push(true) end
    end

    local m = JailBreak.ScoreboardMarkup
    panel:SetHTML(JailBreak.UI:Document(m.body, m.css .. (JailBreak.UI.BadgeCSS or ""), (JailBreak.ClassIconJS or "") .. m.js))
end

function GM:ScoreboardShow()
    if not IsValid(panel) then CreateScoreboard() end
    JailBreak:RequestBadgeDefs() -- only if the list never came
    panel:SetVisible(true)
    panel:QueueJavascript("JB.emit('reset')") -- the options menu never stays open from last time
    panel:MakePopup()                    -- mouse usable for the clicks
    panel:SetKeyboardInputEnabled(false) -- keyboard stays in game (movement, TAB release)
    Push(true)
    return true
end

function GM:ScoreboardHide()
    if IsValid(panel) then
        panel:SetVisible(false)
    end
    return true
end

JailBreak.AddHook("Think", function(self)
    if not IsValid(panel) or not panel:IsVisible() then return end
    if RealTime() < nextPush then return end
    nextPush = RealTime() + 1 / REFRESH
    Push(false)
end, "Scoreboard_Refresh")

JailBreak.AddHook("InitPostEntity", CreateScoreboard, "Scoreboard_Preload")
JailBreak.AddHook("OnScreenSizeChanged", CreateScoreboard, "Scoreboard_Resize")
JailBreak.UI:Rebuild("scoreboard", CreateScoreboard) -- Lua refresh
concommand.Add("jb_scoreboard_reload", CreateScoreboard)


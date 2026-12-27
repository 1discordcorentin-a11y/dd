-- oink.industries
-- lua source: addons/lovelyhud_3815969643/lua/lovelyhud/cl_doors.lua
--[[
    lovelyHud – Doors (DarkRP)

    What DarkRP writes when you look at a door or vehicle ("Unowned", who owns it, …) as a small
    card below the crosshair, and its door menu (F2, or reload with the keys) as a window in the
    look of the HUD. The menu offers what DarkRP's does, under the same conditions, and every
    button runs DarkRP's own command, so its prices and permissions stay as they are. Turned off
    in the editor (Server → Doors), DarkRP's own text and menu come back.
]]

local D = LovelyHud.Draw
local S = D.S
local K = LovelyHud.Kit
local L = LovelyHud.L

local cvEnabled = GetConVar("lovelyhud_enabled")

local RANGE = 40000 -- how close a door has to be, like in DarkRP (200 units, squared)
local DANGER = Color(255, 69, 58)

local function Active()
    return LovelyHud.Config.Doors ~= false and DarkRP ~= nil and LovelyHud.IsSupported() and cvEnabled:GetBool()
end

-- Whether you may change door settings. DarkRP asks CAMI, which may answer later, so it's
-- asked every second like DarkRP does.
local settingsAccess = false
local function UpdateAccess()
    local ply = LocalPlayer()
    if not CAMI or not IsValid(ply) then return end
    CAMI.PlayerHasAccess(ply, "DarkRP_ChangeDoorSettings", function(allowed) settingsAccess = allowed == true end)
end
timer.Create("LovelyHud_DoorAccess", 1, 0, UpdateAccess)

-- Names of the players in one of DarkRP's { [UserID] = true } lists
local function Nicks(list)
    local names = {}
    for id in pairs(list or {}) do
        local ply = Player(id)
        if IsValid(ply) and ply:IsPlayer() then names[#names + 1] = ply:Nick() end
    end
    return names
end

-- The key that opens the door menu: reload while you hold the keys, F2 otherwise
local function MenuKey()
    local wep = LocalPlayer():GetActiveWeapon()
    local bind = IsValid(wep) and wep:GetClass() == "keys" and "+reload" or "gm_showteam"
    local key = input.LookupBinding(bind)
    return key and string.upper(key) or (bind == "+reload" and "R" or "F2")
end

------------------------------------------------------------------------
-- What a door says (DarkRP's own text, cl_doors.lua in DarkRP, sorted into a card)
------------------------------------------------------------------------

-- status: the word on top, color: its theme color, names: who owns it, lines: more below,
-- hint: what the menu key does here
local function Describe(ent)
    local me = LocalPlayer()
    local info = { title = ent:getKeysTitle(), lines = {} }
    local blocked, group, teams = ent:getKeysNonOwnable(), ent:getKeysDoorGroup(), ent:getKeysDoorTeams()
    local coOwners = ent:getKeysCoOwners() or {}
    local mine = ent:isKeysOwnedBy(me)

    if ent:isKeysOwned() or next(coOwners) ~= nil then
        local names = Nicks(coOwners)
        if ent:isKeysOwned() then table.insert(names, 1, ent:getDoorOwner():Nick()) end
        info.status, info.color = mine and L"Yours" or L"Owned", mine and "Accent" or "TextDim"
        info.names = #names > 0 and table.concat(names, ", ") or nil
        local allowed = Nicks(ent:getKeysAllowedToOwn())
        if #allowed > 0 then info.lines[#info.lines + 1] = L("May co-own: {1}", table.concat(allowed, ", ")) end
    elseif group then
        info.status, info.color, info.names = L"Owned", "Armor", group
    elseif teams then
        local names = {}
        for index, on in pairs(teams) do
            if on and RPExtraTeams[index] then names[#names + 1] = RPExtraTeams[index].name end
        end
        info.status, info.color, info.names = L"Owned", "Armor", table.concat(names, ", ")
    elseif not blocked then
        info.status, info.color = L"For sale", "Money"
    elseif settingsAccess then
        info.status, info.color = L"Not for sale", "Danger"
    end

    if ent:IsVehicle() then
        local driver = ent:GetDriver()
        if IsValid(driver) and driver:IsPlayer() then info.lines[#info.lines + 1] = L("Driver: {1}", driver:Nick()) end
    end

    -- the menu key: buys right away when that's all there is to do (like DarkRP's menu)
    local buyable = not ent:isKeysOwned() and not blocked and not group and not teams or not mine and ent:isKeysAllowedToOwn(me)
    if settingsAccess or mine then
        info.hint = L"Options"
    elseif buyable then
        info.hint = L"Buy"
    end

    info.show = info.status ~= nil or info.title ~= nil or #info.lines > 0
    return info
end

------------------------------------------------------------------------
-- The card below the crosshair
------------------------------------------------------------------------

local function DrawCard(info, anim)
    local settings = LovelyHud.GetSettings()
    local theme = LovelyHud.GetTheme(settings)
    local c, minimal = theme.Colors, settings.minimal == true
    local radius = S(math.min(theme.Radius, minimal and 10 or 12))
    local padX, padY = S(minimal and 12 or 16), S(minimal and 8 or 11)
    local captionFont, mainFont, textFont = "LovelyHud_Caption", D.Font("LovelyHud_Value", minimal), D.Font("LovelyHud_Small", minimal)
    local color = info.color == "Danger" and DANGER or c[info.color] or c.Text
    local maxText = S(400)

    -- top to bottom: the status, the title (or who owns it), then the rest
    local rows = {}
    if info.status then rows[#rows + 1] = { text = D.Upper(info.status), font = captionFont, color = color } end
    local main = info.title or info.names
    if main then rows[#rows + 1] = { text = main, font = mainFont, color = c.Text } end
    if info.title and info.names then rows[#rows + 1] = { text = info.names, font = textFont, color = c.TextDim } end
    for _, line in ipairs(info.lines) do rows[#rows + 1] = { text = line, font = textFont, color = c.TextDim } end

    -- the key on a little key cap, then what it does
    local key, keyW, hintW, hintH = nil, 0, 0, S(minimal and 20 or 22)
    if info.hint then
        key = MenuKey()
        keyW = math.max(D.TextWidth(key, captionFont) + S(12), hintH)
        hintW = keyW + S(8) + D.TextWidth(info.hint, textFont)
    end

    local contentW, h = hintW, padY * 2
    for i, row in ipairs(rows) do
        row.text = D.FitText(row.text, row.font, maxText)
        contentW = math.max(contentW, D.TextWidth(row.text, row.font))
        h = h + D.FontHeight(row.font) + (i > 1 and S(2) or 0)
    end
    if info.hint then h = h + hintH + (#rows > 0 and S(8) or 0) end

    local w = math.max(contentW + padX * 2, S(minimal and 150 or 180))
    local x = math.Round((ScrW() - w) / 2)
    local y = math.Round(ScrH() / 2 + S(40) - (1 - anim) * S(10)) -- rises a little into place

    surface.SetAlphaMultiplier(anim * LovelyHud.Fade())
    D.Panel(x, y, w, h, radius, c.Background, color)

    local cy = y + padY
    for i, row in ipairs(rows) do
        if i > 1 then cy = cy + S(2) end
        D.Text(row.text, row.font, x + w / 2, cy, row.color, TEXT_ALIGN_CENTER)
        cy = cy + D.FontHeight(row.font)
    end

    if info.hint then
        if #rows > 0 then cy = cy + S(8) end
        local hx = math.Round(x + (w - hintW) / 2)
        D.Badge(hx, cy, keyW, hintH, K.Tint(c.Text, 30), S(6))
        D.Text(key, captionFont, hx + keyW / 2, cy + hintH / 2, c.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        D.Text(info.hint, textFont, hx + keyW + S(8), cy + hintH / 2, c.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    surface.SetAlphaMultiplier(1)
end

local window          -- the door menu while it's open
local seen = { at = -1 } -- the door DarkRP asked about last, and when
local card = { anim = 0 }

-- DarkRP asks before it writes on the door you look at: the card instead
hook.Add("HUDDrawDoorData", "LovelyHud_Doors", function(ent)
    if not Active() then return end
    seen.ent, seen.at = ent, RealTime()
    return true
end)

-- DarkRP asks every frame while you look at the door, so the card fades out once it stops
hook.Add("HUDPaint", "LovelyHud_Doors", function()
    if not Active() then
        card.anim = 0
        return
    end

    local show = false
    if IsValid(seen.ent) and RealTime() - seen.at < 0.1 and not IsValid(window) then
        local info = Describe(seen.ent)
        if info.show then card.info, show = info, true end
    end
    card.anim = D.Approach(card.anim, show and 1 or 0, show and 12 or 16, RealFrameTime())
    if card.anim < 0.01 or not card.info then return end
    if hook.Run("HUDShouldDraw", "LovelyHud_Doors") == false then return end

    DrawCard(card.info, card.anim)
end)

------------------------------------------------------------------------
-- The door menu (DarkRP's keys menu: entities/weapons/keys/cl_menu.lua in DarkRP)
------------------------------------------------------------------------

local function Run(...)
    RunConsoleCommand("darkrp", ...)
end

-- The ownable door or vehicle you look at, close enough (and only that one, when ent is given)
local function LookedAt(ent)
    local ply = LocalPlayer()
    local trace = ply:GetEyeTrace()
    local hit = trace.Entity
    if not IsValid(hit) or ent and hit ~= ent or not hit:isKeysOwnable() then return end
    if trace.HitPos:DistToSqr(ply:EyePos()) > RANGE then return end
    return hit
end

local function SortedPlayers()
    local list = player.GetAll()
    table.sort(list, function(a, b) return string.lower(a:Nick()) < string.lower(b:Nick()) end)
    return list
end

-- The menu's buttons, in the order and under the conditions of DarkRP's menu.
-- run: does it, page: opens a page of the window, close: the window closes afterwards.
local function Actions(ent, access)
    local me = LocalPlayer()
    local vehicle = ent:IsVehicle()
    local list = {}

    if ent:isKeysOwnedBy(me) then
        list[#list + 1] = { label = vehicle and L"Sell vehicle" or L"Sell door", icon = "sell", run = function() Run("toggleown") end, close = true }
        list[#list + 1] = { label = L"Add owner", icon = "addowner", page = "add" }
        list[#list + 1] = { label = L"Remove owner", icon = "removeowner", page = "remove", disabled = not ent:isMasterOwner(me) }
    end
    if access then
        local blocked = ent:getKeysNonOwnable()
        list[#list + 1] = { label = blocked and L"Allow ownership" or L"Disallow ownership", icon = blocked and "allow" or "disallow",
            run = function() Run("toggleownable") end, close = true }
    end
    if access and (ent:isKeysOwned() or ent:getKeysNonOwnable() or ent:getKeysDoorGroup()) or ent:isKeysOwnedBy(me) then
        list[#list + 1] = { label = L"Set title", icon = "title", page = "title" }
    end
    if not ent:isKeysOwned() and not ent:getKeysNonOwnable() and not ent:getKeysDoorGroup() and not ent:getKeysDoorTeams()
        or not ent:isKeysOwnedBy(me) and ent:isKeysAllowedToOwn(me) then
        list[#list + 1] = { label = vehicle and L"Buy vehicle" or L"Buy door", icon = "buy", run = function() Run("toggleown") end, close = true, accent = true }
    end
    if access then
        list[#list + 1] = { label = L"Door group", icon = "doorgroup", page = "group" }
    end
    return list
end

local PAGE_TITLES = { add = "Add owner", remove = "Remove owner", title = "Set title", group = "Door group" }

local function Build(ent, access, startPage)
    local p = K.Palette()
    local c = p.c
    local W = S(400)
    local pad, headH = S(K.PAD), S(K.HEAD)
    local innerW, tileH, gap = W - pad * 2, S(46), S(8)
    local page = "main"

    local function Title()
        if page ~= "main" then return L(PAGE_TITLES[page]) end
        return ent:getKeysTitle() or (ent:IsVehicle() and L"Vehicle" or L"Door")
    end

    local opts = { w = W, h = S(240), toggleBind = "gm_showteam", titleRoom = 0 }
    opts.title = Title()
    opts.subtitle = function()
        local info = Describe(ent)
        if not info.status then return "" end
        return info.names and info.status .. " · " .. info.names or info.status
    end
    opts.think = function()
        -- like DarkRP's menu: it closes when you look away or walk off
        if not IsValid(ent) or not LookedAt(ent) then window.Close() return end
        opts.title = Title()
    end

    local frame = K.Window(p, opts)
    window = frame

    local body = vgui.Create("EditablePanel", frame)
    body:SetPos(pad, headH)

    -- the window takes the height of its page and keeps its middle where it was
    local function Fit(h)
        local tall = headH + h + pad
        frame.homeY = math.Clamp(frame.homeY - math.Round((tall - frame:GetTall()) / 2), 0, math.max(ScrH() - tall, 0))
        frame:SetTall(tall)
        body:SetSize(innerW, h)
    end

    local ShowPage

    -- A full-width button: icon, text, and an arrow when it opens a page
    local function Tile(action, y)
        local tile = vgui.Create("DButton", body)
        tile:SetText("")
        tile:SetPos(0, y)
        tile:SetSize(innerW, tileH)
        tile.hover = 0
        tile.Paint = function(self, w, h)
            self.hover = K.Approach(self.hover, self:IsHovered() and not action.disabled and 1 or 0, 14)
            local alpha = surface.GetAlphaMultiplier()
            if action.disabled then surface.SetAlphaMultiplier(alpha * 0.4) end

            local r = S(10)
            D.RoundedBox(r, 0, 0, w, h, action.accent and K.Tint(c.Accent, 46) or c.Track)
            if self.hover > 0.01 then D.RoundedBox(r, 0, 0, w, h, K.Tint(c.Text, 10 * self.hover)) end
            if self:IsDown() and not action.disabled then D.RoundedBox(r, 0, 0, w, h, K.Tint(K.BLACK, 30)) end

            local x, color = S(14), action.accent and c.Accent or c.Text
            local icon = D.Icons[action.icon]
            if not icon:IsError() then -- (its picture may not be there yet)
                local size = S(18)
                D.Icon(icon, x + size / 2, h / 2, size, action.accent and c.Accent or c.TextDim)
                x = x + size + S(10)
            end
            D.Text(D.FitText(action.label, "LovelyHud_Value", w - x - S(34)), "LovelyHud_Value", x, h / 2, color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if action.page then D.Text("›", "LovelyHud_Value", w - S(16), h / 2, c.TextDim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER) end

            if action.disabled then surface.SetAlphaMultiplier(alpha) end
        end
        tile.DoClick = function()
            if action.disabled then return end
            if action.page then return ShowPage(action.page) end
            action.run()
            if action.close then frame.Close() end
        end
        return tile
    end

    -- "‹ Back" at the top of the other pages; returns the height it takes
    local function Back()
        local link = K.Link(p, body, "‹  " .. L"Back", function() ShowPage("main") end)
        link:SetPos(0, 0)
        return link:GetTall() + S(12)
    end

    local function Caption(text, y)
        local label = vgui.Create("EditablePanel", body)
        label:SetPos(0, y)
        label:SetSize(innerW, S(22))
        label:SetMouseInputEnabled(false)
        label.Paint = function(_, _, h) D.Text(D.Upper(text), "LovelyHud_Caption", S(2), h / 2, c.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
        return S(26)
    end

    local pages = {}

    pages.main = function()
        local y = 0
        for _, action in ipairs(Actions(ent, access)) do
            Tile(action, y)
            y = y + tileH + gap
        end
        return math.max(y - gap, 0)
    end

    -- Players to add as co-owners, or to take off the door
    local function PlayersPage(adding)
        local y = Back()
        local list = {}
        for _, ply in ipairs(SortedPlayers()) do
            local fits
            if adding then
                fits = not ent:isKeysOwnedBy(ply) and not ent:isKeysAllowedToOwn(ply)
            else
                fits = ent:isKeysOwnedBy(ply) and not ent:isMasterOwner(ply) or ent:isKeysAllowedToOwn(ply)
            end
            if fits then list[#list + 1] = ply end
        end

        if #list == 0 then
            local empty = vgui.Create("EditablePanel", body)
            empty:SetPos(0, y)
            empty:SetSize(innerW, S(40))
            empty.Paint = function(_, w, h) D.Text(L"No one available", "LovelyHud_Small", w / 2, h / 2, c.TextDim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
            return y + S(40)
        end

        local rowH, rowGap = S(44), S(6)
        local listH = math.min(#list * (rowH + rowGap) - rowGap, S(300))
        local scroll = vgui.Create("DScrollPanel", body)
        scroll:SetPos(0, y)
        scroll:SetSize(innerW, listH)
        K.ThinScrollbar(scroll, c.Track)

        for _, ply in ipairs(list) do
            local row = vgui.Create("DButton", scroll)
            row:SetText("")
            row:Dock(TOP)
            row:DockMargin(0, 0, #list * (rowH + rowGap) - rowGap > listH and S(8) or 0, rowGap)
            row:SetTall(rowH)
            row.hover = 0
            local avatar = K.Avatar(row, ply, S(30), S(8))
            avatar:SetPos(S(8), math.floor((rowH - S(30)) / 2))
            row.Paint = function(self, w, h)
                self.hover = K.Approach(self.hover, self:IsHovered() and 1 or 0, 14)
                D.RoundedBox(S(10), 0, 0, w, h, c.Track)
                if self.hover > 0.01 then D.RoundedBox(S(10), 0, 0, w, h, K.Tint(c.Text, 10 * self.hover)) end
                if not IsValid(ply) then return end
                local x = S(8) + S(30) + S(12)
                D.Text(D.FitText(ply:Nick(), "LovelyHud_Small", w - x - S(110)), "LovelyHud_Small", x, h / 2, c.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                local job = team.GetName(ply:Team())
                D.Text(D.FitText(job, "LovelyHud_Caption", S(100)), "LovelyHud_Caption", w - S(14), h / 2, team.GetColor(ply:Team()), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
            row.DoClick = function()
                if not IsValid(ply) then return end
                Run(adding and "ao" or "ro", ply:SteamID())
                ShowPage("main")
            end
        end
        return y + listH
    end

    pages.add = function() return PlayersPage(true) end
    pages.remove = function() return PlayersPage(false) end

    pages.title = function()
        local y = Back()
        local box, entry = K.Field(p, body, L"Title")
        box:SetPos(0, y)
        box:SetSize(innerW, S(40))
        entry:SetText(ent:getKeysTitle() or "")

        local function Save()
            Run("title", entry:GetText())
            frame.Close()
        end
        entry.OnEnter = Save
        local save = K.Button(p, body, L"Save", "accent", Save)
        save:SetPos(innerW - save:GetWide(), y + S(40) + S(12))
        timer.Simple(0, function() if IsValid(entry) then entry:RequestFocus() end end)
        return y + S(40) + S(12) + save:GetTall()
    end

    -- Admins: a door group, or the jobs that may own the door (several at once)
    pages.group = function()
        local y = Back()
        local scroll = vgui.Create("DScrollPanel", body)
        scroll:SetPos(0, y)
        K.ThinScrollbar(scroll, c.Track)
        local canvas = vgui.Create("EditablePanel", scroll)
        canvas:Dock(TOP)

        local cy = 0
        local function Section(title, chips)
            local label = vgui.Create("EditablePanel", canvas)
            label:SetPos(0, cy)
            label:SetSize(innerW, S(22))
            label:SetMouseInputEnabled(false)
            label.Paint = function(_, _, h) D.Text(D.Upper(title), "LovelyHud_Caption", S(2), h / 2, c.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
            cy = K.Flow(chips, 0, cy + S(28), innerW - S(10), S(8)) + S(16)
        end

        local groups = { K.Chip(p, canvas, L"None", {
            selected = function() return not ent:getKeysDoorGroup() end,
            click = function() Run("togglegroupownable") end,
        }) }
        local names = {}
        for name in pairs(RPExtraTeamDoors or {}) do names[#names + 1] = name end
        table.sort(names)
        for _, name in ipairs(names) do
            groups[#groups + 1] = K.Chip(p, canvas, name, {
                selected = function() return ent:getKeysDoorGroup() == name end,
                click = function() Run("togglegroupownable", name) end,
            })
        end
        Section(L"Door group", groups)

        local jobs = {}
        for index, job in ipairs(RPExtraTeams or {}) do
            jobs[#jobs + 1] = K.Chip(p, canvas, job.name, {
                dot = job.color,
                selected = function()
                    local teams = ent:getKeysDoorTeams()
                    return teams ~= nil and teams[index] == true
                end,
                click = function() Run("toggleteamownable", tostring(index)) end,
            })
        end
        if #jobs > 0 then Section(L"Jobs", jobs) end

        local contentH = cy - S(16)
        canvas:SetTall(contentH)
        local listH = math.min(contentH, S(360))
        scroll:SetSize(innerW, listH)
        return y + listH
    end

    ShowPage = function(name)
        page = name
        opts.title = Title()
        body:Clear()
        Fit(pages[name]())
    end

    ShowPage(startPage or "main")
    return frame
end

-- Opens the menu for the door you look at; runs its only button right away when it has just one
local function OpenMenu(access)
    if IsValid(window) and not window.closing then return end
    local ent = LookedAt()
    if not ent then return end

    local actions = Actions(ent, access)
    if #actions == 0 then return end
    if #actions == 1 then
        if actions[1].run then return actions[1].run() end
        Build(ent, access, actions[1].page)
    else
        Build(ent, access)
    end
    hook.Call("onKeysMenuOpened", nil, ent, window)
end

------------------------------------------------------------------------
-- Taking over from DarkRP
------------------------------------------------------------------------

local original = LovelyHud.DoorsOriginal or {} -- DarkRP's own menu, kept across Lua refreshes
LovelyHud.DoorsOriginal = original

local function TakeOver()
    if not DarkRP or not DarkRP.openKeysMenu then return end
    original.open = original.open or DarkRP.openKeysMenu

    function DarkRP.openKeysMenu(um)
        if not Active() then return original.open(um) end
        if not CAMI then return OpenMenu(LocalPlayer():IsAdmin()) end
        CAMI.PlayerHasAccess(LocalPlayer(), "DarkRP_ChangeDoorSettings", function(allowed) OpenMenu(allowed == true) end)
    end

    -- the server opens the menu with a user message (F2, reload with the keys); DarkRP hooked
    -- its own function there, so the message gets pointed at the new one
    usermessage.Hook("KeysMenu", function(um) DarkRP.openKeysMenu(um) end)
end

hook.Add("Initialize", "LovelyHud_Doors", TakeOver)
hook.Add("InitPostEntity", "LovelyHud_Doors", TakeOver)
if GAMEMODE then TakeOver() end -- this file was reloaded while playing


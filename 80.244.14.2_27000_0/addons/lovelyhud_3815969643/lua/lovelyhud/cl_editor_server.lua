-- oink.industries
-- lua source: addons/lovelyhud_3815969643/lua/lovelyhud/cl_editor_server.lua
--[[
    lovelyHud – Editor: Server tab (superadmins only)
    What sh_config.lua sets, changed in-game: what lovelyHud takes over, the size of the HUD, who
    may customize it, the chat command and which ranks count as admins. Changes go to the server
    right away, everyone gets them, and they stay after a restart (sh_serverconfig.lua).
]]

local UI = LovelyHud.UI
local U = UI.U
local C = UI.Colors
local D = LovelyHud.Draw
local L = LovelyHud.L

local CONFIRM = 3      -- seconds the reset waits for its second click
local SEND_EVERY = 0.4 -- changes wait this long and go together (a slider sends while you drag)

-- What lovelyHud can take over (darkrp: only on DarkRP servers)
local FEATURES = {
    { key = "Hud", label = "HUD display" },
    { key = "WeaponSelector", label = "Weapon selection" },
    { key = "Scoreboard", label = "Scoreboard" },
    { key = "AdminMenu", label = "Admin menu" },
    { key = "F4Menu", label = "F4 menu", darkrp = true },
    { key = "Doors", label = "Doors", darkrp = true },
    { key = "Chat", label = "Chat" },
    { key = "Voice", label = "Who's talking" },
    { key = "Killfeed", label = "Kill feed" },
    { key = "Banners", label = "Agenda and banners", darkrp = true },
    { key = "Locations", label = "Locations" },
    { key = "ShowDarkRP", label = "Job, money and salary on the HUD", darkrp = true },
}

-- Sliders in percent
local SLIDERS = {
    { key = "Scale", label = "Size", min = 70, max = 150 },
    { key = "LowHealth", label = "Heartbeat below", min = 0, max = 50 },
    { key = "LowAmmo", label = "Low ammo below", min = 0, max = 50 },
}

------------------------------------------------------------------------
-- Sending changes
------------------------------------------------------------------------

local pending -- changes on their way to the server: { option = value }

local function Change(key, value)
    if not pending then
        pending = {}
        timer.Simple(SEND_EVERY, function()
            local changes = pending
            pending = nil
            if changes then LovelyHud.SendServerConfig(changes) end
        end)
    end
    pending[key] = value
end

-- A table option (ranks, who edits) with the changes that are still on their way
local function Pending(key)
    if pending and pending[key] ~= nil then return pending[key] end
    return table.Copy(LovelyHud.Config[key])
end

-- Keeps a control on the server's value. It only moves when that value changes, so your own
-- change doesn't jump back while it's on its way, and changes from other superadmins show up.
local function Follow(panel, get, show)
    local seen = get()
    local think = panel.Think
    panel.Think = function(self)
        if think then think(self) end
        local now = get()
        if now ~= seen then
            seen = now
            show(now)
        end
    end
end

------------------------------------------------------------------------
-- Rows
------------------------------------------------------------------------

local function SwitchRow(card, text, value, onChange)
    local row = UI.Row(card)
    local switch = UI.Switch(row, value, onChange)
    switch:Dock(RIGHT)
    switch:DockMargin(0, U(9), U(16), U(9))
    local label = UI.Label(row, text)
    label:Dock(FILL)
    label:DockMargin(U(16), 0, 0, 0)
    return switch
end

-- Its label and value above a slider
local function SliderRow(card, text, min, max, value, show, onChange)
    local row = UI.Row(card, U(78))
    local separator = row.Paint
    local slider = UI.Slider(row, min, max, value, onChange)
    row.Paint = function(self, w, h)
        separator(self, w, h)
        draw.SimpleText(text, "LovelyHud_UI", U(16), U(14), C.text)
        draw.SimpleText(show(slider.value), "LovelyHud_UI", w - U(16), U(14), C.sub, TEXT_ALIGN_RIGHT)
    end
    row.PerformLayout = function(_, w, h)
        slider:SetPos(U(12), h - U(38))
        slider:SetSize(w - U(24), U(28))
    end
    return slider
end

------------------------------------------------------------------------
-- The tab
------------------------------------------------------------------------

function LovelyHud.BuildServerTab(parent)
    local scroll = UI.ScrollPanel(parent)
    local config = LovelyHud.Config

    -- The master switch. Flipping it builds the editor again (the other tabs come and go).
    UI.Section(scroll, L"Master switch")
    local masterCard = UI.Card(scroll)
    local master = SwitchRow(masterCard, "lovelyHud", config.Enabled ~= false, function(on) Change("Enabled", on) end)
    Follow(master, function() return LovelyHud.Config.Enabled ~= false end, function(on) master:SetValue(on) end)
    UI.FitCard(masterCard)
    UI.Note(scroll, L"Off, lovelyHud is off for everyone without uninstalling it: GMod's, DarkRP's or other addons' HUD, chat, scoreboard and menus come back. Superadmins can still open this tab with the chat command and turn it back on.")
    if config.Enabled == false then return scroll end -- the rest only matters while it's on

    -- What lovelyHud takes over
    UI.Section(scroll, L"Features")
    local features = UI.Card(scroll)
    for _, feature in ipairs(FEATURES) do
        if not feature.darkrp or DarkRP then
            local key = feature.key
            local switch = SwitchRow(features, L(feature.label), config[key] ~= false, function(on) Change(key, on) end)
            Follow(switch, function() return LovelyHud.Config[key] ~= false end, function(on) switch:SetValue(on) end)
        end
    end
    UI.FitCard(features)
    UI.Note(scroll, L"Turned off, GMod's, DarkRP's or the admin mod's own version comes back, or another addon's takes over.")

    -- The HUD of everyone: its size, when the heart beats, when ammo turns red
    UI.Section(scroll, L"HUD")
    local hud = UI.Card(scroll)
    local function Percent(v) return v .. " %" end
    for _, option in ipairs(SLIDERS) do
        local key = option.key
        local function Get() return math.Round(LovelyHud.Config[key] * 100) end
        local slider
        slider = SliderRow(hud, L(option.label), option.min, option.max, Get(), Percent, function(v) Change(key, v / 100) end)
        Follow(slider, Get, function(v)
            if not slider.dragging then slider:SetValue(v) end
        end)
    end
    UI.FitCard(hud)
    UI.Note(scroll, L"Size counts for everyone's HUD. The heart beats below that much health, the ammo turns red below that much of a clip.")

    -- Who may customize the HUD in this gamemode
    local mode = LovelyHud.Gamemode()
    UI.Section(scroll, L"Who customizes the HUD")
    local whoCard = UI.Card(scroll)
    local who = UI.Segmented(UI.Row(whoCard), { L"Everyone", L"Admins" }, function(index)
        local editing = Pending("Editing")
        editing[mode] = index == 1 and "everyone" or "admins"
        Change("Editing", editing)
    end)
    local function Who() return LovelyHud.Config.Editing[mode] == "everyone" and 1 or 2 end
    who.selected, who.anim = Who(), Who()
    who:Dock(FILL)
    who:DockMargin(U(8), U(6), U(8), U(6))
    Follow(who, Who, function(index) who.selected = index end)
    UI.FitCard(whoCard)
    UI.Note(scroll, L"Everyone: each player makes their own HUD, and admins can set one for everyone too. Admins: only admins customize it, and everyone sees what they save.")

    -- The chat command that opens the editor
    UI.Section(scroll, L"Chat command")
    local commandCard = UI.Card(scroll)
    local box, entry = UI.TextEntry(UI.Row(commandCard), "!hud")
    box:Dock(FILL)
    box:DockMargin(U(12), U(7), U(12), U(7))
    entry:SetText(config.ChatCommand)

    local function Apply()
        local command = LovelyHud.CleanOption("ChatCommand", entry:GetText())
        if command and command ~= LovelyHud.Config.ChatCommand then Change("ChatCommand", command) end
        entry:SetText(command or LovelyHud.Config.ChatCommand)
    end
    local baseLoseFocus = vgui.GetControlTable("DTextEntry").OnLoseFocus
    entry.OnEnter = Apply
    entry.OnLoseFocus = function(self)
        Apply()
        if baseLoseFocus then baseLoseFocus(self) end
    end
    Follow(entry, function() return LovelyHud.Config.ChatCommand end, function(command)
        if not entry:HasFocus() then entry:SetText(command) end
    end)
    UI.FitCard(commandCard)
    UI.Note(scroll, L"Opens this editor. For players who may not use it, it just goes through as normal chat.")

    -- Which ranks count as admins (users never do, superadmins always)
    UI.Section(scroll, L"Admin ranks")
    local ranksCard = UI.Card(scroll)
    for _, name in ipairs(LovelyHud.KnownRanks(config.AdminGroups)) do
        if name == "superadmin" then
            local row = UI.Row(ranksCard)
            local always = UI.Label(row, L"Always", "LovelyHud_UI", C.sub)
            always:SizeToContents()
            always:Dock(RIGHT)
            always:DockMargin(0, 0, U(16), 0)
            local label = UI.Label(row, LovelyHud.PrettyRank(name))
            label:Dock(FILL)
            label:DockMargin(U(16), 0, 0, 0)
        elseif name ~= "user" then
            local switch = SwitchRow(ranksCard, LovelyHud.PrettyRank(name), config.AdminGroups[name] == true, function(on)
                local groups = Pending("AdminGroups")
                groups[name] = on or nil
                Change("AdminGroups", groups)
            end)
            Follow(switch, function() return LovelyHud.Config.AdminGroups[name] == true end, function(on) switch:SetValue(on) end)
        end
    end
    UI.FitCard(ranksCard)
    UI.Note(scroll, L"These ranks count as admins for lovelyHud: they can save the HUD for everyone and mark areas. Superadmins can always do everything, this tab included.")

    -- Back to sh_config.lua, with a second click to be sure
    local resetCard = UI.Card(scroll)
    resetCard:DockMargin(U(16), U(16), U(16), 0)
    local reset = vgui.Create("DButton", UI.Row(resetCard))
    reset:SetText("")
    reset:Dock(FILL)
    reset.armed = 0
    reset.Paint = function(self, w, h)
        if self:IsDown() then surface.SetAlphaMultiplier(0.5) end
        local text = RealTime() < self.armed and L"Click again to reset everything" or L"Reset server settings"
        draw.SimpleText(D.FitText(text, "LovelyHud_UI", w - U(32)), "LovelyHud_UI", U(16), h / 2, C.danger, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        surface.SetAlphaMultiplier(1)
    end
    reset.DoClick = function(self)
        if RealTime() >= self.armed then
            self.armed = RealTime() + CONFIRM
            return
        end
        self.armed = 0
        pending = nil
        LovelyHud.SendServerConfig(nil, true)
    end
    UI.FitCard(resetCard)
    UI.Note(scroll, L"Everything here applies to everyone on the server right away and stays after a restart.")

    return scroll
end


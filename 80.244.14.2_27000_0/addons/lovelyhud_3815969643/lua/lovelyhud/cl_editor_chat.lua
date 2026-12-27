-- oink.industries
-- lua source: addons/lovelyhud_3815969643/lua/lovelyhud/cl_editor_chat.lua
--[[
    lovelyHud – Editor: Chat tab (superadmins only)
    Icons in front of names in the chat, per rank and per job, plus rank tags and the time.
    Changes go to the server right away and everyone sees them.
]]

local UI = LovelyHud.UI
local U = UI.U
local C = UI.Colors
local D = LovelyHud.Draw
local L = LovelyHud.L

local allIcons -- every icon GMod comes with (materials/icon16)

local function AllIcons()
    if not allIcons then
        allIcons = {}
        for _, name in ipairs(file.Find("materials/icon16/*.png", "GAME") or {}) do
            allIcons[#allIcons + 1] = "icon16/" .. name
        end
        table.sort(allIcons)
    end
    return allIcons
end

local materials = {}
local function Mat(path)
    materials[path] = materials[path] or Material(path, "smooth")
    return materials[path]
end

-- "admin" becomes "Admin"; for ranks, short ones like "vip" become "VIP" (like the chat's tags)
local function Pretty(name, rank)
    if rank and #name <= 3 then return string.upper(name) end
    return (string.gsub(name, "^%l", string.upper))
end

function LovelyHud.PrettyRank(name)
    return Pretty(name, true)
end

local function DrawIcon(path, x, y, size)
    surface.SetMaterial(Mat(path))
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawTexturedRect(x, y, size, size)
end

-- Every rank the server knows: from the admin mod (CAMI), the players online and `extra` (rank
-- names as keys). Superadmin and admin first, the rest by name, user last. (The Server tab too.)
function LovelyHud.KnownRanks(extra)
    local others, seen = {}, { superadmin = true, admin = true, user = true }
    local function Add(name)
        if isstring(name) and name ~= "" and not seen[name] then
            seen[name] = true
            others[#others + 1] = name
        end
    end

    if CAMI and CAMI.GetUsergroups then
        for name in pairs(CAMI.GetUsergroups()) do Add(name) end
    end
    for _, ply in ipairs(player.GetAll()) do Add(ply:GetUserGroup()) end
    for name in pairs(extra or {}) do Add(name) end
    table.sort(others, function(a, b) return string.lower(a) < string.lower(b) end)

    local list = { "superadmin", "admin" }
    for _, name in ipairs(others) do list[#list + 1] = name end
    list[#list + 1] = "user"
    return list
end

-- DarkRP's jobs (or the gamemode's teams)
local function Jobs(config)
    local list, seen = {}, {}
    for index, info in SortedPairs(team.GetAllTeams()) do
        if index > 0 and index < 1000 and isstring(info.Name) and not seen[info.Name] then
            seen[info.Name] = true
            list[#list + 1] = info.Name
        end
    end
    for name in SortedPairs(config.jobs) do
        if not seen[name] then
            seen[name] = true
            list[#list + 1] = name
        end
    end
    return list
end

------------------------------------------------------------------------
-- Icon picker: a sheet over the editor window with a search and all of GMod's icons
------------------------------------------------------------------------

local function OpenPicker(title, current, onPick)
    local win = LovelyHud.EditorWindow
    if not IsValid(win) then return end

    local sheet = vgui.Create("EditablePanel", win)
    sheet:SetSize(win:GetWide(), win:GetTall())
    sheet:SetZPos(100)
    sheet:SetAlpha(0)
    sheet.anim = 0
    sheet.Think = function(self)
        self.anim = UI.Animate(self.anim, self.closing and 0 or 1, self.closing and 20 or 14)
        self:SetAlpha(math.Round(255 * self.anim))
        if self.closing and self.anim < 0.03 then self:Remove() end
    end
    sheet.Paint = function(_, w, h) D.RoundedBox(U(18), 0, 0, w, h, C.bg) end
    local function Close() sheet.closing = true end

    local header = vgui.Create("EditablePanel", sheet)
    header:Dock(TOP)
    header:SetTall(U(64))
    header.Paint = function(_, w, h)
        draw.SimpleText(D.FitText(title, "LovelyHud_UI_Title", w - U(80)), "LovelyHud_UI_Title", U(20), h / 2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local close = vgui.Create("DButton", header)
    close:SetText("")
    close:SetSize(U(30), U(30))
    close.hover = 0
    close.Paint = function(self, w, h)
        self.hover = UI.Animate(self.hover, self:IsHovered() and 1 or 0)
        draw.SimpleText("×", "LovelyHud_UI_Close", w / 2, h / 2, UI.LerpColor(self.hover, C.sub, C.danger), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    close.DoClick = Close
    header.PerformLayout = function(_, w, h)
        close:SetPos(w - U(16) - close:GetWide(), math.floor((h - close:GetTall()) / 2))
    end

    local searchBox, search = UI.TextEntry(sheet, L"Search icons")
    searchBox.Paint = function(_, w, h) D.RoundedBox(U(10), 0, 0, w, h, C.card) end -- white on the grey sheet
    searchBox:Dock(TOP)
    searchBox:DockMargin(U(16), 0, U(16), U(10))
    searchBox:SetTall(U(36))

    local none = UI.Button(sheet, L"No icon", "secondary-danger", function()
        onPick(nil)
        Close()
    end)
    none:Dock(BOTTOM)
    none:DockMargin(U(16), U(10), U(16), U(16))

    local scroll = UI.ScrollPanel(sheet)
    scroll:Dock(FILL)
    scroll:DockMargin(U(16), 0, U(10), 0)

    local cell = U(40)
    local shown = AllIcons()
    local grid = vgui.Create("EditablePanel", scroll)
    grid:Dock(TOP)
    grid:SetCursor("hand")
    grid.cols = 1

    -- as many columns as fit, as tall as all the rows
    grid.PerformLayout = function(self, w)
        self.cols = math.max(math.floor(w / cell), 1)
        local tall = math.max(math.ceil(#shown / self.cols) * cell, cell)
        if self:GetTall() ~= tall then self:SetTall(tall) end
    end

    search.OnChange = function(self)
        local query = string.lower(string.Trim(self:GetText()))
        shown = {}
        for _, path in ipairs(AllIcons()) do
            if query == "" or string.find(path, query, 8, true) then shown[#shown + 1] = path end
        end
        grid:InvalidateLayout()
    end

    -- only the rows you can see get drawn (there are about a thousand icons)
    grid.Paint = function(self)
        local _, top = self:LocalToScreen(0, 0)
        local _, scrollTop = scroll:LocalToScreen(0, 0)
        local first = math.max(math.floor((scrollTop - top) / cell), 0)
        local last = math.ceil((scrollTop - top + scroll:GetTall()) / cell)
        local mx, my = self:CursorPos()
        local size = U(16)
        self.hovered = nil

        for row = first, last do
            for col = 0, self.cols - 1 do
                local path = shown[row * self.cols + col + 1]
                if not path then break end

                local x, y = col * cell, row * cell
                local over = self:IsHovered() and mx >= x and mx < x + cell and my >= y and my < y + cell
                if over then self.hovered = path end
                if path == current then
                    D.RoundedBox(U(10), x + U(2), y + U(2), cell - U(4), cell - U(4), C.accent)
                elseif over then
                    D.RoundedBox(U(10), x + U(2), y + U(2), cell - U(4), cell - U(4), C.fill)
                end
                DrawIcon(path, x + math.floor((cell - size) / 2), y + math.floor((cell - size) / 2), size)
            end
        end

        if #shown == 0 then
            draw.SimpleText(L"No icon found", "LovelyHud_UI", self:GetWide() / 2, cell / 2, C.sub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    grid.OnMousePressed = function(self, code)
        if code ~= MOUSE_LEFT or not self.hovered then return end
        onPick(self.hovered)
        Close()
    end
end

------------------------------------------------------------------------
-- The tab
------------------------------------------------------------------------

function LovelyHud.BuildChatTab(parent)
    local scroll = UI.ScrollPanel(parent)
    local config = table.Copy(LovelyHud.ChatConfig)

    local function Save()
        LovelyHud.SendChatConfig(config)
    end

    UI.Section(scroll, L"Chat")
    local card = UI.Card(scroll)
    for _, option in ipairs({ { "Rank tags", "tags" }, { "Time in front", "timestamps" } }) do
        local row = UI.Row(card)
        local switch = UI.Switch(row, config[option[2]] == true, function(on)
            config[option[2]] = on
            Save()
        end)
        switch:Dock(RIGHT)
        switch:DockMargin(0, U(9), U(16), U(9))

        local label = UI.Label(row, L(option[1]))
        label:Dock(FILL)
        label:DockMargin(U(16), 0, 0, 0)
    end
    UI.FitCard(card)
    UI.Note(scroll, L"Everything here applies to everyone on the server right away.")

    -- a row per rank or job: its icon, its name, tap to choose
    local function IconSection(title, names, map, ranks)
        if #names == 0 then return end
        UI.Section(scroll, title)

        local section = UI.Card(scroll)
        for _, name in ipairs(names) do
            local row = UI.Row(section)
            local button = vgui.Create("DButton", row)
            button:SetText("")
            button:Dock(FILL)
            button.Paint = function(self, w, h)
                if self:IsDown() then surface.SetAlphaMultiplier(0.5) end
                local size, x = U(16), U(16)
                local icon = map[name]
                if icon then
                    DrawIcon(icon, x, math.floor((h - size) / 2), size)
                else
                    -- no icon yet: just a faint dot where it would be
                    local dot = U(6)
                    D.RoundedBox(dot / 2, x + (size - dot) / 2, math.floor((h - dot) / 2), dot, dot, C.line)
                end
                draw.SimpleText(D.FitText(Pretty(name, ranks), "LovelyHud_UI", w - x - size - U(110)), "LovelyHud_UI", x + size + U(12), h / 2, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(L(icon and "Change" or "Choose"), "LovelyHud_UI", w - U(16), h / 2, C.accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                surface.SetAlphaMultiplier(1)
            end
            button.DoClick = function()
                OpenPicker(L("Icon for {1}", Pretty(name, ranks)), map[name], function(path)
                    map[name] = path
                    Save()
                end)
            end
        end
        UI.FitCard(section)
    end

    IconSection(L"Rank icons", LovelyHud.KnownRanks(config.ranks), config.ranks, true)
    IconSection(L(DarkRP and "Job icons" or "Team icons"), Jobs(config), config.jobs)
    UI.Note(scroll, L"Icons show up in front of the name in the chat. With both, the rank's comes first.")

    return scroll
end


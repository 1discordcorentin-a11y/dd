-- oink.industries
-- lua source: addons/lovelyhud_3815969643/lua/lovelyhud/cl_editor_locations.lua
--[[
    lovelyHud – Editor: Locations tab (admins)
    The areas of this map: rename them (tap the name), remove them (×, then confirm), and a button
    that hands you the toolgun with the Locations tool to mark new ones.
]]

local UI = LovelyHud.UI
local U = UI.U
local C = UI.Colors
local D = LovelyHud.Draw
local L = LovelyHud.L

local UNITS_PER_METER = 52.49
local CONFIRM = 3 -- seconds a "Remove?" or "click again" waits for the second click

local function Send(name, write)
    net.Start(name)
    if write then write() end
    net.SendToServer()
end

-- One area: pin, its name (an inline text field), and × to remove it
local function AreaRow(list, zone)
    local row = UI.Row(list)
    local separator = row.Paint
    row.Paint = function(self, w, h)
        separator(self, w, h)
        D.Icon(D.Mat.Pin, U(28), h / 2, U(18), C.accent)
    end

    local remove = vgui.Create("DButton", row)
    remove:SetText("")
    remove:Dock(RIGHT)
    remove:SetWide(U(44))
    remove.hover, remove.armed = 0, 0
    local armedW = math.max(U(96), D.TextWidth(L"Remove?", "LovelyHud_UI_Bold") + U(28))
    remove.Paint = function(self, w, h)
        self.hover = UI.Animate(self.hover, self:IsHovered() and 1 or 0)
        if RealTime() < self.armed then
            draw.SimpleText(L"Remove?", "LovelyHud_UI_Bold", w - U(14), h / 2, C.danger, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        else
            draw.SimpleText("×", "LovelyHud_UI_Close", w / 2, h / 2, UI.LerpColor(self.hover, C.sub, C.danger), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    remove.Think = function(self)
        local wide = RealTime() < self.armed and armedW or U(44)
        if self:GetWide() ~= wide then self:SetWide(wide) end
    end
    remove.DoClick = function(self)
        if RealTime() < self.armed then
            Send("lovelyhud_zone_remove", function() net.WriteUInt(zone.id, 16) end)
        else
            self.armed = RealTime() + CONFIRM
        end
    end

    local entry = vgui.Create("DTextEntry", row)
    entry:Dock(FILL)
    entry:DockMargin(U(48), U(8), U(4), U(8))
    entry:SetFont("LovelyHud_UI")
    entry:SetDrawLanguageID(false)
    entry:SetText(zone.name)
    entry.Paint = function(self, w, h)
        if self:HasFocus() then D.RoundedBox(U(8), 0, 0, w, h, C.bg) end
        self:DrawTextEntryText(C.text, C.accent, C.text)
    end

    local function Rename()
        local name = string.Trim(entry:GetText())
        if name == "" or name == zone.name then
            entry:SetText(zone.name)
            return
        end
        Send("lovelyhud_zone_rename", function()
            net.WriteUInt(zone.id, 16)
            net.WriteString(name)
        end)
    end
    local baseLoseFocus = vgui.GetControlTable("DTextEntry").OnLoseFocus
    entry.OnEnter = Rename
    entry.OnLoseFocus = function(self)
        Rename()
        if baseLoseFocus then baseLoseFocus(self) end
    end
end

function LovelyHud.BuildLocationsTab(parent)
    local scroll = UI.ScrollPanel(parent)

    -- the areas, rebuilt whenever the server sends new ones
    UI.Section(scroll, L"Areas on this map")
    local list = UI.Card(scroll)

    local function Fill()
        if not IsValid(list) then return end
        list:Clear()
        if #LovelyHud.Zones == 0 then
            local label = UI.Label(UI.Row(list), L"No areas yet", "LovelyHud_UI", C.sub)
            label:Dock(FILL)
            label:DockMargin(U(16), 0, 0, 0)
        end
        for _, zone in ipairs(LovelyHud.Zones) do AreaRow(list, zone) end
        UI.FitCard(list)
        scroll:GetCanvas():InvalidateLayout()
        scroll:InvalidateLayout()
    end
    Fill()
    hook.Add("LovelyHud_ZonesChanged", list, Fill)
    UI.Note(scroll, L"Tap a name to rename it. Where areas overlap, the smaller one counts, so a shop inside the city shows the shop.")

    -- the toolgun with the Locations tool (the editor closes, so unsaved HUD changes would be lost)
    local markCard = UI.Card(scroll)
    markCard:DockMargin(U(16), U(16), U(16), 0)
    local mark = vgui.Create("DButton", UI.Row(markCard))
    mark:SetText("")
    mark:Dock(FILL)
    mark.armed = 0
    mark.Paint = function(self, w, h)
        if self:IsDown() then surface.SetAlphaMultiplier(0.5) end
        local warn = RealTime() < self.armed
        local text = D.FitText(warn and L"Unsaved changes get lost: click again" or L"Mark new areas with the toolgun", "LovelyHud_UI", w - U(32))
        draw.SimpleText(text, "LovelyHud_UI", U(16), h / 2, warn and C.danger or C.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        surface.SetAlphaMultiplier(1)
    end
    mark.DoClick = function(self)
        if LovelyHud.EditorChanged() and RealTime() >= self.armed then
            self.armed = RealTime() + CONFIRM
            return
        end
        RunConsoleCommand("gmod_toolmode", "lovelyhud_location")
        Send("lovelyhud_zone_tool")
        LovelyHud.CloseEditor(false)
    end
    UI.FitCard(markCard)
    UI.Note(scroll, L"Left click the first corner of an area, then the opposite corner, and give it a name. Right click removes the area you look at, R starts over. Open this menu again to see the list.")

    -- how high new areas reach above the corners you click
    UI.Section(scroll, L"Height")
    local heightCard = UI.Card(scroll)
    local heightRow = UI.Row(heightCard, U(78))
    local cvar = GetConVar("lovelyhud_location_height")
    local meters = math.Round((cvar and cvar:GetFloat() or 300) / UNITS_PER_METER)

    heightRow.Paint = function(_, w)
        draw.SimpleText(L"New areas reach up", "LovelyHud_UI", U(16), U(14), C.text)
        draw.SimpleText(meters .. " m", "LovelyHud_UI", w - U(16), U(14), C.sub, TEXT_ALIGN_RIGHT)
    end
    local slider = UI.Slider(heightRow, 1, 60, meters, function(value)
        meters = value
        RunConsoleCommand("lovelyhud_location_height", tostring(math.Round(value * UNITS_PER_METER)))
    end)
    heightRow.PerformLayout = function(_, w, h)
        slider:SetPos(U(12), h - U(38))
        slider:SetSize(w - U(24), U(28))
    end
    UI.FitCard(heightCard)
    UI.Note(scroll, L"Measured from the higher of the two corners. Make it as high as the tallest building in the area.")

    return scroll
end


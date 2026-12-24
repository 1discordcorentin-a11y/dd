-- oink.industries
-- lua source: addons/onyx_scoreboard/lua/onyx/modules/scoreboard/ui/cl_frame.lua
-- by p1ng :D
-- LockDown chrome (LDUI blur/bevel) — features unchanged

local LD = onyx.scoreboard.LD
local C = LD and LD.C
local S = LD and LD.S

--[[------------------------------
// ANCHOR Frame
--------------------------------]]
local PANEL = {}

function PANEL:Init()
    local title = onyx.utf8.upper(onyx.scoreboard:GetOptionValue('title') or 'SCOREBOARD')
    self:SetTitle(title)

    self.blur = onyx.scoreboard.IsBlurActive()

    if (onyx.scoreboard.StyleLDFrame) then
        onyx.scoreboard.StyleLDFrame(self, 'CLEARANCE // SCOREBOARD')
    end

    self.container = self:Add('onyx.Panel')
    self.container.Paint = nil

    local railW = (S and S(52)) or onyx.ScaleTall(52)
    self.sidebar = self:Add('onyx.MiniSidebar')
    self.sidebar:SetContainer(self.container)
    self.sidebar:SetWide(railW)
    self.sidebar:DockPadding(0, (S and S(6)) or 6, 0, 0)

    if (C) then
        self.sidebar.Paint = function(_, w, h)
            -- Soft rail; leave BR shell cut free via parent DockPadding
            surface.SetDrawColor(C.inset.r, C.inset.g, C.inset.b, 180)
            surface.DrawRect(0, 0, w, h)
            surface.SetDrawColor(C.border)
            surface.DrawRect(w - 1, 0, 1, h)
        end
    end

    self.sidebar.OnTabAdded = function(sidebar, tab)
        if (onyx.scoreboard.StyleLDRailTab) then
            onyx.scoreboard.StyleLDRailTab(tab)
        else
            tab:SetRoundness(0)
            tab:SetHiddenLabels(true)
            tab:SetTall(sidebar:GetWide())
        end
    end

    self.sidebar:AddTab({
        name = '<PLAYERS>',
        desc = '',
        icon = 'onyx_scoreboard/player_list.png',
        class = 'onyx.Scoreboard.PlayerList'
    })

    CAMI.PlayerHasAccess(LocalPlayer(), 'onyx_scoreboard_edit', function(bAllowed)
        if (bAllowed and IsValid(self)) then
            self.sidebar:AddTab({
                name = '<ADMIN>',
                desc = '',
                icon = 'onyx_scoreboard/settings_admin.png',
                onClick = function()
                    onyx.scoreboard.OpenAdminSettings()
                    self:Remove()
                    return false
                end
            })
        end
    end)

    self.sidebar:ChooseTab(1)
end

function PANEL:PerformLayout(w, h)
    local cut = (onyx.scoreboard.GetLDShellCut and onyx.scoreboard.GetLDShellCut()) or 0
    local margin = (S and S(10)) or onyx.ScaleTall(10)
    local headerH = (S and S(56)) or 56

    -- 4-corner bevel clearance (opaque children must not cover the cuts)
    self:DockPadding(cut, 0, cut, cut)

    if (IsValid(self.divHeader)) then
        self.divHeader:Dock(TOP)
        self.divHeader:SetTall(headerH)
    end

    if (IsValid(self.sidebar)) then
        self.sidebar:Dock(LEFT)
        self.sidebar:DockMargin(0, 0, 0, 0)
    end

    if (IsValid(self.container)) then
        self.container:Dock(FILL)
        self.container:DockMargin(margin, margin, margin, margin)
    end
end

function PANEL:Paint(w, h)
    if (onyx.scoreboard.PaintLDShell) then
        onyx.scoreboard.PaintLDShell(self, w, h)
        return
    end

    if (self.blur) then
        onyx.DrawBlurExpensive(self, 9)
        draw.RoundedBox(8, 0, 0, w, h, Color(16, 16, 16, 230))
    else
        self.BaseClass.Paint(self, w, h)
    end
end

function PANEL:Think()
    if (self.closeDisabled) then
        local bindButtonName = input.LookupBinding('+showscores', true)
        local bindButtonInt = bindButtonName and input.GetKeyCode(bindButtonName)
        if (not bindButtonInt) then return end

        local newState = input.IsKeyDown(bindButtonInt)
        if (self.oldState == nil) then
            self.oldState = newState
        elseif (self.oldState ~= newState) then
            if (newState) then
                self:Remove()
            end
            self.oldState = newState
        end
    end
end

onyx.gui.Register('onyx.Scoreboard.Frame', PANEL, 'onyx.Frame')


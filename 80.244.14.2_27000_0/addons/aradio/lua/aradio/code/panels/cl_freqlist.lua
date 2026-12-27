-- oink.industries
-- lua source: addons/aradio/lua/aradio/code/panels/cl_freqlist.lua
local PANEL = {}

function PANEL:Init()
    local oldSelf = self

    local logo = vgui.Create("DLabel", self)
    logo:SetSize(self:GetTall(), self:GetTall())
    logo:SetPos(self:GetWide() - self:GetTall()*0.57, 0)
    logo:SetText("!")
    logo:SetFont("aradio_SVG_230")
    logo:SetTextColor(aradio.Colors.Text)
    logo:SetAlpha(25)

    local container = vgui.Create("DScrollPanel", self)
    container:Dock(FILL)
    container:DockMargin(0, self:GetTall()*0.05, 0, self:GetTall()*0.05)

    local title_available = container:Add("DLabel")
    title_available:Dock(TOP)
    title_available:SetText(aradio.L("Available"))
    title_available:SetFont("aradio_Roboto_30")
    title_available:SetTextColor(aradio.Colors.Text120)
    title_available:DockMargin(0, self:GetTall()*0.05, 0, 0)
    title_available:SetTall(select(2, title_available:GetContentSize()))

    for k, v in pairs(aradio.Channels) do
        if !aradio.Config.RadioGroups[k] then
            if !v.password then
                local chan = container:Add("DLabel")
                chan:Dock(TOP)
                chan:SetText(k)
                chan:SetFont("aradio_Roboto_45")
                chan:DockMargin(0, self:GetTall()*0.05, 0, 0)
                chan:aradio_AlphaHover()
                chan:SetTall(select(2, chan:GetContentSize()))
                chan:SetMouseInputEnabled(true)

                function chan:DoClick()
                    oldSelf:EndSelection(k)
                    oldSelf.back:DoClick()
                end
            else
                local containerText = container:Add("DPanel")
                containerText:SetPaintBackground(false)
                containerText:Dock(TOP)
                containerText:DockMargin(0, self:GetTall()*0.05, 0, 0)

                local lock = vgui.Create("DPanel", containerText)
                lock:SetPaintBackground(false)
                lock:Dock(LEFT)
                lock:SetWide(0)
                lock:SetAlpha(0)

                local chan = vgui.Create("DLabel", containerText)
                chan:SetText(k)
                chan:SetFont("aradio_Roboto_45")
                chan:Dock(FILL)
                chan:aradio_AlphaHover()
                chan:SetMouseInputEnabled(true)
                containerText:SetTall(select(2, chan:GetContentSize()))

                local subLock = vgui.Create("DLabel", lock)
                subLock:SetFont("aradio_SVG_30")
                subLock:SetText("!")
                subLock:SetTextColor(aradio.Colors.Text)
                subLock:SetSize(containerText:GetTall(), containerText:GetTall())
                subLock:SetContentAlignment(5)
                subLock:SetMouseInputEnabled(false)

                local subLockW = -select(1, subLock:GetContentSize())
                subLock:SetPos( subLockW, 0)

                // Keep old animations
                local oldEnter = chan.OnCursorEntered
                local oldExit = chan.OnCursorExited

                function chan:OnCursorEntered()
                    oldEnter(self)
                    lock:SizeTo(self:GetTall(), -1, 0.5, 0, 0.5)
                    lock:AlphaTo(255, 0.5)
                    subLock:MoveTo(0, 0, 0.5, 0, 0.5)
                end

                function chan:OnCursorExited()
                    oldExit(self)
                    lock:SizeTo(0, -1, 0.5, 0, 0.5)
                    lock:AlphaTo(0, 0.5)
                    subLock:MoveTo(subLockW, 0, 0.5, 0, 0.5)
                end

                function chan:DoClick()
                    oldSelf:EndSelection(k)
                    oldSelf.back:DoClick()
                end
            end
        end
    end

    local title_unavailable = container:Add("DLabel")
    title_unavailable:Dock(TOP)
    title_unavailable:SetText(aradio.L("Restrained"))
    title_unavailable:SetFont("aradio_Roboto_30")
    title_unavailable:SetTextColor(aradio.Colors.Text120)
    title_unavailable:DockMargin(0, self:GetTall()*0.05, 0, 0)
    title_unavailable:SetTall(select(2, title_available:GetContentSize()))

    local localteam = team.GetName(LocalPlayer():Team())

    for k, v in pairs(aradio.Channels) do
        if aradio.Config.RadioGroups[k] and aradio.Config.RadioGroups[k][localteam] then
            local chan = container:Add("DLabel")
            chan:Dock(TOP)
            chan:SetText(k)
            chan:SetFont("aradio_Roboto_45")
            chan:DockMargin(0, self:GetTall()*0.05, 0, 0)
            chan:aradio_AlphaHover()
            chan:SetTall(select(2, chan:GetContentSize()))

            function chan:DoClick()
                oldSelf:EndSelection(k)
                oldSelf.back:DoClick()
            end
        end
    end

    -- remove unavailable text if it's empty
    local child = container:GetCanvas():GetChildren()
    if child[#child] == title_unavailable then
        title_unavailable:Remove()
    end

    self:ToggleBack(true)
    self:aradio_RemoveCursor()
end

vgui.Register("aradioFreqList", PANEL, "aradioSkeleton")

-- oink.industries
-- lua source: addons/aradio/lua/aradio/code/panels/cl_freqcreate.lua
local PANEL = {}

local matFreq = Material("akulla/aradio/freq.png")
local clr_white25 = Color(255, 255, 255, 25)

function PANEL:Init()
    local logo = vgui.Create("DPanel", self)
    logo:Dock(TOP)
    logo:DockMargin(0, self:GetTall()*0.125, 0, self:GetTall()*0.025)
    logo:SetTall(self:GetTall()*0.2)

    function logo:Paint(w, h)
        surface.SetMaterial(matFreq)
        surface.SetDrawColor(clr_white25)
        surface.DrawTexturedRect(w/2-h/2, 0, h, h)
    end

    local title = vgui.Create("DLabel", self)
    title:SetText(aradio.L("FreqChoice"))
    title:Dock(TOP)
    title:SetFont("aradio_Roboto_45")
    title:DockMargin(0, 0, 0, self:GetTall()*0.025)
    title:SetTall(select(2, title:GetTextSize()))
    title:SetContentAlignment(5)
    title:SetTextColor(color_white)

    surface.SetFont("aradio_Roboto_30")
    local txtw, txth = surface.GetTextSize(aradio.L("FreqList") .. " " .. aradio.L("FreqContinue"))

    local containerButtons = vgui.Create("DPanel", self)
    containerButtons:Dock(BOTTOM)
    containerButtons:SetPaintBackground(false)
    containerButtons:SetTall(txth)
    containerButtons:DockMargin((self:GetWide() - txtw - txth/2)/2, 0, 0, 0)

    local listButton = vgui.Create("DButton", containerButtons)
    listButton:SetText(aradio.L("FreqList"))
    listButton:Dock(LEFT)
    listButton:SetFont("aradio_Roboto_30")
    listButton:DockMargin(0, 0, 0, self:GetTall()*0.05)
    listButton:aradio_AlphaHover()
    listButton:SetWide(listButton:GetTextSize())
    listButton:SetPaintBackground(false)

    local cr = vgui.Create("DButton", containerButtons)
    cr:SetText(aradio.L("FreqContinue"))
    cr:Dock(LEFT)
    cr:SetFont("aradio_Roboto_30")
    cr:DockMargin(txth, 0, 0, self:GetTall()*0.05)
    cr:aradio_AlphaHover()
    cr:SetWide(cr:GetTextSize())
    cr:SetPaintBackground(false)

    local containerAuth = vgui.Create("DPanel", self)
    containerAuth:Dock(FILL)
    containerAuth:DockMargin(0, self:GetTall()*0.05, 0, 0)
    containerAuth:InvalidateLayout(true)
    containerAuth:SetPaintBackground(false)

    // Divide this in two ( Width )
    local containerAuthText = vgui.Create("DPanel", containerAuth)
    containerAuthText:SetPaintBackground(false)
    containerAuthText:Dock(LEFT)
    containerAuthText:SetWide(self:GetWide()/2 - self:GetWide()*0.02)

    local containerAuthEntry = vgui.Create("DPanel", containerAuth)
    containerAuthEntry:SetPaintBackground(false)
    containerAuthEntry:Dock(FILL)
    containerAuthEntry:DockMargin(self:GetWide()*0.04, 0, 0, 0)

    // Infos on Auth Logs
    local Info_AuthID = vgui.Create("DLabel", containerAuthText)
    Info_AuthID:Dock(TOP)
    Info_AuthID:SetFont("aradio_Roboto_30")
    Info_AuthID:SetText(aradio.L("FreqID"))
    Info_AuthID:SetTall(Info_AuthID:GetTall())
    Info_AuthID:DockMargin(0, 0, 0, Info_AuthID:GetTall()*0.25)
    Info_AuthID:SetContentAlignment(6)
    Info_AuthID:SetTextColor(aradio.Colors.Text120)

    local Info_AuthPW = vgui.Create("DLabel", containerAuthText)
    Info_AuthPW:Dock(TOP)
    Info_AuthPW:SetText(aradio.L("Password"))
    Info_AuthPW:SetFont("aradio_Roboto_30")
    Info_AuthPW:SizeToContentsY()
    Info_AuthPW:SetContentAlignment(6)
    Info_AuthPW:SetTextColor(aradio.Colors.Text120)

    // Auth Logs
    local AuthID = vgui.Create("DLabel", containerAuthEntry)
    AuthID:Dock(TOP)
    AuthID:SetText(aradio.L("Name"))
    AuthID:SetFont("aradio_Roboto_30")
    AuthID:SetTall(AuthID:GetTall())
    AuthID:DockMargin(0, 0, 0, AuthID:GetTall()*0.25)
    AuthID:SetTextColor(aradio.Colors.Text)
    AuthID:SetMouseInputEnabled(true)
    AuthID.DoClick = function(self) self:ARadio_AskTextEntry(self:GetText(), 16) end

    local AuthPW = vgui.Create("DLabel", containerAuthEntry)
    AuthPW:Dock(TOP)
    AuthPW:SetText(aradio.L("Password"))
    AuthPW:SetFont("aradio_Roboto_30")
    AuthPW:SizeToContentsY()
    AuthPW:SetTextColor(aradio.Colors.Text)
    AuthPW:SetMouseInputEnabled(true)
    AuthPW.DoClick = function(self) self:ARadio_AskTextEntry(self:GetText(), 16) end

    containerAuthEntry:SizeToContentsY()

    function listButton:DoClick()
        local p = vgui.Create("aradioFreqList", aradio.MainDerma)

        function p:EndSelection(text)
            AuthID:SetText(text)
        end
    end

    function cr:DoClick()
        -- check it's not same as translation
        local name = AuthID:GetText()
        local chan = aradio.Channels[name]

        // Joining channel
        if chan then
            if aradio.Config.RadioGroups[name] and !aradio.Config.RadioGroups[name][team.GetName(LocalPlayer():Team())] then
                aradio:Notif("Join_BadTeam")
                return
            elseif chan.hasPassword and !AuthPW:GetText() then
                aradio:Notif("Join_MissingPassword")
                return
            end
        end

        if !name then
            aradio:Notif("ChannelNameInvalid")
            return
        elseif LocalPlayer().aradioChannelID then
            aradio:Notif("AlreadyInAChannel")
            return
        elseif string.len(name) > 16 then
            aradio:Notif("ChannelTooLong")
            return
        elseif string.len(name) < 2 then
            aradio:Notif("ChannelTooShort")
            return
        end

        net.Start("aradio:ChannelUpdate")
            net.WriteBool(false)
            net.WriteString(AuthID:GetText())
            net.WriteString(AuthPW:GetText())
        net.SendToServer()
    end

    self:aradio_RemoveCursor()
end

vgui.Register("aradioFreqCreate", PANEL, "aradioSkeleton")

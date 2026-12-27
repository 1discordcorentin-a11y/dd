-- oink.industries
-- lua source: addons/aradio/lua/aradio/code/panels/cl_freqmenu.lua
local PANEL = {}
local cache_clrblue = aradio.Colors.TextBlue
local cache_clrwhite = aradio.Colors.Text
local localplyPos

local function hammer_to_meters(vec1, vec2)
    return math.floor(vec1:Distance(vec2) / 52.49) .. "m"
end

--[[
    It's a weird style, but it's made so every margin and size is calculated automatically,
        really easier to made adjustements during dev
]]--

local funcList = {
    {
        logo = "\'",
        func = function()
            net.Start("aradio:VoiceUpdate")
                net.WriteBool(false)
            net.SendToServer()
        end,
        state = "Muted",
        lang = aradio.L("UserMuted"),
    },

    {
        logo = "(",
        func = function()
            net.Start("aradio:VoiceUpdate")
                net.WriteBool(true)
            net.SendToServer()
        end,
        state = "Hear",
        lang = aradio.L("UserHear"),
    },

    {
        logo = "&",
        func = function()
            net.Start("aradio:ChannelUpdate")
                net.WriteBool(true)
            net.SendToServer()
        end,
        lang = aradio.L("UserExit"),
    },

    {
        logo = "%",
        lang = aradio.L("UserGPS"),
        func = function()
            vgui.Create("aradioGPS", aradio.MainDerma)
        end
    },
}

function PANEL:Init()
    local plylist_container = vgui.Create("DPanel", self)
    plylist_container:Dock(RIGHT)
    plylist_container:SetWide(self:GetWide() * 0.2626)

    local cpyBg2 = aradio.Colors.Bg2
    function plylist_container:Paint(w, h)
        surface.SetDrawColor(cpyBg2)
        surface.DrawRect(0, 0, w, h)
    end

    local plylist_title = vgui.Create("DLabel", plylist_container)
    plylist_title:SetText(aradio.Lang.Online)
    plylist_title:Dock(TOP)
    plylist_title:SetFont("aradio_Roboto_30")

    local th = select(2, plylist_title:GetTextSize())
    plylist_title:DockMargin(th/2, th/2, 0, th/2)
    plylist_title:SetTall(th)

    local plylist_separator = vgui.Create("DPanel", plylist_container)
    plylist_separator:Dock(TOP)
    plylist_separator:DockMargin(plylist_container:GetWide()/10, 0, plylist_container:GetWide()/10, th/2)
    plylist_separator:SetTall(2)

    local cpyGrey = aradio.Colors.Grey
    function plylist_separator:Paint(w, h)
        surface.SetDrawColor(aradio.Colors.Grey)
        surface.DrawRect(0, 0, w, h)
    end

    local plylist_scroll = vgui.Create("DScrollPanel", plylist_container)
    plylist_scroll:DockMargin(th/2, 0, th/2, th/2)
    plylist_scroll:Dock(FILL)

    // Cache things
    self.LocalPlayer = LocalPlayer()

    local sbar = plylist_scroll:GetVBar()
    function sbar:Paint() end
    function sbar.btnUp:Paint() end
    function sbar.btnDown:Paint() end

    function sbar.btnGrip:Paint(w, h)
        draw.RoundedBox(0, 0, 0, w, h, color_white)
    end

    local t = {}

    function plylist_scroll:addPlayer(ply)
        if !IsValid(ply) or !ply.Nick then return end
        local pnl = plylist_scroll:Add("DPanel")
        pnl:Dock(TOP)
        pnl:SetPaintBackground(false)

        local plyName = vgui.Create("DLabel", pnl)
        plyName:Dock(TOP)
        plyName:SetText(ply:Nick())
        plyName:SetFont("aradio_Roboto_30")
        plyName:SetTall(select(2, plyName:GetTextSize()))
        plyName:SetTextColor(cache_clrwhite)

        local plyMeter = vgui.Create("DLabel", pnl)
        plyMeter:Dock(TOP)
        plyMeter:SetText(ply:Nick())
        plyMeter:SetFont("aradio_Roboto_20")
        plyMeter:SetTall(select(2, plyMeter:GetTextSize()))
        plyMeter:SetContentAlignment(6)
        plyMeter:SetTextColor(cache_clrwhite)
        plyMeter:SetMouseInputEnabled(true)
        pnl.plyMeter = plyMeter

        local plyMute = vgui.Create("DLabel", plyMeter)
        plyMute:Dock(LEFT)
        plyMute:SetFont("aradio_SVG_19")
        plyMute:SetText(ply:IsMuted() and "\'" or ")")
        plyMute:SetWide(plyMute:GetContentSize())
        plyMute:SetContentAlignment(5)
        plyMute:SetTextColor(aradio.Colors.Text60)
        plyMute:aradio_AlphaHover()

        function plyMute:DoClick()
            if IsValid(ply) then
                ply:SetMuted(!ply:IsMuted())
                ply.aradiomuted = ply:IsMuted()
                plyMute:SetText(ply:IsMuted() and "\'" or ")")
            end
        end

        pnl:SetTall(plyName:GetTall() + plyMeter:GetTall())

        function pnl:Think()
            if !localplyPos then return end

            if !IsValid(ply) then
                self:Remove()
            else
                if ply:IsSpeaking() and plyName:GetTextColor() != cache_clrblue then
                    plyName:SetTextColor(cache_clrblue)
                elseif !ply:IsSpeaking() and plyName:GetTextColor() != cache_clrwhite then
                    plyName:SetTextColor(cache_clrwhite)
                end

                plyMeter:SetText(hammer_to_meters(localplyPos, ply:GetPos()))
            end
        end

        t[ply:UserID()] = pnl
    end

    function plylist_scroll:removePlayer(ply)
        if t and t[ply:UserID()] then
            t[ply:UserID()]:Remove()
        end
    end

    function plylist_scroll:getMeterPanelPlayer(ply)
        if t and t[ply:UserID()] then
            return t[ply:UserID()].plyMeter
        end
    end

    aradio.playerscrolllist = plylist_scroll

    for k, v in ipairs(aradio.Channels[LocalPlayer().aradioChannelID].members) do
        if v == LocalPlayer() then continue end
        plylist_scroll:addPlayer(v)
    end

    local option_container = vgui.Create("DPanel", self)
    option_container:Dock(TOP)
    option_container:DockMargin(self:GetWide() * 0.1, self:GetTall()*0.25, self:GetWide() * 0.1, self:GetTall()*0.1)
    option_container:SetTall(self:GetTall()*0.3)
    option_container:SetPaintBackground(false)

    local freqTitle = vgui.Create("DLabel", self)
    freqTitle:Dock(TOP)
    freqTitle:SetFont("aradio_Roboto_30")
    freqTitle:SetText(aradio.L("FreqName", LocalPlayer().aradioChannelID))
    freqTitle:SetTextColor(aradio.Colors.Text)
    freqTitle:SetContentAlignment(5)
    freqTitle:SetTall(select(2, freqTitle:GetContentSize()))

    if freqTitle:GetContentSize() > (self:GetWide() - plylist_container:GetWide()) * 0.9 then
        freqTitle:SetFont("aradio_Roboto_25")
    end

    local freqDesc = vgui.Create("DLabel", self)
    freqDesc:Dock(TOP)
    freqDesc:SetFont("aradio_Roboto_30")
    freqDesc:SetText("")
    freqDesc:SetTextColor(aradio.Colors.Text120)
    freqDesc:SetContentAlignment(5)
    freqDesc:SetTall(select(2, freqDesc:GetContentSize()))

    local pnlw = self:GetWide()*0.8 - plylist_container:GetWide()
    local marginw = (pnlw - table.Count(funcList)*option_container:GetTall())/4

    for k, v in ipairs(funcList) do
        local but = vgui.Create("DLabel", option_container)
        but:Dock(LEFT)
        but:SetWide(option_container:GetTall())
        but:SetText(v.logo)
        but:SetFont("aradio_SVG_70")
        but:SetContentAlignment(5)
        but:SetMouseInputEnabled(true)
        but:SetTextColor(aradio.Colors.Text180)
        but.aradioButton = true

        if v.state then
            function but:Think()
                self:SetTextColor(aradio["state" .. v.state] and aradio.Colors.Blue or (self:IsHovered() and aradio.Colors.Text or aradio.Colors.Text120))
            end
        else
            but:aradio_AlphaHover()
        end

        // Keep old animations
        local oldEnter = but.OnCursorEntered
        local oldExit = but.OnCursorExited

        function but:OnCursorEntered()
            freqDesc:SetText(v.lang)
            oldEnter(self)
        end

        function but:OnCursorExited()
            timer.Simple(0, function()
                local p = vgui.GetHoveredPanel()
                if IsValid(p) and !p.aradioButton and IsValid(freqDesc) then
                    freqDesc:SetText("")
                end
            end)

            oldExit(self)

            if v.state then
                but:SetTextColor(aradio["state" .. v.state] and aradio.Colors.Blue or aradio.Colors.Text120)
            end
        end

        function but:DoClick()
            if v.state then
                if !aradio.NetCD(LocalPlayer(), "StateChange", 0.5) then return end
                aradio["state" .. v.state] = !aradio["state" .. v.state]
                but:SetTextColor(aradio["state" .. v.state] and aradio.Colors.Blue or aradio.Colors.Text)
            end

            v.func(but)
        end

        if k != 1 then
            but:DockMargin(marginw, 0, marginw, 0)
        end
    end

    self:aradio_RemoveCursor()
end

function PANEL:Think()
    localplyPos = self.LocalPlayer:GetPos()
end

vgui.Register("aradioFreqMenu", PANEL, "aradioSkeleton")

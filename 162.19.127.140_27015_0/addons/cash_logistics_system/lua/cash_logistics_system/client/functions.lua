-- oink.industries
-- lua source: addons/cash_logistics_system/lua/cash_logistics_system/client/functions.lua
local CONFIG = UBS_GLOBAL.Cfg
local LANG = UBS_GLOBAL.Lang
local UBS = UBS || {}

--| Fonts

UBS.lastScrH = 0

function UBS_GLOBAL:InitFonts()
    -- Non responsive fonts

    if UBS.lastScrH == 0 then
        surface.CreateFont("UBS.18", {font = "Rajdhani Regular", size = 18, weight = 500, antialias = true})
        surface.CreateFont("UBS.24", {font = "Rajdhani Regular", size = 24, weight = 500, antialias = true})
        surface.CreateFont("UBS.32", {font = "Rajdhani Bold", size = 32, weight = 600, antialias = true})
        surface.CreateFont("UBS.48", {font = "Rajdhani Bold", size = 48, weight = 600, antialias = true})
    end

    -- Responsive fonts

    local h = ScrH()
    if (ScrH()==UBS.lastScrH) then return end

    UBS.lastScrH = ScrH()

    surface.CreateFont("UBS.Small", {font = "Rajdhani Regular", size = math.ceil(h*.02), weight = 500, antialias = true})
    surface.CreateFont("UBS.Regular", {font = "Rajdhani Regular", size = math.ceil(h*.022), weight = 500, antialias = true})
    surface.CreateFont("UBS.Big", {font = "Rajdhani Bold", size = math.ceil(h*.024), weight = 500, antialias = true})
    surface.CreateFont("UBS.Subtitle", {font = "Rajdhani Bold", size = math.ceil(h*.056), weight = 500, antialias = true})
end

UBS_GLOBAL:InitFonts()

--| Mission stop

function UBS:MissionStop()
    UBS_GLOBAL.ClientInMission = nil

    if CONFIG.RemoveVehicleOnStop then
        hook.Remove("HUDPaint", "UBS_VanToScreen")
    end

    hook.Remove("HUDPaint", "UBS_ManagerToScreen")
    hook.Remove("HUDPaint", "UBS_SafeboxToScreen")

    timer.Destroy("UBS_MissionTimer")

    if !IsValid(UBS.Infos) then return end

    UBS.Infos:AlphaTo(0, .5, 0)

    UBS.Infos:MoveTo(-UBS.Infos:GetWide(), (ScrH()*.5) - (UBS.Infos:GetTall()*.5), .5, 0, .5, function()
        if IsValid(UBS.Infos) then
            UBS.Infos:Remove()
        end
    end)
end

--| Mission start / GUI

UBS.TDelay = {[1] = 1, [2] = 0}

function UBS:MissionStart(key)
    if (!key || !isnumber(key)) then return end
    if !CONFIG["Mission"][key] then return end

    local mission = CONFIG["Mission"][key]

    timer.Destroy("UBS_MissionTimer")
    timer.Create("UBS_MissionTimer", mission["time"], 1, function() UBS:MissionStop() end)

    surface.SetFont("UBS.Regular")
    local title = string.upper(LANG["mission"].." "..LANG["inProgress"].." ["..mission["name"].."]")

    local tW, tH = surface.GetTextSize(title)
    tW = (tW + (tH*2))

    if IsValid(UBS.Infos) then UBS.Infos:Remove() end

    UBS.Infos = vgui.Create("UBS_MissionInfos")

    local Infos = UBS.Infos
    Infos:SetSize(tW, (ScrH()*.14))
    Infos:SetPos(-Infos:GetWide(), (ScrH()*.5) - (UBS.Infos:GetTall()*.5))
    Infos:MoveTo((ScrH()*.02), (ScrH()*.5) - (UBS.Infos:GetTall()*.5), .5, 0, .5)
    Infos:SetMissionTitle(title)
    Infos.tCol = CONFIG.Colors[1]

    tW, tH = nil, nil

    function Infos:PaintOver(w, h)
        local timeLeft = (timeLeft || timer.TimeLeft("UBS_MissionTimer"))
        local p = (p || 0)
        local t = (UBS["TDelay"][2]-CurTime())

        if timeLeft then
            if (t<0) then
                timeLeft = (timer.TimeLeft("UBS_MissionTimer") || 0)
                UBS["TDelay"][2] = (CurTime()+UBS["TDelay"][1])
            end

            if (timeLeft<30) then
                if (self.tCol~=CONFIG.Colors[7]) then self.tCol = CONFIG.Colors[6] end
            end

            p = ((timeLeft/mission["time"])*w)
        end

        if timeLeft then
            local fTime = string.FormattedTime(timeLeft, "%02i:%02i")

            surface.SetDrawColor(self.tCol)
            surface.DrawRect(0, (h*.24), p, (h*.02))
      
            draw.SimpleText(fTime, "UBS.Big", (w*.5), (h*.45), self.tCol, 1, 3)
            draw.SimpleText(DarkRP.formatMoney(mission["transfer"]), "UBS.Big", (w*.5), (h*.8), CONFIG.Colors[1], 1, 3)
        end
    end

    UBS_GLOBAL.ClientInMission = true
end

--| _G

function UBS_GLOBAL:MissionStart(key) return UBS:MissionStart(key) end
function UBS_GLOBAL:MissionStop() return UBS:MissionStop() end

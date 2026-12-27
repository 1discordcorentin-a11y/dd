-- oink.industries
-- lua source: addons/lovelyhud_3815969643/lua/lovelyhud/cl_locations.lua
--[[
    lovelyHud – Locations

    Admins mark areas of the map with the Locations tool (toolgun, from the editor's Locations tab)
    and name them: Airport, City, Industrial area, … The HUD shows the area you're in (the
    "Location" row), and when you walk into one, its name fades in at the top of the screen.
]]

local D = LovelyHud.Draw
local S = D.S
local K = LovelyHud.Kit
local L = LovelyHud.L

local cvEnabled = GetConVar("lovelyhud_enabled")

LovelyHud.Zones = LovelyHud.Zones or {}

local function Enabled()
    return LovelyHud.Config.Locations ~= false and LovelyHud.IsSupported()
end

net.Receive("lovelyhud_zones", function()
    local zones = {}
    for i = 1, net.ReadUInt(12) do
        local zone = { id = net.ReadUInt(16), name = net.ReadString(), min = net.ReadVector(), max = net.ReadVector() }
        local size = zone.max - zone.min
        zone.volume = size.x * size.y * size.z
        zones[i] = zone
    end
    LovelyHud.Zones = zones
    hook.Run("LovelyHud_ZonesChanged")
end)

-- Short messages from the server (area saved, removed, …): English with {1} for names, translated here
net.Receive("lovelyhud_notice", function()
    local text, kind, values = net.ReadString(), net.ReadString(), {}
    for i = 1, net.ReadUInt(4) do values[i] = net.ReadString() end
    LovelyHud.Notify(L(text, unpack(values)), kind, 3)
end)

-- The area at a position: the smallest one around it (a shop in the city counts as the shop)
function LovelyHud.ZoneAt(pos)
    local best
    for _, zone in ipairs(LovelyHud.Zones) do
        if pos:WithinAABox(zone.min, zone.max) and (not best or zone.volume < best.volume) then best = zone end
    end
    return best
end

------------------------------------------------------------------------
-- Where you are
------------------------------------------------------------------------

local announce = {} -- the area that's being announced and since when

local nextCheck = 0
hook.Add("Think", "LovelyHud_Location", function()
    local now = RealTime()
    if now < nextCheck then return end
    nextCheck = now + 0.25

    local ply = LocalPlayer()
    local zone = Enabled() and IsValid(ply) and LovelyHud.ZoneAt(ply:GetPos() + Vector(0, 0, 16))
    local name = zone and zone.name or nil
    if name == LovelyHud.Location then return end

    LovelyHud.Location = name -- the "Location" row shows it (cl_modules.lua)
    if name then announce.name, announce.start = name, now end
end)

------------------------------------------------------------------------
-- The name fading in when you enter an area
------------------------------------------------------------------------

local IN, HOLD, OUT = 0.5, 2.6, 0.8 -- seconds
local shadow = Color(0, 0, 0, 0)
local white = Color(255, 255, 255)

hook.Add("HUDPaint", "LovelyHud_LocationAnnounce", function()
    if not announce.name then return end
    local t = RealTime() - announce.start
    if t > IN + HOLD + OUT then
        announce.name = nil
        return
    end

    if not Enabled() or not cvEnabled:GetBool() then return end
    local settings = LovelyHud.GetSettings()
    if settings.announceLocation == false or hook.Run("HUDShouldDraw", "LovelyHud_Location") == false then return end

    local appear = math.Clamp(t / IN, 0, 1)
    local alpha = math.min(appear, math.Clamp((IN + HOLD + OUT - t) / OUT, 0, 1))
    alpha = alpha * LovelyHud.Fade() * LovelyHud.VehicleFade("announce")
    if alpha < 0.01 then return end

    local c = LovelyHud.GetTheme(settings).Colors
    local ease = 1 - (1 - appear) ^ 3
    local name = D.Case(announce.name)
    local font = "LovelyHud_Place"
    local cx = ScrW() / 2
    local y = math.Round(ScrH() * 0.2 + (1 - ease) * S(12)) -- rises a little while it appears

    surface.SetAlphaMultiplier(alpha)

    -- pin, name with a soft shadow, and a line that grows from the middle
    local icon = S(26)
    D.Icon(D.Mat.Pin, cx, y + icon / 2, icon, c.Accent)

    local textY = y + icon + S(6)
    shadow.a = 150
    D.Text(name, font, cx, textY + S(2), shadow, TEXT_ALIGN_CENTER)
    D.Text(name, font, cx, textY, white, TEXT_ALIGN_CENTER)

    local lineW = math.Round((D.TextWidth(name, font) + S(48)) * ease)
    D.Badge(math.Round(cx - lineW / 2), textY + D.FontHeight(font) + S(4), lineW, S(3), c.Accent)

    surface.SetAlphaMultiplier(1)
end)

------------------------------------------------------------------------
-- Naming a new area (the server asks after the second corner)
------------------------------------------------------------------------

local UNITS_PER_METER = 52.49

net.Receive("lovelyhud_zone_name", function()
    local min, max = net.ReadVector(), net.ReadVector()
    local size = max - min
    local meters = string.format("%d × %d m", math.Round(size.x / UNITS_PER_METER), math.Round(size.y / UNITS_PER_METER))

    if IsValid(LovelyHud.ZoneWindow) then LovelyHud.ZoneWindow:Remove() end

    local p = K.Palette()
    local W, H, pad = S(440), S(212), S(K.PAD)
    local win = K.Window(p, {
        w = W, h = H, title = L"New area",
        subtitle = function() return L("About {1}. Players see its name on their HUD.", meters) end,
    })
    LovelyHud.ZoneWindow = win

    local box, entry = K.Field(p, win, L"Name, e.g. Airport, City or Industrial area")
    box:SetPos(pad, S(K.HEAD) + S(4))
    box:SetSize(W - pad * 2, S(44))

    local function Save()
        local name = string.Trim(entry:GetText())
        if name == "" then return end
        net.Start("lovelyhud_zone_add")
        net.WriteString(name)
        net.WriteVector(min)
        net.WriteVector(max)
        net.SendToServer()
        win.Close()
    end

    local save = K.Button(p, win, L"Save", "accent", Save)
    local cancel = K.Button(p, win, L"Cancel", nil, function() win.Close() end)
    save:SetPos(W - pad - save:GetWide(), H - pad - save:GetTall())
    cancel:SetPos(W - pad - save:GetWide() - S(10) - cancel:GetWide(), H - pad - cancel:GetTall())

    entry.OnEnter = Save
    entry.OnChange = function(self)
        save.disabled = string.Trim(self:GetText()) == ""
    end
    entry:OnChange()
    entry:RequestFocus()
end)


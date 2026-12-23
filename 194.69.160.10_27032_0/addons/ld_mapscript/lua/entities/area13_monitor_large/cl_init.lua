-- oink.industries
-- lua source: addons/ld_mapscript/lua/entities/area13_monitor_large/cl_init.lua
include("shared.lua")

ENT.Lats = 32

local colors = {
    countdown = Color(255, 106, 112),
    background = Color(22,55,94),
    foreground = Color(255,255,255),
    text = Color(255,255,255),
    black = Color(0,0,0),
    green = Color(0,255,76),
    yellow = Color(255,153,0),
    red = Color(255,0,0),
}

surface.CreateFont("A13.Screen.Numbers", {
    font = "ConsoleText",
    size = 85
})

surface.CreateFont("A13.Screen.Small", {
    font = "ConsoleText",
    size = 30
})

surface.CreateFont("A13.Screen.Normal", {
    font = "ConsoleText",
    size = 75,
    weight = 600,
    italic = false,
})

surface.CreateFont("A13.Screen.Huge", {
    font = "ConsoleText",
    size = 160,
    weight = 600,
    italic = false,
})

surface.CreateFont("A13.Screen.Big", {
    font = "ConsoleText",
    size = 110,
    weight = 600,
    italic = false,
})

ENT.PlayingSound = false

local health
function ENT:Draw()
    if health == nil then return end

    self:DrawModel()

    local data = math.Round(self:GetData_Float1(), 4)
    local healthText = "STABLE"
    local healthColor = nil
    local bgColor = colors.background

    local melting = GetGlobalBool("LD.Reactor.Melting", false)
    if melting then
        healthText = "FUSION EN COURS"
        healthColor = colors.red
    elseif health == 5 then
        healthText = "STABLE"
        healthColor = colors.green
    elseif health == 4 then
        healthText = "INSTABLE"
        healthColor = colors.yellow
    elseif health == 3 then
        healthText = "ALERTE"
        healthColor = colors.yellow
    elseif health == 2 then
        healthText = "ALERTE"
        healthColor = colors.red
    elseif health == 1 then
        healthText = "CRITIQUE"
        --healthColor = colors.red
    elseif health == 0 then
        healthText = "À L’ARRÊT"
        healthColor = colors.red
    end

    if health <= 2 and health != 0 then
        bgColor = HSVToColor(0, 1, math.Round(CurTime()%1))

        healthColor = HSVToColor(0, 1, math.Round(-CurTime()%1))
    end

    local ang = self:LocalToWorldAngles(Angle(0,270,90))
    local pos = self:LocalToWorld(Vector(0,93,59.5))
    local w = 1850
    local h = 1205

    cam.Start3D2D(pos, ang, 0.1)
        draw.RoundedBox(0, 0, 0, w, h, bgColor)
        
        draw.DrawText("ÉTAT DU CŒUR", "A13.Screen.Big", w/2, 50, colors.text, TEXT_ALIGN_CENTER)
        draw.DrawText(healthText, "A13.Screen.Huge", w/2, 200, (healthColor and healthColor or colors.black), TEXT_ALIGN_CENTER)
        if melting then
            local seconds = math.max(0, math.ceil(GetGlobalFloat("LD.Reactor.MeltdownDeadline", 0) - CurTime()))
            local countdown = ("/// %02d:%02d ///"):format(math.floor(seconds / 60), seconds % 60)
            local bandWidth = w * 0.64
            local bandX = (w - bandWidth) / 2
            local bandY, bandHeight = 345, 112
            local sweepWidth = bandWidth * 0.2
            local sweepX = bandX + (bandWidth - sweepWidth) * (CurTime() % 2 / 2)

            surface.SetDrawColor(38, 5, 9, 220)
            surface.DrawRect(bandX, bandY, bandWidth, bandHeight)
            surface.SetDrawColor(255, 54, 65, 62)
            surface.DrawRect(sweepX, bandY, sweepWidth, bandHeight)
            surface.SetDrawColor(255, 64, 74, 190)
            surface.DrawOutlinedRect(bandX, bandY, bandWidth, bandHeight)
            draw.DrawText(countdown, "A13.Screen.Big", w/2, bandY, colors.countdown, TEXT_ALIGN_CENTER)
        end

        draw.DrawText(self:GetData_Str1(), "A13.Screen.Big", w/2, 475, colors.text, TEXT_ALIGN_CENTER)

        draw.DrawText(self:GetData_Str2(), "A13.Screen.Normal", 50, 650, colors.text, TEXT_ALIGN_LEFT)
        draw.RoundedBox(0, w - ((w/3)+100), 650, w/3, 80, colors.foreground)
        draw.DrawText(math.Round(self:GetData_Float1(), 4), "A13.Screen.Numbers", w - 100 - ((w/3)/2), 650, colors.black, TEXT_ALIGN_CENTER)

        draw.DrawText(self:GetData_Str3(), "A13.Screen.Normal", 50, 750, colors.text, TEXT_ALIGN_LEFT)
        draw.RoundedBox(0, w - ((w/3)+100), 750, w/3, 80, colors.foreground)
        draw.DrawText(math.Round(self:GetData_Float2(), 4), "A13.Screen.Numbers", w - 100 - ((w/3)/2), 750, colors.black, TEXT_ALIGN_CENTER)

        draw.DrawText(self:GetData_Str4(), "A13.Screen.Normal", 50, 950, colors.text, TEXT_ALIGN_LEFT)
        draw.RoundedBox(0, w - ((w/3)+100), 950, w/3, 80, colors.foreground)
        draw.DrawText(math.Round(self:GetData_Float3(), 4), "A13.Screen.Numbers", w - 100 - ((w/3)/2), 950, colors.black, TEXT_ALIGN_CENTER)

        draw.DrawText("REACTOROS v1.22 BÊTA — NE PAS UTILISER EN PRODUCTION", "A13.Screen.Small", w/2, 1180, colors.text, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

function ENT:Think()
    health = self:GetCoreHealth()

    local dlight = DynamicLight( self:EntIndex() )
	if ( dlight ) then
        local r = 20
        local g = 40
        local b = 100

        if health <= 2 and health != 0 then
            local color = HSVToColor(0, 1, math.Round(CurTime()%1))

            r = color.r
            g = 0
            b = 0
        end

		dlight.pos = self:LocalToWorld(Vector(-70,0,0))
		dlight.r = r
		dlight.g = g
		dlight.b = b
		dlight.brightness = 4
		dlight.decay = 1000
		dlight.size = 300
		dlight.dietime = CurTime() + 1
	end
end

function ENT:Initialize()

end

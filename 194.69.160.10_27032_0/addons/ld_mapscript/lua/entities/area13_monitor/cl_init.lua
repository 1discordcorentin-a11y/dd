-- oink.industries
-- lua source: addons/ld_mapscript/lua/entities/area13_monitor/cl_init.lua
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

surface.CreateFont("A13.Monitor.Small", {
    font = "ConsoleText",
    size = 13
})

surface.CreateFont("A13.Monitor.Small.Bold", {
    font = "ConsoleText",
    size = 14,
    weight = 600,
    italic = true,
})

surface.CreateFont("A13.Monitor.Huge", {
    font = "ConsoleText",
    size = 40,
    weight = 600,
    italic = false,
})

surface.CreateFont("A13.Monitor.Huge.Number", {
    font = "ConsoleText",
    size = 55,
    weight = 0,
    italic = false,
})

ENT.PlayingSound = false

local health = 5
function ENT:Draw()
    self:DrawModel()

    local melting = self:GetProbe() == "Health" and GetGlobalBool("LD.Reactor.Melting", false)
    local data = math.Round(self:GetData(), 4)
    local healthColor = nil
    local bgColor = colors.background

    if self:GetProbe() == "Health" then
        health = data

        if melting then
            data = "FUSION EN COURS"
            healthColor = colors.red
        elseif data == 5 then
            data = "STABLE"
            healthColor = colors.green
        elseif data == 4 then
            data = "INSTABLE"
            healthColor = colors.yellow
        elseif data == 3 then
            data = "ALERTE"
            healthColor = colors.yellow
        elseif data == 2 then
            data = "ALERTE"
            healthColor = colors.red
        elseif data == 1 then
            data = "CRITIQUE"
            --healthColor = colors.red
        elseif data == 0 then
            data = "À L’ARRÊT"
            healthColor = colors.red
        end
    end

    if health <= 2 and health != 0 then
        bgColor = HSVToColor(0, 1, math.Round(CurTime()%1))

        healthColor = HSVToColor(0, 1, math.Round(-CurTime()%1))
    end

    local ang = self:LocalToWorldAngles(Angle(0,90,85.5))
    local pos = self:LocalToWorld(Vector(11.73,-9.7,11.9))
    local w = 650
    local h = 540

    cam.Start3D2D(pos, ang, 0.03)
        draw.RoundedBox(0, 0, 0, w, h, bgColor)
        draw.DrawText("REACTOROS v1.22 BÊTA", "A13.Monitor.Small.Bold", 0, 0, colors.text, TEXT_ALIGN_LEFT)
        draw.DrawText("> VERSION DE TEST — NE PAS UTILISER EN PRODUCTION", "A13.Monitor.Small", 0, h-20, colors.text, TEXT_ALIGN_LEFT)

        draw.DrawText(self:GetLabel(), "A13.Monitor.Huge", w/2, 200, colors.text, TEXT_ALIGN_CENTER)
        if self:GetProbe() != "Health" then draw.RoundedBox(0, w/2 - 260, 250, 520, 50, colors.foreground) end
        draw.DrawText(tostring(data), "A13.Monitor.Huge.Number", w/2, 250, (healthColor and healthColor or colors.black), TEXT_ALIGN_CENTER)
        if melting then
            local seconds = math.max(0, math.ceil(GetGlobalFloat("LD.Reactor.MeltdownDeadline", 0) - CurTime()))
            local countdown = ("/// %02d:%02d ///"):format(math.floor(seconds / 60), seconds % 60)
            local bandWidth = w * 0.64
            local bandX = (w - bandWidth) / 2
            local bandY, bandHeight = 325, 62
            local sweepWidth = bandWidth * 0.2
            local sweepX = bandX + (bandWidth - sweepWidth) * (CurTime() % 2 / 2)

            surface.SetDrawColor(38, 5, 9, 220)
            surface.DrawRect(bandX, bandY, bandWidth, bandHeight)
            surface.SetDrawColor(255, 54, 65, 62)
            surface.DrawRect(sweepX, bandY, sweepWidth, bandHeight)
            surface.SetDrawColor(255, 64, 74, 190)
            surface.DrawOutlinedRect(bandX, bandY, bandWidth, bandHeight)
            draw.DrawText(countdown, "A13.Monitor.Huge.Number", w/2, bandY, colors.countdown, TEXT_ALIGN_CENTER)
        end
    cam.End3D2D()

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

		dlight.pos = self:LocalToWorld(Vector(30,0,10))
		dlight.r = r
		dlight.g = g
		dlight.b = b
		dlight.brightness = 1
		dlight.decay = 1000
		dlight.size = 128
		dlight.dietime = CurTime() + 1
	end
end

function ENT:Think()

    -- if health <= 2 then
    --     if math.Round(CurTime()%1) != 1 then 
    --         self:StopSound("npc/attack_helicopter/aheli_crash_alert2.wav") 
    --         return
    --     else
    --         self:EmitSound("npc/attack_helicopter/aheli_crash_alert2.wav", 60, 20, 1)
    --     end
    -- else
    --     self:StopSound("npc/attack_helicopter/aheli_crash_alert2.wav") 
    -- end

end

function ENT:Initialize()

end

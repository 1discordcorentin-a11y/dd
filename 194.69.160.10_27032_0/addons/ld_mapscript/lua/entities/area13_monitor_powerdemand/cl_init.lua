-- oink.industries
-- lua source: addons/ld_mapscript/lua/entities/area13_monitor_powerdemand/cl_init.lua
include("shared.lua")

ENT.Lats = 32

local colors = {
    background = Color(22,55,94),
    foreground = Color(255,255,255),
    text = Color(255,255,255),
    black = Color(0,0,0),
    green = Color(0,255,76),
    yellow = Color(255,153,0),
    red = Color(255,0,0),
}

surface.CreateFont("A13.Monitor.PowerDemand.Small", {
    font = "ConsoleText",
    size = 13
})

surface.CreateFont("A13.Monitor.PowerDemand.Small.Bold", {
    font = "ConsoleText",
    size = 14,
    weight = 600,
    italic = true,
})

surface.CreateFont("A13.Monitor.PowerDemand.Huge", {
    font = "ConsoleText",
    size = 40,
    weight = 600,
    italic = false,
})

surface.CreateFont("A13.Monitor.PowerDemand.Normal", {
    font = "ConsoleText",
    size = 30,
    weight = 600,
    italic = false,
})

surface.CreateFont("A13.Monitor.PowerDemand.Huge.Number", {
    font = "ConsoleText",
    size = 55,
    weight = 0,
    italic = false,
})

ENT.PlayingSound = false

local health = 5
function ENT:Draw()
    self:DrawModel()

    local data = math.Round(self:GetData(), 4)
    local healthColor = nil
    local bgColor = colors.background

    local health = self:GetCoreHealth()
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
        draw.DrawText("REACTOROS v1.22 BÊTA", "A13.Monitor.PowerDemand.Small.Bold", 0, 0, colors.text, TEXT_ALIGN_LEFT)
        draw.DrawText("> VERSION DE TEST — NE PAS UTILISER EN PRODUCTION", "A13.Monitor.PowerDemand.Small", 0, h-20, colors.text, TEXT_ALIGN_LEFT)

        -- Create some fake facilities, these numbers all sum up to 1
        local facilities = {
            0.512347,
            0.029000,
            0.236891,
            0.078200,
            0.143562,
        }
        
        local total = 0
        for i, n in ipairs(facilities) do
            local power = math.Round(tonumber(data)*n, 4)

            local name = "ZONE-13"
            if i==2 then
                name = "POSTE-37"
            elseif i==3 then
                name = "SITE-██"
            elseif i==4 then
                name = "POSTE-229"
            elseif i==5 then
                name = "ZONE-21"
            end

            draw.DrawText(name, "A13.Monitor.PowerDemand.Normal", 65, (i*65)+10, colors.text, TEXT_ALIGN_LEFT)
            draw.RoundedBox(0, w-(w/2)-65, i*65, w/2, 50, colors.foreground)
            draw.DrawText(tostring(power), "A13.Monitor.PowerDemand.Huge.Number", (w-(w/2)-65) + (w/2)/2, i*65, (healthColor and healthColor or colors.black), TEXT_ALIGN_CENTER)
        end

        draw.DrawText("DEMANDE TOTALE (GW)", "A13.Monitor.PowerDemand.Huge", w/2, 400, colors.text, TEXT_ALIGN_CENTER)
        draw.RoundedBox(0, w/2 - 260, 450, 520, 50, colors.foreground)
        draw.DrawText(tostring(data), "A13.Monitor.PowerDemand.Huge.Number", w/2, 450, (healthColor and healthColor or colors.black), TEXT_ALIGN_CENTER)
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

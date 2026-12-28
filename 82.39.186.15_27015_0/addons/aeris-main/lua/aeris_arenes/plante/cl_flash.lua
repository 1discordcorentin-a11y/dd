-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/plante/cl_flash.lua
local GLOW = Material("sprites/light_glow02_add")
local LIFE, RATE = 0.12, 5
local flashes = {}
local nextFlash = 0

hook.Add("PostDrawTranslucentRenderables", "aeris/arenes/plante/flash", function(_, sky)
    if sky or game.GetMap() ~= AerisArenes.MAP or not AerisArenes.TURFFIELD_ZONES then return end
    local box = AerisArenes.TURFFIELD_ZONES.stade
    if not LocalPlayer():GetPos():WithinAABox(box[1], box[2]) then return end
    local now = RealTime()
    if now >= nextFlash then
        nextFlash = now + math.Rand(0.5, 1.5) / RATE
        local a = math.Rand(0, math.pi * 2)
        local r = math.Rand(0.85, 1)
        local c = (box[1] + box[2]) / 2
        flashes[#flashes + 1] = { pos = Vector(c.x + math.cos(a) * 2116 * r, c.y + math.sin(a) * 3215 * r, math.Rand(-12556, -12195)), t = now }
    end
    render.SetMaterial(GLOW)
    for i = #flashes, 1, -1 do
        local f = flashes[i]
        local age = (now - f.t) / LIFE
        if age >= 1 then
            table.remove(flashes, i)
        else
            local size = 90 * (1 - age)
            render.DrawSprite(f.pos, size, size, color_white)
        end
    end
end)


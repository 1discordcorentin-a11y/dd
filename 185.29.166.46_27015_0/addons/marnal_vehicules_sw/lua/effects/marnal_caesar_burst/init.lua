-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/effects/marnal_caesar_burst/init.lua
-- Impact of a 155 mm high explosive shell: flash, earth jet, dark smoke column,
-- dust ring pushed along the ground by the blast wave, falling clods.
-- Visual and sound only. Damage and push are computed by marnal_caesar_shell.
local SMOKE = {}
for i = 1, 16 do SMOKE[i] = string.format("particle/smokesprites_%04d", i) end
local EARTH = {"effects/lvs_base/particle_debris_01", "effects/lvs_base/particle_debris_02"}
local FIRE = {"effects/fire_cloud1", "effects/fire_cloud2"}
local CLODS = {"effects/fleck_cement1", "effects/fleck_cement2"}
local GLOW = "sprites/light_glow02_add"
local WARP = Material("particle/warp1_warp")

local SOUND_SPEED = 13504 -- Units per second, 343 m/s.
local FAR = 9000
local WARP_TIME = .22
local WARP_SIZE = 1700
local WIND = Vector(14, 9, 0)
local WATER_PROBE = Vector(0, 0, 4)
local WHITE = Color(255, 255, 255)

-- Dust colour of the ground that was hit, then of the smoke column above it.
local EARTH_TINT = {dust = Vector(150, 126, 98), jet = Vector(74, 60, 46)}
local STONE_TINT = {dust = Vector(158, 153, 145), jet = Vector(92, 88, 82)}
local WATER_TINT = {dust = Vector(205, 214, 220), jet = Vector(190, 202, 210)}
local TINTS = {
    [MAT_DIRT] = EARTH_TINT,
    [MAT_GRASS] = EARTH_TINT,
    [MAT_FOLIAGE] = EARTH_TINT,
    [MAT_SAND] = {dust = Vector(186, 164, 126), jet = Vector(128, 108, 80)},
    [MAT_SNOW] = {dust = Vector(214, 218, 224), jet = Vector(120, 118, 116)},
}

-- Shells that burst within the same few seconds share one particle budget.
local recent = {}
local function detail(distance)
    local now, alive = CurTime(), 0
    for i = #recent, 1, -1 do
        if now - recent[i] > 6 or recent[i] > now then table.remove(recent, i) else alive = alive + 1 end
    end
    recent[#recent + 1] = now
    local share = alive >= 5 and .35 or alive >= 2 and .6 or 1
    return distance > FAR and math.min(share, .6) or share
end

local function add(emitter, material, pos, velocity, life, startSize, endSize, alpha, colour, drag, gravity)
    local p = emitter:Add(istable(material) and material[math.random(#material)] or material, pos)
    if not p then return end
    p:SetVelocity(velocity)
    p:SetDieTime(life)
    p:SetStartSize(startSize)
    p:SetEndSize(endSize)
    p:SetStartAlpha(alpha)
    p:SetEndAlpha(0)
    p:SetColor(colour.x, colour.y, colour.z)
    p:SetAirResistance(drag)
    p:SetGravity(gravity)
    p:SetRoll(math.Rand(-180, 180))
    p:SetRollDelta(math.Rand(-.3, .3))
    return p
end

local function playSound(hit, distance)
    timer.Simple(distance / SOUND_SPEED, function()
        sound.Play("LVS.BOMB_EXPLOSION", hit)
        sound.Play("LVS.BOMB_EXPLOSION_DYNAMIC", hit)
    end)
end

function EFFECT:Init(data)
    local hit, normal = data:GetOrigin(), data:GetNormal()
    local scale = MarnalCaesar.Config.BurstScale
    local distance = EyePos():Distance(hit)
    self.Born = CurTime()
    self.Center = hit + normal * 60
    self.Scale = scale
    self:SetRenderBoundsWS(hit - Vector(1, 1, 1) * WARP_SIZE, hit + Vector(1, 1, 1) * WARP_SIZE)
    playSound(hit, distance)

    local water = bit.band(util.PointContents(hit + WATER_PROBE), CONTENTS_WATER) ~= 0
    local tint = WATER_TINT
    if water then
        local splash = EffectData()
        splash:SetOrigin(hit)
        splash:SetScale(80)
        util.Effect("WaterSurfaceExplosion", splash)
    else
        local ground = util.TraceLine({start = hit + normal * 12, endpos = hit - normal * 24, mask = MASK_SOLID_BRUSHONLY})
        tint = TINTS[ground.MatType] or STONE_TINT
    end

    -- Smoke sprites are unlit: follow the light of the place so they do not glow at night.
    local light = render.GetLightColor(hit + normal * 48)
    local shade = math.Clamp(math.max(light.x, light.y, light.z) * 1.3 + .2, .28, 1)
    local dust, jet = tint.dust * shade, tint.jet * shade

    local emitter = ParticleEmitter(hit)
    if not emitter then return end
    emitter:SetNearClip(70, 320) -- Fade sprites on the camera: no full screen overdraw.
    local share = detail(distance)
    local origin = hit + normal * 10
    local up = (normal + Vector(0, 0, 1)):GetNormalized()

    -- Blast wave running along the ground. Sprites are cut by the ground when they
    -- outgrow their height, so every puff rises as it widens.
    local side = normal:Angle()
    local right, top = side:Right(), side:Up()
    local count = math.ceil(54 * share)
    for i = 1, count do
        local angle = math.rad(i * 360 / count + math.Rand(-6, 6))
        local out = right * math.cos(angle) + top * math.sin(angle)
        local size = math.Rand(120, 185) * scale
        add(emitter, SMOKE, origin + (out * 60 + normal * 24) * scale,
            out * (2300 + 1700 * (i % 3) + math.Rand(-500, 500)) * scale + normal * (size * 2.7),
            math.Rand(1.9, 3.3), 60 * scale, size, math.random(150, 195), dust, 520, WIND)
    end

    -- Smoke column. Each puff stops at its own height, then drifts with the wind.
    count = math.ceil(34 * share)
    for i = 1, count do
        local height = i / count
        local size = (math.Rand(250, 310) + 130 * height) * scale
        add(emitter, SMOKE, origin + (normal * 75 + VectorRand() * 30) * scale,
            (up * (90 + 1850 * height * math.Rand(.85, 1.1)) + VectorRand() * (100 + 130 * math.abs(2 * height - 1))) * scale,
            math.Rand(4.5, 6) + 3 * height, 150 * scale, size, math.random(205, 245),
            jet * math.Rand(.85, 1.25), 165, WIND + Vector(0, 0, math.Rand(10, 24)))
    end

    -- Crown of earth: spokes thrown outwards, each one a string of puffs falling back.
    local spokes = math.ceil(13 * share)
    for spoke = 1, spokes do
        local angle = math.rad(spoke * 360 / spokes + math.Rand(-10, 10))
        local lean = math.Rand(.22, .75)
        local direction = (up + (right * math.cos(angle) + top * math.sin(angle)) * lean):GetNormalized()
        local speed = math.Rand(850, 1450)
        for link = 1, 4 do
            add(emitter, water and SMOKE or EARTH, origin + direction * 40 * scale,
                direction * (speed * (.4 + .15 * link) * scale), math.Rand(1.1, 1.9), 26 * scale,
                math.Rand(85, 135) * scale, 255, jet, 35, Vector(0, 0, -760 * scale))
        end
    end

    if not water then
        util.Decal("Scorch", hit + normal * 8, hit - normal * 16)
        for _ = 1, math.ceil(12 * share) do
            add(emitter, FIRE, origin + normal * 60, (VectorRand() * 560 + up * 460) * scale, math.Rand(.16, .36),
                70 * scale, math.Rand(190, 290) * scale, 255, Vector(255, 176, 96), 260, vector_origin)
        end
        if distance < FAR then
            for _ = 1, math.ceil(38 * share) do
                local clod = add(emitter, CLODS, origin + normal * 20, (up * math.Rand(500, 1500) + VectorRand() * 620) * scale,
                    math.Rand(2.4, 4), math.Rand(7, 16), 5, 255, jet, 8, Vector(0, 0, -800))
                if clod then
                    clod:SetCollide(true)
                    clod:SetBounce(.2)
                    clod:SetRollDelta(math.Rand(-9, 9))
                end
            end
        end
        add(emitter, GLOW, origin + normal * 50, vector_origin, .13, 700 * scale, 1500 * scale, 255,
            Vector(255, 196, 120), 0, vector_origin)
        local flash = DynamicLight(self:EntIndex())
        if flash then
            flash.pos = origin + normal * 90
            flash.r, flash.g, flash.b = 255, 178, 96
            flash.brightness = 6
            flash.size = 1500 * scale
            flash.decay = 6000
            flash.dietime = CurTime() + .25
        end
    end
    emitter:Finish()
end

function EFFECT:Think()
    return CurTime() - self.Born < WARP_TIME
end

-- Air distortion of the blast wave.
function EFFECT:Render()
    local age = (CurTime() - self.Born) / WARP_TIME
    if age < 0 or age >= 1 then return end
    local size = WARP_SIZE * self.Scale * (.15 + .85 * age)
    render.UpdateRefractTexture()
    render.SetMaterial(WARP)
    render.DrawSprite(self.Center, size, size, WHITE)
end


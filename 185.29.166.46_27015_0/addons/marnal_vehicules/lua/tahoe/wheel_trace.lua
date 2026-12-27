-- oink.industries
-- lua source: addons/marnal_vehicules/lua/tahoe/wheel_trace.lua
local bands = {}
local segment = math.pi / 12
local inset = math.cos(segment / 2)
local shoulderWidth = 1.34
local shoulderSlope = 1.17 * inset / shoulderWidth
for index = 0, 23 do
    local angle = (index + 0.5) * segment
    bands[#bands+1] = {math.cos(angle), math.sin(angle)}
end

local function TestTire(wheel, start, delta, isBox, extents)
    local radius, width = wheel:GetRadius(), wheel:GetWidth()
    if radius <= 0 or width <= 0 then return true end

    local base = wheel:GetBase()
    local axle = wheel:GetForward()
    local up = IsValid(base) and base:GetUp() or wheel:GetUp()
    local side = up:Cross(axle):GetNormalized()
    if side:LengthSqr() < 0.1 then return true end
    local vertical = axle:Cross(side)
    local origin = start - wheel:GetPos()
    local halfWidth = width * 0.5
    local tread = (radius - 0.05) * inset
    local bevel = tread + shoulderSlope * (halfWidth - shoulderWidth)
    local enter, leave, face = 0, 1

    local function TestPlane(normal, limit)
        if isBox then
            limit = limit + extents.x * math.abs(normal.x)
                + extents.y * math.abs(normal.y) + extents.z * math.abs(normal.z)
        end
        local distance = origin:Dot(normal) - limit
        local movement = delta:Dot(normal)
        if math.abs(movement) < 0.0001 then return distance <= 0 end
        local t = -distance / movement
        if movement < 0 then
            if t > enter then enter, face = t, normal end
        else
            leave = math.min(leave, t)
        end
        return enter <= leave
    end

    if not TestPlane(axle, halfWidth) or not TestPlane(-axle, halfWidth) then return false end
    local shoulder = axle * shoulderSlope
    for _, band in ipairs(bands) do
        local radial = side * band[1] + vertical * band[2]
        if not TestPlane(radial, tread) or not TestPlane(radial + shoulder, bevel)
            or not TestPlane(radial - shoulder, bevel) then return false end
    end
    return {
        HitPos = start + delta * enter,
        Fraction = enter,
        Normal = face and face:GetNormalized() or -delta:GetNormalized(),
    }
end

local function InstallTireTrace(wheel)
    if not IsValid(wheel) then return end
    wheel.TestCollision = TestTire
    wheel:EnableCustomCollisions()
end

if CLIENT then
    hook.Add("NetworkEntityCreated", "TahoeWheelTrace", function(wheel)
        if wheel:GetClass() ~= "lvs_wheeldrive_wheel" then return end
        if not string.StartsWith(wheel:GetModel() or "", "models/marnal/vehicules/codeecho/tahoe/wheel_") then return end
        InstallTireTrace(wheel)
    end)
end

return InstallTireTrace


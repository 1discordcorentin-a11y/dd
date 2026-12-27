-- oink.industries
-- lua source: addons/marnal_serval_lvs/lua/entities/marnal_serval_lvs/cl_init.lua
include("shared.lua")
DEFINE_BASECLASS("lvs_base_wheeldrive")

function ENT:OnSpawn()
    BaseClass.OnSpawn(self)
    for _, door in ipairs(self.ServalDoors) do
        self:CreateBonePoseParameter(door.name, self:LookupBone(door.name), angle_zero, Angle(0,door.travel,0))
    end
    self.ServalWheelRig = {}
    for axle, tires in ipairs(self.AMFDefinition.axles) do
        for side, tire in ipairs(tires) do
            local name = "wheel_" .. side .. "_" .. axle
            table.insert(self.ServalWheelRig, {key = name, center = Vector(unpack(tire.pos)),
                damper = self:LookupBone(name .. "_damper")})
        end
    end
    self.ServalGauges = {}
    for _, name in ipairs({"mph","rpm","fuel","temp"}) do self.ServalGauges[name] = self:LookupBone(name) end
    self.ServalSteeringWheel = self:LookupBone("drivewheel")
end

local steeringAxis = Vector(0,-2.7,-2.4):GetNormalized()

local dialAxis = Vector(0,-0.87,-0.50):GetNormalized()
-- ManipulateBone* copy their argument: one scratch angle/vector per frame for every gauge and damper.
local rotation, shift = Angle(), Vector()
local function needle(vehicle, bone, degrees)
    if not bone then return end
    rotation:SetUnpacked(0, 0, 0)
    rotation:RotateAroundAxis(dialAxis, degrees)
    vehicle:ManipulateBoneAngles(bone, rotation)
end

function ENT:UpdatePoseParameters(steer, speed, rpm, throttle, brake, handbrake, clutch, gear, temperature, fuel)
    local gauges = self.ServalGauges
    if gauges then
        needle(self, gauges.mph, math.Clamp(speed / 180, 0, 1) * 260)
        needle(self, gauges.rpm, math.Clamp(rpm / 6000, 0, 1) * 260)
        needle(self, gauges.fuel, math.Clamp(fuel, 0, 1) * 100)
        needle(self, gauges.temp, math.Clamp(temperature, 0, 1) * 100)
    end
    if self.ServalSteeringWheel then
        rotation:SetUnpacked(0, 0, 0)
        rotation:RotateAroundAxis(steeringAxis, math.Clamp(steer,-1,1) * 100)
        self:ManipulateBoneAngles(self.ServalSteeringWheel, rotation)
    end
    local rigs = self.ServalWheelRig
    if not rigs then return end
    for _, rig in ipairs(rigs) do
        local wheel = self:GetNW2Entity(rig.key)
        if not IsValid(wheel) or not rig.damper then continue end
        local offset = self:WorldToLocal(wheel:GetPos())
        offset:Sub(rig.center)
        -- Bone translations use the native SMD basis (Y, -X, Z).
        shift:SetUnpacked(offset.y, -offset.x, offset.z)
        self:ManipulateBonePosition(rig.damper, shift)
    end
end

local DRIVER_EYE, SIGHT_OFFSET = Vector(-11,31.6,85), Vector(-5,5,0)
function ENT:LVSCalcView(ply, pos, angles, fov, pod)
    local view = BaseClass.LVSCalcView(self, ply, pos, angles, fov, pod)
    if not view or pod:GetThirdPersonMode() then return view end
    local seat = pod:GetNWInt("pPodIndex")
    if seat == 1 then
        view.origin = self:LocalToWorld(DRIVER_EYE)
        view.znear = 1
    elseif seat == 2 then
        local optic = self:GetNW2Entity("AMFBarrel")
        if IsValid(optic) then
            view.origin = optic:LocalToWorld(self:GetNW2Vector("AMFSight") + SIGHT_OFFSET)
            view.angles = optic:GetAngles()
            view.znear = 0.5
        end
    end
    return view
end

function ENT:DrawServalShot(origin, direction)
    local light = DynamicLight(self:EntIndex())
    if light then
        light.pos = origin
        light.r, light.g, light.b = 255, 181, 110
        light.brightness, light.size, light.decay = 1.4, 90, 1250
        light.dietime = CurTime() + 0.06
    end
    local emitter = ParticleEmitter(origin)
    if not emitter then return end
    local puff = emitter:Add("particle/particle_smokegrenade", origin + direction * 3)
    if puff then
        puff:SetVelocity(self:GetVelocity() + direction * 24 + Vector(0,0,9))
        puff:SetDieTime(0.33)
        puff:SetStartAlpha(55)
        puff:SetEndAlpha(0)
        puff:SetStartSize(2)
        puff:SetEndSize(9)
        puff:SetRoll(math.Rand(-2,2))
        puff:SetColor(145,140,132)
    end
    emitter:Finish()
end

net.Receive("MarnalServalShotFX", function()
    local car, origin, direction = net.ReadEntity(), net.ReadVector(), net.ReadNormal()
    if IsValid(car) and car.DrawServalShot then car:DrawServalShot(origin, direction) end
end)


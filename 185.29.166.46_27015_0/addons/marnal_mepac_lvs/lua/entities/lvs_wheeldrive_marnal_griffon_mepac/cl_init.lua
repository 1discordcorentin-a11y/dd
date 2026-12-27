-- oink.industries
-- lua source: addons/marnal_mepac_lvs/lua/entities/lvs_wheeldrive_marnal_griffon_mepac/cl_init.lua
include("shared.lua")

function ENT:PostDraw()
    if MarnalCaesar and MarnalCaesar.Console then MarnalCaesar.Console.Draw(self) end
end

-- The animated GLB uses one matte at each of these frames. Interpolate
-- the same two shapes on the Source mesh, including on a late PVS entry.
local matteTimes = {}
for frame = 138, 166, 2 do matteTimes[#matteTimes + 1] = frame / 40 end
for frame = 168, 180 do matteTimes[#matteTimes + 1] = frame / 40 end

local function applyMatte(car, seconds)
    if not car.MatteIDs then
        local ids = {}
        for id = 0, car:GetFlexNum() - 1 do
            local label = car:GetFlexName(id) or ""
            local number = label:match("^masque_(%d+)$")
            if number then ids[tonumber(number) + 1] = id end
        end
        car.MatteIDs = ids
    end
    local first, second, firstWeight, secondWeight
    if seconds > 0 then
        local right = 1
        while right <= #matteTimes and seconds >= matteTimes[right] do
            right = right + 1
        end
        local left = right - 1
        local from = matteTimes[left] or 0
        local to = matteTimes[right]
        secondWeight = to and (seconds - from) / (to - from) or 0
        firstWeight = 1 - secondWeight
        first, second = car.MatteIDs[left], car.MatteIDs[right]
    end
    local oldFirst, oldSecond = car.MatteFirst, car.MatteSecond
    if oldFirst and oldFirst ~= first and oldFirst ~= second then car:SetFlexWeight(oldFirst, 0) end
    if oldSecond and oldSecond ~= first and oldSecond ~= second then car:SetFlexWeight(oldSecond, 0) end
    if first then car:SetFlexWeight(first, firstWeight) end
    if second then car:SetFlexWeight(second, secondWeight) end
    car.MatteFirst, car.MatteSecond = first, second
end

function ENT:OnFrame()
    local id = self:GetSequence()
    local phase = self:GetSequenceName(id)
    if phase == "idle" then
        if self.MatteFirst or self.MatteSecond then applyMatte(self, 0) end
        return
    end
    local duration = self:SequenceDuration(id)
    if duration <= 0 then return end
    local elapsed = math.Clamp(CurTime() - self:GetPresentationStart(), 0, duration)
    self:SetCycle(elapsed / duration)
    if phase == "chargement" then
        applyMatte(self, elapsed)
    elseif phase == "replier" then
        applyMatte(self, matteTimes[#matteTimes])
    elseif self.MatteFirst or self.MatteSecond then
        applyMatte(self, 0)
    end
end

local DRIVER_EYE = Vector(-12.4, 31.924, 90)
function ENT:CalcViewOverride(ply, pos, angles, fov, pod)
    if IsValid(pod) and pod==self:GetGunnerSeat() and not pod:GetThirdPersonMode() then
        pos=self:LocalToWorld(self.ConsoleEyePosition)
    elseif IsValid(pod) and self:GetDriverSeat() == pod and not pod:GetThirdPersonMode() then
        -- The base driver camera adds eleven units forward and seven up.
        pos = self:LocalToWorld(DRIVER_EYE)
    end
    return pos, angles, fov
end


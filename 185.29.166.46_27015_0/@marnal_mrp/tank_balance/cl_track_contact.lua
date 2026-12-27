-- oink.industries
-- lua source: @marnal_mrp/tank_balance/cl_track_contact.lua



local profiles = {
["models/marnal/vehicules/mrp/fac1a3370e8d8f3b66d4066f.mdl"]={
{bone="s1l",pose="suspension_left_1",attachment="vehicle_suspension_l_1",support={Vector(4.4140499,11.1543808,48.5599061),Vector(-0.3407490,11.1543808,49.0447062),Vector(-0.3463719,1.2387886,48.2151161),Vector(4.4140499,-9.9668083,48.5599061),Vector(-0.3407490,-9.9668083,49.0447062)}},{bone="s2l",pose="suspension_left_2",attachment="vehicle_suspension_l_2",support={Vector(-0.0975697,11.1543884,49.0446952),Vector(-0.0975697,-9.9668007,49.0446952)}},{bone="s3l",pose="suspension_left_3",attachment="vehicle_suspension_l_3",support={Vector(0.1852405,11.1543884,49.0446843),Vector(0.1852405,-9.9668007,49.0446843)}},{bone="s4l",pose="suspension_left_4",attachment="vehicle_suspension_l_4",support={Vector(-0.5323574,11.1543999,49.0446736),Vector(-0.5323574,-9.9668007,49.0446736)}},{bone="s5l",pose="suspension_left_5",attachment="vehicle_suspension_l_5",support={Vector(-0.2555668,11.1543999,49.0446526),Vector(-0.2555668,-9.9667892,49.0446526)}},{bone="s6l",pose="suspension_left_6",attachment="vehicle_suspension_l_6",support={Vector(0.9600399,11.1544113,49.0446413),Vector(-3.0779621,11.1544113,48.7694411),Vector(0.9712551,1.2388191,48.2150412),Vector(0.9600399,-9.9667816,49.0446413),Vector(-3.0779621,-9.9667816,48.7694411)}},{bone="s1r",pose="suspension_right_1",attachment="vehicle_suspension_r_1",support={Vector(4.4140575,9.9667816,48.5599061),Vector(-0.3407261,9.9667816,49.0447062),Vector(-0.3463490,0.0511894,48.2151161),Vector(4.4140575,-11.1544113,48.5599061),Vector(-0.3407261,-11.1544113,49.0447062)}},{bone="s2r",pose="suspension_right_2",attachment="vehicle_suspension_r_2",support={Vector(-0.0975468,9.9667892,49.0446952),Vector(-0.0975468,-11.1543999,49.0446952)}},{bone="s3r",pose="suspension_right_3",attachment="vehicle_suspension_r_3",support={Vector(0.1852605,9.9668007,49.0446843),Vector(0.1852501,-11.1543999,49.0446843)}},{bone="s4r",pose="suspension_right_4",attachment="vehicle_suspension_r_4",support={Vector(-0.5323365,9.9668007,49.0446736),Vector(-0.5323460,-11.1543884,49.0446736)}},{bone="s5r",pose="suspension_right_5",attachment="vehicle_suspension_r_5",support={Vector(-0.2555478,9.9668007,49.0446526),Vector(-0.2555478,-11.1543884,49.0446526)}},{bone="s6r",pose="suspension_right_6",attachment="vehicle_suspension_r_6",support={Vector(0.9600551,9.9668083,49.0446413),Vector(-3.0779469,9.9668083,48.7694411),Vector(0.9712627,0.0512199,48.2150412),Vector(0.9600551,-11.1543808,49.0446413),Vector(-3.0779469,-11.1543808,48.7694411)}},
},
["models/marnal/vehicules/mrp/d094797cbe8cd86930c90e74.mdl"]={
{bone="s1l",pose="suspension_left_1",attachment="vehicle_suspension_l_1",support={Vector(-0.1428375,7.6634876,19.9275259),Vector(-0.1291122,11.5638706,19.2249260),Vector(-0.1291122,-11.2012623,19.2249260),Vector(3.4226913,7.6634876,19.5601560)}},{bone="s2l",pose="suspension_left_2",attachment="vehicle_suspension_l_2",support={Vector(0.0088730,11.5638706,19.2166960),Vector(0.0088730,7.6634876,19.9236160),Vector(0.0088844,-11.2012623,19.2166960)}},{bone="s3l",pose="suspension_left_3",attachment="vehicle_suspension_l_3",support={Vector(0.5357265,11.5638706,19.2121522),Vector(0.5357265,7.6634876,19.9147624),Vector(0.5357265,-11.2012699,19.2121522)}},{bone="s4l",pose="suspension_left_4",attachment="vehicle_suspension_l_4",support={Vector(0.7946744,11.5638591,19.2055182),Vector(0.7946744,7.6634876,19.9120282),Vector(0.7946744,-11.2012699,19.2055182)}},{bone="s5l",pose="suspension_left_5",attachment="vehicle_suspension_l_5",support={Vector(0.6296234,11.5638477,19.2023210),Vector(0.6296234,7.6634800,19.9049212),Vector(0.6296234,-11.2012699,19.2023210)}},{bone="s6l",pose="suspension_left_6",attachment="vehicle_suspension_l_6",support={Vector(-4.1805496,7.6634800,19.4043309),Vector(-0.4707413,11.5638477,19.1808409),Vector(-0.4707413,-11.2012699,19.1808409),Vector(2.8921051,11.5638477,19.1965309),Vector(2.8921051,7.6634800,19.8995210),Vector(2.8921051,-11.2012699,19.1965309)}},{bone="s1r",pose="suspension_right_1",attachment="vehicle_suspension_r_1",support={Vector(-0.1428375,-7.6634701,19.9275619),Vector(-0.1291122,11.2012798,19.2249620),Vector(-0.1291122,-11.5638531,19.2249620),Vector(3.4226913,-7.6634701,19.5601920)}},{bone="s2r",pose="suspension_right_2",attachment="vehicle_suspension_r_2",support={Vector(0.0088730,-7.6634701,19.9236521),Vector(0.0088730,-11.5638531,19.2167320),Vector(0.0088844,11.2012798,19.2167320)}},{bone="s3r",pose="suspension_right_3",attachment="vehicle_suspension_r_3",support={Vector(0.5357265,11.2012874,19.2121883),Vector(0.5357265,7.2754299,19.9147984),Vector(0.5357265,-11.5638531,19.2121883)}},{bone="s4r",pose="suspension_right_4",attachment="vehicle_suspension_r_4",support={Vector(0.7946744,11.2012874,19.2055543),Vector(0.7946744,7.2754299,19.9120642),Vector(0.7946744,-11.5638417,19.2055543)}},{bone="s5r",pose="suspension_right_5",attachment="vehicle_suspension_r_5",support={Vector(0.6296234,11.2012874,19.2023571),Vector(0.6296234,7.2754299,19.9049572),Vector(0.6296234,-11.5638302,19.2023571)}},{bone="s6r",pose="suspension_right_6",attachment="vehicle_suspension_r_6",support={Vector(-4.1805496,7.2754299,19.4043670),Vector(-0.4707413,11.2012874,19.1808770),Vector(-0.4707413,-11.5638302,19.1808770),Vector(2.8921051,11.2012874,19.1965670),Vector(2.8921051,7.2754299,19.8995570),Vector(2.8921051,-11.5638302,19.1965670)}},
},
["models/marnal/vehicules/mrp/9bf7b83639baa3463972971a.mdl"]={
{bone="s1l",pose="suspension_left_1",attachment="vehicle_suspension_l_1",support={Vector(2.5762639,10.2700005,40.2236190),Vector(-0.9557338,10.2700005,40.4656190),Vector(2.5762639,-10.9436035,40.2236190),Vector(-0.9557338,-10.9708023,39.8256190)}},{bone="s2l",pose="suspension_left_2",attachment="vehicle_suspension_l_2",support={Vector(-0.5338893,10.2700005,40.4656184),Vector(-0.5338893,-10.9708023,39.8256184)}},{bone="s3l",pose="suspension_left_3",attachment="vehicle_suspension_l_3",support={Vector(-0.7225013,10.2700005,40.4656085),Vector(-0.7225013,-10.9708023,39.8256085)}},{bone="s4l",pose="suspension_left_4",attachment="vehicle_suspension_l_4",support={Vector(0.1049237,10.2700005,40.4655986),Vector(0.1049237,-10.9708023,39.8255986)}},{bone="s5l",pose="suspension_left_5",attachment="vehicle_suspension_l_5",support={Vector(-0.0334011,10.2700005,40.4655880),Vector(-0.0334011,-10.9708023,39.8255880)}},{bone="s6l",pose="suspension_left_6",attachment="vehicle_suspension_l_6",support={Vector(0.3643803,10.2700005,40.4655773),Vector(0.3643803,-10.9708023,39.8255773)}},{bone="s7l",pose="suspension_left_7",attachment="vehicle_suspension_l_7",support={Vector(0.5794530,10.2700005,40.4655767),Vector(-3.0909496,10.2700005,40.2023767),Vector(-3.0909496,-10.9436035,40.2023767),Vector(0.5794530,-10.9708023,39.8255767)}},{bone="s1r",pose="suspension_right_1",attachment="vehicle_suspension_r_1",support={Vector(-0.4346614,10.9772034,39.8256218),Vector(3.0973363,10.9524002,40.2236218),Vector(-0.4346614,10.9524002,40.4656218),Vector(3.0973363,-10.2635994,40.2236218),Vector(-0.4346614,-10.2635994,40.4656218)}},{bone="s2r",pose="suspension_right_2",attachment="vehicle_suspension_r_2",support={Vector(0.4028172,10.9772034,39.8256211),Vector(0.4028172,10.9524002,40.4656212),Vector(0.4028172,-10.2635994,40.4656212)}},{bone="s3r",pose="suspension_right_3",attachment="vehicle_suspension_r_3",support={Vector(-0.8886142,10.9772034,39.8256113),Vector(-0.8886142,10.9524002,40.4656113),Vector(-0.8886142,-10.2635994,40.4656113)}},{bone="s4r",pose="suspension_right_4",attachment="vehicle_suspension_r_4",support={Vector(0.6260457,10.9772034,39.8256013),Vector(0.6260457,10.9524002,40.4656013),Vector(0.6260457,-10.2635994,40.4656013)}},{bone="s5r",pose="suspension_right_5",attachment="vehicle_suspension_r_5",support={Vector(0.9668889,10.9772034,39.8255906),Vector(0.9668889,10.9524002,40.4655906),Vector(0.9668889,-10.2635994,40.4655906)}},{bone="s6r",pose="suspension_right_6",attachment="vehicle_suspension_r_6",support={Vector(0.4011082,10.9772034,39.8255801),Vector(0.4011082,10.9524002,40.4655801),Vector(0.4011082,-10.2635994,40.4655801)}},{bone="s7r",pose="suspension_right_7",attachment="vehicle_suspension_r_7",support={Vector(0.3289265,10.9772034,39.8255794),Vector(0.3289265,10.9524002,40.4655794),Vector(-3.3414760,10.9524002,40.2023794),Vector(0.3289265,-10.2635994,40.4655794),Vector(-3.3414760,-10.2635994,40.2023794)}},
},
}


local support, rayStart, rayEnd, offset = Vector(), Vector(), Vector(), Vector()
local ray = {start = rayStart, endpos = rayEnd, mask = MASK_SOLID}


local LOD_FULL_SQR = 800 * 800
local LOD_20HZ_SQR = 2000 * 2000
local LOD_PAUSE_SQR = 2500 * 2500
local INTERVAL_20HZ = 0.05
local INTERVAL_10HZ = 0.1

local IDLE_REFRESH = 0.5
local IDLE_SPEED_SQR = 1
local IDLE_MOVE_SQR = 0.25
local IDLE_TURN = 0.1

local EXTEND_RATE = 120
local MAX_EXTEND_STEP = 0.1

local function contactDue(self, state, now)
if not state._trackContactInit then return true end

local pos = self:GetPos()
local distSqr = EyePos():DistToSqr(pos)

if distSqr >= LOD_PAUSE_SQR or now < (state._nextTrackContact or 0) then return false end

if distSqr >= LOD_20HZ_SQR then
state._nextTrackContact = now + INTERVAL_10HZ
elseif distSqr >= LOD_FULL_SQR then
state._nextTrackContact = now + INTERVAL_20HZ
end

if not state._trackContactSettled or now >= state._trackContactIdleUntil then return true end

if self:GetVelocity():LengthSqr() >= IDLE_SPEED_SQR then return true end

if state._trackContactPos:DistToSqr(pos) >= IDLE_MOVE_SQR then return true end

local ang, last = self:GetAngles(), state._trackContactAng

return math.abs(ang.p - last.p) + math.abs(ang.y - last.y) + math.abs(ang.r - last.r) >= IDLE_TURN
end

local function traceContact(self, state, profile, now)
local up = self:GetUp()



local crosshair = self:GetCrosshairFilterEnts()
if state.MarnalTrackFilterSource ~= crosshair then
state.MarnalTrackFilterSource = crosshair
state.MarnalTrackIgnore = {[self] = true}
for _, ent in pairs(crosshair) do state.MarnalTrackIgnore[ent] = true end
end
if not state.MarnalTrackFilter then
state.MarnalTrackFilter = function(ent)
if state.MarnalTrackIgnore[ent] then return false end
local part = ent
for _ = 1, 8 do
if not IsValid(part) then break end
if part == self or (part.GetBase and part:GetBase() == self) then return false end
part = part:GetParent()
end
return true
end
end
ray.filter = state.MarnalTrackFilter
state.MarnalTrackTravel = state.MarnalTrackTravel or {}

local extend = math.min(state._trackContactDt, math.max(RealFrameTime(), MAX_EXTEND_STEP)) * EXTEND_RATE
local settled = true
local forward, right = self:GetForward(), self:GetRight()
for _, item in ipairs(profile) do
local att = self:GetAttachment(self:LookupAttachment(item.attachment))
if not att then continue end
local travel = 32


for _, point in ipairs(item.support) do

support:Set(att.Pos)
offset:Set(forward)
offset:Mul(point.x)
support:Add(offset)
offset:Set(right)
offset:Mul(point.y)
support:Add(offset)
rayStart:Set(up)
rayStart:Mul(8)
rayStart:Add(support)
rayEnd:Set(up)
rayEnd:Mul(-100)
rayEnd:Add(support)
local trace = util.TraceLine(ray)
if trace.Hit and not trace.StartSolid and up.z > 0.2 then
offset:Set(support)
offset:Sub(trace.HitPos)
travel = math.min(travel,offset:Dot(up)-point.z)
end
end
travel = math.Clamp(travel,0,32)


local previous = state.MarnalTrackTravel[item.pose]

if previous and travel > previous + extend then

travel = previous + extend
settled = false
end

state.MarnalTrackTravel[item.pose] = travel


self:SetBonePoseParameter(item.pose, travel/32)
end


state._trackContactInit = true
state._trackContactSettled = settled
state._trackContactIdleUntil = now + IDLE_REFRESH
state._trackContactDt = 0
state._trackContactPos = state._trackContactPos or Vector()
state._trackContactAng = state._trackContactAng or Angle()
state._trackContactPos:Set(self:GetPos())
state._trackContactAng:Set(self:GetAngles())
end

return function(self)
local state = self:GetTable()
if self:GetHP() <= 0 then
if state._ResetSubMaterials then
state._ResetSubMaterials = nil
for id = 0, 128 do self:SetSubMaterial(id) end
end
return
end
state._ResetSubMaterials = true
local profile = profiles[self:GetModel()]
if not profile then return end
if not state.MarnalGroundContactReady then

for _, item in ipairs(profile) do
self:CreateBonePoseParameter(item.pose, self:LookupBone(item.bone), nil, nil,
Vector(0,10,0), Vector(0,-22,0))
end
state.MarnalGroundContactReady = true
end

state._trackContactDt = (state._trackContactDt or 0) + RealFrameTime()
local now = RealTime()

if contactDue(self, state, now) then
traceContact(self, state, profile, now)
end

self:CalcTrackScrollTexture()
end


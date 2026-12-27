-- oink.industries
-- lua source: @tfa/modules/cl_tfa_particles_lua.lua
local vector_origin = Vector()

TFA.Particles = TFA.Particles or {}
TFA.Particles.FlareParts = {}
TFA.Particles.VMAttachments = {}

local VMAttachments = TFA.Particles.VMAttachments
local FlareParts = TFA.Particles.FlareParts

local ply, vm, wep

local IsValid_ = FindMetaTable("Entity").IsValid
local GetModel = FindMetaTable("Entity").GetModel
local lastVMModel, lastVMAtts

local lastRequired = 0
local RealTime = RealTime
local CurTime = CurTime
local FrameTime = FrameTime
local LocalPlayer = LocalPlayer
local ipairs = ipairs
local istable = istable
local isfunction = isfunction
local WorldToLocal = WorldToLocal
local table = table

local thinkAttachments = {}
local slowThinkers = 0




local followers, followed = {}, 0
local moved = Vector()
local sin, cos, rad = math.sin, math.cos, math.rad


local muzzleEnt, muzzleAtt, mx, my, mz, xx, xy, xz, yx, yy, yz, zx, zy, zz

local function ReadMuzzle(ent, att)
if muzzleEnt == ent and muzzleAtt == att then return mx ~= nil end
muzzleEnt, muzzleAtt, mx = ent, att, nil
local angpos = ent:GetAttachment(att)
if not angpos then return false end
mx, my, mz = angpos.Pos:Unpack()
local p, y, r = angpos.Ang:Unpack()
p, y, r = rad(p), rad(y), rad(r)
local sp, cp, sy, cy, sr, cr = sin(p), cos(p), sin(y), cos(y), sin(r), cos(r)
xx, xy, xz = cp * cy, sp * sr * cy - cr * sy, sp * cr * cy + sr * sy
yx, yy, yz = cp * sy, sp * sr * sy + cr * cy, sp * cr * sy - sr * cy
zx, zy, zz = -sp, sr * cp, cr * cp

return true
end


function TFA.Particles.ReadMuzzle(ent, att)
if not ply then
ply = LocalPlayer()
end

if not IsValid_(vm) then
vm = ply:GetViewModel()
if not IsValid_(vm) then return false end
end

muzzleEnt = nil

return IsValid(ent) and att ~= nil and ReadMuzzle(ent, att)
end


function TFA.Particles.StayOnMuzzle(particle, life, x, y, z)
followed = followed + 1
local entry = followers[followed]

if not entry then
entry = {}
followers[followed] = entry
end

x, y, z = x - mx, y - my, z - mz
entry.particle, entry.ent, entry.att, entry.dies, entry.first = particle, muzzleEnt, muzzleAtt, CurTime() + life, true
entry.x, entry.y, entry.z = x * xx + y * yx + z * zx, x * xy + y * yy + z * zy, x * xz + y * yz + z * zz
end

local function MoveFollowers()
local now, dt, kept = CurTime(), FrameTime(), 0
local weapon = IsValid_(ply) and ply:GetActiveWeapon()
local still = not weapon or not IsValid_(vm) or IsValid(weapon) and weapon.IsCurrentlyScoped and weapon:IsCurrentlyScoped()
muzzleEnt = nil

for i = 1, followed do
local entry = followers[i]
local ent = entry.ent

if now < entry.dies and IsValid(ent) then
kept = kept + 1
followers[i], followers[kept] = followers[kept], entry
local first = entry.first
entry.first = false
local owner = not still and ent:GetOwner()

if owner and IsValid(owner) and ReadMuzzle(ent, entry.att) then
local particle = entry.particle
local x, y, z = entry.x, entry.y, entry.z
local vx, vy, vz = particle:GetVelocity():Unpack()
vx, vy, vz = vx * dt, vy * dt, vz * dt
local px, py, pz = mx + xx * x + xy * y + xz * z + vx, my + yx * x + yy * y + yz * z + vy, mz + zx * x + zy * y + zz * z + vz

if first then
local ox, oy, oz = owner:GetVelocity():Unpack()
local part = dt * 1.1
ox, oy, oz = ox * part, oy * part, oz * part
px, py, pz = px + ox, py + oy, pz + oz
part = ent == vm and 1 or 0.5
vx, vy, vz = vx + ox * part, vy + oy * part, vz + oz * part
end

moved:SetUnpacked(px, py, pz)
particle:SetPos(moved)
entry.x, entry.y, entry.z = x + vx * xx + vy * yx + vz * zx, y + vx * xy + vy * yy + vz * zy, z + vx * xz + vy * yz + vz * zz
end
else
entry.particle, entry.ent = nil, nil
end
end

followed = kept
muzzleEnt = nil
end

hook.Add("PreDrawEffects", "TFAMuzzleUpdate", function()
if followed > 0 then MoveFollowers() end
if lastRequired < RealTime() then return end

if not ply then
ply = LocalPlayer()
end

if not IsValid_(vm) then
vm = ply:GetViewModel()
if not IsValid_(vm) then return end
end

local vmmodel = GetModel(vm)

if vmmodel ~= lastVMModel then
lastVMModel = vmmodel
lastVMAtts = vm:GetAttachments()
end

if not lastVMAtts then return end

if slowThinkers == 0 then
for i in pairs(thinkAttachments) do
VMAttachments[i] = vm:GetAttachment(i)
end
else
for i = 1, #lastVMAtts do
VMAttachments[i] = vm:GetAttachment(i)
end
end

for _, v in ipairs(FlareParts) do
if v and v.ThinkFunc then
v:ThinkFunc()
end
end
end)

function TFA.Particles.RegisterParticleThink(particle, partfunc)
if not particle or not isfunction(partfunc) then return end

if not ply then
ply = LocalPlayer()
end

if not IsValid_(vm) then
vm = ply:GetViewModel()
if not IsValid_(vm) then return end
end

particle.ThinkFunc = partfunc

if IsValid(particle.FollowEnt) and particle.Att then
local angpos = particle.FollowEnt:GetAttachment(particle.Att)

if angpos then
particle.OffPos = WorldToLocal(particle:GetPos(), particle:GetAngles(), angpos.Pos, angpos.Ang)
end
end

local att = particle.Att

local isFast = partfunc == TFA.Particles.FollowMuzzle and att ~= nil
local isVM = particle.FollowEnt == vm

if isFast then
if isVM then
thinkAttachments[att] = (thinkAttachments[att] or 0) + 1
end
else
slowThinkers = slowThinkers + 1
end

table.insert(FlareParts, particle)

timer.Simple(particle:GetDieTime(), function()
if particle then
table.RemoveByValue(FlareParts, particle)
end

if not isFast then
slowThinkers = slowThinkers - 1
elseif isVM and att then
thinkAttachments[att] = thinkAttachments[att] - 1
if thinkAttachments[att] <= 0 then thinkAttachments[att] = nil end
end
end)

lastRequired = RealTime() + 0.5
end

function TFA.Particles.FollowMuzzle(self, first)
if lastRequired < RealTime() then
lastRequired = RealTime() + 0.5
return
end

lastRequired = RealTime() + 0.5

if self.isfirst == nil then
self.isfirst = false
first = true
end

if not IsValid_(ply) or not IsValid_(vm) then return end
wep = ply:GetActiveWeapon()
if IsValid(wep) and wep.IsCurrentlyScoped and wep:IsCurrentlyScoped() then return end

if not IsValid(self.FollowEnt) then return end
local owent = self.FollowEnt:GetOwner() or self.FollowEnt
if not IsValid(owent) then return end

local firvel

if first then
firvel = owent:GetVelocity() * FrameTime() * 1.1
else
firvel = vector_origin
end

if not self.Att or not self.OffPos then return end

if self.FollowEnt == vm then
local angpos = VMAttachments[self.Att]

if angpos then
local tmppos = LocalToWorld(self.OffPos, self:GetAngles(), angpos.Pos, angpos.Ang)
local npos = tmppos + self:GetVelocity() * FrameTime()
self.OffPos = WorldToLocal(npos + firvel, self:GetAngles(), angpos.Pos, angpos.Ang)
self:SetPos(npos + firvel)
end

return
end

local angpos = self.FollowEnt:GetAttachment(self.Att)

if angpos then
local tmppos = LocalToWorld(self.OffPos, self:GetAngles(), angpos.Pos, angpos.Ang)
local npos = tmppos + self:GetVelocity() * FrameTime()
self.OffPos = WorldToLocal(npos + firvel * 0.5, self:GetAngles(), angpos.Pos, angpos.Ang)
self:SetPos(npos + firvel)
end
end


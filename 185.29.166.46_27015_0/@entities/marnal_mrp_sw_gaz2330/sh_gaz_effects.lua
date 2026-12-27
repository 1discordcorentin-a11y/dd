-- oink.industries
-- lua source: @entities/marnal_mrp_sw_gaz2330/sh_gaz_effects.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
local cartridgeModel = "models/marnal/vehicules/mrp/gaz2330_rws_smoke_cartridge.mdl"
local shotMessage = "MarnalGaz2330Shot"
local capacity = 8
ENT.GazSmokeCapacity = capacity

function ENT:GetGazSmokeAmmo()
return capacity - self:GetNWInt("GazSmokeSpent", 0)
end

if SERVER then
local flight = include("marnal_mrp/vehicles/sv_smoke_flight.lua")
util.AddNetworkString(shotMessage)

function ENT:GazWeaponVisual(weapon, muzzle, loadout)
local flash = EffectData()
flash:SetOrigin(muzzle.Pos)
flash:SetNormal(muzzle.Ang:Forward())
flash:SetEntity(weapon)
util.Effect("lvs_muzzle", flash)

net.Start(shotMessage, true)
net.WriteEntity(self)
net.WriteUInt(loadout, 3)
net.SendPVS(muzzle.Pos)
end

function ENT:FireGazSmoke(weapon)
local ammo = weapon:GetAmmo()
if ammo < 2 or ammo > capacity or ammo % 2 ~= 0 then return end

local first = capacity - ammo + 1
local mouths = {}
for index = first, first + 1 do
local mouth = self:GetAttachment(self:LookupAttachment("smoke_rws_" .. index))
if not mouth then return end
mouths[#mouths + 1] = mouth
end

local sight = self:GetAttachment(self:LookupAttachment("muzzle_rws"))
if not sight then return end
local mark, filter = flight.Aim(self, sight)
local thrown = {}
for _, mouth in ipairs(mouths) do
local item = ents.Create("lvs_item_smoke")
if not IsValid(item) then break end

thrown[#thrown + 1] = item
item:SetOwner(self)
item:SetPos(mouth.Pos)
item:SetAngles(mouth.Ang)
item:Spawn()
item:SetModel(MarnalPackChemins.Model(cartridgeModel))
item:SetSkin(self:GetSkin())
item:Activate()
if IsValid(item.TrailEntity) then item.TrailEntity:Remove() end
end
if #thrown ~= 2 then
for _, item in ipairs(thrown) do item:Remove() end
return
end
for i, item in ipairs(thrown) do
local mouth = mouths[i]
local side = i == 1 and 1 or -1
local spread = math.Clamp(mouth.Pos:Distance(mark) * .045, 4, 24)
flight.Start(item, mouth.Pos, mouth.Ang:Forward(), mark + sight.Ang:Right() * (side * spread), filter, true)
end

weapon:TakeAmmo(2)
self:SetNWInt("GazSmokeSpent", capacity - weapon:GetAmmo())
if IsValid(self.SNDSmoke) then self.SNDSmoke:PlayOnce(100, 1) end
end

function ENT:SyncGazSmokeCaps(loadout)
local remainingPairs = loadout == 6 and self:GetGazSmokeAmmo() / 2 or -1
if self.GazCapsRemaining == remainingPairs then return end
self.GazCapsRemaining = remainingPairs
local spentPairs = capacity / 2 - remainingPairs
for pair = 1, capacity / 2 do
local group = self:FindBodygroupByName("gaz_rws_pair_" .. pair)
if group >= 0 then
local state = 0
if remainingPairs >= 0 then
state = pair <= spentPairs and 2 or 1
end
self:SetBodygroup(group, state)
end
end
end

function ENT:WeaponRestoreAmmo()
local changed = baseclass.Get("lvs_base").WeaponRestoreAmmo(self)
if self:GetGazSmokeAmmo() == capacity then return changed end
self:SetNWInt("GazSmokeSpent", 0)
return true
end

return
end

local guns = {"gun", "muzzle_kord", "muzzle_pkp", "muzzle_ags"}
local recoil = {
[2] = {bones = guns, stroke = 0.70, duration = 0.075},
[3] = {bones = guns, stroke = 0.95, duration = 0.095},
[4] = {bones = guns, stroke = 1.30, duration = 0.15},
[5] = {bones = {"atgm", "muzzle_atgm"}, stroke = 0.90, duration = 0.20},
[6] = {bones = {"rws_barrel_slide"}, stroke = 2.6, duration = 0.095},
}
local active = {}

local function recoilScale(shot)
local elapsed = CurTime() - shot.started
local duration = shot.profile.duration
if elapsed < 0 or elapsed >= duration then return 0 end
local ramp = 0.014
if elapsed < ramp then return 0.55 + 0.45 * elapsed / ramp end
return ((duration - elapsed) / (duration - ramp)) ^ 2
end

local function drawRecoil(vehicle)
local shot = active[vehicle]
if not shot or vehicle:GetBodygroup(1) + 1 ~= shot.loadout then return end
local profile = shot.profile
local scale = recoilScale(shot)
if scale == 0 then return end
local root = vehicle:GetBoneMatrix(shot.indices[1])
if not root then return end



local offset = root:GetRight() * (profile.stroke * scale)
for _, index in ipairs(shot.indices) do
local matrix = vehicle:GetBoneMatrix(index)
if matrix then
matrix:SetTranslation(matrix:GetTranslation() + offset)
vehicle:SetBoneMatrix(index, matrix)
end
end
end

function ENT:StartGazRecoil(loadout)
local profile = recoil[loadout]
if not profile or self:GetBodygroup(1) + 1 ~= loadout then return end
local first = self:LookupBone(profile.bones[1])
if not first then return end

local indices = {first}
for index = 2, #profile.bones do
local bone = self:LookupBone(profile.bones[index])
if bone then indices[#indices + 1] = bone end
end
if not self.GazRecoilCallback then
self.GazRecoilCallback = self:AddCallback("BuildBonePositions", drawRecoil)
end
active[self] = {loadout = loadout, profile = profile, indices = indices, started = CurTime()}
self:InvalidateBoneCache()
end

net.Receive(shotMessage, function()
local vehicle = net.ReadEntity()
local loadout = net.ReadUInt(3)
if IsValid(vehicle) and vehicle.StartGazRecoil then vehicle:StartGazRecoil(loadout) end
end)

hook.Add("PreDrawOpaqueRenderables", "MarnalGaz2330Recoil", function(depth, sky, sky3d)
if depth or sky3d then return end
local now = CurTime()
for vehicle, shot in pairs(active) do
if IsValid(vehicle) then
vehicle:InvalidateBoneCache()
if now - shot.started >= shot.profile.duration then active[vehicle] = nil end
else
active[vehicle] = nil
end
end
end)


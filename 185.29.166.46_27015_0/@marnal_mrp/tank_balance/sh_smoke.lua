-- oink.industries
-- lua source: @marnal_mrp/tank_balance/sh_smoke.lua
local function launchSmoke(ent)
local base = ent:GetVehicle()
if not IsValid(base) then return end
local right = base:GetAttachment(base:LookupAttachment(base.SmokeRight))
local left = base:GetAttachment(base:LookupAttachment(base.SmokeLeft))
if not right or not left then return end
ent:TakeAmmo(1)
ent:EmitSound("lvs/smokegrenade.wav")
for _, muzzle in ipairs({right, left}) do
for _, offset in ipairs({-5, 0, 5}) do
local ang = Angle(muzzle.Ang.p, muzzle.Ang.y, muzzle.Ang.r)
ang:RotateAroundAxis(base:GetUp(), offset)
local grenade = ents.Create("lvs_item_smoke")
if IsValid(grenade) then
grenade:SetPos(muzzle.Pos)
grenade:SetAngles(ang)
grenade:Spawn()
grenade:Activate()
local phys = grenade:GetPhysicsObject()
if IsValid(phys) then phys:SetVelocity(ang:Forward() * 1000) end
end
end
end
end

return launchSmoke


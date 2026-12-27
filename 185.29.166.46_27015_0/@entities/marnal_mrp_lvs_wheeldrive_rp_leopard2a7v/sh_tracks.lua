-- oink.industries
-- lua source: @entities/marnal_mrp_lvs_wheeldrive_rp_leopard2a7v/sh_tracks.lua
if SERVER then AddCSLuaFile("marnal_mrp/tank_balance/cl_track_contact.lua") end
if SERVER then
ENT.PivotSteerEnable = true
ENT.PivotSteerByBrake = false
ENT.PivotSteerWheelRPM = 25

ENT.TrackGibs = {
["left"] = {
{
mdl = "models/marnal/vehicules/mrp/3dabceeefeaaba8cc510a6de.mdl",
pos = Vector(0,55,0),
ang = Angle(0,0,0),
},
},
["right"] = {
{
mdl = "models/marnal/vehicules/mrp/3dabceeefeaaba8cc510a6de.mdl",
pos = Vector(0,-55,0),
ang = Angle(0,0,0),
},
}
}

function ENT:OnLeftTrackRepaired()
self:SetBodygroup(2,0)
end

function ENT:OnLeftTrackDestroyed()
self:SetBodygroup(2,1)
end

function ENT:OnRightTrackRepaired()
self:SetBodygroup(3,0)
end

function ENT:OnRightTrackDestroyed()
self:SetBodygroup(3,1)
end

local createDrive = include("marnal_mrp/tank_balance/sv_drive.lua")
local function addTrackArmor(self, side)
if side == 1 then return self:AddArmor( Vector(0,59,11), Angle(0,0,0), Vector(-154,-18,-44), Vector(154,13,44), 1000, self.Tracks ) end
return self:AddArmor( Vector(0,-59,11), Angle(0,0,0), Vector(-154,-18,-44), Vector(154,13,44), 1000, self.Tracks )
end



hook.Add("ShouldCollide", "MRP_Leopard_CorpsChenilleSansSol", function(a, b)
if a.MRPCorpsSansSol and b:IsWorld() then return false end
if b.MRPCorpsSansSol and a:IsWorld() then return false end
end)

function ENT:TracksCreate()
createDrive(self, "models/marnal/vehicules/mrp/ccebdd4b31b2faaae006991b.mdl", addTrackArmor)
local tp = self._TrackPhysics
if IsValid(tp) then
tp.MRPCorpsSansSol = true
tp:SetCustomCollisionCheck(true)
tp:CollisionRulesChanged()
end
end

else

ENT.TrackSystemEnable = true

ENT.TrackScrollTexture = "marnal/vehicules/leopard2a7v/0b47d23a/tracks"
ENT.ScrollTextureData = {
["$bumpmap"] = "marnal/vehicules/leopard2a7v/0b47d23a/tracks_nm",
["$phong"] = "1",
["$alphatest"] = "1",
["$nocull"] = "1",
["$phongboost"] = "0.5",
["$phongexponent"] = "10",
["$phongfresnelranges"] = "[1 1 1]",
["$translate"] = "[0.0 0.0 0.0]",
["$colorfix"] = "{255 255 255}",
["Proxies"] = {
["TextureTransform"] = {
["translateVar"] = "$translate",
["centerVar"]    = "$center",
["resultVar"]    = "$basetexturetransform",
},
["Equals"] = {
["srcVar1"] =  "$colorfix",
["resultVar"] = "$color",
}
}
}

ENT.TrackLeftSubMaterialID = 7
ENT.TrackLeftSubMaterialMul = Vector(0,-0.0189,0)

ENT.TrackRightSubMaterialID = 8
ENT.TrackRightSubMaterialMul = Vector(0,-0.0189,0)

ENT.TrackPoseParameterLeft = "spin_wheels_left"
ENT.TrackPoseParameterLeftMul = -1.252

ENT.TrackPoseParameterRight = "spin_wheels_right"
ENT.TrackPoseParameterRightMul = -1.252

ENT.TrackSounds = "lvs/vehicles/type10/type10_tracks.wav"
ENT.TrackHull = Vector(2,2,1)
ENT.TrackData = {}
for i = 1, 7 do
for n = 0, 1 do
local LR = n == 0 and "l" or "r"
local LeftRight = n == 0 and "left" or "right"
local data = {
Attachment = {
name = "vehicle_suspension_"..LR.."_"..i,
toGroundDistance = 40.47,
traceLength = 100,
},
PoseParameter = {
name = "!suspension_"..LeftRight.."_"..i,
range = 32,
rangeMultiplier = 1,
lerpSpeed = 25,
}
}
table.insert( ENT.TrackData, data )
end
end
end

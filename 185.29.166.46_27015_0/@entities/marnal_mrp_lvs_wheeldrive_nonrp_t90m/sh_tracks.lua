-- oink.industries
-- lua source: @entities/marnal_mrp_lvs_wheeldrive_nonrp_t90m/sh_tracks.lua
if SERVER then AddCSLuaFile("marnal_mrp/tank_balance/cl_track_contact.lua") end
if SERVER then
ENT.PivotSteerEnable = true
ENT.PivotSteerByBrake = false
ENT.PivotSteerWheelRPM = 25

ENT.TrackGibs = {
["left"] = {
{
mdl = "models/marnal/vehicules/mrp/13115ecf2cc0ee113e8b5da4.mdl",
pos = Vector(0,57.4,0),
ang = Angle(-90,-90,0),
},
},
["right"] = {
{
mdl = "models/marnal/vehicules/mrp/13115ecf2cc0ee113e8b5da4.mdl",
pos = Vector(0,-57.4,0),
ang = Angle(-90,-90,0),
},
}
}

function ENT:OnLeftTrackRepaired()
self:SetBodygroup(4,0)
end

function ENT:OnLeftTrackDestroyed()
self:SetBodygroup(4,1)
end

function ENT:OnRightTrackRepaired()
self:SetBodygroup(5,0)
end

function ENT:OnRightTrackDestroyed()
self:SetBodygroup(5,1)
end

local createDrive = include("marnal_mrp/tank_balance/sv_drive.lua")
local function addTrackArmor(self, side)
if side == 1 then return self:AddArmor( Vector(-3,68,12.5), Angle(0,0,0), Vector(-145,-21.5,-34), Vector(145,21.5,34), 1000, self.Tracks ) end
return self:AddArmor( Vector(-3,-68,12.5), Angle(0,0,0), Vector(-145,-21.5,-34), Vector(145,21.5,34), 1000, self.Tracks )
end




hook.Add("ShouldCollide", "MRP_T90M_CorpsChenilleSansSol", function(a, b)
if a.MRPCorpsSansSol and b:IsWorld() then return false end
if b.MRPCorpsSansSol and a:IsWorld() then return false end
end)

function ENT:TracksCreate()
createDrive(self, "models/marnal/vehicules/mrp/27e023454c57eea88298d1a8.mdl", addTrackArmor)
local tp = self._TrackPhysics
if IsValid(tp) then
tp.MRPCorpsSansSol = true
tp:SetCustomCollisionCheck(true)
tp:CollisionRulesChanged()
end
end

else

ENT.TrackSystemEnable = true

ENT.TrackScrollTexture = "marnal/vehicules/t90m/81ea4833/tracks"
ENT.ScrollTextureData = {
["$bumpmap"] = "marnal/vehicules/t90m/81ea4833/tracks_nm",
["$phong"] = "1",
["$phongboost"] = "0.02",
["$phongexponent"] = "3",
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

ENT.TrackLeftSubMaterialID = 6
ENT.TrackLeftSubMaterialMul = Vector(0,0.0118,0)

ENT.TrackRightSubMaterialID = 7
ENT.TrackRightSubMaterialMul = Vector(0,0.0118,0)

ENT.TrackPoseParameterLeft = "spin_wheels_left"
ENT.TrackPoseParameterLeftMul =  -1.252

ENT.TrackPoseParameterRight = "spin_wheels_right"
ENT.TrackPoseParameterRightMul =  -1.252

ENT.TrackSounds = "lvs/vehicles/t62/t62_tracks.wav"
ENT.TrackHull = Vector(2,2,1)
ENT.TrackData = {}
for i = 1, 6 do
for n = 0, 1 do
local LR = n == 0 and "l" or "r"
local LeftRight = n == 0 and "left" or "right"
local data = {
Attachment = {
name = "vehicle_suspension_"..LR.."_"..i,
toGroundDistance = 19.88,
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

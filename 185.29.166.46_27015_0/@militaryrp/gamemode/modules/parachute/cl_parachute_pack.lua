-- oink.industries
-- lua source: @militaryrp/gamemode/modules/parachute/cl_parachute_pack.lua

local P = ParadoxMRP.Parachute

local DRAW_DISTANCE = 1500 ^ 2

local TOP, BOTTOM = "ValveBiped.Bip01_Spine4", "ValveBiped.Bip01_Spine1"
local OFFSET_UP, OFFSET_FRONT = -1.35, 0.2
local LEAN = 4.5

local THIGHS = {cuisse_G = "ValveBiped.Bip01_L_Thigh", cuisse_D = "ValveBiped.Bip01_R_Thigh"}

local BACKPACK_NAMES = {"sac", "backpack", "back gear", "vest extras 2"}
local PACK_NONE = {["marnal_sfg/african"] = 2}

local pack
local groupsByModel = {}

local function backpackGroups(ply)
local model = ply:GetModel()
local groups = groupsByModel[model]

if groups then return groups end

groups = {}
groupsByModel[model] = groups
local none = 0

for path, value in pairs(PACK_NONE) do
if string.find(model, path, 1, true) then none = value end
end

for _, group in ipairs(ply:GetBodyGroups()) do
local name = string.lower(group.name)

for _, word in ipairs(BACKPACK_NAMES) do
if string.find(name, word, 1, true) then
groups[group.id] = none

break
end
end
end

return groups
end

local function wearsBackpack(ply)
for id, none in pairs(backpackGroups(ply)) do
if ply:GetBodygroup(id) ~= none then return true end
end

return false
end

local thighs = {}

local function boneMatrix(ply, name)
local bone = ply:LookupBone(name)

return bone and ply:GetBoneMatrix(bone)
end


local function followThighs(entity)
local standing = Matrix()
standing:SetAngles(entity:GetAngles())

for name, thigh in pairs(thighs) do
local bone = entity:LookupBone(name)
local matrix = bone and entity:GetBoneMatrix(bone)

if matrix then

local moved = Matrix()
moved:SetAngles(thigh:GetRight():AngleEx(-thigh:GetForward()))
matrix = moved * standing:GetInverseTR() * matrix
matrix:SetTranslation(thigh:GetTranslation())
entity:SetBoneMatrix(bone, matrix)
end
end
end

hook.Add("PostPlayerDraw", "ParadoxMRP:ParachutePack", function(ply)
local state, wep = P.State(ply)

if not wep or not ply:Alive() or (state == P.NONE and wearsBackpack(ply)) then return end
if EyePos():DistToSqr(ply:GetPos()) > DRAW_DISTANCE then return end

local visual = P.Visual()

if not visual or not visual.pack then return end

local top, bottom = boneMatrix(ply, TOP), boneMatrix(ply, BOTTOM)

if not top or not bottom then return end

if not IsValid(pack) then
pack = ClientsideModel(visual.pack, RENDERGROUP_OPAQUE)

if not IsValid(pack) then return end

pack:SetNoDraw(true)
pack:AddCallback("BuildBonePositions", followThighs)
end

local along = (top:GetTranslation() - bottom:GetTranslation()):GetNormalized()

local front = -top:GetRight()
front = (front - along * front:Dot(along)):GetNormalized()

local lean = math.rad(LEAN)
local up = along * math.cos(lean) - front * math.sin(lean)
local forward = along * math.sin(lean) + front * math.cos(lean)

for name, thigh in pairs(THIGHS) do
thighs[name] = boneMatrix(ply, thigh)
end

pack:SetPos(top:GetTranslation() + along * OFFSET_UP + front * OFFSET_FRONT)
pack:SetAngles(forward:AngleEx(up))
pack:SetupBones()
pack:DrawModel()
end)


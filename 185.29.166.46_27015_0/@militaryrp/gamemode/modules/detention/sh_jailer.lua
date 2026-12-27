-- oink.industries
-- lua source: @militaryrp/gamemode/modules/detention/sh_jailer.lua

local DEFAULT_MODEL = "models/player/Group01/Female_01.mdl"
local HULL_MIN = Vector(-16, -16, 0)
local HULL_MAX = Vector(16, 16, 72)

local npc = {
Type = "anim", Base = "base_anim", PrintName = "Gardien",
Spawnable = false, AdminOnly = true, DoNotDuplicate = true, AutomaticFrameAdvance = true,
}

if SERVER then
local function resolveModel(candidate)
if isstring(candidate) and candidate ~= "" and candidate ~= "models/error.mdl"
and util.IsValidModel(candidate) then
return candidate
end

return DEFAULT_MODEL
end

local function applyModel(ent, model)
util.PrecacheModel(model)
ent:SetModel(model)
ent:SetMoveType(MOVETYPE_NONE)
ent:SetSolid(SOLID_BBOX)
ent:SetCollisionBounds(HULL_MIN, HULL_MAX)

local idle = ent:SelectWeightedSequence(ACT_IDLE)

if idle < 0 then
idle = ent:LookupSequence("idle_all_01")
end

if idle >= 0 then
ent:ResetSequence(idle)
end
end

function npc:Initialize()
applyModel(self, resolveModel(self:GetModel()))
self:SetUseType(SIMPLE_USE)
end

function npc:ParadoxGetPersistenceData()
return {model = self:GetModel()}
end

function npc:ParadoxApplyPersistenceData(custom)
if not istable(custom) then return end

if isstring(custom.model) and custom.model ~= "" and util.IsValidModel(custom.model) then
applyModel(self, custom.model)
end
end

function npc:Use(ply)
ParadoxMRP.Detention.OpenJailer(ply, self)
end
else
function npc:Draw() self:DrawModel() end
end

scripted_ents.Register(npc, "mrp_jailer")


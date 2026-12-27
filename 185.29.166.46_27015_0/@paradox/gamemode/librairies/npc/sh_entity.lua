-- oink.industries
-- lua source: @paradox/gamemode/librairies/npc/sh_entity.lua
local NPC, npcState = Paradox.NPC, Paradox._internalState.npc
local MAX_YAW_SPEED, ERROR_MODEL = 90, "models/error.mdl"

local ENT = {
Type = "ai", Base = "base_ai", PrintName = "PNJ Paradox", Category = "Paradox",
AutomaticFrameAdvance = true, Spawnable = false, AdminOnly = true,
}

function ENT:Initialize()
NPC.LiveEntities[self] = true

if not SERVER then return end

self:SetHullType(HULL_HUMAN)
self:SetHullSizeNormal()
self:SetNPCState(NPC_STATE_SCRIPT)
self:SetSolid(SOLID_BBOX)
self:CapabilitiesAdd(bit.bor(CAP_ANIMATEDFACE, CAP_TURN_HEAD))
self:SetUseType(SIMPLE_USE)
self:SetMaxYawSpeed(MAX_YAW_SPEED)
end

function ENT:OnRemove(fullUpdate)
if fullUpdate then return end

NPC.LiveEntities[self] = nil

if SERVER and npcState.closeSessionsForNPC then npcState.closeSessionsForNPC(self) end
end

if SERVER then
function ENT:ParadoxGetPersistenceData() return {defID = self.paradoxNPCDefID} end

function ENT:ParadoxApplyPersistenceData(custom)
if not istable(custom) or not isstring(custom.defID) or custom.defID == "" then return end

local defID = custom.defID
self.paradoxNPCDefID = defID

if self:Paradox_GetVar("NPCDefID") ~= defID then self:Paradox_SetVar2("NPCDefID", defID) end

local def = NPC.Definitions[defID]

if not def then return end

local cur = string.lower(self:GetModel() or "")

if (cur == "" or cur == ERROR_MODEL) and cur ~= string.lower(def.model) then
self:SetModel(def.model)
self:SetHullType(HULL_HUMAN)
self:SetHullSizeNormal()
self:SetSolid(SOLID_BBOX)
end

if isnumber(def.skin) and not Paradox.IsPermaEntity(self) then self:SetSkin(def.skin) end

local seq = isstring(def.sequence) and def.sequence ~= "" and self:LookupSequence(def.sequence) or -1

if seq < 0 then return end

self:ResetSequence(seq)
self:SetCycle(0)
self:SetPlaybackRate(1)
end

function ENT:Use(activator) NPC.OpenForPlayer(activator, self) end
end

scripted_ents.Register(ENT, "paradox_npc")

for _, ent in ipairs(ents.FindByClass("paradox_npc")) do NPC.LiveEntities[ent] = true end


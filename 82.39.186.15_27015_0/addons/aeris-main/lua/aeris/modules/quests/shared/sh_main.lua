-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/quests/shared/sh_main.lua
local Quests = Aeris.Quests
local CFG = Quests.Config

local MINUTE = 60
local BASE_CLASS = "ent_aeris_npc_base"
local CRYSTAL_SPACING = 56
local IDLE_SEQUENCE = "idle_all_01"

Quests.CRYSTALS = 5
Quests.EVENTS = {
	Miss = 1,
	Touch = 2,
	Caught = 3,
	Empty = 4,
	Found = 5,
	Gust = 6,
	Out = 7,
	Lit = 8,
	Echo = 9,
	Strike = 10,
	Wrong = 11,
	Right = 12,
}

function Quests:GetPlace(sId)
	local tPlaces = CFG.Enabled and CFG.Places[game.GetMap()]

	return tPlaces and tPlaces[sId]
end

function Quests:GetReward(ply, sId)
	return Aeris.Leveling:GetActivityReward(ply, CFG.List[sId], CFG)
end

function Quests:GetTool(ply)
	local eTool = ply:GetWeapon(CFG.Tool)

	return IsValid(eTool) and eTool.GetLevel and eTool or nil
end

function Quests:IsSheltering(ply)
	local eTool = ply:GetActiveWeapon()

	return IsValid(eTool) and eTool:GetClass() == CFG.Tool and eTool:GetKind() == "neiges"
		and ply:KeyDown(IN_ATTACK2)
end

function Quests:FormatTime(iSeconds)
	local iMinutes, iRest = math.floor(iSeconds / MINUTE), math.floor(iSeconds % MINUTE)
	if iMinutes >= MINUTE then
		return math.floor(iMinutes / MINUTE) .. " h " .. string.format("%02d", iMinutes % MINUTE)
	end
	if iMinutes == 0 then return iRest .. " s" end

	return iRest == 0 and iMinutes .. " min" or iMinutes .. " min " .. iRest
end

function Quests:GetCrystalPos(iCrystal)
	local tPlace = self:GetPlace("roche")
	local flTurn = (iCrystal - (Quests.CRYSTALS + 1) / 2) * CRYSTAL_SPACING
	local flAngle = math.rad(tPlace.ang.y + flTurn)

	return tPlace.Center + Vector(math.cos(flAngle), math.sin(flAngle), 0) * tPlace.Radius
end

hook.Add("SetupMove", "aeris/quests/shelter-flame", function(ply, mv)
	if not mv:KeyDown(IN_ATTACK2) or Quests:IsSheltering(ply) == false then return end

	local flSpeed = CFG.List.neiges.ShelterSpeed
	mv:SetMaxSpeed(math.min(mv:GetMaxSpeed(), flSpeed))
	mv:SetMaxClientSpeed(math.min(mv:GetMaxClientSpeed(), flSpeed))
end)

local function registerNPC(tQuest)
	local ENT = {
		Type = "anim",
		Base = BASE_CLASS,
		PrintName = "NPC - Quête : " .. tQuest.npc,
		Author = "Aeris",
		Category = "Aeris - NPC",
		Spawnable = false,
		RenderGroup = RENDERGROUP_TRANSLUCENT,
		sQuest = tQuest.id,
	}

	if SERVER then
		function ENT:Initialize()
			self:SetModel(tQuest.model)
			self:SetCollisionBounds(Vector(-8, -8, 0), Vector(8, 8, 72))
			self:SetSolid(SOLID_BBOX)
			self:SetUseType(SIMPLE_USE)
			self:DropToFloor()
		end
	else
		function ENT:Think()
			local iIdle = self:LookupSequence(IDLE_SEQUENCE)
			if iIdle < 1 then return end

			if self:GetSequence() ~= iIdle then self:ResetSequence(iIdle) end
			self:SetCycle(CurTime() / self:SequenceDuration(iIdle) % 1)
		end

		function ENT:Draw()
			self.BaseClass.Draw(self)
			Quests:DrawBadge(self)
		end
	end

	scripted_ents.Register(ENT, CFG.NPCPrefix .. tQuest.id)
end

Aeris.NPC = Aeris.NPC or {}
Aeris.NPC.Config = Aeris.NPC.Config or {}

for sId, tQuest in pairs(CFG.List) do
	registerNPC(tQuest)
	Aeris.NPC.Config[CFG.NPCPrefix .. sId] = setmetatable({name = tQuest.npc}, {
		__index = function(_, sKey)
			if sKey == "steps" and CLIENT then return Quests:BuildSteps(tQuest) end
		end,
	})
end


-- oink.industries
-- lua source: addons/marnal_base_tfa/lua/tfa/modules/tfa_npc_teamcolor.lua
local ENTMETA = FindMetaTable("Entity")
local PLYMETA = FindMetaTable("Player")
local NPCMETA = FindMetaTable("NPC")

local IsValid = ENTMETA.IsValid

local Alive = PLYMETA.Alive
local GetActiveWeapon = PLYMETA.GetActiveWeapon
local GetAimVector = PLYMETA.GetAimVector
local GetShootPos = PLYMETA.GetShootPos

local Disposition = NPCMETA.Disposition

local util_TraceLine = util.TraceLine
local MASK_SHOT = MASK_SHOT

if SERVER then
	util.AddNetworkString("TFA_NPC_DISP")

	-- weak keys: entries of disconnected players / removed NPCs no longer accumulate
	local WEAK_KEYS = {__mode = "k"}
	local NPCDispCacheSV = setmetatable({}, WEAK_KEYS)

	local npcs = {}
	local npcCount = 0

	local function trackNPC(ent)
		if not ent:IsNPC() or npcs[ent] then return end

		npcs[ent] = true
		npcCount = npcCount + 1
	end

	for _, ent in ents.Iterator() do
		trackNPC(ent)
	end

	hook.Add("OnEntityCreated", "TFA_TrackNPC", trackNPC)
	hook.Add("EntityRemoved", "TFA_TrackNPC", function(ent)
		if not npcs[ent] then return end

		npcs[ent] = nil
		npcCount = npcCount - 1
	end)

	function TFA.HasNPCs()
		return npcCount > 0
	end

	local TRACE_LENGTH = 0xffff
	local trOut = {}
	local tr = {mask = MASK_SHOT, endpos = Vector(), output = trOut}

	-- A trace through the whole map for every player on every tick, only to give the crosshair a color in front of an NPC, was the
	-- most expensive part of the weapons. Five times per second is enough, and only for those who have an NPC in front of them.
	local CHECK_EVERY = math.max(1, math.Round(0.2 / engine.TickInterval())) -- in ticks
	local REACH = 256 -- from the middle of the NPC to the line of sight: larger than any of them, and than what it walks meanwhile
	local positions = {} -- x, y, z of every NPC, one after the other
	local tick = 0

	local WorldSpaceCenter = ENTMETA.WorldSpaceCenter
	local Unpack = FindMetaTable("Vector").Unpack

	local function readPositions()
		local count = 0

		for ent in pairs(npcs) do
			if IsValid(ent) then
				positions[count + 1], positions[count + 2], positions[count + 3] = Unpack(WorldSpaceCenter(ent))
				count = count + 3
			end
		end

		for i = #positions, count + 1, -1 do
			positions[i] = nil
		end
	end

	local function hasNPCInFront(start, aim)
		local sx, sy, sz = Unpack(start)
		local ax, ay, az = Unpack(aim)

		for i = 1, #positions, 3 do
			local x, y, z = positions[i] - sx, positions[i + 1] - sy, positions[i + 2] - sz
			local along = x * ax + y * ay + z * az

			if along > -REACH and x * x + y * y + z * z - along * along < REACH * REACH then return true end
		end

		return false
	end

	local function sendDisposition(ply)
		if not Alive(ply) then return end

		local wep = GetActiveWeapon(ply)

		if not IsValid(wep) or not wep.IsTFAWeapon then return end

		local start, aim = GetShootPos(ply), GetAimVector(ply)
		if not hasNPCInFront(start, aim) then return end

		tr.start = start
		tr.endpos:Set(aim)
		tr.endpos:Mul(TRACE_LENGTH)
		tr.endpos:Add(tr.start)
		tr.filter = ply
		util_TraceLine(tr)
		local target = trOut.Entity

		if not IsValid(target) or not target:IsNPC() then return end

		local cache = NPCDispCacheSV[ply]

		if not cache then
			cache = setmetatable({}, WEAK_KEYS)
			NPCDispCacheSV[ply] = cache
		end

		local disp = Disposition(target, ply)

		if cache[target] == disp then return end

		cache[target] = disp
		net.Start("TFA_NPC_DISP")
		net.WriteEntity(target)
		net.WriteUInt(disp, 3)
		net.Send(ply)
	end

	-- not all the players on the same tick
	hook.Add("Tick", "TFA_NPCDispositionSync", function()
		tick = (tick + 1) % CHECK_EVERY

		if npcCount == 0 then return end
		if tick == 0 then readPositions() end

		for i, ply in player.Iterator() do
			if i % CHECK_EVERY == tick then
				sendDisposition(ply)
			end
		end
	end)
else
	local NPCDispCacheSV = {}
	net.Receive("TFA_NPC_DISP", function()
		local ent = net.ReadEntity()
		local disp = net.ReadUInt(3)

		NPCDispCacheSV[ent] = disp
	end)

	function TFA.GetNPCDisposition(ent)
		return NPCDispCacheSV[ent]
	end
end

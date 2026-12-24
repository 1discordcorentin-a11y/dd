-- oink.industries
-- lua source: addons/deceive/lua/deceive/cl_disguise.lua

local pending = {}
local retryTimer = "deceive.disguise.pending"

-- Applique une mise à jour dès que les joueurs nécessaires sont connus du client.
local function applyDisguise(userID, update)
	local ply = Player(userID)
	if not IsValid(ply) then return false end

	local previousTeam = ply.Deceive_UniformTeam or ply.Disguised_Team
	local target
	if update.target ~= 0 then
		target = Player(update.target)
		if not IsValid(target) then return false end
	end

	ply.Disguised = target
	ply.Disguised_Team = target and update.team or nil
	ply.Deceive_UniformTeam = not target and update.team ~= 0 and update.team or nil
	if previousTeam ~= (ply.Deceive_UniformTeam or ply.Disguised_Team) then
		hook.Run("DeceiveDisplayedJobChanged", ply)
	end
	return true
end

net.Receive("deceive.disguise", function()
	local userID = net.ReadUInt(32)
	local update = {
		target = net.ReadUInt(32),
		team = net.ReadUInt(32),
		expires = RealTime() + 15
	}

	pending[userID] = nil
	if applyDisguise(userID, update) then return end

	pending[userID] = update
	if timer.Exists(retryTimer) then return end
	timer.Create(retryTimer, 0.25, 0, function()
		local now = RealTime()
		for uid, queued in pairs(pending) do
			if applyDisguise(uid, queued) or now >= queued.expires then
				pending[uid] = nil
			end
		end
		if next(pending) == nil then timer.Remove(retryTimer) end
	end)
end)


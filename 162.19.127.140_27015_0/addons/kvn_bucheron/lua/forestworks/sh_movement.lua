-- oink.industries
-- lua source: addons/kvn_bucheron/lua/forestworks/sh_movement.lua





local FW = ForestWorks

function FW.IsCarrying(ply)
	return ply:GetNWString("FW.Carry", "") ~= ""
end


function FW.IsPulling(ply)
	return IsValid(ply:GetNWEntity("FW.Pulling", NULL))
end

local function pullCommand(ply, cmd)
	if not FW.IsPulling(ply) then return end

	cmd:SetButtons(bit.band(cmd:GetButtons(), bit.bnot(bit.bor(IN_SPEED, IN_JUMP, IN_ATTACK, IN_ATTACK2))))
end

function FW.IsPlanting(ply)
	return ply:GetNWString("FW.Plant", "") ~= ""
end






local CLICK = IN_GRENADE1
local CLICK2 = IN_GRENADE2


local function plantCommand(ply, cmd)
	local at = ply:GetNWFloat("FW.PlantAt", 0)
	if at <= 0 or CurTime() - at > 5 then return end

	cmd:ClearMovement()
	cmd:SetButtons(0)
end

local function toolCommand(ply, cmd)
	local carrying = FW.IsCarrying(ply)
	local planting = FW.IsPlanting(ply)

	if not carrying and not planting then
		ply.FWButtons = nil

		return
	end

	local buttons = cmd:GetButtons()
	local left = bit.band(buttons, bit.bor(IN_ATTACK, CLICK)) ~= 0
	local right = bit.band(buttons, bit.bor(IN_ATTACK2, CLICK2)) ~= 0

	if SERVER then
		local held = bit.bor(left and IN_ATTACK or 0, right and IN_ATTACK2 or 0)
		local previous = ply.FWButtons or held
		ply.FWButtons = held

		local pressed = bit.band(held, bit.bnot(previous))

		if bit.band(pressed, IN_ATTACK2) ~= 0 then
			if carrying then
				if FW.Net.Allow(ply, "drop", 2, 3) then FW.Transport.Drop(ply) end
			else
				FW.Planting.Cancel(ply, true)
			end
		elseif bit.band(pressed, IN_ATTACK) ~= 0 and planting and not carrying then
			FW.Planting.Confirm(ply)
		end
	end

	local removed = bit.bor(IN_ATTACK, IN_ATTACK2, CLICK, CLICK2)

	if carrying and ply:GetNWBool("FW.NoSprint", false) then removed = bit.bor(removed, IN_SPEED) end

	local result = bit.band(buttons, bit.bnot(removed))

	if CLIENT then
		if left then result = bit.bor(result, CLICK) end
		if right then result = bit.bor(result, CLICK2) end
	end

	cmd:SetButtons(result)
end








FW.MoveActive = FW.MoveActive or setmetatable({}, { __mode = "k" })
local ACTIVE = FW.MoveActive

function FW.MoveChanged(ply)
	if not IsValid(ply) then return end

	local on = FW.IsCarrying(ply) or FW.IsPulling(ply) or FW.IsPlanting(ply) or ply:GetNWFloat("FW.PlantAt", 0) > 0
		or ply:GetNWFloat("FW.Speed", 1) < 1

	if on then
		ACTIVE[ply] = true
	elseif ACTIVE[ply] then
		ACTIVE[ply] = nil
		ply.FWButtons = nil
	end
end

local function active(ply)
	if SERVER then return ACTIVE[ply] end

	return FW.IsCarrying(ply) or FW.IsPulling(ply) or FW.IsPlanting(ply) or ply:GetNWFloat("FW.PlantAt", 0) > 0 or ply.FWButtons ~= nil
end

hook.Remove("StartCommand", "ForestWorks.Pull")
hook.Remove("StartCommand", "ForestWorks.HandPlant")

hook.Add("StartCommand", "ForestWorks.Commands", function(ply, cmd)
	if SERVER and not ACTIVE[ply] then return end

	if not active(ply) then
		if ply.FWButtons ~= nil then ply.FWButtons = nil end

		return
	end

	pullCommand(ply, cmd)
	plantCommand(ply, cmd)
	toolCommand(ply, cmd)
end)

hook.Add("SetupMove", "ForestWorks.Speed", function(ply, mv)
	if SERVER and not ACTIVE[ply] then return end

	local factor = ply:GetNWFloat("FW.Speed", 1)
	if factor >= 1 then return end

	local limit = mv:GetMaxClientSpeed()
	if ply:GetNWBool("FW.NoSprint", false) or FW.IsPulling(ply) then limit = math.min(limit, ply:GetWalkSpeed()) end

	limit = limit * math.max(factor, FW.Config.Carry.MinSpeed)

	mv:SetMaxClientSpeed(limit)
	mv:SetMaxSpeed(limit)
end)


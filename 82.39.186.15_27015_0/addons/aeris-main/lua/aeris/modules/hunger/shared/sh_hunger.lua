-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/hunger/shared/sh_hunger.lua
function Aeris.Hunger:Get(pPlayer)
	return pPlayer:GetNWInt("Aeris:Hunger", self.Config.Max)
end

function Aeris.Hunger:IsStarving(pPlayer)
	return self:Get(pPlayer) <= 0
end

function Aeris.Hunger:GetSpeedMultiplier(pPlayer)
	return self:IsStarving(pPlayer) and self.Config.StarvingSpeedMultiplier or 1
end

hook.Add("StartCommand", "Aeris.Hunger:NoSprint", function(pPlayer, cmd)
	if Aeris.Hunger:IsStarving(pPlayer) then
		cmd:RemoveKey(IN_SPEED)
	end
end)

hook.Add("SetupMove", "Aeris.Hunger:Slow", function(pPlayer, mv)
	if not Aeris.Hunger:IsStarving(pPlayer) then return end

	mv:SetMaxSpeed(mv:GetMaxSpeed() * Aeris.Hunger.Config.StarvingSpeedMultiplier)
	mv:SetMaxClientSpeed(mv:GetMaxClientSpeed() * Aeris.Hunger.Config.StarvingSpeedMultiplier)
end)


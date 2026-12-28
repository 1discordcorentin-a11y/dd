-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/dodge.lua
local CFG = Aeris.Fight.Config.Dodge
local DODGE_BUTTON = IN_GRENADE1
local SWIM_LEVEL = 2

Aeris.Fight.DodgeButton = DODGE_BUTTON

function Aeris.Fight.IsDodging(ent)
	local dodge = ent.AerisDodge

	return dodge ~= nil and dodge.isActive == true
end

local function isRestrained(ply)
	if (ply.stunned or 0) > 0 or ply:IsFlagSet(FL_FROZEN) or ply:IsCharging() then return true end
	if Aeris.Interaction.IsCuffed(ply) or Aeris.PoliceStun.IsParalyzed(ply) then return true end

	return Aeris.Montures:GetRiddenMount(ply) ~= nil or AerisArenes.GAMES[Aeris.Epreuve.GetZone(ply)] ~= nil
end

local function canDodge(ply)
	if not Aeris.Fight.IsPokemonPlayer(ply) or not ply:Alive() or ply:GetMoveType() ~= MOVETYPE_WALK then return false end
	if not ply:OnGround() and not ply:GetIsFlying() and ply:WaterLevel() < SWIM_LEVEL then return false end
	if isRestrained(ply) or Aeris.Fight:IsAttackOnCooldown(ply, CFG.ID) then return false end

	return CLIENT or Aeris.Fight:IsAbleToAttack(ply) and not ply.AerisTunnelActive
end

local function getAxis(mv, positive, negative)
	return (mv:KeyDown(positive) and 1 or 0) - (mv:KeyDown(negative) and 1 or 0)
end

local function getDirection(ply, mv)
	local yaw = Angle(0, Aeris.Fight.GetMoveAngles(ply, mv).y, 0)
	local direction = yaw:Forward() * getAxis(mv, IN_FORWARD, IN_BACK)
		+ yaw:Right() * getAxis(mv, IN_MOVERIGHT, IN_MOVELEFT)
	if direction:IsZero() then return -yaw:Forward() end

	return direction:GetNormalized()
end

hook.Add("SetupMove", "aeris/fight/start-dodge", function(ply, mv)
	if not mv:KeyDown(DODGE_BUTTON) then return end

	local now = CurTime()
	if ply.AerisDodge and ply.AerisDodge.start == now or not canDodge(ply) then return end

	ply.AerisDodge = {start = now, direction = getDirection(ply, mv)}
	if SERVER then
		Aeris.Fight.StartDodge(ply)
	elseif IsFirstTimePredicted() then
		Aeris.Fight.Cooldowns[CFG.ID] = {start = now, duration = CFG.Cooldown}
	end
end)

hook.Add("Move", "aeris/fight/dodge-dash", function(ply, mv)
	local dodge = ply.AerisDodge
	local progress = dodge and (CurTime() - dodge.start) / CFG.DashTime
	if not progress or progress < 0 or progress >= 1 then return end

	local velocity = dodge.direction * Lerp(progress, CFG.Speed, CFG.EndSpeed)
	velocity.z = ply:GetIsFlying() and 0 or mv:GetVelocity().z
	mv:SetVelocity(velocity)
	mv:SetForwardSpeed(0)
	mv:SetSideSpeed(0)
end)


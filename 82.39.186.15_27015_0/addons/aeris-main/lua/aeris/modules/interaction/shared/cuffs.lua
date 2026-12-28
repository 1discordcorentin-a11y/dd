-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/interaction/shared/cuffs.lua
local CFG = Aeris.Interaction.Config.Cuffs

local BLOCKED_BUTTONS = bit.bor(IN_SPEED, IN_JUMP, IN_ATTACK, IN_ATTACK2, IN_RELOAD)
local FREE_WEAPON = "keys"

function Aeris.Interaction.IsCuffed(ply)
	return IsValid(ply) and ply:GetNWBool("Aeris:Cuffed", false)
end

function Aeris.Interaction.GetDragger(ply)
	local pDragger = ply:GetNWEntity("Aeris:DraggedBy")

	if IsValid(pDragger) then return pDragger end
end

local function followDragger(mv, pDragger)
	mv:SetForwardSpeed(0)
	mv:SetSideSpeed(0)

	local vOffset = pDragger:GetPos() - mv:GetOrigin()
	vOffset.z = 0

	local flPull = math.max(vOffset:Length() - CFG.Drag.Distance, 0) * CFG.Drag.Pull
	local vVelocity = vOffset:GetNormalized() * math.min(flPull, CFG.Drag.MaxSpeed)
	vVelocity.z = mv:GetVelocity().z
	mv:SetVelocity(vVelocity)
end

hook.Add("StartCommand", "aeris/interaction/cuffed-block-buttons", function(ply, cmd)
	if not Aeris.Interaction.IsCuffed(ply) then return end

	cmd:RemoveKey(BLOCKED_BUTTONS)
end)

hook.Add("SetupMove", "aeris/interaction/cuffed-slow", function(ply, mv)
	if not Aeris.Interaction.IsCuffed(ply) then return end

	local pDragger = Aeris.Interaction.GetDragger(ply)
	if pDragger then
		followDragger(mv, pDragger)
		return
	end

	mv:SetMaxSpeed(mv:GetMaxSpeed() * CFG.SpeedMultiplier)
	mv:SetMaxClientSpeed(mv:GetMaxClientSpeed() * CFG.SpeedMultiplier)
end)

hook.Add("PlayerSwitchWeapon", "aeris/interaction/cuffed-keep-hands-free", function(ply, _, eNewWeapon)
	if not Aeris.Interaction.IsCuffed(ply) then return end
	if IsValid(eNewWeapon) and eNewWeapon:GetClass() == FREE_WEAPON then return end

	return true
end)


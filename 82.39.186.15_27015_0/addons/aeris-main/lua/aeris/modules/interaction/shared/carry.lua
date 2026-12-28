-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/interaction/shared/carry.lua
function Aeris.Interaction.GetCarriedTrainer(ply)
	local pCarried = ply:GetNW2Entity("Aeris:CarriedTrainer")

	return IsValid(pCarried) and pCarried or nil
end

hook.Add("StartCommand", "aeris/interaction/put-down", function(ply, cmd)
	local bPressed = cmd:KeyDown(IN_ATTACK2)
	local bNewPress = bPressed and not ply.bAerisSecondaryHeld
	ply.bAerisSecondaryHeld = bPressed
	if not bPressed then
		ply.bAerisPuttingDown = nil
		return
	end

	local pCarried = Aeris.Interaction.GetCarriedTrainer(ply)
	if not pCarried and not ply.bAerisPuttingDown then return end

	cmd:RemoveKey(IN_ATTACK2)
	if not pCarried or not bNewPress then return end

	ply.bAerisPuttingDown = true
	if SERVER then Aeris.Interaction.PutDown(ply) end
end)


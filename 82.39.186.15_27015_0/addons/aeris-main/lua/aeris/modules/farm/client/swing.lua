-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/farm/client/swing.lua
local PICKAXE_CLASS = "aeris_pickaxe"
local SWING_SLOTS = {GESTURE_SLOT_ATTACK_AND_RELOAD, GESTURE_SLOT_CUSTOM}

local function getSwingLength()
	return Aeris.Farm.Pickaxe.HitDelay * #SWING_SLOTS
end

local function getSwingWeight(elapsed, length)
	local swing = Aeris.Farm.Pickaxe.Swing
	local rise = elapsed / swing.FadeIn
	local fall = (length - elapsed) / swing.FadeOut

	return math.ease.InOutSine(math.Clamp(math.min(rise, fall), 0, 1))
end

local function getSwingCycle(elapsed, length)
	local impactDelay = Aeris.Farm.Pickaxe.ImpactDelay
	local impactCycle = Aeris.Farm.Pickaxe.Swing.ImpactCycle
	if elapsed < impactDelay then return elapsed / impactDelay * impactCycle end

	return math.Remap(elapsed, impactDelay, length, impactCycle, 1)
end

local function detectSwing(ply)
	local weapon = ply:GetActiveWeapon()
	if not IsValid(weapon) or weapon:GetClass() ~= PICKAXE_CLASS then return end
	if not weapon.GetSwingStart then return end

	local swingStart = weapon:GetSwingStart()
	if swingStart <= (ply.AerisLastSwing or 0) then return end

	ply.AerisLastSwing = swingStart
	if CurTime() - swingStart > getSwingLength() then return end

	local slotIndex = (ply.AerisSwingSlot or 0) % #SWING_SLOTS + 1
	ply.AerisSwingSlot = slotIndex
	ply.AerisSwings = ply.AerisSwings or {}
	ply.AerisSwings[slotIndex] = RealTime()
end

local function updateSwing(ply, slotIndex, sequence)
	local slot = SWING_SLOTS[slotIndex]
	local length = getSwingLength()
	local elapsed = RealTime() - ply.AerisSwings[slotIndex]
	if elapsed >= length then
		ply.AerisSwings[slotIndex] = nil
		ply:AnimResetGestureSlot(slot)
		return
	end

	ply:AddVCDSequenceToGestureSlot(slot, sequence, getSwingCycle(elapsed, length), true)
	ply:AnimSetGestureWeight(slot, getSwingWeight(elapsed, length))
end

hook.Add("UpdateAnimation", "Aeris.Farm:PickaxeSwing", function(ply)
	detectSwing(ply)

	local swings = ply.AerisSwings
	if not swings or next(swings) == nil then return end

	local sequence = ply:LookupSequence(Aeris.Farm.Pickaxe.Swing.Sequence)
	if sequence < 0 then return end

	for slotIndex = 1, #SWING_SLOTS do
		if swings[slotIndex] then updateSwing(ply, slotIndex, sequence) end
	end
end)


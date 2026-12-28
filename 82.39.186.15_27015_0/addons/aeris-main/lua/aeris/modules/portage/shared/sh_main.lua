-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/portage/shared/sh_main.lua
local CFG = Aeris.Portage.Config

local NW_TRAINER = "Aeris.Portage.Trainer"
local NW_POKEMON = "Aeris.Portage.Pokemon"
local NW_START = "Aeris.Portage.Start"
local NW_STRUGGLE = "Aeris.Portage.Struggle"
local NW_PRESSED = "Aeris.Portage.Pressed"
local FREE_WEAPON = "keys"
local STRUGGLE_ANIM_TIME = 0.35
local CARRIER_BLOCKED = bit.bor(IN_DUCK, IN_RELOAD)

Aeris.Portage.NW_TRAINER = NW_TRAINER
Aeris.Portage.NW_POKEMON = NW_POKEMON
Aeris.Portage.NW_START = NW_START
Aeris.Portage.NW_STRUGGLE = NW_STRUGGLE
Aeris.Portage.NW_PRESSED = NW_PRESSED
Aeris.Portage.FREE_WEAPON = FREE_WEAPON

local function getLinked(ply, sKey)
	local pLinked = ply:GetNWEntity(sKey)

	return IsValid(pLinked) and pLinked or nil
end

function Aeris.Portage:GetTrainer(pPokemon)
	return getLinked(pPokemon, NW_TRAINER)
end

function Aeris.Portage:GetPokemon(pTrainer)
	return getLinked(pTrainer, NW_POKEMON)
end

function Aeris.Portage:IsInvolved(ply)
	return self:GetTrainer(ply) ~= nil or self:GetPokemon(ply) ~= nil
end

function Aeris.Portage:IsLiftable(pPokemon)
	local tPokemon = pPokemon:GetCharacterPokemon()
	if not tPokemon then return false end

	local bForced = CFG.Species[tPokemon.id]
	if bForced ~= nil then return bForced end

	return tPokemon.tall <= CFG.MaxTall and tPokemon.weight <= CFG.MaxWeight
end

function Aeris.Portage:GetStruggle(pPokemon)
	local flIdle = CurTime() - pPokemon:GetNWFloat(NW_PRESSED) - CFG.Struggle.HoldTime

	return math.max(pPokemon:GetNWFloat(NW_STRUGGLE) - math.max(flIdle, 0) * CFG.Struggle.Decay, 0)
end

function Aeris.Portage:IsStruggling(pPokemon)
	return CurTime() - pPokemon:GetNWFloat(NW_PRESSED) < STRUGGLE_ANIM_TIME
end

hook.Add("StartCommand", "aeris/portage/block-buttons", function(ply, cmd)
	if Aeris.Portage:GetPokemon(ply) then
		if SERVER then Aeris.Portage:ReadTrainerButtons(ply, cmd) end
		cmd:RemoveKey(CARRIER_BLOCKED)
	elseif Aeris.Portage:GetTrainer(ply) then
		if SERVER then Aeris.Portage:ReadPokemonButtons(ply, cmd) end
		cmd:SetButtons(CLIENT and bit.band(cmd:GetButtons(), IN_JUMP) or 0)
		cmd:ClearMovement()
	end
end)

hook.Add("SetupMove", "aeris/portage/slow-trainer", function(ply, mv)
	if not Aeris.Portage:GetPokemon(ply) then return end

	mv:SetMaxSpeed(mv:GetMaxSpeed() * CFG.SpeedMultiplier)
	mv:SetMaxClientSpeed(mv:GetMaxClientSpeed() * CFG.SpeedMultiplier)
end)

hook.Add("PlayerSwitchWeapon", "aeris/portage/keep-hands-busy", function(ply, _, eWeapon)
	if not Aeris.Portage:GetPokemon(ply) then return end
	if IsValid(eWeapon) and eWeapon:GetClass() == FREE_WEAPON then return end

	return true
end)

hook.Add("CalcMainActivity", "aeris/portage/carried-pose", function(ply)
	if ply.seqOverride or not Aeris.Portage:GetTrainer(ply) then return end

	return Aeris.Portage:IsStruggling(ply) and ACT_MP_RUN or ACT_MP_STAND_IDLE, -1
end)


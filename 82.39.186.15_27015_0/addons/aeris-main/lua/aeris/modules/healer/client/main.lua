-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/healer/client/main.lua
local CFG = Aeris.Healer.Config

local REPLY_TIMEOUT = 2

function Aeris.Healer:RequestHeal(vFrame, eNPC)
	if not IsValid(eNPC) then return end

	local vSelector = vFrame.vSelector
	if IsValid(vSelector) then vSelector:SetVisible(false) end

	net.Start("Aeris.Healer:HealTeam")
	net.WriteEntity(eNPC)
	net.SendToServer()

	timer.Simple(REPLY_TIMEOUT, function()
		if IsValid(vFrame) and IsValid(vSelector) then vSelector:SetVisible(true) end
	end)
end

net.Receive("Aeris.Healer:Refused", function()
	Aeris.NPC:CloseDialog()
end)

net.Receive("Aeris.Healer:Scene", function()
	local pPlayer = net.ReadEntity()
	local eNPC = net.ReadEntity()
	local eMachine = net.ReadEntity()
	local flWalk = net.ReadFloat()
	local tPatients = {}
	for iPatient = 1, net.ReadUInt(3) do
		tPatients[iPatient] = {
			pPokemon = net.ReadEntity(),
			bFainted = net.ReadBool(),
			iHealth = net.ReadUInt(20),
			iMaxHealth = net.ReadUInt(20),
		}
	end

	local bMine = pPlayer == LocalPlayer()

	if not IsValid(pPlayer) or not IsValid(eNPC) or not IsValid(eMachine) then
		if bMine then Aeris.NPC:CloseDialog() end

		return
	end

	Aeris.Healer.Scene:Start(pPlayer, eNPC, eMachine, tPatients, flWalk, bMine)
end)

local function FindNearest(sClass)
	local eBest
	local flBest = math.huge

	for _, eEntity in ipairs(ents.FindByClass(sClass)) do
		local flDist = eEntity:GetPos():DistToSqr(LocalPlayer():GetPos())
		if flDist < flBest then
			flBest = flDist
			eBest = eEntity
		end
	end

	return eBest
end

concommand.Add("aeris_healer_preview", function(_, _, tArgs)
	if not Aeris:IsAdmin(LocalPlayer()) then return end

	local eNPC, eMachine = FindNearest("ent_aeris_npc_healer"), FindNearest("ent_aeris_healer_machine")
	if not eNPC or not eMachine then
		print("[Healer] Infirmière ou machine introuvable autour de vous.")
		return
	end

	local iCount = math.Clamp(math.floor(tonumber(tArgs[1]) or CFG.MaxBalls), 1, CFG.MaxBalls)
	local tTeam = Aeris.Healer:GetPatients(Aeris.PokemonCatch:GetLocalTrainerTeam())
	local tPatients = {}
	for iPatient = 1, iCount do
		tPatients[iPatient] = {pPokemon = tTeam[iPatient], iHealth = iPatient * 15, iMaxHealth = 100}
	end

	local vecStand = eMachine:LocalToWorld(CFG.StandOffset)
	local flWalk = Aeris.Healer:GetWalkTime(vecStand:Distance(eNPC:GetPos()))

	Aeris.Healer.Scene:Start(LocalPlayer(), eNPC, eMachine, tPatients, flWalk, true)
end)


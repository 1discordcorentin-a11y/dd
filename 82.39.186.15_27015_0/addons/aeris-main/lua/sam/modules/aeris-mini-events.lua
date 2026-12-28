-- oink.industries
-- lua source: addons/aeris-main/lua/sam/modules/aeris-mini-events.lua
if SAM_LOADED then return end

local command = sam.command
local IDS = "alpha, meteores, colis ou voleur"

command.set_category("Aeris")

local function reply(ply, sText)
	if IsValid(ply) then return ply:sam_send_message(sText) end

	print("[Aeris:MiniEvents] " .. sText)
end

command.new("startevent")
	:SetPermission("startevent", "superadmin")

	:AddArg("text", {
		hint = IDS,
	})

	:AddArg("number", {
		hint = "délai en secondes (vide = annonce normale)",
		optional = true,
		default = -1,
		round = true
	})

	:Help("Lance un mini-event, sans minimum de joueurs.")

	:OnExecute(function(ply, sId, iDelay)
		sId = string.lower(sId)
		local tKind = Aeris.MiniEvents:GetKind(sId)
		if not tKind then return reply(ply, "Events possibles : " .. IDS .. ".") end

		local bStarted, sReason = Aeris.MiniEvents:Start(sId, iDelay >= 0 and iDelay or nil, true)
		reply(ply, bStarted and tKind.title .. " annoncé." or sReason)
	end)
:End()

command.new("stopevent")
	:SetPermission("stopevent", "superadmin")

	:Help("Arrête le mini-event en cours et supprime tout ce qu'il a créé.")

	:OnExecute(function(ply)
		local tEvent = Aeris.MiniEvents.Current
		if not tEvent then return reply(ply, "Aucun event en cours.") end

		Aeris.MiniEvents:Finish(tEvent.kind.title .. " arrêté par le staff.")
		reply(ply, "Event arrêté.")
	end)
:End()


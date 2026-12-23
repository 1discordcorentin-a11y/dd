-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/86-departs.lua












local function retirerSCB()
	hook.Remove("player_disconnect", "SCB.LeaveMessage")
	hook.Remove("player_connect_client", "SCB.JoinMessage")
end
retirerSCB()

hook.Add("InitPostEntity", "kaven_departs", retirerSCB)

local function remplacer(modele, cle, valeur)
	return (string.gsub(modele, cle, function() return valeur end))
end

net.Receive("kvn.depart", function()
	local nom, raison, bot = net.ReadString(), net.ReadString(), net.ReadBool()
	if not (scb and istable(scb.language) and isfunction(scb.escape)) then return end
	if istable(scb.config) and scb.config.enable_custom_leave_messages == false then return end
	local cv = GetConVar("scb_joindisconnect_message")
	if cv and not cv:GetBool() then return end
	local L = scb.language
	local ligne
	if bot or raison == "" or not isstring(L.player_left) then
		ligne = remplacer(L.bot_left or "{#f44336 NAME} a quitté la ville", "NAME", scb.escape(nom))
	else
		ligne = remplacer(remplacer(L.player_left, "NAME", scb.escape(nom)), "REASON", scb.escape(raison))
		ligne = remplacer(ligne, "STEAMID", "")
	end
	chat.AddText(ligne)
end)


-- oink.industries
-- lua source: addons/opti_sunset_echapmenu/lua/sunset_echapmenu/client/cl_network.lua
-- Vote Top Serveurs : état reçu du serveur, affiché par l'encart en bas du menu
-- (cl_interface.lua en HTML, cl_interface_lua.lua en 32 bits).
-- iEtat : 1 = peut voter, 2 = en train de voter, 3 = déjà voté (chrono)
SEchap.tVoteEtat = SEchap.tVoteEtat or { iEtat = 1, fFin = 0 }

-- 40000 -> « 40 000 € »
function SEchap:VoteArgent()
	local s = tostring(math.floor(self.Config.Vote.iGain))
	s = string.reverse((string.gsub(string.reverse(s), "(%d%d%d)", "%1 ")))
	return string.Trim(s) .. " €"
end

-- Etat actuel et secondes restantes avant le prochain vote
function SEchap:VoteInfos()
	local t = self.tVoteEtat
	local iReste = math.max(0, math.ceil(t.fFin - RealTime()))
	local iEtat = t.iEtat
	if iEtat == 3 and iReste <= 0 then iEtat = 1 end
	return { etat = iEtat, reste = iReste, gain = self:VoteArgent() }
end

-- Menu ouvert : on demande l'état au serveur
function SEchap:VoteDemander(bVote)
	net.Start("SEchap:VoteDemande")
		net.WriteBool(bVote == true)
	net.SendToServer()
end

-- Clic sur « Voter » : page de vote avec le SteamID64 déjà rempli
function SEchap:VoteOuvrir()
	if self:VoteInfos().etat == 3 then return end
	gui.OpenURL(self.Config.Vote.sUrl .. "?pseudo=" .. LocalPlayer():SteamID64())
	self:VoteDemander(true)
end

net.Receive("SEchap:Vote", function()
	local t = SEchap.tVoteEtat
	t.iEtat = net.ReadUInt(2)
	t.fFin = RealTime() + net.ReadUInt(13)

	-- La version Lua relit VoteInfos() toute seule, le HTML doit être prévenu
	local vFrame = SEchap.vFrame
	if IsValid(vFrame) and IsValid(vFrame.vHTML) then
		vFrame.vHTML:QueueJavascript("window.SEchapVote && SEchapVote(" .. util.TableToJSON(SEchap:VoteInfos()) .. ");")
	end
end)


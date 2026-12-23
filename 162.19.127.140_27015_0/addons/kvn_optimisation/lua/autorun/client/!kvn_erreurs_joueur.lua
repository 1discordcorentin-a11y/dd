-- oink.industries
-- lua source: addons/kvn_optimisation/lua/autorun/client/!kvn_erreurs_joueur.lua
















if SERVER then
	AddCSLuaFile()
	return
end

local ENVOI_S, MAX_SIG, MAX_ENVOI = 15, 40, 8
local vues, nSig, aEnvoyer = {}, 0, {}
local dedans = false

local function niveau(n)
	if not istable(n) then return "?", "?", "?" end
	return tostring(n.File or n.short_src or "?"), tostring(n.Line or n.currentline or "?"), tostring(n.Function or n.name or "?")
end

local function noter(message, realm, pile)
	if realm == "menu" then return end
	message = string.sub(tostring(message or ""), 1, 300)
	local lieu = "?"
	if istable(pile) and pile[1] then
		local f, l = niveau(pile[1])
		lieu = f .. ":" .. l
	end
	local sig = string.sub(lieu .. " | " .. string.gsub(message, "%d+", "N"), 1, 200)
	local v = vues[sig]
	if v then
		v.n = v.n + 1
		v.change = true
		return
	end
	if nSig >= MAX_SIG then return end
	nSig = nSig + 1
	local lignes = {}
	if istable(pile) then
		for i = 1, math.min(4, #pile) do
			local f, l, fn = niveau(pile[i])
			lignes[#lignes + 1] = f .. ":" .. l .. " " .. fn
		end
	end
	vues[sig] = { m = message, l = string.sub(lieu, 1, 120), p = string.sub(table.concat(lignes, "\n"), 1, 400), n = 1, change = true }
	aEnvoyer[#aEnvoyer + 1] = sig
end


hook.Add("OnLuaError", "kaven_erreurs_joueur", function(message, realm, pile)
	if dedans then return end
	dedans = true
	pcall(noter, message, realm, pile)
	dedans = false
end)

local function envoyer()
	local lot = {}

	for i = #aEnvoyer, 1, -1 do
		if #lot >= MAX_ENVOI then break end
		lot[#lot + 1] = aEnvoyer[i]
		table.remove(aEnvoyer, i)
	end
	if #lot < MAX_ENVOI then
		for sig, v in pairs(vues) do
			if #lot >= MAX_ENVOI then break end
			if v.change and v.envoyee then
				local deja = false
				for _, s in ipairs(lot) do if s == sig then deja = true break end end
				if not deja then lot[#lot + 1] = sig end
			end
		end
	end
	if #lot == 0 then return end
	net.Start("kaven_erreurs_joueur")
	net.WriteUInt(#lot, 4)
	for _, sig in ipairs(lot) do
		local v = vues[sig]
		net.WriteString(sig)
		net.WriteString(v.m)
		net.WriteString(v.l)
		net.WriteString(v.p)
		net.WriteUInt(math.min(v.n, 65535), 16)
		v.change, v.envoyee = false, true
	end
	net.SendToServer()
end


hook.Add("InitPostEntity", "kaven_erreurs_joueur", function()
	timer.Create("kaven_erreurs_joueur", ENVOI_S, 0, function()
		local ok = pcall(envoyer)
		if not ok then timer.Remove("kaven_erreurs_joueur") end
	end)
end)

concommand.Add("kaven_erreurs_joueur", function()
	local n = 0
	for sig, v in pairs(vues) do
		n = n + 1
		MsgN(string.format("  %5d  %s", v.n, sig))
	end
	MsgN(string.format("[KAVEN] %d erreur(s) Lua distincte(s) dans ce jeu depuis la connexion (%d en attente d'envoi).", n, #aEnvoyer))
end)


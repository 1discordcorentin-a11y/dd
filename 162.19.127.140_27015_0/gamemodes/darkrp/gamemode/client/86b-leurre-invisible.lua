-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/86b-leurre-invisible.lua






























KAVEN.LeurreInvisible = KAVEN.LeurreInvisible or {}
local L = KAVEN.LeurreInvisible





function L.Cache(p)
	if p:IsBot() then return true end
	local s = p:SteamID()
	return s == "NULL" or s == ""
end
local cache = L.Cache


L.Enveloppes = L.Enveloppes or setmetatable({}, { __mode = "k" })




hook.Add("chatHideRecipient", "kaven_leurre_invisible", function(ply)
	if IsValid(ply) and cache(ply) then return true end
end)



local profondeur, avantGA, avantIt = 0, nil, nil


local function sansBots()
	local r = {}
	for _, p in ipairs(avantGA()) do
		if not cache(p) then r[#r + 1] = p end
	end
	return r
end
local function iterSansBots() return ipairs(sansBots()) end

local function rendre(ok, ...)
	profondeur = profondeur - 1
	if profondeur == 0 then
		player.GetAll, player.Iterator = avantGA, avantIt
		avantGA, avantIt = nil, nil
	end
	if not ok then error((...), 0) end
	return ...
end


function L.Envelopper(f)
	local e = function(...)
		if profondeur == 0 then
			avantGA, avantIt = player.GetAll, player.Iterator
			player.GetAll, player.Iterator = sansBots, iterSansBots
		end
		profondeur = profondeur + 1
		return rendre(pcall(f, ...))
	end
	L.Enveloppes[e] = true
	return e
end

local function poser(tbl, champ)
	if not istable(tbl) then return end
	local f = rawget(tbl, champ)
	if isfunction(f) and not L.Enveloppes[f] then tbl[champ] = L.Envelopper(f) end
end

local function source(f)
	local i = isfunction(f) and debug.getinfo(f, "S")
	return i and i.short_src or ""
end




local FSPECTATE = { "HUDPaint", "Think", "RenderScreenspaceEffects" }

function L.Installer()

	local A = SlownLS and SlownLS.ATM and SlownLS.ATM.Scenes
	if istable(A) then
		poser(A.p_transfer, "Load")
		poser(A.g_members, "Load")
	end

	local O = OnePrint and OnePrint.Tabs
	if istable(O) then
		for _, t in pairs(O) do
			if istable(t) and isfunction(rawget(t, "Run")) and not L.Enveloppes[t.Run]
				and string.find(source(t.Run), "tabs/users.lua", 1, true) then
				poser(t, "Run")
			end
		end
	end

	if zgo2 and istable(zgo2.Logbook) then poser(zgo2.Logbook, "ShareList") end

	if RFS then
		if istable(RFS.Screen) then poser(RFS.Screen, "Settings") end
		if istable(RFS.Terminal) then poser(RFS.Terminal, "ManageUsers") end
	end

	local SP = vgui.GetControlTable and vgui.GetControlTable("SPlayerSelector")
	if istable(SP) and isfunction(SP.addOption) and not L.Enveloppes[SP.addOption] then
		local origine = SP.addOption
		local e = function(self, ply, ...)
			if IsValid(ply) and ply:IsPlayer() and cache(ply) then return end
			return origine(self, ply, ...)
		end
		L.Enveloppes[e] = true
		SP.addOption = e
	end

	if FAdmin and FAdmin.ScoreBoard and istable(FAdmin.ScoreBoard.Main) then poser(FAdmin.ScoreBoard.Main, "PlayerListView") end
	local H = hook.GetTable()
	for _, ev in ipairs(FSPECTATE) do
		local f = H[ev] and H[ev].FSpectate
		if isfunction(f) and not L.Enveloppes[f] then hook.Add(ev, "FSpectate", L.Envelopper(f)) end
	end
end

L.Installer()
hook.Add("InitPostEntity", "kaven_leurre_invisible", function() L.Installer() end)
timer.Create("kaven_leurre_invisible", 1, 0, function() L.Installer() end)


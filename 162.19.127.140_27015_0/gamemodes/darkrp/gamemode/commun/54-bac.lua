-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/54-bac.lua


















KAVEN.BAC = KAVEN.BAC or {}
local B = KAVEN.BAC

B.NW = "kvn_bac_nombre"
B.GroupeCles = "Commissariat et mairie"

B.GroupesCles = { [B.GroupeCles] = true, Mairie = true }

local function places()
	local t = TEAM_BAC and RPExtraTeams and RPExtraTeams[TEAM_BAC]
	return t and tonumber(t.max) or 0
end

local function agent(ply)
	local s = IsValid(ply) and ply.KvnPolService
	return s and s.metier == "bac" or false
end


function B.Nombre()
	if CLIENT then return GetGlobalInt(B.NW, 0) end
	local n = 0
	for _, p in ipairs(player.GetAll()) do
		if agent(p) then n = n + 1 end
	end
	return n
end

if SERVER then
	local function maj() SetGlobalInt(B.NW, B.Nombre()) end
	B.Maj = maj

	hook.Add("KvnPolice_PriseDeService", "kaven_bac", function() timer.Simple(0, maj) end)
	hook.Add("KvnPolice_FinDeService", "kaven_bac", function() timer.Simple(0, maj) end)
	hook.Add("PlayerDisconnected", "kaven_bac", function() timer.Simple(0, maj) end)
	timer.Create("kaven_bac_nombre", 10, 0, maj)
	maj()


	local function cles(ply, ent)
		if agent(ply) and IsValid(ent) and ent.getKeysDoorGroup and B.GroupesCles[ent:getKeysDoorGroup() or ""] then return true end
	end
	hook.Add("canKeysLock", "kaven_bac_cles", cles)
	hook.Add("canKeysUnlock", "kaven_bac_cles", cles)
end












function B.Poser()
	if B.Pose then return end
	if not (KvnPolice and isfunction(KvnPolice.Raison)) then
		ErrorNoHalt("[KAVEN] BAC : KvnPolice.Raison absente au chargement du gamemode, la limite de la BAC n'est pas posée\n")
		return
	end
	B.Pose = true
	B.RaisonOrigine = KvnPolice.Raison
	B.RaisonEnveloppe = function(ply, cle, ...)
		local raison = B.RaisonOrigine(ply, cle, ...)
		if raison or cle ~= "bac" then return raison end
		local max = places()
		if max > 0 and not agent(ply) and B.Nombre() >= max then
			return "La BAC est complète : " .. max .. " agents sont déjà en service."
		end
		return raison
	end
	KvnPolice.Raison = B.RaisonEnveloppe
end
B.Poser()


if CLIENT then
	B.NumPlayersOrigine = B.NumPlayersOrigine or team.NumPlayers
	local origine = B.NumPlayersOrigine
	function team.NumPlayers(t)
		if TEAM_BAC and t == TEAM_BAC then return GetGlobalInt(B.NW, 0) end
		return origine(t)
	end
end


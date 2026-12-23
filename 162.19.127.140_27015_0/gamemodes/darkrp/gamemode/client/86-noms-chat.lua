-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/86-noms-chat.lua

























KAVEN.ChatGrades = KAVEN.ChatGrades or {}
local CG = KAVEN.ChatGrades

CG.Tags = {
	["Carte Gold"] = "[{#F5C34A Gold}]",
	["Carte Platine"] = "[{#B0C6D6 Platine}]",
	["Carte Black"] = "[{#FF7AC6 B}{#FFD36E l}{#7AF2D6 a}{#8AB4FF c}{#FF7AC6 k}]",
}

CG.SansRang = { user = true, vip = true, booster = true, kvn_vip = true, [""] = true }

local function groupeReel(ply)
	local V = KAVEN.VIP
	if V and V.GroupeReel then
		local ok, g = pcall(V.GroupeReel, ply)
		if ok and isstring(g) then return g end
	end
	return ply:GetUserGroup() or "user"
end

function CG.Tag(ply, origine)
	local tags = scb and scb.tags
	if not istable(tags) or not IsValid(ply) then return origine(ply) end
	local perso = tags[ply:SteamID()] or tags[ply:SteamID64()]
	if perso then return perso end
	local g = groupeReel(ply)
	if not CG.SansRang[g] and tags[g] then return tags[g] end
	local V = KAVEN.VIP
	if V and V.Palier then
		local ok, carte = pcall(V.Palier, ply)
		if ok and carte and CG.Tags[carte] then return CG.Tags[carte] end
	end
	return origine(ply)
end

function CG.Poser()
	local PLAYER = FindMetaTable("Player")
	local actuelle = PLAYER.SCB_GetTag
	if not isfunction(actuelle) or actuelle == CG.Enveloppe then return end
	CG.Origine = actuelle
	CG.Enveloppe = function(ply) return CG.Tag(ply, CG.Origine) end
	PLAYER.SCB_GetTag = CG.Enveloppe
end

CG.Poser()
hook.Add("InitPostEntity", "kaven_chat_grades", function() CG.Poser() end)


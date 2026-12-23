-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/22d-radio-ecrite.lua













if CLIENT then
	if DarkRP and DarkRP.declareChatCommand then
		DarkRP.declareChatCommand({ command = "radio", description = "Gendarmerie et pompiers : écrire à ses collègues (les autres : radio par canal).", delay = 1.5 })
	end
	return
end



KAVEN = KAVEN or {}
if KAVEN.RadioDarkRP == nil then
	local c = DarkRP.getChatCommand and DarkRP.getChatCommand("radio")
	KAVEN.RadioDarkRP = c and c.callback or false
end
DarkRP.declareChatCommand({ command = "radio", description = "Gendarmerie et pompiers : écrire à ses collègues (les autres : radio par canal).", delay = 1.5 })

local BLANC = Color(255, 255, 255)


local function gradeCourt(A, ply)
	if not (A and isfunction(A.GradeDe) and isfunction(A.InfoGrade)) then return nil end
	local ok, g = pcall(A.GradeDe, ply)
	local info = ok and A.InfoGrade(g)
	return istable(info) and info.court or nil
end

local CANAUX = {
	{
		titre = "[Radio] ", couleur = Color(84, 160, 255),

		membre = function(p)
			if KvnPolice then return p.KvnPolService ~= nil end
			return isfunction(p.isCP) and p:isCP() or false
		end,
		grade = function(p) return gradeCourt(KvnPolice, p) end,
	},
	{
		titre = "[Radio] ", couleur = Color(235, 87, 60),
		membre = function(p)
			if KvnPompiers and isfunction(KvnPompiers.EstPompier) then return KvnPompiers.EstPompier(p) end
			return TEAM_POMPIER ~= nil and p:Team() == TEAM_POMPIER
		end,
		grade = function(p) return gradeCourt(KvnPompiers, p) end,
	},
}

local function canalDe(ply)
	for _, c in ipairs(CANAUX) do
		if c.membre(ply) then return c end
	end
end

DarkRP.defineChatCommand("radio", function(ply, args)
	local canal = canalDe(ply)
	if not canal then
		if KAVEN.RadioDarkRP then return KAVEN.RadioDarkRP(ply, args) end
		DarkRP.notify(ply, 1, 4, "La radio est réservée à la gendarmerie et aux pompiers.")
		return ""
	end
	local function dire(texte)
		texte = string.Trim(texte or "")
		if texte == "" then
			DarkRP.notify(ply, 1, 4, "Écris ton message après /radio.")
			return ""
		end

		if canalDe(ply) ~= canal then return "" end
		local grade = canal.grade(ply)
		local tete = canal.titre .. (grade and (grade .. " ") or "") .. ply:Nick()
		for _, p in player.Iterator() do
			if canal.membre(p) then DarkRP.talkToPerson(p, canal.couleur, tete, BLANC, texte, ply) end
		end
		return ""
	end
	return args, dire
end)


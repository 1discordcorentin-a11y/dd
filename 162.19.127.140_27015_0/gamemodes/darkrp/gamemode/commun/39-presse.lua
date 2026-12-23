-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/39-presse.lua











KAVEN.Presse = KAVEN.Presse or {}
local P = KAVEN.Presse

P.Net = {
	cmd     = "kvn_presse_cmd",
	liste   = "kvn_presse_liste",
	nouveau = "kvn_presse_nouveau",
	retire  = "kvn_presse_retire",
	reponse = "kvn_presse_reponse",
	votes   = "kvn_presse_votes",
}




P.Actions = { publier = 1, supprimer = 2, etat = 3, liste = 4, voter = 5 }
P.Votes = P.Votes or {}
P.Reponses = { etat = 0, publie = 1, refuse = 2, supprime = 3 }


P.TitreMax = 80
P.TexteMax = 1500
P.TitreMin = 3
P.TexteMin = 20
P.Visibles = 30
P.Attente = 10 * 60



function P.EstJournaliste(ply)
	if not IsValid(ply) then return false end
	local t = ply:Team()
	if TEAM_JOURNALISTE and t == TEAM_JOURNALISTE then return true end
	local job = RPExtraTeams and RPExtraTeams[t]
	return job ~= nil and job.command == "journaliste"
end



local NON_STAFF = { user = true, vip = true, booster = true, kvn_vip = true, [""] = true }
function P.EstStaff(ply)
	if not (IsValid(ply) and ply:IsPlayer()) then return false end
	local V = KAVEN.VIP
	local g = (V and V.GroupeReel and V.GroupeReel(ply)) or ply:GetUserGroup() or "user"
	return not NON_STAFF[g]
end



function P.Date(ts)
	ts = tonumber(ts) or 0
	local T = KAVEN.Temps
	if not T then return os.date("%H:%M", ts) end
	local maintenant = os.time()
	local jour = T.Jour(ts)
	if jour == T.Jour(maintenant) then return T.Lisible(ts, "%H:%M") end
	if jour == T.Jour(maintenant - 86400) then return "Hier" end
	return T.Lisible(ts, "%d/%m")
end





local INVISIBLES = {
	[0x00AD] = true, [0x061C] = true, [0x180E] = true, [0x2028] = true, [0x2029] = true, [0xFEFF] = true,
}
local function invisible(cp)
	if INVISIBLES[cp] then return true end
	if cp >= 0x200B and cp <= 0x200F then return true end
	if cp >= 0x202A and cp <= 0x202E then return true end
	if cp >= 0x2060 and cp <= 0x206F then return true end
	if cp >= 0xFFF0 and cp <= 0xFFFF then return true end
	if cp >= 0xE000 and cp <= 0xF8FF then return true end
	return false
end

local byte, char, sub, concat = string.byte, string.char, string.sub, table.concat







function P.Nettoyer(s, lignes)
	s = tostring(s or "")
	local out, n = {}, 0
	local i, len = 1, #s
	local espace, sauts = false, 0
	while i <= len do
		local c = byte(s, i)
		local cp, taille = nil, 1
		if c < 0x80 then
			cp = c
		elseif c >= 0xC2 and c <= 0xDF then
			local c2 = byte(s, i + 1)
			if c2 and c2 >= 0x80 and c2 <= 0xBF then cp, taille = (c - 0xC0) * 64 + (c2 - 0x80), 2 end
		elseif c >= 0xE0 and c <= 0xEF then
			local c2, c3 = byte(s, i + 1, i + 2)
			if c2 and c3 and c2 >= 0x80 and c2 <= 0xBF and c3 >= 0x80 and c3 <= 0xBF then
				local v = (c - 0xE0) * 4096 + (c2 - 0x80) * 64 + (c3 - 0x80)
				if v >= 0x800 and not (v >= 0xD800 and v <= 0xDFFF) then cp, taille = v, 3 end
			end
		elseif c >= 0xF0 and c <= 0xF4 then
			local c2, c3, c4 = byte(s, i + 1, i + 3)
			if c2 and c3 and c4 and c2 >= 0x80 and c2 <= 0xBF and c3 >= 0x80 and c3 <= 0xBF and c4 >= 0x80 and c4 <= 0xBF then
				local v = (c - 0xF0) * 262144 + (c2 - 0x80) * 4096 + (c3 - 0x80) * 64 + (c4 - 0x80)
				if v >= 0x10000 and v <= 0x10FFFF then cp, taille = v, 4 end
			end
		end
		if cp == nil then
			i = i + 1
		elseif cp == 13 and byte(s, i + 1) == 10 then
			i = i + 1
		else
			if cp == 13 then cp = 10 end
			if cp == 10 and not lignes then cp = 32 end
			if cp == 9 then cp = 32 end
			if cp == 10 then
				sauts = sauts + 1
				espace = false
				if sauts <= 2 and n > 0 then

					if out[#out] == " " then out[#out] = nil n = n - 1 end
					out[#out + 1] = "\n" n = n + 1
				end
			elseif cp == 32 then
				if not espace and n > 0 and out[#out] ~= "\n" then out[#out + 1] = " " n = n + 1 end
				espace = true
			elseif cp < 32 or (cp >= 127 and cp <= 159) or invisible(cp) then

			else
				out[#out + 1] = sub(s, i, i + taille - 1) n = n + 1
				espace, sauts = false, 0
			end
			i = i + taille
		end
	end

	while n > 0 and (out[#out] == " " or out[#out] == "\n") do out[#out] = nil n = n - 1 end
	return concat(out), n
end


function P.Longueur(s)
	local n = 0
	for i = 1, #s do
		local c = byte(s, i)
		if c < 0x80 or c >= 0xC0 then n = n + 1 end
	end
	return n
end





do
	local J = KAVEN.Journal
	if J and J.Categories and J.TypeVersCategorie then
		for _, cat in ipairs(J.Categories) do
			if cat.cle == "vie" then
				for _, typ in ipairs({ "article_publie", "article_supprime" }) do
					if not J.TypeVersCategorie[typ] then
						cat.types[#cat.types + 1] = typ
						J.TypeVersCategorie[typ] = "vie"
					end
				end
			end
		end
	end
end


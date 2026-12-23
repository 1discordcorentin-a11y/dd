-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/78-telephone-presse.lua






















local COOKIE = "kvn_tel_presse_lus"
local UN_JOUR = 86400

local lus
local premiereFois

local function liste()
	return KAVEN and KAVEN.Presse and KAVEN.Presse.Articles or {}
end

local function chargerLus()
	if lus then return end
	lus = {}
	local brut = cookie.GetString(COOKIE, nil)
	premiereFois = brut == nil
	for id in string.gmatch(brut or "", "%d+") do lus[tonumber(id)] = true end
end


local function sauverLus()
	local a, ids = liste(), {}
	for _, x in ipairs(a) do
		if lus[x.id] then ids[#ids + 1] = x.id end
	end
	if #a == 0 then return end
	cookie.Set(COOKIE, table.concat(ids, ","))
end

local function marquerLu(id)
	id = tonumber(id)
	if not id then return end
	chargerLus()
	if lus[id] then return end
	lus[id] = true
	sauverLus()

	if KAVEN.Presse and isfunction(KAVEN.Presse.MarquerLu) then KAVEN.Presse.MarquerLu(id) end
end

local function charge()
	chargerLus()
	local a = liste()

	if premiereFois and #a > 0 then
		premiereFois = false
		local limite = os.time() - UN_JOUR
		for _, x in ipairs(a) do
			if (tonumber(x.date) or 0) < limite then lus[x.id] = true end
		end
		sauverLus()
	end
	local P = KAVEN.Presse
	local articles, ids = {}, {}
	for i, x in ipairs(a) do

		local ok, peut = false, false
		if P and isfunction(P.PeutSupprimer) then ok, peut = pcall(P.PeutSupprimer, x) end
		local v = P and P.Votes and P.Votes[x.id]
		articles[i] = { id = x.id, titre = x.titre, texte = x.texte, auteur = x.auteur, date = x.date, peutSupprimer = ok and peut == true,
			likes = v and v.l or 0, dislikes = v and v.d or 0, monVote = P and P.MesVotes and P.MesVotes[x.id] or 0,
			peutVoter = P ~= nil and isfunction(P.PeutVoter) and P.PeutVoter(x) == true }
		if lus[x.id] then ids[#ids + 1] = x.id end
	end
	return { articles = articles, lus = ids }
end

local function supprimer(id)
	local P = KAVEN.Presse
	id = tonumber(id)
	if not (id and P and isfunction(P.Supprimer) and isfunction(P.PeutSupprimer)) then return end
	for _, x in ipairs(liste()) do
		if x.id == id then
			if P.PeutSupprimer(x) then P.Supprimer(id) end
			return
		end
	end
end

local function pousser()
	local T = KvnTel
	if not T then return end
	local f = T.VersPageSeul or T.VersPage
	if f then f("presse", charge()) end
end


local function pousserVotes(ids)
	local T, P = KvnTel, KAVEN.Presse
	if not (T and P and istable(ids) and #ids > 0) then return end
	local f = T.VersPageSeul or T.VersPage
	if not f then return end
	local votes = {}
	for i, id in ipairs(ids) do
		local v = P.Votes and P.Votes[id]
		votes[i] = { id = id, l = v and v.l or 0, d = v and v.d or 0, m = P.MesVotes and P.MesVotes[id] or 0 }
	end
	f("presse_votes", { votes = votes })
end



local function toutLu(ids)
	chargerLus()
	local change = false
	for _, id in ipairs(istable(ids) and ids or {}) do
		id = tonumber(id)
		if id and not lus[id] then
			lus[id] = true
			change = true
			if KAVEN.Presse and isfunction(KAVEN.Presse.MarquerLu) then KAVEN.Presse.MarquerLu(id) end
		end
	end
	if change then sauverLus() end
end

local function voter(d)
	local P = KAVEN.Presse
	local id, vote = tonumber(d.id), tonumber(d.vote)
	if not (id and vote and P and isfunction(P.Voter) and isfunction(P.PeutVoter)) then return end
	for _, x in ipairs(liste()) do
		if x.id == id then
			if P.PeutVoter(x) then P.Voter(id, vote) end
			return
		end
	end
end


local function brancherAction()
	if not KvnTel then return end
	KvnTel.ActionsClient = KvnTel.ActionsClient or {}
	KvnTel.ActionsClient.presse_lu = function(d)
		if istable(d) then marquerLu(d.id) end
	end
	KvnTel.ActionsClient.presse_supprimer = function(d)
		if istable(d) then supprimer(d.id) end
	end
	KvnTel.ActionsClient.presse_tout_lu = function(d)
		if istable(d) then toutLu(d.ids) end
	end
	KvnTel.ActionsClient.presse_vote = function(d)
		if istable(d) then voter(d) end
	end
end
brancherAction()

hook.Add("KavenPresseMaj", "kvn_tel_presse", function() pousser() end)
hook.Add("KavenPresseVotes", "kvn_tel_presse", function(ids) pousserVotes(ids) end)
hook.Add("KvnTel_PagePrete", "kvn_tel_presse", function() pousser() end)

hook.Add("KavenPresseNouveau", "kvn_tel_presse", function(a)
	if not istable(a) then return end
	local moi = LocalPlayer()

	if IsValid(moi) and a.sid and a.sid ~= "" and a.sid == moi:SteamID64() then
		marquerLu(a.id)
		pousser()
		return
	end
	if KvnTel and isfunction(KvnTel.NotifLocale) then
		local titre = string.Trim(tostring(a.titre or ""))
		KvnTel.NotifLocale("presse", "La Presse", titre ~= "" and titre or "Nouvel article")
	end
end)

hook.Add("InitPostEntity", "kvn_tel_presse", function()
	brancherAction()
	pousser()
end)


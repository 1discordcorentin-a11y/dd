-- oink.industries
-- lua source: addons/kvn_chat/lua/kvn_chat/cl_emojis.lua






local K = KvnChat
local D = K.D
K.Emojis = K.Emojis or {}
local E = K.Emojis

local function ensemble(chaine)
	local t, l = {}, {}
	for nom in string.gmatch(chaine or "", "%S+") do
		if not t[nom] then t[nom] = true l[#l + 1] = nom end
	end
	return t, l
end

E.Kaven, E.ListeKaven = ensemble(K.EmojisKaven)
E.Pack = ensemble(K.EmojisPack)
E.Categories = { { cle = "kaven", nom = "KAVEN", icone = "kaven", liste = E.ListeKaven } }
for _, c in ipairs(K.EmojisCategories or {}) do
	local _, l = ensemble(c.liste)
	E.Categories[#E.Categories + 1] = { cle = c.cle, nom = c.nom, icone = c.icone, liste = l }
end
K.EmojisPack, K.EmojisCategories = nil, nil


function E.Existe(nom)
	return isstring(nom) and (E.Kaven[nom] or E.Pack[nom]) == true
end



local mats = {}
local file_, attente = {}, {}

local function charger(nom)
	local m
	if E.Kaven[nom] then
		m = D.Image("e_" .. nom)
	else
		m = Material("scb/emojis/" .. nom .. ".png", "smooth mips")
		if m:IsError() then m = nil end
	end
	mats[nom] = m or false
end


function E.Materiau(nom)
	local m = mats[nom]
	if m ~= nil then return m or nil end
	if not attente[nom] and E.Existe(nom) then
		attente[nom] = true
		file_[#file_ + 1] = nom
	end
	return nil
end


function E.Absent(nom)
	return mats[nom] == false
end

hook.Add("Think", "kvn_chat_emojis", function()
	if #file_ == 0 then return end
	for _ = 1, math.min(4, #file_) do
		local nom = table.remove(file_, 1)
		attente[nom] = nil
		if mats[nom] == nil then charger(nom) end
	end
end)



local RECENTS = "kvn_chat/emojis_recents.txt"
E.Recents = {}
do
	local brut = file.Read(RECENTS, "DATA")
	for nom in string.gmatch(brut or "", "%S+") do
		if E.Existe(nom) and #E.Recents < 32 then E.Recents[#E.Recents + 1] = nom end
	end
end

function E.Utilise(nom)
	if not E.Existe(nom) then return end
	for i = #E.Recents, 1, -1 do
		if E.Recents[i] == nom then table.remove(E.Recents, i) end
	end
	table.insert(E.Recents, 1, nom)
	while #E.Recents > 32 do table.remove(E.Recents) end
	file.Write(RECENTS, table.concat(E.Recents, " "))
end





local POPULAIRES = {
	"joy", "heart", "fire", "thumbsup", "sob", "skull", "eyes", "ok_hand", "clap", "pray", "100", "smile", "sweat_smile",
	"wink", "thinking_face", "heart_eyes", "kissing_heart", "rage", "cry", "sunglasses", "tada", "laughing", "grin",
	"smirk", "pensive", "flushed", "scream", "muscle", "wave", "kaven", "gg", "coeur", "money_mouth_face", "moneybag",
	"gun", "police_car", "rotating_light", "beer", "pizza", "crown", "gem", "boom", "zap", "star", "sparkles",
}




function E.Chercher(q)
	q = string.lower(string.Trim(q or ""))
	q = string.gsub(q, "^:", "")
	q = string.gsub(q, ":$", "")
	local sortie, vus = {}, {}
	local function ajouter(nom)
		if nom and not vus[nom] and E.Existe(nom) and #sortie < 64 then vus[nom] = true sortie[#sortie + 1] = nom end
	end
	if q == "" then return sortie end
	ajouter(K.EmojisMots and K.EmojisMots[q])
	for _, nom in ipairs(E.Recents) do
		if string.sub(nom, 1, #q) == q then ajouter(nom) end
	end
	for _, nom in ipairs(POPULAIRES) do
		if string.sub(nom, 1, #q) == q then ajouter(nom) end
	end
	for mot, nom in pairs(K.EmojisMots or {}) do
		if string.sub(mot, 1, #q) == q then ajouter(nom) end
	end
	for _, c in ipairs(E.Categories) do
		for _, nom in ipairs(c.liste) do
			if string.sub(nom, 1, #q) == q then ajouter(nom) end
		end
	end
	if #q >= 2 then
		for _, c in ipairs(E.Categories) do
			for _, nom in ipairs(c.liste) do
				if string.find(nom, q, 1, true) then ajouter(nom) end
			end
		end
	end
	return sortie
end


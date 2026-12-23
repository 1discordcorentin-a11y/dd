-- oink.industries
-- lua source: addons/kvn_chat/lua/kvn_chat/sh_config.lua


KvnChat = KvnChat or {}
local K = KvnChat

K.Config = {

	Longueur = 126,


	Ecart = 0.35,

	Historique = 200,

	Rappels = 40,


	GifEcart = 10,

	GifLargeurMax = 220,
	GifHauteur = 92,
}


K.OP = {
	ENVOYER = 1,
}






function K.EstBlack(ply)
	local V = KAVEN and KAVEN.VIP
	if not (IsValid(ply) and V and V.Palier) then return false end
	local ok, carte = pcall(V.Palier, ply)
	return ok and carte == "Carte Black"
end


function K.PeutGif(ply)
	return K.EstBlack(ply)
end


function K.Groupe(ply)
	local V = KAVEN and KAVEN.VIP
	if V and V.GroupeReel then
		local ok, g = pcall(V.GroupeReel, ply)
		if ok and isstring(g) then return g end
	end
	return ply:GetUserGroup() or "user"
end



local function gradeDuGenre(ply, genre)
	local R = KAVEN and KAVEN.Roles
	local grades = R and R.Grades
	if not istable(grades) then return nil end
	local def = grades[K.Groupe(ply)]
	if istable(def) and def.genre == genre and def.nom then return def end
	return nil
end


function K.Grade(ply) return gradeDuGenre(ply, "staff") end

function K.GradeVip(ply) return gradeDuGenre(ply, "vip") end




function K.PeutCouleurs(ply)
	if not IsValid(ply) then return false end
	if K.Grade(ply) then return true end
	local V = KAVEN and KAVEN.VIP
	if V and V.Socle then
		local ok, oui = pcall(V.Socle, ply)
		return ok and oui == true
	end
	return false
end




function K.Couper(texte, n)
	if #texte <= n then return texte end
	local fin = n

	while fin > 0 do
		local b = string.byte(texte, fin + 1)
		if not b or b < 0x80 or b >= 0xC0 then break end
		fin = fin - 1
	end
	return string.sub(texte, 1, fin)
end



function K.Nettoyer(texte)
	texte = string.gsub(tostring(texte or ""), "%c", " ")
	texte = string.Trim(texte)
	return K.Couper(texte, K.Config.Longueur)
end


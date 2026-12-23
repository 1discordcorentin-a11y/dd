-- oink.industries
-- lua source: addons/kvn_recompenses/lua/kvn_recompenses/sh_config.lua



KvnRec = KvnRec or {}
local C = {}
KvnRec.C = C





C.Devise = "$"

function KvnRec.Devise()
	local n = KvnNotif and KvnNotif.Config
	return (n and isstring(n.Devise) and n.Devise ~= "") and n.Devise or C.Devise
end


function KvnRec.Chiffres(n)
	n = math.floor(math.abs(tonumber(n) or 0))
	local t = tostring(n):reverse():gsub("(%d%d%d)", "%1 "):reverse()
	return (t:gsub("^ ", ""))
end
function KvnRec.Argent(n) return KvnRec.Chiffres(n) .. " " .. KvnRec.Devise() end



C.Serie = {


	Montants = { 100000, 75000, 50000, 50000, 50000, 50000, 50000 },
	Paliers = { [7] = true, [30] = true, [100] = true },
	Bascule = 4,
	Grace = 1,
	AttenteRepli = 20,
	AttenteMax = 15 * 60,
	DureeCarte = 6,
}

function KvnRec.MontantSerie(serie)
	local m = C.Serie.Montants
	return m[((math.max(1, serie) - 1) % #m) + 1]
end



C.Menu = {


	Touche = KEY_F6,
	NomTouche = "F6",
	Chat = { "!recompenses", "/recompenses", "!récompenses", "/récompenses", "!f6", "/f6" },
	Rafraichir = 60,
}



C.Uniques = {
	discord = 100000,
	pseudo = 100000,
}

C.Discord = {
	Invitation = "https://discord.gg/kavenrp",


	Essais = 8,
	FenetreEssais = 15 * 60,
}

C.Pseudo = {

	Mot = "kaven rp",





	MiniProfil = "https://steamcommunity.com/miniprofile/%d",
	Profil = "https://steamcommunity.com/profiles/%s/?xml=1&kvn=%d",
}



C.Rappels = {
	PremierMenu = 20 * 60,
	PremierBoutique = 50 * 60,
	Intervalle = 60 * 60,
	Site = "https://kavenrp.fr/boutique",
}





KvnRec.OP = {
	SERIE = 2,
	MENU = 5,
	UNIQUE = 6,
	RAPPEL = 7,
}
KvnRec.OPC = {
	MENU = 3,
	DISCORD = 4,
	PSEUDO = 5,
	SERIE = 6,
}

KvnRec.RES = {
	VERSE = 1,
	CODE = 2,
	AUTRE_STEAM = 3,
	DEJA_DISCORD = 4,
	DEJA = 5,
	INJOIGNABLE = 6,
	PAS_DE_MOT = 7,
	STEAM_ANCIEN = 8,
	TROP = 9,
	REFUS = 10,
	FERME = 11,
	LIE = 12,
}


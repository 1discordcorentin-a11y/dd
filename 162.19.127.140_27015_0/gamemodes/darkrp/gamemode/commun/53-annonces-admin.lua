-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/53-annonces-admin.lua

















KAVEN.AnnoncesAdmin = KAVEN.AnnoncesAdmin or {}
local H = KAVEN.AnnoncesAdmin


H.TitreMax = 40
H.MessageMax = 140


H.Durees = { 10, 20, 30 }
H.DureeDefaut = 20





H.Tons = {
	{ cle = "annonce", nom = "Annonce", etiquette = "ANNONCE" },
	{ cle = "event", nom = "Event", etiquette = "EVENT" },
	{ cle = "important", nom = "Important", etiquette = "IMPORTANT" },
	{ cle = "cadeau", nom = "Cadeau", etiquette = "CADEAU" },
}
H.TonDefaut = 1
H.TonParCle = {}
for i, t in ipairs(H.Tons) do
	t.num = i
	H.TonParCle[t.cle] = t
end





local ADMINS = {}
for _, g in ipairs((KAVEN.Protections and KAVEN.Protections.Admins)
	or { "superadmin", "fondateur", "gerant", "responsable", "sadmin", "admin" }) do
	ADMINS[g] = true
end



function H.Peut(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end

	local V = KAVEN.VIP
	local g = (V and V.GroupeReel and V.GroupeReel(ply)) or ply:GetUserGroup()


	return ADMINS[g] == true or ply:GetNWBool("kaven_droit_annonce", false) == true
end




local function couper(s, max)
	local n = 0
	for i = 1, #s do
		local c = string.byte(s, i)
		if c < 0x80 or c >= 0xC0 then
			n = n + 1
			if n > max then return string.TrimRight(string.sub(s, 1, i - 1)) end
		end
	end
	return s
end
H.Couper = couper





function H.Nettoyer(s, max)
	s = tostring(s or "")
	local P = KAVEN.Presse
	if P and P.Nettoyer then
		s = P.Nettoyer(s, false)
	else

		s = string.Trim((string.gsub(string.gsub(s, "[%c\127]", " "), " +", " ")))
	end
	return couper(s, max or H.MessageMax)
end



local N = KAVEN.Net


N.Declarer("kvn.annadmin.ouvrir", { cadence = 2 })


N.Declarer("kvn.annadmin.menu", {})




N.Declarer("kvn.annadmin.envoyer", {
	cadence = 1,
	champs = {
		{ nom = "staff", type = "booleen" },
		{ nom = "titre", type = "chaine", max = H.TitreMax * 4 },
		{ nom = "message", type = "chaine", max = H.MessageMax * 4 },
		{ nom = "duree", type = "entier", min = 5, max = 60 },
		{ nom = "ton", type = "entier", min = 1, max = #H.Tons },
	},
})


N.Declarer("kvn.annadmin.reponse", {
	champs = {
		{ nom = "ok", type = "booleen" },
		{ nom = "texte", type = "chaine", max = 200 },
	},
})



N.Declarer("kvn.annadmin.diffuser", {
	champs = {
		{ nom = "staff", type = "booleen" },
		{ nom = "titre", type = "chaine", max = H.TitreMax * 4 },
		{ nom = "message", type = "chaine", max = H.MessageMax * 4 },
		{ nom = "auteur", type = "chaine", max = 128 },
		{ nom = "grade", type = "chaine", max = 64 },
		{ nom = "duree", type = "entier", min = 5, max = 60 },
		{ nom = "ton", type = "entier", min = 1, max = #H.Tons },
	},
})





do
	local J = KAVEN.Journal
	if J and J.Categories and J.TypeVersCategorie and not J.TypeVersCategorie.annonce_admin then
		for _, cat in ipairs(J.Categories) do
			if cat.cle == "chat" then
				cat.types[#cat.types + 1] = "annonce_admin"
				J.TypeVersCategorie.annonce_admin = "chat"
			end
		end
	end
	if J and J.TypesJournal then
		J.TypesJournal.annonce_admin = "annonce du staff en haut de l'ecran (!annonce) : a qui, style, titre, message, duree"
	end
end


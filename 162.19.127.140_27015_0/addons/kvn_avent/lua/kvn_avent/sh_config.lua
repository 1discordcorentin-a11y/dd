-- oink.industries
-- lua source: addons/kvn_avent/lua/kvn_avent/sh_config.lua



KvnAvent = KvnAvent or {}
KvnAvent.C = {
	Annee = 2026,
	Dernier = 25,
	JoursOr = { [5] = true, [10] = true, [15] = true, [20] = true, [24] = true, [25] = true },
	Bascule = 0,
	AutoDelai = 12,
	AutoAttenteMax = 180,
	RappelApres = 20 * 60,
	Commandes = { ["!avent"] = true, ["/avent"] = true, ["!calendrier"] = true, ["/calendrier"] = true, ["!noel"] = true },
}


KvnAvent.OP = { ETAT = 0, RESULTAT = 1, DEMANDE = 2, OUVRIR = 3, NOTIF = 4 }


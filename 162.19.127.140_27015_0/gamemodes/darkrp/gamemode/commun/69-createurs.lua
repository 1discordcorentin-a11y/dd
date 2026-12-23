-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/69-createurs.lua





















KAVEN.Createurs = KAVEN.Createurs or {}
local CR = KAVEN.Createurs


CR.Source = "createurs"


CR.Commandes = { ["!tiktok"] = true, ["/tiktok"] = true, ["!createurs"] = true, ["/createurs"] = true }






CR.Rappels = { "", "bareme", "", "bonus", "", "", "", "", "", "payes", "top" }




local N = KAVEN.Net
local function declarer(nom, spec)
	if N and N.Declarer and not N.Spec(nom) then N.Declarer(nom, spec) end
end


declarer("kvn.createurs.ouvrir", {
	champs = { { nom = "source", type = "chaine", max = 40 } },
})





declarer("kvn.createurs.moment", {
	champs = {
		{ nom = "id",       type = "entier", min = 0, max = 2 ^ 31 },
		{ nom = "genre",    type = "chaine", max = 16 },
		{ nom = "vues",     type = "entier", min = 0, max = 2 ^ 31 },
		{ nom = "kristaux", type = "entier", min = 0, max = 2 ^ 31 },
		{ nom = "bonus",    type = "entier", min = 0, max = 2 ^ 31 },
		{ nom = "palier",   type = "entier", min = 0, max = 2 ^ 31 },
		{ nom = "videos",   type = "entier", min = 0, max = 1000 },


		{ nom = "total",    type = "entier", min = 0, max = 2 ^ 31 },
		{ nom = "jaime",    type = "entier", min = 0, max = 2 ^ 31 },
		{ nom = "requis",   type = "entier", min = 0, max = 2 ^ 31 },
		{ nom = "raison",   type = "chaine", max = 24 },
		{ nom = "texte",    type = "chaine", max = 200 },
	},
})



declarer("kvn.createurs.vu", {
	cadence = 2,
	champs = { { nom = "id", type = "entier", min = 0, max = 2 ^ 31 } },
})





declarer("kvn.createurs.annonce", {
	champs = {
		{ nom = "genre",    type = "chaine", max = 16 },
		{ nom = "variante", type = "entier", min = 0, max = 100 },
		{ nom = "nom",      type = "chaine", max = 48 },
		{ nom = "handle",   type = "chaine", max = 40 },
		{ nom = "vues",     type = "entier", min = 0, max = 2 ^ 31 },
		{ nom = "nombre",   type = "entier", min = 0, max = 100000 },
		{ nom = "kpt",      type = "entier", min = 0, max = 1000000 },
		{ nom = "vpt",      type = "entier", min = 0, max = 100000000 },
		{ nom = "bk",       type = "entier", min = 0, max = 1000000 },
		{ nom = "bv",       type = "entier", min = 0, max = 100000000 },




		{ nom = "kristaux", type = "entier", min = 0, max = 2 ^ 31 },
		{ nom = "avant",    type = "entier", min = 0, max = 2 ^ 31 },
		{ nom = "compte",   type = "chaine", max = 20 },
	},
})


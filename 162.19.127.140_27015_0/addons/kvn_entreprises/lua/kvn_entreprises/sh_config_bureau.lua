-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/sh_config_bureau.lua

























KvnEntreprises = KvnEntreprises or {}
local E = KvnEntreprises
E.Config = E.Config or {}
local C = E.Config







C.ModuleInterieurs = { temoin = "kvn_interieurs_0112", absente = "palace_ch102_sdb", carte = "entreprises" }

C.BureauxFixes = {


	logistique = { mode = "instance",
		instance = { pos = Vector(4744, -3432, 4), ang = Angle(0, 180, 0), carte = "entreprises" } },


	btp = { mode = "instance",
		instance = { pos = Vector(-9112, -1760, 10), ang = Angle(0, 180, 0), carte = "entreprises" } },





	auto = { mode = "instance",
		instance = { pos = Vector(-8540, 8500, 8), ang = Angle(0, 180, 0), carte = "entreprises" } },






	hotel = { mode = "instance",
		instance = { pos = Vector(7596, -6910, 344), ang = Angle(0, 270, 0), carte = "entreprises", module = true },
		public = { pos = Vector(7612, -6536, 344), ang = Angle(0, 270, 0), carte = "entreprises",
			nom = "sur le palier de l'escalier, au premier étage de l'Hôtel Castelmar" } },




	boite = { mode = "public",
		public = { pos = Vector(-6000, 2101, -472), ang = Angle(0, 0, 0), carte = "entreprises", module = true,
			nom = "au Club, dans l'arrière-salle sud" },
		repli = { pos = Vector(-7842, 2950, -472), ang = Angle(0, 180, 0), carte = "entreprises",
			nom = "au Club, dans le hall après le sas" } },







	immo = { mode = "instance", temoin = "agence_immo_porte",
		instance = { pos = Vector(10900, -6790, 72), ang = Angle(0, 90, 0), carte = "entreprises" },
		public = { pos = Vector(11450, -6820, 76), ang = Angle(0, 0, 0), carte = "entreprises",
			nom = "au Cabinet Lascaris, en bord de mer",
			coffre = { pos = Vector(11478, -6716, 76), lacet = 180 },
			clients = { pos = Vector(11420, -6950, 76), lacet = 90 } } },
}




C.Tablette = C.Tablette or {}
local T = C.Tablette
T.prix = T.prix or 25000
T.classe = T.classe or "kvn_ent_tablette"
T.commande = T.commande or "tabletteentreprise"
T.motif = T.motif or "entreprise_tablette"
T.rendre_s = T.rendre_s or 0.5


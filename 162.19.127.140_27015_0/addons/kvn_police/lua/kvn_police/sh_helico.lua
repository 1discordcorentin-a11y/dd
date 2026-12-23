-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/sh_helico.lua














KvnPolice = KvnPolice or {}
KvnPolice.OP = KvnPolice.OP or {}
do
	local CODES = { HELICO = 91, HELICO_ETAT = 249 }
	for nom, code in pairs(CODES) do

		for autre, c in pairs(KvnPolice.OP) do
			if c == code and autre ~= nom then
				ErrorNoHalt("[Kaven Gendarmerie] code réseau " .. code .. " de " .. nom .. " déjà pris par " .. autre .. "\n")
			end
		end
		KvnPolice.OP[nom] = code
	end
end

KvnPolice.Config = KvnPolice.Config or {}
KvnPolice.Config.Helico = {
	classe = "kvn_gign_helico",
	immat = "F-MJDV",


	metiers = { gipn = true },


	decollage = 12,
	zone = 240,
	recharge = 480,
	retourMax = 60,
	cibleDelai = 3,
	perdueGarde = 25,


	viseeMax = 9000,
	viseeCone = 0.9962,
	viseeConeMax = 6000,


	vitesse = 1500,
	vitesseZone = 700,
	accel = 420,
	orbite = 900,
	orbiteVitesse = 0.12,
	hauteur = 1600,
	plafondMarge = 150,
	toitMin = 300,
	bordMarge = 700,
	bordPas = 400,
	gabarit = { Vector(-300, -300, -110), Vector(300, 300, 110) },
	sondes = 520,
	hz = 10,




	projecteur = { fov = 26, portee = 9000, lumiere = 3.2, lumiereNuit = 7, couleur = Color(255, 246, 228) },
}


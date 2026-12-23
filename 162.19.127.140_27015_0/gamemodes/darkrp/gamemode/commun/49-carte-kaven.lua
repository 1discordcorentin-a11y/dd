-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/49-carte-kaven.lua












KAVEN.CarteKaven = KAVEN.CarteKaven or {}
local CK = KAVEN.CarteKaven

CK.Arme = "kvn_carte_kaven"
CK.Net = "kvn_carte_kaven"


CK.NW_CARTE = "kvn_ck_carte"
CK.NW_MEMBRE = "kvn_ck_membre"

CK.NW_MONTRE = "kvn_ck_montre"

CK.DistanceMontrer = 130
CK.DelaiMontrer = 2.5
CK.DureeVue = 7
CK.DistanceVue = 260


CK.Dessins = {
	carte_gold = { tex = "gold", nom = "Carte Gold" },
	carte_platine = { tex = "platine", nom = "Carte Platine" },
	carte_black = { tex = "black", nom = "Carte Black" },
}







local function configurer()
	local c = GAMEMODE and GAMEMODE.Config
	if not c then return end
	c.DisallowDrop = c.DisallowDrop or {}
	c.DisallowDrop[CK.Arme] = true
	c.noStripWeapons = c.noStripWeapons or {}
	c.noStripWeapons[CK.Arme] = true
end
hook.Add("InitPostEntity", "kaven_carte_kaven", configurer)
configurer()


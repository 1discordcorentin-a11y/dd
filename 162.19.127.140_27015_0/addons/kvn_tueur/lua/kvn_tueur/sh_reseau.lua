-- oink.industries
-- lua source: addons/kvn_tueur/lua/kvn_tueur/sh_reseau.lua












































































































KvnTueur = KvnTueur or {}
KvnTueur.Reseau = KvnTueur.Reseau or {}
local R = KvnTueur.Reseau

R.DEM, R.REP, R.POU = "kvn_tueur_dem", "kvn_tueur_rep", "kvn_tueur_pou"

R.Demandes = {
	"client.etat", "client.commander", "client.annuler", "client.offre", "client.message", "client.rdv",
	"client.rdv_rep", "client.lu",
	"tueur.etat", "tueur.accepter", "tueur.refuser", "tueur.offre", "tueur.abandonner", "tueur.message",
	"tueur.rdv", "tueur.rdv_rep", "tueur.lu", "tueur.renseigner", "tueur.code", "tueur.note", "tueur.classement",
	"tueur.tenue", "tueur.ecoute", "tueur.gadgets",
}
R.Poussees = { "client", "tueur", "cibles", "carte", "gadgets", "execute" }

R.NumeroDemande, R.NumeroPoussee = {}, {}
for i, nom in ipairs(R.Demandes) do R.NumeroDemande[nom] = i end
for i, nom in ipairs(R.Poussees) do R.NumeroPoussee[nom] = i end

R.BITS_ID, R.BITS_DEMANDE, R.BITS_LONGUEUR, R.BITS_POUSSEE = 16, 6, 16, 5
R.LONGUEUR_MAX = 16000

R.CHARGE_MAX = 60000

if SERVER then
	util.AddNetworkString(R.DEM)
	util.AddNetworkString(R.REP)
	util.AddNetworkString(R.POU)
end


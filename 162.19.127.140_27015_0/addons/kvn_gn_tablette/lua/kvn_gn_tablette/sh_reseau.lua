-- oink.industries
-- lua source: addons/kvn_gn_tablette/lua/kvn_gn_tablette/sh_reseau.lua












KvnGnTab = KvnGnTab or {}
KvnGnTab.Reseau = KvnGnTab.Reseau or {}
local R = KvnGnTab.Reseau

R.DEM, R.REP, R.POU, R.POS = "kvn_gnt_dem", "kvn_gnt_rep", "kvn_gnt_pou", "kvn_gnt_pos"

R.Demandes = {
	"init",
	"casier.liste", "casier.fiche", "casier.ajouter", "casier.effacer",
	"avis.liste", "avis.lancer", "avis.lever",
	"effectifs",
	"drone.etat", "drone.action",
	"inter.creer", "inter.colonne", "inter.placer", "inter.note", "inter.decompte", "inter.assaut", "inter.chef",
	"inter.terminer", "inter.suivre",
	"avis.joueurs",
}
R.Poussees = { "moi", "inter", "avis", "casier" }

R.NumeroDemande, R.NumeroPoussee = {}, {}
for i, nom in ipairs(R.Demandes) do R.NumeroDemande[nom] = i end
for i, nom in ipairs(R.Poussees) do R.NumeroPoussee[nom] = i end

R.BITS_ID, R.BITS_DEMANDE, R.BITS_LONGUEUR, R.BITS_POUSSEE = 16, 6, 12, 4
R.BITS_AGENTS, R.BITS_CAP = 7, 9
R.AGENTS_MAX = 127

if SERVER then
	util.AddNetworkString(R.DEM)
	util.AddNetworkString(R.REP)
	util.AddNetworkString(R.POU)
	util.AddNetworkString(R.POS)
end


function R.Coord(v)
	v = math.floor((tonumber(v) or 0) + 0.5)
	if v > 32767 then return 32767 end
	if v < -32768 then return -32768 end
	return v
end


function R.Cap(v)
	v = math.floor((tonumber(v) or 0) + 0.5) % 360
	if v < 0 then v = v + 360 end
	return v
end


-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/36-tirages.lua









KAVEN.Tirages = KAVEN.Tirages or {}
local T = KAVEN.Tirages

T.NetCmd = "kvn_tirage_cmd"
T.NetListe = "kvn_tirage_liste"
T.NetShow = "kvn_tirage_show"

T.Actions = { liste = 1, enregistrer = 2, supprimer = 3, lancer = 4, annuler = 5, etat = 6 }
T.Delais = { 0, 30, 60, 120 }
T.LotMax = 60
T.MontantMax = 25000000
T.DureeTour = 8.5
T.DureeGagnant = 9
T.Sons = "https://kavenrp.fr/sons/tirage-"


function T.Gerant(ply)
	if not IsValid(ply) then return false end


	if SERVER then
		local F = KAVEN.Fondateurs
		return F ~= nil and F.Est(ply) == true
	end
	if ply:IsSuperAdmin() then return true end
	local V = KAVEN.VIP
	local g = V and V.GroupeReel and V.GroupeReel(ply) or ply:GetUserGroup()
	return g == "fondateur"
end


function T.Argent(n)
	n = math.floor(tonumber(n) or 0)
	local s = tostring(n):reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")
	return s .. " $"
end


-- oink.industries
-- lua source: addons/kvn_tpe/lua/kvn_tpe/sh_config.lua



KvnTPE.Config = KvnTPE.Config or {}
local C = KvnTPE.Config

C.Arme = "kvn_tpe"





C.Metiers = { "vendeurarmes", "cuisinier", "smoothie", "vigneron", "entrepreneur", "medecin", "casino",
	"organisateur", "depanneur", "bus", "journaliste" }




C.Urssaf = true
C.UrssafSource = "tpe"
C.UrssafSecteurs = {
	vendeurarmes = "Armurerie", cuisinier = "Restauration", smoothie = "Smoothies", vigneron = "Viticulture",
	entrepreneur = "Entreprise", casino = "Commerce", organisateur = "Commerce", depanneur = "Commerce",
	medecin = "Commerce", bus = "Commerce", journaliste = "Commerce",
}


C.MontantMin = 1
C.MontantMax = 5000000


C.Distance = 105
C.DistanceAccord = 131

C.Duree = 20
C.DelaiDemande = 3
C.DelaiEssai = 0.5
C.DelaiAccord = 0.6
C.RefusMax = 3
C.RefusBlocage = 120
C.RefusOubli = 600
C.ExpirationCompte = true

C.LibelleMax = 32
C.HistoMax = 20
C.DelaiHisto = 2



C.Modele = "models/props_lab/keypad.mdl"
C.Echelle = 0.75


C.Sons = {
	touche = "buttons/button14.wav",
	tendre = "buttons/blip1.wav",
	demande = "buttons/button17.wav",
	paye = "garrysmod/content_downloaded.wav",
	refus = "buttons/button10.wav",
	clic = "ui/buttonclick.wav",
}


C.Etat = { PRET = 0, ATTENTE = 1, ACCEPTE = 2, REFUSE = 3, EXPIRE = 4, ANNULE = 5, ECHEC = 6 }


function KvnTPE.Montant(v)
	if type(v) ~= "number" or v ~= v then return nil end
	if v ~= math.floor(v) then return nil end
	if v < C.MontantMin or v > C.MontantMax then return nil end
	return v
end



function KvnTPE.Libelle(t)
	if type(t) ~= "string" then return "" end
	t = string.sub(t, 1, C.LibelleMax * 4)
	t = string.gsub(t, "[%z\1-\31\127]", " ")
	t = string.gsub(t, "%s+", " ")
	t = string.gsub(t, "^ ", "")
	local sortie, n, i = {}, 0, 1
	while i <= #t and n < C.LibelleMax do
		local o = string.byte(t, i)
		local l = (o >= 240 and 4) or (o >= 224 and 3) or (o >= 192 and 2) or 1
		if o >= 128 and o < 192 then l = 0 end
		local complet = l > 0 and i + l - 1 <= #t
		for k = 1, l - 1 do
			local s = complet and string.byte(t, i + k)
			if not s or s < 128 or s >= 192 then complet = false break end
		end
		if complet then
			sortie[#sortie + 1] = string.sub(t, i, i + l - 1)
			n = n + 1
			i = i + l
		else
			i = i + 1
		end
	end
	t = table.concat(sortie)
	t = string.gsub(t, " $", "")
	return t
end


function KvnTPE.Argent(n)
	n = math.floor(tonumber(n) or 0)
	local s = tostring(math.abs(n))
	local k
	repeat s, k = string.gsub(s, "^(%d+)(%d%d%d)", "%1 %2") until k == 0
	return (n < 0 and "-" or "") .. s .. " $"
end


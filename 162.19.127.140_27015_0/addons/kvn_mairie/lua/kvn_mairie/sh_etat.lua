-- oink.industries
-- lua source: addons/kvn_mairie/lua/kvn_mairie/sh_etat.lua






KvnMairie = KvnMairie or {}
local C = KvnMairie.Config

function KvnMairie.EtatVide()
	return {
		regime = 0,
		maire = "", maireNom = "",
		impots = {},
		plafond = C.PlafondDemocratie,

		tresor = { enAttente = 0, coffre = 0, prochainVersement = 0, ouvrableA = 0, recettesHeure = 0, historique = {} },
		braquage = { actif = false, fin = 0, prochainPossible = 0 },
		changementRegimeA = 0,
		graceFin = 0,
		mandatDepuis = 0,
	}
end

KvnMairie.Etat = KvnMairie.Etat or KvnMairie.EtatVide()
KvnMairie.DecalageHorloge = KvnMairie.DecalageHorloge or 0


function KvnMairie.Maintenant()
	return os.time() + (CLIENT and KvnMairie.DecalageHorloge or 0)
end




function KvnMairie.TrouverMetiers()
	for i, job in pairs(RPExtraTeams or {}) do
		if job.command == C.CommandeMaire then KvnMairie.TEAM_MAIRE = i end
		if job.command == C.CommandeGarde then KvnMairie.TEAM_GARDE = i end
	end
	return KvnMairie.TEAM_MAIRE, KvnMairie.TEAM_GARDE
end

function KvnMairie.TeamMaire()
	if not KvnMairie.TEAM_MAIRE then KvnMairie.TrouverMetiers() end
	return KvnMairie.TEAM_MAIRE
end

function KvnMairie.TeamGarde()
	if not KvnMairie.TEAM_GARDE then KvnMairie.TrouverMetiers() end
	return KvnMairie.TEAM_GARDE
end


function KvnMairie.CommandeDe(ply)
	local job = IsValid(ply) and RPExtraTeams and RPExtraTeams[ply:Team()]
	return job and job.command or ""
end

local exoneres
function KvnMairie.EstExonere(commande)
	if not exoneres then
		exoneres = {}
		for _, c in ipairs(C.Exoneres) do exoneres[c] = true end
	end
	return exoneres[commande] == true
end



function KvnMairie.Regime() return KvnMairie.Etat.regime or 0 end
function KvnMairie.EstDictature() return KvnMairie.Etat.regime == 2 end


function KvnMairie.EstMaire(ply)
	local sid = KvnMairie.Etat.maire
	return IsValid(ply) and sid ~= nil and sid ~= "" and ply:SteamID64() == sid
end

function KvnMairie.JoueurMaire()
	local sid = KvnMairie.Etat.maire
	if not sid or sid == "" then return nil end
	for _, p in ipairs(player.GetAll()) do
		if p:SteamID64() == sid then return p end
	end
end

function KvnMairie.EstGarde(ply)
	local t = KvnMairie.TeamGarde()
	return t ~= nil and IsValid(ply) and ply:Team() == t
end


function KvnMairie.GuichetEtatCivil(ent)
	if not IsValid(ent) then return false end
	local z = C.ZoneMairie and C.ZoneMairie[string.lower(game.GetMap())]
	return z ~= nil and ent:GetPos():WithinAABox(z[1], z[2])
end

function KvnMairie.Gardes()
	local liste = {}
	for _, p in ipairs(player.GetAll()) do
		if KvnMairie.EstGarde(p) then liste[#liste + 1] = p end
	end
	return liste
end



function KvnMairie.Impot(commande)
	if KvnMairie.Etat.regime == 0 or KvnMairie.EstExonere(commande) then return 0 end
	local taux = tonumber(KvnMairie.Etat.impots[commande]) or 0
	return math.Clamp(math.floor(taux), 0, KvnMairie.Plafond())
end

function KvnMairie.Plafond()
	return KvnMairie.Etat.regime == 2 and C.PlafondDictature or C.PlafondDemocratie
end


function KvnMairie.PlacesGardes()
	local r = KvnMairie.Etat.regime
	if r == 2 then return C.GardesDictature end
	if r == 1 then return C.GardesDemocratie end
	return 0
end




function KvnMairie.RaisonGarde(ply)
	if KvnMairie.Etat.regime == 0 then return "Il n'y a pas de maire à protéger pour l'instant." end
	if KvnMairie.EstMaire(ply) then return "Le maire ne se garde pas lui-même." end
	local places, pris = KvnMairie.PlacesGardes(), 0
	for _, p in ipairs(KvnMairie.Gardes()) do
		if p ~= ply then pris = pris + 1 end
	end
	if pris >= places then
		if KvnMairie.Etat.regime == 1 then
			return "Les " .. places .. " places de garde sont prises. En dictature, le maire en a " .. C.GardesDictature .. "."
		end
		return "Les " .. places .. " places de garde sont prises."
	end
end

function KvnMairie.PeutEtreGarde(ply)
	return KvnMairie.RaisonGarde(ply) == nil
end




hook.Add("SetupMove", "KvnMairie_Sac", function(ply, mv)
	if ply:GetNWInt("kvn_sac", 0) <= 0 then return end
	local f = C.VitesseSac
	mv:SetMaxSpeed(mv:GetMaxSpeed() * f)
	mv:SetMaxClientSpeed(mv:GetMaxClientSpeed() * f)
end)


local function declarer()
	if not KvnMairie.TEAM_MAIRE then KvnMairie.TrouverMetiers() end
	if DarkRP and DarkRP.declareChatCommand and not KvnMairie.CommandeDeclaree then
		KvnMairie.CommandeDeclaree = true
		DarkRP.declareChatCommand({ command = "candidat", description = "Se présenter à l'élection du maire.", delay = 2 })
	end
end

hook.Add("loadCustomDarkRPItems", "KvnMairie_Etat", function() declarer() end)
hook.Add("InitPostEntity", "KvnMairie_Etat", function() KvnMairie.TrouverMetiers() end)



if CLIENT then
	KvnMairie.Recevoir[KvnMairie.OP.ETAT] = function(t)
		if type(t.tresor) ~= "table" or type(t.braquage) ~= "table" or type(t.impots) ~= "table" then return end
		if tonumber(t.maintenant) then KvnMairie.DecalageHorloge = t.maintenant - os.time() end
		KvnMairie.Etat = t
		hook.Run("KvnMairie_Etat", t)
	end


	hook.Add("InitPostEntity", "KvnMairie_Demande", function()
		timer.Simple(1, function() KvnMairie.Envoyer(KvnMairie.OP.ETAT_DEMANDE, {}) end)
	end)
end


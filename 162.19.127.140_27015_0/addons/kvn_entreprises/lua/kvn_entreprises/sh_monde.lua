-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/sh_monde.lua











KvnEntreprises = KvnEntreprises or {}
local E = KvnEntreprises
E.Monde = E.Monde or {}
local M = E.Monde

M.NW_A = "kvn_ent_a"
M.NW_DOM = "kvn_ent_dom"
M.NW_PALIER = "kvn_ent_palier"
M.NW_DORE = "kvn_ent_dore"
M.NW_NOM = "kvn_ent_nom"
M.NW_ID = "kvn_ent_id"
M.NW_EXCLU = "kvn_ent_exclu"
M.NW_TAB = "kvn_ent_tab"
M.NW_MISSION = "kvn_ent_mission"
M.NW_REPOS = "kvn_ent_repos"

local function cfg() return E.Config or {} end





function M.MetierAutorise(ply, equipe)
	equipe = equipe or (IsValid(ply) and ply:Team())
	if not equipe then return false end
	local job = RPExtraTeams and RPExtraTeams[equipe]
	if not job then return false end
	local c = cfg()
	if job.command and (c.MetiersExclus or {})[job.command] then return false end
	if TEAM_AFK and equipe == TEAM_AFK then return false end
	local defaut = (GAMEMODE and GAMEMODE.DefaultTeam) or TEAM_CITIZEN
	if defaut and equipe == defaut then return true end
	return (c.MetiersCategories or {})[job.category] == true
end




function M.EstExclusif(classe)
	if not isstring(classe) then return false end
	local x = cfg().Exclusifs or {}
	if x.classes and x.classes[classe] then return true end
	for _, p in ipairs(x.prefixes or {}) do
		if string.sub(classe, 1, #p) == p then return true end
	end
	return false
end


function M.NbExclusifs(ply)
	if SERVER and isfunction(E.CompterExclusifs) then return E.CompterExclusifs(ply) end
	return IsValid(ply) and ply:GetNW2Int(M.NW_EXCLU, 0) or 0
end


function M.AUneEntreprise(ply)
	if SERVER and isfunction(E.De) then return E.De(ply) ~= nil end
	return IsValid(ply) and ply:GetNW2Bool(M.NW_A, false)
end



function M.Travaille(ply)
	if SERVER and isfunction(E.Travaille) then return E.Travaille(ply) end
	if not IsValid(ply) then return false end
	if ply:GetNW2Bool(M.NW_MISSION, false) then return true, 0 end
	local reste = ply:GetNW2Float(M.NW_REPOS, 0) - CurTime()
	if reste > 0 then return true, reste end
	return false
end




function M.TablettePossedee(ply)
	if SERVER and E.Tablette and isfunction(E.Tablette.Possede) then return E.Tablette.Possede(ply) == true end
	return IsValid(ply) and ply:GetNW2Bool(M.NW_TAB, false)
end


M.Textes = {
	pasEntreprise = "Il te faut une entreprise",
	metier = "Citoyen ou métier légal seulement",
	dejaTablette = "Déjà achetée",
	enCommande = "Finis ta commande d'entreprise, puis attends %d min",
	apresCommande = "Tu viens de travailler pour ton entreprise : encore %d min",
}



function M.PeutAcheterTablette(ply)
	if not M.AUneEntreprise(ply) then return false, M.Textes.pasEntreprise end
	if not M.MetierAutorise(ply) then return false, M.Textes.metier end
	if M.TablettePossedee(ply) then return false, M.Textes.dejaTablette end
	return true
end


function M.RaisonExclusif(ply)
	local oui, reste = M.Travaille(ply)
	if not oui then return nil end
	local delai = math.ceil(((cfg().Regles or {}).actif_si_action_depuis_s or 300) / 60)
	if (reste or 0) <= 0 then return string.format(M.Textes.enCommande, delai) end
	return string.format(M.Textes.apresCommande, math.max(1, math.ceil(reste / 60)))
end



hook.Add("canBuyCustomEntity", "KvnEntreprises_Exclusif", function(ply, item)
	if not (IsValid(ply) and istable(item)) then return end
	local classe = item.ent
	local T = cfg().Tablette
	if T and classe == T.classe then
		local ok, raison = M.PeutAcheterTablette(ply)
		if not ok then return false, false, raison end
		return
	end
	if M.EstExclusif(classe) and M.AUneEntreprise(ply) then
		local raison = M.RaisonExclusif(ply)
		if raison then return false, false, raison .. "." end
	end
end)


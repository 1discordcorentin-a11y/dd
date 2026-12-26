-- oink.industries
-- lua source: addons/lbdh_fortifications/lua/lbdh_fortifications/sh_fortif.lua
--[[-------------------------------------------------------------------------
    Partage : une classe d'entite par modele, et leur inscription dans
    gred_emp_tool (menu, droits par job, reglages de chantier).
---------------------------------------------------------------------------]]

LBDH_Fortif = LBDH_Fortif or {}

local cfg = LBDH_Fortif.Config
local PREFIX = "lbdh_fortif_"

LBDH_Fortif.ByClass = {}

-- Une classe par modele, derivee de lbdh_fortif_base (lua/entities). Enregistree
-- depuis l'autorun, donc AVANT la fin du chargement : scripted_ents.OnLoaded leur
-- pose aussi leur baseclass. Type explicite : sans lui, rien ne dit au moteur
-- qu'il s'agit d'une entite « anim ».
for _, def in ipairs(cfg.Modeles) do
	local class = PREFIX .. def.id
	def.class = class
	LBDH_Fortif.ByClass[class] = def

	scripted_ents.Register({
		Type = "anim",
		Base = "lbdh_fortif_base",
		PrintName = def.nom,
		Category = "LBDH Fortifications",
		Spawnable = true,
		AdminOnly = true,
		Model = "models/lbdh/fortif/" .. def.id .. ".mdl",
		FortifTaille = def.taille,
		Morceaux = def.morceaux or 1, -- modeles de collision <id>_c2..cK (lbdh_fortif_morceau)
	}, class)
	-- Pas de precache des morceaux : comme les modeles des pieces, charges a la
	-- premiere pose (un precache au demarrage allonge la connexion de chacun).
end

function LBDH_Fortif.GetTaille(taille)
	return cfg.Tailles[taille]
end

--- Camp d'un joueur (cfg.Camps), ou nil s'il n'en a pas.
function LBDH_Fortif.Camp(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return nil end

	local name = team.GetName(ply:Team()) or ""

	for prefix, camp in pairs(cfg.Camps) do
		if string.sub(name, 1, #prefix) == prefix then return camp end
	end

	return nil
end

-- Increment d'un coup de pelle dans gred_emp_tool, pour une entite additionnelle :
-- random(10.1, 20.1) (15.1 en moyenne) * 25 / bornes * BuildRate. Pour obtenir
-- `coups` coups : BuildRate = bornes / (3.775 * coups).
local function BuildRateFor(def, taille)
	return math.max(def.bornes or 100, 1) / (3.775 * taille.Coups)
end

--[[ Inscription dans la config de l'outil. Idempotent : rejoue a chaque
     rechargement de la config de l'outil (hook GredEmplacementTool_ConfigLoaded),
     qui recree ses tables et effacerait sinon nos entrees. ]]
function LBDH_Fortif.Inject()
	local tool = gred and gred.EmplacementTool
	if not tool or not tool.AdditionalEntities then return false end

	tool.AdditionalCategories = tool.AdditionalCategories or {}
	tool.MenuStats = tool.MenuStats or {}
	tool.BuildSettings = tool.BuildSettings or {}
	tool.TeamWhiteList = tool.TeamWhiteList or {}

	for class, def in pairs(LBDH_Fortif.ByClass) do
		local taille = cfg.Tailles[def.taille]

		tool.AdditionalEntities[class] = def.nom
		tool.AdditionalCategories[class] = taille.Categorie
		-- Sous-titre de la tuile : ce qui concerne le pionnier devant le menu. Le
		-- plafond par camp n'y tient pas (tuile ~165 px) : il sort dans le message
		-- de refus, quand il est atteint.
		local famille = cfg.Familles[taille.Famille]

		tool.MenuStats[class] = {
			Calibre = taille.Nom,
			Role = (taille.Constructeurs > 1 and (taille.Constructeurs .. " constructeurs") or "1 constructeur")
				.. " · " .. (famille and (famille.Plafond .. " par pionnier") or (taille.Plafond .. " par camp")),
		}
		tool.BuildSettings[class] = {
			Slot = false,             -- piece libre : survit a la mort, part au depart / changement de job
			KeepFrozen = true,
			GroundOffset = def.sol or 0,
			BuildRate = BuildRateFor(def, taille),
			MinBuilders = taille.Constructeurs,
			Timeout = taille.Delai,
		}

		for palier, jobs in pairs(cfg.Metiers) do
			if palier >= taille.Palier then
				for _, job in ipairs(jobs) do
					tool.TeamWhiteList[job] = tool.TeamWhiteList[job] or {}
					tool.TeamWhiteList[job][class] = true
				end
			end
		end
	end

	return true
end

-- L'outil charge avant nous (autorun, ordre alphabetique) : on s'inscrit tout de
-- suite, puis a chaque rechargement de sa config.
-- Enveloppe : Inject rend true, et une valeur rendue par un abonne couperait
-- hook.Call pour les suivants.
LBDH_Fortif.Inject()
hook.Add("GredEmplacementTool_ConfigLoaded", "LBDH_Fortif_Inject", function() LBDH_Fortif.Inject() end)


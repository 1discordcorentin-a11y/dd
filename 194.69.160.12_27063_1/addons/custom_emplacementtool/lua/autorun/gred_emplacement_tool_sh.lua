-- oink.industries
-- lua source: addons/custom_emplacementtool/lua/autorun/gred_emplacement_tool_sh.lua

gred = gred or {}

gred.EmplacementTool = gred.EmplacementTool or {}

-- Reglages de chantier d'une classe, defauts compris. Partage : le serveur s'en sert
-- pour la progression et le timer de nettoyage, le client pour le compte a rebours et
-- la mention du nombre de constructeurs.
-- BuildRate ne contient QUE le multiplicateur propre a l'entite : le multiplicateur
-- global gred.EmplacementTool.BuildRate reste lu au moment du coup, pour qu'un
-- changement de config en cours de partie s'applique aux chantiers deja poses.
gred.EmplacementTool.GetBuildSettings = function(className)
	local settings = gred.EmplacementTool.BuildSettings and gred.EmplacementTool.BuildSettings[className]

	return {
		BuildRate    = settings and settings.BuildRate or 1,
		MinBuilders  = settings and settings.MinBuilders or 1,
		Timeout      = settings and settings.Timeout or gred.EmplacementTool.DefaultBuildTimeout or 120,
		Slot         = settings and settings.Slot or nil,
		Loose        = settings ~= nil and settings.Slot == false,
		GroundOffset = settings and settings.GroundOffset or nil,
		KeepFrozen   = settings and settings.KeepFrozen or false,
	}
end

-- Hauteur a ajouter au point vise pour poser le modele. Par defaut on releve le
-- modele de toute sa partie sous l'origine (|mins.z|) ; un GroundOffset dans
-- BuildSettings pose au contraire l'ORIGINE au sol, pour les pieces dessinees avec
-- une partie enterree (fosses, sous-sols des fortifications). Partage : le fantome
-- du client et la pose du serveur doivent tomber au meme endroit.
gred.EmplacementTool.GetPlacementOffset = function(className, mins)
	local settings = gred.EmplacementTool.BuildSettings and gred.EmplacementTool.BuildSettings[className]

	if settings and isnumber(settings.GroundOffset) then return settings.GroundOffset end

	return math.abs(math.min(mins and mins.z or 0, 0))
end

-- Hauteur a ajouter au point vise pour poser l'AFFUT d'un canon Gredwitch
-- (gred_emp_base). Sans roues : ancien calcul, le bas de l'affut au sol (|mins.z|).
-- Avec roues : ce sont les ROUES qui portent le canon. Sur les canons forges, les
-- beches des fleches ouvertes descendent plus bas que les roues (sK 18 : 15 u,
-- GPF : 20 u), et poser l'affut sur ses beches laissait les roues en l'air. On pose
-- donc le bas des roues au sol : les beches s'enfoncent dans la terre, comme sur une
-- vraie piece en batterie. wheelsMins = mins du modele des roues (GetModelBounds).
-- Partage : le fantome du client et la pose du serveur tombent au meme endroit.
gred.EmplacementTool.GetHullGroundOffset = function(className, entTable, hullMins, wheelsMins)
	local settings = gred.EmplacementTool.BuildSettings and gred.EmplacementTool.BuildSettings[className]

	if settings and isnumber(settings.GroundOffset) then return settings.GroundOffset end

	if entTable and entTable.WheelsModel and isvector(entTable.WheelsPos) and wheelsMins then
		return -(entTable.WheelsPos.z + wheelsMins.z)
	end

	return math.abs(math.min(hullMins and hullMins.z or 0, 0))
end

-- Emplacements par joueur. Le slot par defaut garde la cle historique
-- « GredEmplacement » (champ du joueur ET NWEntity du meme nom) : lbdh_dca et le
-- client la lisent directement. Un Slot de BuildSettings ouvre une cle a part,
-- « GredEmplacement_<slot> », pour qu'une radio ne chasse pas la MG du joueur.
--
-- Slot = false : piece LIBRE (fortifications). Pas de limite par joueur, donc pas
-- de cle : GetSlotKey rend nil. Le poseur en garde la liste dans
-- ply.GredLooseEmplacements ; elles survivent a sa mort et partent a sa
-- deconnexion ou a son changement de job. Le plafond, s'il y en a un, est
-- l'affaire du hook GredEmplacementTool_CanBuild.
local DEFAULT_SLOT_KEY = "GredEmplacement"

gred.EmplacementTool.GetSlotKey = function(className)
	local settings = gred.EmplacementTool.BuildSettings and gred.EmplacementTool.BuildSettings[className]
	local slot = settings and settings.Slot

	if slot == false then return nil end

	return slot and (DEFAULT_SLOT_KEY .. "_" .. slot) or DEFAULT_SLOT_KEY
end

-- Toutes les cles d'emplacement possibles, pour le nettoyage (mort, job, depart).
gred.EmplacementTool.GetSlotKeys = function()
	local keys, seen = { DEFAULT_SLOT_KEY }, { [DEFAULT_SLOT_KEY] = true }

	for className in pairs(gred.EmplacementTool.BuildSettings or {}) do
		local key = gred.EmplacementTool.GetSlotKey(className)

		if key and not seen[key] then
			seen[key] = true
			keys[#keys + 1] = key
		end
	end

	return keys
end

-- Timer de retrait apres la mort. Le slot par defaut garde son nom historique.
gred.EmplacementTool.GetCleanupTimerName = function(ply, slotKey)
	local name = "gred_emp_cleanup_" .. ply:UniqueID()

	return (slotKey == nil or slotKey == DEFAULT_SLOT_KEY) and name or (name .. "_" .. slotKey)
end

gred.EmplacementTool.GetTeamConfig = function(teamID, configTable)
	if not configTable then return nil end
	local byID = configTable[teamID]
	if byID then return byID end
	
	local teamName = team.GetName(teamID)
	if teamName and configTable[teamName] then
		return configTable[teamName]
	end
	
	return nil
end

-- Niveau GENERAL (variable DarkRP « level ») exige pour une piece de la liste
-- blanche d'un job : ["classe"] = true (aucun) ou un nombre. Les jobs sans paliers
-- de specialite (canonniers, servants de DCA) progressent ainsi avec le niveau du
-- joueur, comme leurs armes (JobAllowedWeapons de limule_kits).
gred.EmplacementTool.RequiredLevel = function(teamID, className)
	local whitelist = gred.EmplacementTool.TeamWhiteList and gred.EmplacementTool.GetTeamConfig(teamID, gred.EmplacementTool.TeamWhiteList)
	local value = whitelist and whitelist[className]

	return isnumber(value) and value or 0
end

gred.EmplacementTool.PlayerLevel = function(ply)
	if not IsValid(ply) or not ply.getDarkRPVar then return 0 end

	return tonumber(ply:getDarkRPVar("level")) or 0
end

-- Droit d'un joueur sur une classe selon la liste blanche / noire de son job et
-- son niveau. Verifie au menu, a la selection ET a la pose : changer de job entre
-- la selection et le clic ne doit pas laisser poser une piece interdite.
-- Second retour : la raison a montrer, quand elle vaut la peine d'etre dite.
gred.EmplacementTool.CanUse = function(ply, className)
	if not IsValid(ply) or not className then return false end

	if gred.EmplacementTool.TeamWhiteList then
		local whitelist = gred.EmplacementTool.GetTeamConfig(ply:Team(), gred.EmplacementTool.TeamWhiteList)
		if not whitelist or not whitelist[className] then return false end
	end

	if gred.EmplacementTool.TeamBlackList then
		local blacklist = gred.EmplacementTool.GetTeamConfig(ply:Team(), gred.EmplacementTool.TeamBlackList)
		if blacklist and blacklist[className] then return false end
	end

	local requis = gred.EmplacementTool.RequiredLevel(ply:Team(), className)

	if requis > gred.EmplacementTool.PlayerLevel(ply) then
		return false, "Niveau " .. requis .. " requis pour cette pièce."
	end

	return true
end



function GetFormatedEmplacementNameInternal(NameToPrint,PrintName)
	return NameToPrint or string.Replace(PrintName,"[EMP]","")
end

-- Nom corrige de la config (MenuNames) s'il y en a un, sinon nil.
gred.EmplacementTool.GetMenuName = function(className)
	return className and gred.EmplacementTool.MenuNames and gred.EmplacementTool.MenuNames[className] or nil
end

-- Une entite additionnelle prend le nom du menu : son PrintName est celui du menu Q
-- (« Radio Fixe WW2 » pour le poste), pas celui qu'on veut sur la barre de chantier.
-- MenuNames passe avant tout : le menu, la barre de chantier et « Modifier » disent
-- la meme chose.
function GetFormatedEmplacementName(ent)
	local class = ent.GetClass and ent:GetClass()
	local menuName = gred.EmplacementTool.GetMenuName(class)

	if menuName then return menuName end

	local additional = class and gred.EmplacementTool.AdditionalEntities and gred.EmplacementTool.AdditionalEntities[class]

	if additional then return additional end

	return GetFormatedEmplacementNameInternal(ent.NameToPrint,ent.PrintName)
end

function GetBaseEmplacement(ent,CheckedEntities)
	CheckedEntities = CheckedEntities or {}
	
	if CheckedEntities[ent] then return nil end
	CheckedEntities[ent] = true
	
	if ent.GetClass and ent:GetClass() == "gred_prop_emp" then
		for k,v in pairs(ent:GetChildren()) do
			if not CheckedEntities[v] then
				if v.Base == "gred_emp_base" then
					return v
				elseif v.GetClass and v:GetClass() == "gred_prop_emp" then
					local Child = GetBaseEmplacement(v,CheckedEntities)
					
					if IsValid(Child) then
						return Child
					end
				end
			end
		end
	end
	local parent = ent:GetParent()
	
	if IsValid(parent) and not CheckedEntities[parent] then
		if parent.Base == "gred_emp_base" then
			return parent
		elseif parent.GetClass and parent:GetClass() == "gred_prop_emp" then
			return GetBaseEmplacement(parent,CheckedEntities)
		end
	end
	
	return nil
end

-- Resout l'entite visee en emplacement modifiable. Trois cas : un gred_emp_base,
-- une de ses pieces (gred_prop_emp) dont il faut remonter au parent, ou une entite
-- additionnelle -- une DCA LVS par exemple -- qui se represente elle-meme.
-- Sans ce dernier cas, « Modifier » ne voyait pas les entites additionnelles :
-- une fois posees, plus moyen de les liberer ni de les retirer.
gred.EmplacementTool.GetEditableEmplacement = function(entity)
	if not IsValid(entity) then return nil end

	if entity.Base == "gred_emp_base" then return entity end

	local class = entity.GetClass and entity:GetClass()

	if class == "gred_prop_emp" then
		return GetBaseEmplacement(entity)
	end

	if class and gred.EmplacementTool.AdditionalEntities[class] then
		return entity
	end

	return nil
end

-- Objet physique a figer / liberer : le hull pour un gred_emp_base, l'entite
-- elle-meme pour une entite additionnelle, qui n'a pas de hull separe.
gred.EmplacementTool.GetEmplacementPhysics = function(ent)
	if not IsValid(ent) then return nil end

	local target = ent.GetHull and ent:GetHull() or ent

	if not IsValid(target) then target = ent end

	return target:GetPhysicsObject()
end

function BuildToolEntitiesTable(BaseEnt,ent)
	BaseEnt.ToolEntities = BaseEnt.ToolEntities or {}
	
	table.insert(BaseEnt.ToolEntities,ent)
	
	for k,v in pairs(ent:GetChildren()) do
		if IsValid(v) and (v:GetClass() == "gred_prop_emp" or v.Base == "gred_emp_base") then
			BuildToolEntitiesTable(BaseEnt,v)
		end
	end
end

local LowCaliber = {
	["wac_base_7mm"] = true,
	["wac_base_12mm"] = true,
}

local BlacklistedClasses = {
	["gred_emp_base"] = true,
}

-- Name et Ordre ne servent qu'a l'affichage du menu : le reseau ne transporte que
-- l'indice de la categorie (1 a 7) et celui de l'entree, jamais le nom.
gred.GetEmplacementList = function() -- this sorting is necessary so the server and clients get the same IDs
	local OutList = {
		[1] = {
			Name = "Mitrailleuses",
			Ordre = 10,
			Tab = {},
		},
		[2] = {
			Name = "Canons automatiques",
			Ordre = 20,
			Tab = {},
		},
		[3] = {
			Name = "Canons",
			Ordre = 30,
			Tab = {},
		},
		[4] = {
			Name = "Mortiers",
			Ordre = 40,
			Tab = {},
		},
		[5] = {
			Name = gred.EmplacementTool.OthersCategoryName or "Autres",
			Ordre = 50,
			Tab = {},
		},
	}
	
	local EmplacementType
	local EmplacementList = {}
	local AdditionalList = {}

	for k,v in pairs(scripted_ents.GetList()) do
		local entTable = v.t
		local className = entTable and (entTable.ClassName or k)

		if entTable and v.Base == "gred_emp_base" and className and not BlacklistedClasses[className] then
			EmplacementList[className] = entTable
		elseif className and gred.EmplacementTool.AdditionalEntities[className] then
			AdditionalList[className] = gred.EmplacementTool.AdditionalEntities[className]
		end
	end

	-- Categories supplementaires : gred.EmplacementTool.AdditionalCategories
	-- [classe] = "Nom". Le client envoie la categorie sur 3 bits : indices 6 et 7
	-- au plus, le reste retombe dans « Others ». Triees par nom, pour que serveur
	-- et client obtiennent les memes indices.
	local AdditionalCategories = gred.EmplacementTool.AdditionalCategories or {}
	local ExtraCategories, CategoryIndex = {}, {}

	for ClassName in pairs(AdditionalList) do
		if AdditionalCategories[ClassName] then ExtraCategories[AdditionalCategories[ClassName]] = true end
	end

	for CategoryName in SortedPairs(ExtraCategories) do
		if #OutList >= 7 then break end

		local CategoryOrder = gred.EmplacementTool.CategoryOrder

		OutList[#OutList + 1] = { Name = CategoryName, Ordre = CategoryOrder and CategoryOrder[CategoryName] or (#OutList + 1) * 10, Tab = {} }
		CategoryIndex[CategoryName] = #OutList
	end

	-- SortedPairs, et pas l'insertion directe dans la boucle pairs() ci-dessus :
	-- l'ID envoye par le client est un indice dans ce Tab, donc les deux cotes
	-- doivent le construire dans le meme ordre. Sans tri, deux entites
	-- additionnelles pouvaient s'echanger leurs IDs et faire poser l'autre.
	for ClassName,Name in SortedPairs(AdditionalList) do
		local tab = {}
		tab.ClassName = ClassName
		tab.Name = gred.EmplacementTool.GetMenuName(ClassName) or Name

		table.insert(OutList[CategoryIndex[AdditionalCategories[ClassName]] or 5].Tab,tab)
	end

	for k,v in SortedPairs(EmplacementList) do
		if v.IsAAA then
			EmplacementType = 5
		elseif v.EmplacementType == "MG" then
			if v.AmmunitionTypes and LowCaliber[v.AmmunitionTypes[1][2]] or LowCaliber[v.AmmunitionType or ""] then
				EmplacementType = 1
			else
				EmplacementType = 2
			end
		elseif v.EmplacementType == "Cannon" then
			EmplacementType = 3
		elseif v.EmplacementType == "Mortar" then
			EmplacementType = 4
		else
			EmplacementType = 5
		end
		
		local tab = {}
		tab.ClassName = v.ClassName
		tab.Name = gred.EmplacementTool.GetMenuName(v.ClassName) or GetFormatedEmplacementNameInternal(v.NameToPrint,v.PrintName)
		
		table.insert(OutList[EmplacementType].Tab,tab)
	end

	-- L'ID d'une entree voyage sur 8 bits (5 jusqu'a la MAJ Panpito, qui porte les
	-- canons a 45) : au-dela de 255 par categorie, le menu enverrait un ID tronque
	-- et ferait poser autre chose.
	for _, Category in ipairs(OutList) do
		if #Category.Tab > 255 then
			ErrorNoHalt("[gred_emp_tool] categorie « " .. Category.Name .. " » : " .. #Category.Tab .. " entrees, 255 au plus.\n")
		end
	end

	return OutList
end

-- gred.GetEmplacementList()

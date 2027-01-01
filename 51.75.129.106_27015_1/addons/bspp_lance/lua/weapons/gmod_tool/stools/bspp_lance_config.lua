-- oink.industries
-- lua source: addons/bspp_lance/lua/weapons/gmod_tool/stools/bspp_lance_config.lua
TOOL.Category = "Sapeurs-Pompiers de Paris"
TOOL.Name = "#tool.bspp_lance_config.name"
TOOL.ClientConVar = {genre = "sortie"}
TOOL.Information = {{name = "left"}, {name = "right"}, {name = "reload"}}

local GENRES = {
	{id = "sortie", nom = "Sortie de lance (4 max)"},
	{id = "panneau", nom = "Panneau de pompe"},
	{id = "aspiration", nom = "Arrivée d'eau (tuyau vers la borne)"},
	{id = "borne", nom = "Borne incendie"},
	{id = "borne_invisible", nom = "Borne invisible (sur une borne de la map)"},
}

if CLIENT then
	language.Add("tool.bspp_lance_config.name", "Lances incendie BSPP")
	language.Add("tool.bspp_lance_config.desc", "Place les lances, le panneau de pompe et les bornes")
	language.Add("tool.bspp_lance_config.left", "Placer l'élément choisi")
	language.Add("tool.bspp_lance_config.right", "Supprimer l'élément le plus proche")
	language.Add("tool.bspp_lance_config.reload", "Revenir à la config d'origine de ce modèle de camion")
end

local function CamionDe(ent)
	while IsValid(ent) do
		if BsppLance.EstCamionPossible(ent) then return ent end
		ent = ent:GetParent()
	end
end

local function PlacerBorne(trace, ply, invisible)
	local ang = Angle(0, ply:EyeAngles().y - 90, 0)
	local pos = BsppLance.PlacerPied(trace.HitPos, ang)
	if invisible then pos = LocalToWorld(-BsppLance.SORTIE_BORNE, angle_zero, trace.HitPos, ang) end

	BsppLance.CreerBorne(pos, ang, invisible)
	BsppLance.SauverBornes()
end

local function PlacerSurCamion(genre, camion, trace)
	local modele = string.lower(camion:GetModel())
	local points = table.Copy(BsppLance.Points[modele] or {sorties = {}})
	local pos = camion:WorldToLocal(trace.HitPos + trace.HitNormal)
	local ang = camion:WorldToLocalAngles(trace.HitNormal:Angle())

	if genre == "sortie" then
		if #points.sorties >= BsppLance.MAX_LIGNES then return false end

		points.sorties[#points.sorties + 1] = {pos = pos, ang = ang}
	elseif genre == "panneau" then
		points.panneau = {pos = pos, ang = ang}
	else
		points.aspiration = {pos = pos, ang = ang}
	end

	BsppLance.Points[modele] = points
	BsppLance.ActualiserPoints()

	return true
end

function TOOL:LeftClick(trace)
	if CLIENT then return true end

	local ply = self:GetOwner()
	if not BsppLance.PeutConfigurer(ply) then return false end

	local genre = self:GetClientInfo("genre")

	if genre == "borne" or genre == "borne_invisible" then
		PlacerBorne(trace, ply, genre == "borne_invisible")

		return true
	end

	local camion = CamionDe(trace.Entity)

	if not camion then
		BsppLance.Notifier(ply, "Vise un camion.", true)

		return false
	end

	local place = PlacerSurCamion(genre, camion, trace)
	if not place then BsppLance.Notifier(ply, "4 sorties maximum par camion.", true) end

	return place
end

local RAYON_SUPPRESSION = 45

local function SupprimerBorne(pos)
	for borne in BsppLance.Iterer(BsppLance.Bornes) do
		local permanente = borne:GetClass() == "bspp_lance_borne"

		if permanente and BsppLance.PosBorne(borne):Distance(pos) < RAYON_SUPPRESSION then
			borne.bsppLancePermanente = false
			borne:Remove()
			BsppLance.SauverBornes()

			return true
		end
	end

	return false
end

local function SupprimerPoint(camion, trace)
	local modele = string.lower(camion:GetModel())
	if not BsppLance.Points[modele] then return false end

	local points = table.Copy(BsppLance.Points[modele])

	local vise = camion:WorldToLocal(trace.HitPos)
	local distance, effacer = RAYON_SUPPRESSION, nil

	local function Comparer(point, action)
		if not point or point.pos:Distance(vise) >= distance then return end

		distance = point.pos:Distance(vise)
		effacer = action
	end

	for i, sortie in ipairs(points.sorties) do
		Comparer(sortie, function() table.remove(points.sorties, i) end)
	end

	Comparer(points.panneau, function() points.panneau = nil end)
	Comparer(points.aspiration, function() points.aspiration = nil end)
	if not effacer then return false end

	effacer()
	BsppLance.Points[modele] = points
	BsppLance.ActualiserPoints()

	return true
end

function TOOL:RightClick(trace)
	if CLIENT then return true end
	if not BsppLance.PeutConfigurer(self:GetOwner()) then return false end

	local camion = CamionDe(trace.Entity)
	if camion then return SupprimerPoint(camion, trace) end

	return SupprimerBorne(trace.HitPos)
end

function TOOL:Reload(trace)
	if CLIENT then return true end
	if not BsppLance.PeutConfigurer(self:GetOwner()) then return false end

	local camion = CamionDe(trace.Entity)
	if not camion then return false end

	BsppLance.Points[string.lower(camion:GetModel())] = nil
	BsppLance.ActualiserPoints()

	return true
end

function TOOL:DrawHUD()
	BsppLance.DessinerPointsOutil()
end

function TOOL.BuildCPanel(panneau)
	panneau:Help("Les points sont enregistrés par modèle : tous les camions du même modèle les auront.")

	local liste = panneau:ComboBox("Élément à placer", "bspp_lance_config_genre")
	liste:SetSortItems(false)

	for _, genre in ipairs(GENRES) do
		liste:AddChoice(genre.nom, genre.id)
	end

	panneau:Help("Borne invisible : vise le raccord d'une borne déjà présente dans la map.")
end


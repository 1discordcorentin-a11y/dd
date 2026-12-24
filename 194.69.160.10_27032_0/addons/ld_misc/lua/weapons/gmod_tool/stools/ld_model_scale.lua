-- oink.industries
-- lua source: addons/ld_misc/lua/weapons/gmod_tool/stools/ld_model_scale.lua
TOOL.Category = "LockDown"
TOOL.Name = "#tool.ld_model_scale.name"
TOOL.Command = nil
TOOL.ConfigName = ""

TOOL.ClientConVar["scale"] = "1"

-- Charge aussi le rendu lors d'un rechargement de l'outil en session.
if SERVER then
	AddCSLuaFile("autorun/ld_model_scale_ragdolls.lua")
elseif not LDModelScaleRagdolls then
	include("autorun/ld_model_scale_ragdolls.lua")
end

local MIN_SCALE = 0.1
local MAX_SCALE = 10
local MODIFIER_NAME = "ld_model_scale"

--- Retourne l'échelle visuelle, y compris celle des ragdolls.
-- @param ent Entity
-- @return number
local function getScale(ent)
	if ent:GetClass() == "prop_ragdoll" then
		return ent:GetNWFloat("LDModelScale", 1)
	end

	return ent:GetModelScale()
end

if CLIENT then
	language.Add("tool.ld_model_scale.name", "Taille du modèle")
	language.Add("tool.ld_model_scale.desc", "Agrandir ou rétrécir visuellement un modèle.")
	language.Add("tool.ld_model_scale.left", "Appliquer la taille")
	language.Add("tool.ld_model_scale.right", "Copier la taille du modèle")
	language.Add("tool.ld_model_scale.reload", "Rétablir la taille d'origine")
end

TOOL.Information = {
	{ name = "left" },
	{ name = "right" },
	{ name = "reload" }
}

--- Vérifie que la cible peut recevoir une échelle de modèle.
-- @param ent Entity
-- @return boolean
local function isValidTarget(ent)
	if not IsValid(ent) or ent:IsWorld() or ent:IsPlayer() then return false end

	local model = ent:GetModel()
	return isstring(model) and model ~= ""
end

if SERVER then
	--- Applique et mémorise une échelle pour la duplication.
	-- @param ent Entity
	-- @param scale number
	local function applyScale(ent, scale)
		scale = math.Clamp(tonumber(scale) or 1, MIN_SCALE, MAX_SCALE)
		if ent:GetClass() == "prop_ragdoll" then
			ent:SetModelScale(1, 0)
			ent:SetNWFloat("LDModelScale", scale)
		else
			ent:SetModelScale(scale, 0)
		end

		if scale == 1 then
			duplicator.ClearEntityModifier(ent, MODIFIER_NAME)
		else
			duplicator.StoreEntityModifier(ent, MODIFIER_NAME, { scale = scale })
		end
	end

	--- Réapplique l'échelle enregistrée lors d'une duplication.
	-- @param _ Player
	-- @param ent Entity
	-- @param data table
	local function restoreScale(_, ent, data)
		if not isValidTarget(ent) or not istable(data) then return end

		applyScale(ent, data.scale)
	end

	duplicator.RegisterEntityModifier(MODIFIER_NAME, restoreScale)

	--- Enregistre une annulation restaurant l'échelle précédente.
	-- @param ply Player
	-- @param ent Entity
	-- @param previousScale number
	local function addUndo(ply, ent, previousScale)
		undo.Create("Taille du modèle")
		undo.SetPlayer(ply)
		undo.AddFunction(function(_, target, oldScale)
			if not isValidTarget(target) then return end

			applyScale(target, oldScale)
		end, ent, previousScale)
		undo.Finish()
	end

	--- Applique l'échelle et prépare son annulation.
	-- @param ply Player
	-- @param ent Entity
	-- @param scale number
	local function applyWithUndo(ply, ent, scale)
		local previousScale = getScale(ent)
		applyScale(ent, scale)
		addUndo(ply, ent, previousScale)
	end

	function TOOL:LeftClick(tr)
		if not isValidTarget(tr.Entity) then return false end

		local scale = math.Clamp(self:GetClientNumber("scale", 1), MIN_SCALE, MAX_SCALE)
		applyWithUndo(self:GetOwner(), tr.Entity, scale)
		return true
	end

	function TOOL:RightClick(tr)
		if not isValidTarget(tr.Entity) then return false end

		local scale = math.Clamp(getScale(tr.Entity), MIN_SCALE, MAX_SCALE)
		self:GetOwner():ConCommand(string.format("ld_model_scale_scale %.3f", scale))
		return true
	end

	function TOOL:Reload(tr)
		if not isValidTarget(tr.Entity) then return false end

		applyWithUndo(self:GetOwner(), tr.Entity, 1)
		return true
	end
end

if CLIENT then
	function TOOL:LeftClick(tr)
		return isValidTarget(tr.Entity)
	end

	function TOOL:RightClick(tr)
		return isValidTarget(tr.Entity)
	end

	function TOOL:Reload(tr)
		return isValidTarget(tr.Entity)
	end

	--- Construit les contrôles du panneau de l'outil.
	-- @param panel ControlPanel
	function TOOL.BuildCPanel(panel)
		panel:Help("Choisissez une taille uniforme, puis appliquez-la avec le clic gauche.")
		panel:NumSlider("Multiplicateur de taille", "ld_model_scale_scale", MIN_SCALE, MAX_SCALE, 2)
		panel:Help("La taille visuelle change, mais les collisions physiques restent inchangées.")
	end
end


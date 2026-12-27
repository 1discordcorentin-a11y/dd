-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/weapons/tfa_gun_base/client/fov.lua
-- SUNSET PERF 22/12/2026 : acces directs a la table de l'arme (self2) et aux fonctions du moteur, au lieu de repasser a chaque
-- fois par Weapon.__index (recherche dans deux metatables, puis appel au moteur pour rendre la table). Meme comportement.
local ENTITY = FindMetaTable("Entity")
local GetTable = ENTITY.GetTable

local LocalPlayer = LocalPlayer
local math = math

local function GetScreenAspectRatio()
	return ScrW() / ScrH()
end

local function ScaleFOVByWidthRatio(fovDegrees, ratio)
	local halfAngleRadians = fovDegrees * (0.5 * math.pi / 180.0)
	local t = math.tan(halfAngleRadians)
	t = t * ratio
	local retDegrees = (180.0 / math.pi) * math.atan(t)

	return retDegrees * 2.0
end

local default_fov_cv = GetConVar("default_fov")

function SWEP:GetTrueFOV()
	local fov = TFADUSKFOV or default_fov_cv:GetFloat()
	local ply = LocalPlayer()

	if not ply:IsValid() then return fov end

	if ply:GetFOV() < ply:GetDefaultFOV() - 1 then
		fov = ply:GetFOV()
	end

	if TFADUSKFOV_FINAL then
		fov = TFADUSKFOV_FINAL
	end

	return fov
end

function SWEP:GetViewModelFinalFOV()
	local fov_default = default_fov_cv:GetFloat()
	local self2 = GetTable(self)
	local fov = self2.GetTrueFOV(self)
	local flFOVOffset = fov_default - fov
	local fov_vm = self2.ViewModelFOV - flFOVOffset
	local aspectRatio = GetScreenAspectRatio() * 0.75 -- (4/3)
	--local final_fov = ScaleFOVByWidthRatio( fov,  aspectRatio )
	local final_fovViewmodel = ScaleFOVByWidthRatio(fov_vm, aspectRatio)

	return final_fovViewmodel
end


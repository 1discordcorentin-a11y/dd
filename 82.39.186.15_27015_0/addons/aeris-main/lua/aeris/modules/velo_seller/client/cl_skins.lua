-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/velo_seller/client/cl_skins.lua
local MATERIALS = {}

local function GetMaterial(sPath)
	MATERIALS[sPath] = MATERIALS[sPath] or Material(sPath)

	return MATERIALS[sPath]
end

function Aeris.VeloSeller.PushSkin(ent)
	for iIndex, mMaterial in pairs(ent.AerisSkinMaterials or {}) do
		render.MaterialOverrideByIndex(iIndex, mMaterial)
	end
end

function Aeris.VeloSeller.PopSkin(ent)
	for iIndex in pairs(ent.AerisSkinMaterials or {}) do
		render.MaterialOverrideByIndex(iIndex, nil)
	end
end

local function RenderWithSkin(ent, iFlags)
	Aeris.VeloSeller.PushSkin(ent)
	ent:DrawModel(iFlags)
	Aeris.VeloSeller.PopSkin(ent)
end

function Aeris.VeloSeller:SetSkin(ent, tPaths, bRenderOverride)
	if not tPaths or next(tPaths) == nil then
		ent.AerisSkinMaterials = nil
		if ent.RenderOverride == RenderWithSkin then
			ent.RenderOverride = nil
		end

		return
	end

	local tMaterials = {}
	for iIndex, sPath in pairs(tPaths) do
		tMaterials[iIndex] = GetMaterial(sPath)
	end

	ent.AerisSkinMaterials = tMaterials
	if bRenderOverride then
		ent.RenderOverride = RenderWithSkin
	end
end

function Aeris.VeloSeller:GetSkinPaths(tSkin)
	if not tSkin then return end

	return tSkin.materials or {[0] = tSkin.material}
end


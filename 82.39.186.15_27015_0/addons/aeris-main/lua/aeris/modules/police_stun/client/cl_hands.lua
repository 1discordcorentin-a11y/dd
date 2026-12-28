-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/police_stun/client/cl_hands.lua
local SLEEVE_SLOT, SKIN_SLOT = 0, 1
local SLEEVE_COLOR = Color(43, 61, 103)

local tMaterials = {}

local function getMaterial(cTint)
	local sName = "aeris_police_hands_" .. cTint.r .. "_" .. cTint.g .. "_" .. cTint.b
	if not tMaterials[sName] then
		tMaterials[sName] = CreateMaterial(sName, "VertexLitGeneric", {
			["$basetexture"] = "color/white",
			["$color2"] = string.format("{%d %d %d}", cTint.r, cTint.g, cTint.b),
			["$halflambert"] = 1,
			["$model"] = 1,
		})
	end

	return "!" .. sName
end

local function getSkinTone(ply)
	local tDraft = ply:GetTrainerDraft() or Aeris.CharacterCreator:GetDefaultTrainerDraft()

	return Color(unpack(Aeris.CharacterCreator:GetSheet(tDraft).peau))
end

function Aeris.PoliceStun.PaintHands(eHands, ply, cSleeve)
	local cSkin = getSkinTone(ply)
	eHands:SetSubMaterial(SLEEVE_SLOT, getMaterial(cSleeve or cSkin))
	eHands:SetSubMaterial(SKIN_SLOT, getMaterial(cSkin))
end

hook.Add("PreDrawPlayerHands", "aeris/police-stun/toon-hands", function(eHands, _, ply, eWeapon)
	if eWeapon:GetClass() ~= Aeris.PoliceStun.Config.Weapon then return end
	if eWeapon:IsWaitingCharge() then return true end

	Aeris.PoliceStun.PaintHands(eHands, ply, SLEEVE_COLOR)
end)

hook.Add("PostDrawPlayerHands", "aeris/police-stun/toon-hands", function(eHands, _, _, eWeapon)
	if eWeapon:GetClass() ~= Aeris.PoliceStun.Config.Weapon then return end

	eHands:SetSubMaterial()
end)


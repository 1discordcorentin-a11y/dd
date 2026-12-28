-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/camps/client/warning.lua
local CAMP_CLASS = "ent_aeris_camp"
local CHECK_DELAY = 0.2
local WARNING_COOLDOWN = 15
local COLOR_WARNING = Color(229, 72, 77)

local bWasInside = false
local fNextWarning = 0

local function getCamp(pLocal)
	if not Aeris.Fight.IsPokemonPlayer(pLocal) or not pLocal:Alive() then return end
	if pLocal:GetMoveType() == MOVETYPE_NOCLIP then return end

	local vPos = pLocal:GetPos()
	for _, eCamp in ipairs(ents.FindByClass(CAMP_CLASS)) do
		if not eCamp.GetAliveCount or eCamp:GetAliveCount() == 0 then continue end

		local vDelta = vPos - eCamp:GetPos()
		if math.abs(vDelta.z) > Aeris.Camps.Config.ZoneHeight then continue end
		if vDelta:Length2DSqr() <= eCamp:GetZoneRadius() ^ 2 then return eCamp end
	end
end

timer.Create("Aeris:Camps:Warning", CHECK_DELAY, 0, function()
	local pLocal = LocalPlayer()
	if not IsValid(pLocal) then return end

	local eCamp = getCamp(pLocal)
	local bInside = eCamp ~= nil
	local bEntered = bInside and not bWasInside
	bWasInside = bInside
	if not bEntered or CurTime() < fNextWarning then return end

	fNextWarning = CurTime() + WARNING_COOLDOWN
	if Aeris.Camps:IsAboveCap(pLocal, Aeris.Camps:GetLevelCap(eCamp:GetMaxLevel())) then
		Aeris.ZonesPopups.Show("Camp trop facile pour toi", "CAMP SAUVAGE")

		return
	end

	Aeris.ZonesPopups.Show("Territoire ennemi", "CAMP SAUVAGE", COLOR_WARNING)
end)


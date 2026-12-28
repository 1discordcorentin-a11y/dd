-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/bosses/shared/dungeons.lua
Aeris.Bosses.Dungeons = {}
Aeris.Bosses.DungeonZones = {}

local PORTAL_RETURN = Vector(0, 0, 8)

function Aeris.Bosses:GetDungeon(sBoss)
	return self.Dungeons[sBoss]
end

function Aeris.Bosses:GetHazardTime(iHazard)
	local tHazards = self.Config.Hazards

	return (CurTime() + iHazard * tHazards.Offset) % tHazards.Period
end

function Aeris.Bosses:IsDungeonZone(sZone)
	return sZone ~= nil and self.DungeonZones[sZone] == true
end

function Aeris.Bosses:IsPvPProtected(pPlayer)
	if self.Config.PvP then return false end

	return pPlayer.tBossSession ~= nil or self:IsDungeonZone(AerisArenes.ZoneAt(pPlayer:GetPos()))
end

function Aeris.Bosses:BlocksPvP(pAttacker, eTarget)
	if pAttacker == eTarget or not IsValid(pAttacker) or not IsValid(eTarget) then return false end
	if not pAttacker:IsPlayer() or not eTarget:IsPlayer() then return false end

	return self:IsPvPProtected(pAttacker) or self:IsPvPProtected(eTarget)
end

function Aeris.Bosses:IsPlayerInDungeon(pPlayer)
	return self:IsDungeonZone(Aeris.Epreuve.GetZone(pPlayer))
end

function Aeris.Bosses:RegisterDungeon(sBoss, tDungeon)
	local tRooms = tDungeon.rooms
	local vOrigin = tDungeon.origin

	local sZone = "donjon_" .. sBoss

	self.Dungeons[sBoss] = tDungeon
	self.DungeonZones[sZone] = true
	AerisArenes.ROOMS[sZone] = {
		mins = vOrigin + tRooms[1].mins,
		maxs = vOrigin + tRooms[#tRooms].maxs,
		exit = tDungeon.portal + PORTAL_RETURN,
		angles = Angle(0, tDungeon.portalYaw, 0),
		biome = tDungeon.biome,
		fog = tDungeon.fog,
		sounds = tDungeon.sounds,
		place = tDungeon.place,
	}
end

for sBoss, tDungeon in pairs(Aeris.Bosses.Config.Dungeons[game.GetMap()] or {}) do
	Aeris.Bosses:RegisterDungeon(sBoss, tDungeon)
end


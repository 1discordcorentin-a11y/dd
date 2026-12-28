-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/bushes/shared/sh_main.lua
local CFG = Aeris.Bushes.Config

local PROP_TEXTURE = "**studio**"

Aeris.Bushes.INDEX_BITS = 12

local bushes

function Aeris.Bushes.GetAll()
	if bushes then return bushes end

	bushes = Aeris.Seats.ReadStaticProps("maps/" .. game.GetMap() .. ".bsp", CFG.Models)
	if not bushes then
		print("[Aeris Bushes] Buissons de la map illisibles :", game.GetMap())
		bushes = {}
	end

	for _, bush in ipairs(bushes) do
		bush.center = bush.pos + bush.ang:Up() * bush.model.height / 2
	end

	return bushes
end

hook.Add("InitPostEntity", "aeris/bushes/read-map", function()
	Aeris.Bushes.GetAll()
end)

local function isAvailable(ply)
	if not ply:Alive() or ply:GetMoveType() ~= MOVETYPE_WALK or not ply:OnGround() then return false end
	if Aeris.Seats.IsSeated(ply) or Aeris.Montures:GetRider(ply) then return false end

	return not Aeris.Seats.IsBusy(ply)
end

local function isInReach(bush, pos)
	if math.abs(bush.pos.z - pos.z) > CFG.MaxHeightGap then return false end

	return bush.pos:Distance2DSqr(pos) < (bush.model.radius + CFG.Reach) ^ 2
end

local function isHidden(ply, eye, bush)
	local sight = util.TraceLine({
		start = eye,
		endpos = bush.center,
		mask = MASK_SOLID_BRUSHONLY,
		filter = ply
	})

	return sight.HitWorld and sight.HitTexture ~= PROP_TEXTURE
end

local function isUsingSomethingElse(ply, eye, aimEnd)
	local trace = util.TraceLine({start = eye, endpos = aimEnd, mask = MASK_SOLID, filter = ply})

	return IsValid(trace.Entity) or Aeris.Seats.FindPlace(ply) ~= nil
end

function Aeris.Bushes.Find(ply)
	if not isAvailable(ply) then return end

	local pos, eye = ply:GetPos(), ply:EyePos()
	local aimEnd = eye + ply:GetAimVector() * CFG.AimRange
	local nearest, nearestDistance
	for index, bush in ipairs(Aeris.Bushes.GetAll()) do
		if isInReach(bush, pos) then
			local distance = util.DistanceToLine(eye, aimEnd, bush.center)
			if distance < bush.model.radius and (not nearest or distance < nearestDistance) then
				nearest, nearestDistance = index, distance
			end
		end
	end
	if not nearest or isHidden(ply, eye, bushes[nearest]) or isUsingSomethingElse(ply, eye, aimEnd) then return end

	return nearest
end


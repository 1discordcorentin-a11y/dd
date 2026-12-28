-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/cl_halos.lua
local CHECK_INTERVAL = 0.5
local SLICES = 25
local BASE_DISTANCE = 3500
local DISTANCE_PER_SCALE = 3000
local MAX_DISTANCE = 9000

local SPRITE_CLASSES = {"env_sprite", "class C_Sprite"}

local function updateSprite(sprite, eyePos)
	local range = math.min(BASE_DISTANCE + (sprite:GetModelScale() or 1) * DISTANCE_PER_SCALE, MAX_DISTANCE)
	local hidden = sprite:GetPos():DistToSqr(eyePos) > range * range
	if sprite.aerisHidden == hidden then return end

	sprite.aerisHidden = hidden
	sprite:SetNoDraw(hidden)
end

if game.GetMap() == AerisArenes.MAP then
	local sprites, slice = {}, 0

	local function refresh()
		sprites = {}
		for _, class in ipairs(SPRITE_CLASSES) do table.Add(sprites, ents.FindByClass(class)) end
	end

	timer.Create("aeris/arenes/halo-distance", CHECK_INTERVAL / SLICES, 0, function()
		slice = slice % SLICES + 1
		if slice == 1 then refresh() end

		local eyePos = EyePos()
		for i = slice, #sprites, SLICES do
			local sprite = sprites[i]
			if IsValid(sprite) and sprite:IsDormant() then
				sprite.aerisHidden = nil
			elseif IsValid(sprite) then
				updateSprite(sprite, eyePos)
			end
		end
	end)
end


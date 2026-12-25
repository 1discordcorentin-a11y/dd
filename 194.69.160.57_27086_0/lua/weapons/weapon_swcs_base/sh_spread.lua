-- oink.industries
-- lua source: lua/weapons/weapon_swcs_base/sh_spread.lua
AddCSLuaFile()

function SWEP:GetSpreadOffset(rand, iIndex)
	local fAngle, fMagnitude

	local iSeed = tonumber(self.ItemAttributes["spread seed"])

	if self:GetBullets() <= 1 or iIndex > 63 then
		fAngle = rand:RandomFloat(0, math.pi * 2)
		fMagnitude = rand:RandomFloat()
	else
		local data = self.m_SpreadData[iIndex]
		fAngle = data.fAngle
		fMagnitude = data.fMagnitude
	end

	return fAngle, fMagnitude
end

function SWEP:GenerateSpreadTable(data)
	local iBulletsInShot = self:GetBullets()

	if iBulletsInShot <= 1 then
		return
	end

	iBulletsInShot = math.min(iBulletsInShot, 63)

	local iSeed = tonumber(self.ItemAttributes["spread seed"])
	if not iSeed then
	-- gen new seed based on CRC of weapon name
	--iSeed = tonumber(util.CRC(self:GetClass()))
		assert(false, string.format("No spread seed found for weapon %s", self:GetClass()))
	return
	end

	local flBulletFrac = 1 / math.max(iBulletsInShot, 1)
	local rand = UniformRandomStream(iSeed)

	for i = 0, 63 do
		local idxBullet = i % iBulletsInShot

		local fAngle = rand:RandomFloat(0, 2 * math.pi)
		local fMagnitude = math.Clamp(rand:RandomFloat(idxBullet * flBulletFrac, (idxBullet + 1) * flBulletFrac), 0, 1)

		table.insert(data, {
			fAngle = fAngle,
			fMagnitude = fMagnitude,
		})
	end
end


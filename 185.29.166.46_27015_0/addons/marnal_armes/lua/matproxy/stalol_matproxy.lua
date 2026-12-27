-- oink.industries
-- lua source: addons/marnal_armes/lua/matproxy/stalol_matproxy.lua
--Made by Stalol. Please do not distribute without his explicit permission, don't be an asshole

local basevec = Vector(1, 1, 1)
local resvar = "$envmaptint"
local HDRFix = 0
-- Scratch vectors: bind runs per material per drawn entity, SetVector copies them.
local target = Vector()
local blended = Vector()

matproxy.Add({
	name = "TFACubemapMultiplier",

	init = function(self, mat, values)
		self.ResultVar = values.resultvar or resvar
		self.MultVar = values.multiplier
	end,

	bind = function(self, mat, ent)
		local rgbvec = basevec

		if IsValid(ent) then
			local mv = self.MultVar
			local lightvec = render.GetLightColor(ent:GetPos())

			if render.GetHDREnabled() then
				HDRFix = 25
			else
				HDRFix = 1
			end

			local average = (lightvec[1] + lightvec[2] + lightvec[3]) / 3 / HDRFix
			local coeff = mv and mat:GetVector(mv) or basevec
			local from = mat:GetVector(self.ResultVar)
			local delta = RealFrameTime() * 10
			-- Lerp(delta, from, coeff * average) without its four temporary vectors.
			target:Set(coeff)
			target:Mul(average)

			if delta > 1 then
				rgbvec = target
			elseif delta < 0 then
				rgbvec = from
			else
				blended:Set(target)
				blended:Sub(from)
				blended:Mul(delta)
				blended:Add(from)
				rgbvec = blended
			end
		end

		mat:SetVector(self.ResultVar, rgbvec)
	end
})

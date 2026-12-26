-- oink.industries
-- lua source: addons/lbdh_canons/lua/effects/lbdh_canon_culasse/init.lua
-- Fumée de culasse LBDH (addon lbdh_canons) : bouffée gris clair à l'ouverture, quand Gredwitch
-- éjecte la douille physique (gred_prop_casing, côté serveur ; pas de modèle client ici).
-- Programmée par LBDH_CANONS.ProgrammerCulasse à AnimPlayTime + TimeToEjectShell.
-- Données : Origin = attache shelleject, Normal = son axe, Scale = échelle du calibre,
-- Magnitude = palier (0 ou 1), Radius = variante (1 A, 2 B, 3 C).

local math = math
local Vector, VectorRand = Vector, VectorRand

function EFFECT:Init(data)
	local C = LBDH_CANONS
	if not C or not C.VariantesParIndex then return end
	local pos = data:GetOrigin()
	local dir = data:GetNormal()
	local s = math.Clamp(data:GetScale(), 0.1, 3)
	local v = C.VariantesParIndex[math.Round(data:GetRadius())] or C.Variantes.B
	local palier = math.Round(data:GetMagnitude())

	local lc = render.GetLightColor(pos)
	local cr = math.Clamp(lc.x, 0, 1) * 0.8 + 0.2
	local cg = math.Clamp(lc.y, 0, 1) * 0.8 + 0.2
	local cb = math.Clamp(lc.z, 0, 1) * 0.8 + 0.2

	local n = math.random(4, 6) * (v.culasse or 1)
	if palier >= 1 then n = n * 0.5 end
	n = C.Reserver(math.Round(n), 4)
	if n <= 0 then return end

	local em = ParticleEmitter(pos, false)
	if not em then return end
	local vent = Vector(C.VENT[1], C.VENT[2], C.VENT[3]) * 0.5
	for i = 1, n do
		local pt = em:Add(string.format("particle/smokesprites_%04d", math.random(1, 16)), pos + VectorRand() * 3 * s)
		if pt then
			pt:SetDieTime(math.Rand(2, 4))
			pt:SetVelocity(dir * math.Rand(20, 60) + VectorRand() * 15 + Vector(0, 0, math.Rand(10, 30)))
			pt:SetAirResistance(80)
			pt:SetGravity(vent + Vector(0, 0, 25))
			pt:SetStartAlpha(math.Rand(70, 100))
			pt:SetEndAlpha(0)
			pt:SetStartSize(4 * s)
			pt:SetEndSize(40 * s * math.Rand(0.8, 1.2) * math.sqrt(v.culasse or 1))
			pt:SetRoll(math.Rand(0, 360))
			pt:SetRollDelta(math.Rand(-0.3, 0.3))
			pt:SetColor(215 * cr, 213 * cg, 208 * cb)
		end
	end
	em:Finish()
end

function EFFECT:Think()
	return false
end

function EFFECT:Render()
end


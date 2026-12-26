-- oink.industries
-- lua source: addons/lbdh_canons/lua/lbdh_canons/cl_trainee.lua
-- LBDH Canons, client : traînée de fumée derrière l'obus au départ (27/10, sa demande : « de la fumée qui suit un peu
-- l'obus quand on tire »). Chaque obus Gredwitch (base_shell) tiré par une pièce laisse sur ses premiers mètres un
-- filet de fumée grise, dense près de la bouche puis de plus en plus mince, qui s'élargit et dérive avec le vent
-- (C.VENT) avant de se dissiper. Les obus de mortier, que Gredwitch fait tomber à la verticale au-dessus de la cible,
-- n'en ont pas. Coupé avec les effets (lbdh_canons_fx 0) ou par lbdh_canons_trainee 0.

local C = LBDH_CANONS
local IsValid, CurTime, EyePos = IsValid, CurTime, EyePos
local math, hook = math, hook
local Vector = Vector

local cvTrainee = CreateClientConVar("lbdh_canons_trainee", "1", true, false,
	"LBDH Canons : traînée de fumée derrière l'obus au départ (0 = aucune)", 0, 1)

local FUMEES = {}
for i = 1, 9 do FUMEES[i] = "particle/smokesprites_000" .. i end
local VENT = Vector(C.VENT and C.VENT[1] or 0, C.VENT and C.VENT[2] or 0, C.VENT and C.VENT[3] or 0)
local AGE_MAX = 1.2          -- s : au-delà, l'obus ne laisse plus rien
local VUE_MAX = 12000        -- u : plus loin, personne ne la verrait

local suivis = {}
local nSuivis = 0
local thinkPose = false

local function finir(shell, s)
	if IsValid(s.em) then s.em:Finish() end
	suivis[shell] = nil
	nSuivis = nSuivis - 1
end

local function bouffee(s, pos, frac)
	local cal = s.cal
	local p = s.em:Add(FUMEES[math.random(1, #FUMEES)], pos)
	if not p then return end
	local dense = 1 - frac
	p:SetVelocity(VENT * 0.4 + VectorRand() * (6 + cal * 0.05))
	p:SetGravity(Vector(0, 0, 4) + VENT * 0.6)
	p:SetAirResistance(40)
	p:SetDieTime(math.Rand(1.6, 2.8) * (0.55 + 0.45 * dense) * (0.8 + cal / 300))
	p:SetStartAlpha(math.Rand(45, 75) * (0.35 + 0.65 * dense))
	p:SetEndAlpha(0)
	p:SetStartSize(4 + cal * 0.12)
	p:SetEndSize((14 + cal * 0.45) * (0.7 + 0.5 * frac))
	p:SetRoll(math.Rand(0, 360))
	p:SetRollDelta(math.Rand(-0.4, 0.4))
	local g = math.random(178, 205)
	p:SetColor(g, g, g)
	p:SetCollide(false)
end

local function etape()
	local now = CurTime()
	local eye = EyePos()
	for shell, s in pairs(suivis) do
		if not IsValid(shell) or now - s.t0 > AGE_MAX or s.fait >= s.longueur then
			finir(shell, s)
		else
			local pos = shell:GetPos()
			if not s.der then
				s.der = pos
			elseif pos ~= s.der then
				local seg = pos - s.der
				local L = seg:Length()
				if not s.verifie then
					s.verifie = true
					-- obus de mortier : Gredwitch le fait tomber droit sur la cible, pas de traînée
					if seg.z < -0.7 * L or s.der:DistToSqr(eye) > VUE_MAX * VUE_MAX then
						s.fait = s.longueur   -- fini au prochain passage
					else
						s.em = ParticleEmitter(s.der, false)
					end
				end
				if L > 0 and IsValid(s.em) then
					local dir = seg / L
					local x = s.reste
					while x < L and s.fait + x < s.longueur do
						bouffee(s, s.der + dir * x, (s.fait + x) / s.longueur)
						x = x + s.pas
					end
					s.reste = x - L
					s.fait = s.fait + L
				end
				s.der = pos
			end
		end
	end
	if nSuivis <= 0 then
		hook.Remove("Think", "lbdh_canons_trainee")
		thinkPose = false
	end
end

hook.Add("OnEntityCreated", "lbdh_canons_trainee", function(ent)
	if not IsValid(ent) or ent:GetClass() ~= "base_shell" then return end
	if not cvTrainee:GetBool() or C.FXMode() == 0 or not C.Actif() then return end
	-- le calibre arrive par NetworkVar : lu au tick suivant
	timer.Simple(0, function()
		if not IsValid(ent) or suivis[ent] then return end
		local cal = math.Clamp(tonumber(ent.GetCaliber and ent:GetCaliber()) or 75, 20, 300)
		suivis[ent] = {
			t0 = CurTime(), cal = cal, fait = 0, reste = 0,
			pas = 26 + cal * 0.22,                 -- u entre deux bouffées
			longueur = 500 + cal * 11,             -- u de traînée : ~19 m pour un 37 mm, ~25 m pour un 75, ~41 m pour un 150
		}
		nSuivis = nSuivis + 1
		if not thinkPose then
			hook.Add("Think", "lbdh_canons_trainee", etape)
			thinkPose = true
		end
	end)
end)


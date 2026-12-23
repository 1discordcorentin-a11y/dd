-- oink.industries
-- lua source: addons/kvn_noel/lua/kvn_noel/cl_flocons.lua






local N = KVN_NOEL

local CV = CreateClientConVar("kvn_flocons", "1", true, false, "Noël : 1 = quelques flocons tombent autour de vous, 0 = aucun", 0, 1)

local PAR_SECONDE = 40
local RAYON = 700
local MATIERE = "kaven/noel/flocon"

local F = N.Flocons or {}
N.Flocons = F
if F.Emetteur and F.Emetteur:IsValid() then F.Emetteur:Finish() end
F.Emetteur, F.Dehors, F.Reste = nil, false, 0

local function arreter()
	if F.Emetteur and F.Emetteur:IsValid() then F.Emetteur:Finish() end
	F.Emetteur = nil
end




local function dehors()
	local o = LocalPlayer():EyePos()
	local tr = util.TraceLine({ start = o, endpos = o + Vector(0, 0, 4096), mask = MASK_SOLID_BRUSHONLY })
	return tr.HitSky or not tr.Hit
end

timer.Create("kvn_flocons", 0.5, 0, function()
	local voulu = N.Pose and N.Ambiance and CV:GetBool() and IsValid(LocalPlayer())
	F.Dehors = voulu and dehors() or false
	if not F.Dehors then arreter() end
end)

local rand = math.Rand
hook.Add("Think", "kvn_flocons", function()
	if not F.Dehors then return end
	local moi = LocalPlayer()
	if not IsValid(moi) then return end
	if not (F.Emetteur and F.Emetteur:IsValid()) then
		F.Emetteur = ParticleEmitter(moi:EyePos(), false)
		if not F.Emetteur then return end
		F.Emetteur:SetNearClip(12, 40)
	end
	F.Reste = F.Reste + FrameTime() * PAR_SECONDE
	local n = math.floor(F.Reste)
	if n <= 0 then return end
	F.Reste = F.Reste - n
	local oeil = moi:EyePos()
	local av = moi:EyeAngles():Forward()
	av.z = 0
	av:Normalize()

	local p0 = oeil + moi:GetVelocity() * 0.9
	local em = F.Emetteur
	em:SetPos(oeil)
	for _ = 1, math.min(n, 8) do

		local a = math.random() < 0.67 and math.atan2(av.y, av.x) + rand(-0.9, 0.9) or rand(0, 2 * math.pi)
		local r = RAYON * math.random() ^ 1.4 + 40
		local pos = Vector(p0.x + math.cos(a) * r, p0.y + math.sin(a) * r, oeil.z + rand(100, 380))
		local p = em:Add(MATIERE, pos)
		if p then
			p:SetVelocity(Vector(rand(8, 22), rand(-6, 10), -rand(42, 62)))
			p:SetDieTime(rand(8.5, 10.5))
			local s = rand(1.4, 2.6)
			p:SetStartSize(s)
			p:SetEndSize(s * 0.9)
			p:SetRoll(rand(0, 360))
			p:SetRollDelta(rand(-1.5, 1.5))
			p:SetColor(236, 242, 255)
			p:SetAirResistance(0)
			p:SetGravity(Vector(0, 0, 0))
			p:SetCollide(false)
			p:SetLighting(false)

			p:SetStartAlpha(210)
			p:SetEndAlpha(0)
		end
	end
end)


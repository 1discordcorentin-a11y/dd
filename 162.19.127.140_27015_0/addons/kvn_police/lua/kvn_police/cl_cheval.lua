-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/cl_cheval.lua



local CH = KvnPolice.Cheval
local C = CH.Config


local poses = {}
local ZERO = Angle(0, 0, 0)

local function poser(ply, oui)
	for nom, ang in pairs(C.Pose) do
		local os = ply:LookupBone(nom)
		if os then ply:ManipulateBoneAngles(os, oui and ang or ZERO, false) end
	end
end

timer.Create("KvnPolice_ChevalPoses", 0.25, 0, function()
	for ply in pairs(poses) do
		if not (IsValid(ply) and CH.Monture(ply)) then
			if IsValid(ply) then poser(ply, false) end
			poses[ply] = nil
		end
	end
	for _, e in ipairs(ents.FindByClass("kvn_police_cheval")) do
		local s = e:GetSiege()
		local d = IsValid(s) and s:GetDriver()
		if IsValid(d) and not poses[d] then
			poses[d] = true
			poser(d, true)
		end
	end
end)


local vue = { origin = Vector(), angles = Angle(), fov = 75, drawviewer = true }
local centre, fin, recul = Vector(), Vector(), Vector()
local trace = { start = centre, endpos = fin, mins = Vector(-6, -6, -6), maxs = Vector(6, 6, 6), mask = MASK_SOLID_BRUSHONLY }
local resultat = {}
trace.output = resultat
hook.Add("CalcView", "KvnPolice_Cheval", function(ply, _, angles, fov)
	local cheval = CH.Monture(ply)
	if not cheval then return end
	local veh = ply:GetVehicle()
	if not veh:GetThirdPersonMode() then return end
	centre:Set(cheval:GetPos())
	centre.z = centre.z + 110
	recul:Set(angles:Forward())
	recul:Mul(-170)
	fin:Set(centre)
	fin:Add(recul)
	util.TraceHull(trace)
	vue.origin:Set(resultat.HitPos)
	vue.angles = angles
	vue.fov = fov
	return vue
end)


local rappelJusqua = 0
local dernier
local TEXTE = "Z trot  ·  Maj galop  ·  Alt pas  ·  S reculer  ·  E descendre"
surface.CreateFont("KvnPoliceCheval", { font = "Roboto", size = 22, weight = 600, extended = true })
local FOND = Color(14, 22, 44, 200)
local BLANC = Color(235, 240, 248)
hook.Add("HUDPaint", "KvnPolice_Cheval", function()
	local ply = LocalPlayer()
	local cheval = IsValid(ply) and CH.Monture(ply)
	if cheval ~= dernier then
		dernier = cheval
		if cheval then rappelJusqua = CurTime() + 8 end
	end
	if not cheval or CurTime() > rappelJusqua then return end
	surface.SetFont("KvnPoliceCheval")
	local w, h = surface.GetTextSize(TEXTE)
	local x, y = ScrW() / 2 - w / 2 - 16, ScrH() - 150
	draw.RoundedBox(6, x, y, w + 32, h + 14, FOND)
	draw.SimpleText(TEXTE, "KvnPoliceCheval", ScrW() / 2, y + 7 + h / 2, BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)


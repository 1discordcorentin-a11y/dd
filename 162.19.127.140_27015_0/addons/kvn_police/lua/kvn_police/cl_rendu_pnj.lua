-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/cl_rendu_pnj.lua













KvnPolice = KvnPolice or {}
local R = KvnPolice.Rendu or {}
KvnPolice.Rendu = R

local PNJ = {}
R.PNJ = PNJ

local NOMS = { geolier = "Geôlier", infirmier = "Infirmière", ecurie = "Écurie de la garde" }
local REPLIS = {

	geolier = { "models/player/eliot/gendmod_01.mdl", "models/player/barney.mdl" },
	infirmier = { "models/sentry/gtav/service/vnursebpm.mdl", "models/sentry/gtav/service/vnursewpm.mdl",
		"models/player/group03m/female_01.mdl", "models/player/mossman.mdl" },
}
local SEQUENCES = { "idle_all_01", "idle_all_02" }
local PORTEE_REGARD = 260
local PORTEE_NOM, PORTEE_NOM_PLEIN = 260, 200

local function C() return KvnPolice.Config or {} end


local function modeleDe(ent, genre)
	local m = ent:GetModel()
	if isstring(m) and m ~= "" and util.IsValidModel(m) and not string.find(string.lower(m), "error", 1, true) then return m end
	local cfg = C().Modeles and C().Modeles[genre]
	return R.ModeleValide(cfg) or R.ModeleValide(REPLIS[genre]) or "models/player/barney.mdl"
end

local function perso(ent, genre)
	local m = modeleDe(ent, genre)
	local b = ent.kvnPNJ
	if IsValid(b) and ent.kvnPNJModele == m then return b end
	if IsValid(b) then b:Remove() end
	b = ClientsideModel(m, RENDERGROUP_OPAQUE)
	if not IsValid(b) then return nil end
	b:SetNoDraw(true)
	b:SetSkin(0)
	if KvnPolice.HabillerPNJ then KvnPolice.HabillerPNJ(b, genre) end
	ent.kvnPNJ = b
	ent.kvnPNJModele = m
	ent.kvnSeq = 1
	ent.kvnDebutSeq = CurTime() - math.Rand(0, 3)
	ent.kvnYaw, ent.kvnPitch = 0, 0

	local seqs = {}
	for _, nom in ipairs(SEQUENCES) do
		local s = b:LookupSequence(nom)
		if s and s >= 0 then seqs[#seqs + 1] = s end
	end
	if #seqs == 0 then
		for _, nom in ipairs(C().SequencesPNJ or { "idle_subtle", "idle_passive", "idle" }) do
			local s = b:LookupSequence(nom)
			if s and s >= 0 then seqs[#seqs + 1] = s break end
		end
	end
	ent.kvnSeqs = seqs
	return b
end

function PNJ.Retirer(ent)
	if IsValid(ent.kvnPNJ) then ent.kvnPNJ:Remove() end
	ent.kvnPNJ = nil
end

local function clientProcheCalcul(ent)
	local meilleur, dm
	local tete = ent:GetPos() + Vector(0, 0, 64)
	for _, p in ipairs(player.GetAll()) do
		if p:Alive() and not p:GetNoDraw() then
			local d = p:EyePos():DistToSqr(tete)
			if d < PORTEE_REGARD * PORTEE_REGARD and (not dm or d < dm) then

				if (p:GetPos() - ent:GetPos()):GetNormalized():Dot(ent:GetForward()) > -0.2 then meilleur, dm = p, d end
			end
		end
	end
	return meilleur
end





local function clientProche(ent)
	local t = RealTime()
	if ent.kvnProcheT and t < ent.kvnProcheT then
		local c = ent.kvnProche
		if c == false then return nil end
		if IsValid(c) then return c end
	end
	ent.kvnProcheT = t + 0.1
	local c = clientProcheCalcul(ent)
	ent.kvnProche = c or false
	return c
end


local function estPolice()
	local m = KvnPolice.Moi
	if m and m.service then return true end
	if KvnPolice.Hud and KvnPolice.Hud.Demo then return true end
	return false
end

local function nom(ent, genre, b)
	if not estPolice() then return end
	local d = EyePos():Distance(ent:GetPos() + Vector(0, 0, 60))
	local a = math.Clamp((PORTEE_NOM - d) / (PORTEE_NOM - PORTEE_NOM_PLEIN), 0, 1)
	if a <= 0 then return end
	local texte = NOMS[genre] or genre

	local haut = ent:GetPos() + Vector(0, 0, 80)
	local tb = IsValid(b) and b:LookupBone("ValveBiped.Bip01_Head1")
	if tb then
		local p = b:GetBonePosition(tb)
		if p then haut = Vector(ent:GetPos().x, ent:GetPos().y, p.z + 15) end
	end
	local ang = Angle(0, EyeAngles().y - 90, 90)
	local f = R.Police("fort", 26)
	surface.SetFont(f)
	local tw = surface.GetTextSize(texte)
	local l = tw + 36
	cam.Start3D2D(haut, ang, 0.05)
		draw.RoundedBox(19, -l / 2, -19, l, 38, Color(10, 31, 38, 205 * a))
		draw.SimpleText(texte, f, 0, 0, Color(244, 247, 243, 235 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end

function PNJ.Dessiner(ent, genre)
	local b = perso(ent, genre)
	if not IsValid(b) then ent:DrawModel() return end

	local seqs = ent.kvnSeqs or {}
	local seq = seqs[ent.kvnSeq] or seqs[1]
	if seq then
		if b:GetSequence() ~= seq then b:ResetSequence(seq) end
		local duree = math.max(b:SequenceDuration(seq), 1) * 1.35
		local c = (CurTime() - ent.kvnDebutSeq) / duree
		if c >= 1 then
			ent.kvnDebutSeq = CurTime()
			ent.kvnSeq = (ent.kvnSeq % math.max(#seqs, 1)) + 1
			c = 0
		end
		b:SetCycle(c % 1)
	end
	b:SetPos(ent:GetPos())
	b:SetAngles(ent:GetAngles())

	local cible = clientProche(ent)
	local ty, tp = 0, 0
	if IsValid(cible) then
		local dir = ent:WorldToLocal(cible:EyePos()) - Vector(0, 0, 64)
		local a = dir:Angle()
		ty = math.Clamp(math.NormalizeAngle(a.y), -60, 60)
		tp = math.Clamp(math.NormalizeAngle(a.p), -30, 30)
		b:SetEyeTarget(cible:EyePos())
	else
		ty = math.sin(CurTime() * 0.23 + ent:EntIndex()) * 12
		b:SetEyeTarget(b:GetPos() + ent:GetForward() * 100 + Vector(0, 0, 64))
	end
	local k = math.min(1, FrameTime() * 3)
	ent.kvnYaw = ent.kvnYaw + (ty - ent.kvnYaw) * k
	ent.kvnPitch = ent.kvnPitch + (tp - ent.kvnPitch) * k
	b:SetPoseParameter("head_yaw", ent.kvnYaw)
	b:SetPoseParameter("head_pitch", ent.kvnPitch)
	b:SetPoseParameter("aim_yaw", ent.kvnYaw * 0.25)
	b:InvalidateBoneCache()
	b:SetupBones()
	b:DrawModel()
	if EyePos():DistToSqr(ent:GetPos()) < PORTEE_NOM * PORTEE_NOM then nom(ent, genre, b) end
end

PNJ.RenderMin, PNJ.RenderMax = Vector(-24, -24, 0), Vector(24, 24, 96)


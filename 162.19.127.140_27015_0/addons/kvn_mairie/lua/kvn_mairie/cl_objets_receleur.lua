-- oink.industries
-- lua source: addons/kvn_mairie/lua/kvn_mairie/cl_objets_receleur.lua








local O = KvnMairie.Objets
local C = O.C

local R = {}
O.Receleur = R

local SEQUENCES = { "idle_all_01", "idle_all_02" }
local PORTEE_REGARD = 260
local LUEUR = Material("sprites/light_glow02_add")
local COULEUR_LUEUR = Color(255, 196, 120, 170)


local function chemin()
	if R.Chemin then return R.Chemin end
	local V = KvnMairie.Modeles and KvnMairie.Modeles.Visuels or {}
	for _, m in ipairs({ KvnMairie.Config.ModeleReceleur, V.Banquier, "models/player/group03/male_07.mdl" }) do
		if isstring(m) and util.IsValidModel(m) then R.Chemin = m return m end
	end
	R.Chemin = "models/player/group03/male_07.mdl"
	return R.Chemin
end

local function modele(ent)
	local m = ent.kvnModele
	if IsValid(m) then return m end
	m = ClientsideModel(chemin(), RENDERGROUP_OPAQUE)
	if not IsValid(m) then return end
	m:SetNoDraw(true)
	ent.kvnModele = m
	ent.kvnSeq = 1
	ent.kvnDebutSeq = CurTime()
	ent.kvnYaw, ent.kvnPitch = 0, 0
	return m
end

local function clientProcheCalcul(ent)
	local meilleur, dm
	local tete = ent:GetPos() + Vector(0, 0, 64)
	for _, p in ipairs(player.GetAll()) do
		if p:Alive() and not p:GetNoDraw() and p:GetMoveType() ~= MOVETYPE_NOCLIP and p:GetColor().a > 0 and not (p.sam_get_nwvar and p:sam_get_nwvar("cloaked") == true) then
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


local function lampe(ent)
	return ent:LocalToWorld(Vector(16, 0, 96))
end

local function invite(ent)
	local ply = LocalPlayer()
	local d = ply:EyePos():Distance(ent:GetPos() + Vector(0, 0, 60))
	local a = math.Clamp((150 - d) / 40, 0, 1)
	if a <= 0 then return end
	local butin = ply:GetNWInt("kvn_sac", 0) > 0 and ply:GetNWInt("kvn_sac_o", 0) == (KvnMairie.Config.OrigineBanque or 3)

	local em = KvnGangs and KvnGangs.EtatMallette
	local mallette = istable(em) and em.actif == true and em.moi == true and em.phase == "portee"
	local txt = mallette and "Livrer la mallette" or butin and "Revendre le sac" or "Parler au receleur"
	cam.Start3D2D(ent:LocalToWorld(Vector(4, 0, 84)), O.Angle3D2D(ent:GetForward()), 0.05)
		local f = O.Police("fort", 26)
		surface.SetFont(f)
		local tw = surface.GetTextSize(txt)
		local l = tw + 86
		O.TexteEspace("RECELEUR DU PORT", O.Police("gras", 18), -l / 2 + 12, -50, Color(C.menthe.r, C.menthe.g, C.menthe.b, 220 * a), 3)
		draw.RoundedBox(22, -l / 2, -22, l, 44, Color(10, 31, 38, 220 * a))
		draw.RoundedBox(9, -l / 2 + 10, -15, 30, 30, Color(255, 209, 102, 255 * a))
		draw.SimpleText("E", O.Police("titre", 20), -l / 2 + 25, 0, Color(10, 31, 38, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(txt, f, -l / 2 + 52, 0, Color(244, 247, 243, 255 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end

function R.Dessiner(ent)
	local m = modele(ent)
	if not IsValid(m) then ent:DrawModel() return end

	local nom = SEQUENCES[ent.kvnSeq]
	local seq = m:LookupSequence(nom)
	if seq and seq >= 0 then
		if m:GetSequence() ~= seq then m:ResetSequence(seq) end
		local duree = math.max(m:SequenceDuration(seq), 1) * 1.35
		local c = (CurTime() - ent.kvnDebutSeq) / duree
		if c >= 1 then
			ent.kvnDebutSeq = CurTime()
			ent.kvnSeq = ent.kvnSeq % #SEQUENCES + 1
			c = 0
		end
		m:SetCycle(c % 1)
	end
	m:SetPos(ent:GetPos())
	m:SetAngles(ent:GetAngles())

	local cible = clientProche(ent)
	local ty, tp = 0, 0
	if IsValid(cible) then
		local dir = ent:WorldToLocal(cible:EyePos()) - Vector(0, 0, 64)
		local a = dir:Angle()
		ty = math.Clamp(math.NormalizeAngle(a.y), -60, 60)
		tp = math.Clamp(math.NormalizeAngle(a.p), -30, 30)
		m:SetEyeTarget(cible:EyePos())
	else
		ty = math.sin(CurTime() * 0.31) * 18
		m:SetEyeTarget(m:GetPos() + ent:GetForward() * 100 + Vector(0, 0, 64))
	end
	local k = math.min(1, FrameTime() * 3)
	ent.kvnYaw = ent.kvnYaw + (ty - ent.kvnYaw) * k
	ent.kvnPitch = ent.kvnPitch + (tp - ent.kvnPitch) * k
	m:SetPoseParameter("head_yaw", ent.kvnYaw)
	m:SetPoseParameter("head_pitch", ent.kvnPitch)
	m:SetPoseParameter("aim_yaw", ent.kvnYaw * 0.25)
	m:InvalidateBoneCache()
	m:SetupBones()
	local l = lampe(ent)
	O.Eclairer(ent:GetPos() + Vector(0, 0, 40), 1, 0.05, {
		{ type = MATERIAL_LIGHT_POINT, color = Vector(1.5, 1.1, 0.65), pos = l, fiftyPercentDistance = 60, zeroPercentDistance = 170 },
	})
	m:DrawModel()
	O.FinEclairage()
	if EyePos():DistToSqr(l) < 1500 * 1500 then
		render.SetMaterial(LUEUR)
		render.DrawSprite(l, 18, 18, COULEUR_LUEUR)
	end
	if cible == LocalPlayer() then invite(ent) end
end


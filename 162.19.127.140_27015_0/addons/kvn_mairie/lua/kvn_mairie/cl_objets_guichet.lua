-- oink.industries
-- lua source: addons/kvn_mairie/lua/kvn_mairie/cl_objets_guichet.lua







local O = KvnMairie.Objets
local C = O.C
local V = KvnMairie.Modeles.Visuels

local G = {}
O.Guichet = G

local SEQUENCES = { "idle_all_01", "idle_all_02" }
local PORTEE_REGARD = 260

local function banquier(ent)
	local b = ent.kvnBanquier
	if IsValid(b) then return b end
	b = ClientsideModel(V.Banquier, RENDERGROUP_OPAQUE)
	if not IsValid(b) then return end
	b:SetNoDraw(true)
	b:SetSkin(0)
	ent.kvnBanquier = b
	ent.kvnSeq = 1
	ent.kvnDebutSeq = CurTime()
	ent.kvnYaw, ent.kvnPitch = 0, 0
	return b
end

local function clientProche(ent)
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

local function enseigne(ent, proche)
	local haut = ent:LocalToWorld(Vector(2, 0, 88))
	local ang = O.Angle3D2D(ent:GetForward())
	local W = 620
	cam.Start3D2D(haut, ang, 0.055)

		draw.RoundedBox(26, -W / 2, -70, W, 140, Color(10, 31, 38, 238))
		surface.SetDrawColor(34, 201, 190, 255)
		surface.DrawRect(-W / 2 + 26, 64, W - 52, 4)
		local mat = O.Materiau("guichet_logo", "logo", { ["$vertexalpha"] = 1, ["$vertexcolor"] = 1, ["$translucent"] = 1 }, "UnlitGeneric")
		surface.SetMaterial(mat)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(-W / 2 + 26, -52, 104, 104)

		local civil = KvnMairie.GuichetEtatCivil and KvnMairie.GuichetEtatCivil(ent)
		O.TexteEspace(civil and "MAIRIE DE KAVEN" or "BANQUE DE KAVEN", O.Police("gras", 22), -W / 2 + 150, -46, C.menthe, 3.5)
		draw.SimpleText(civil and "État civil" or "Guichet", O.Police("titre", 64), -W / 2 + 148, -18, C.craie)
	cam.End3D2D()
	if proche then
		local d = LocalPlayer():EyePos():Distance(ent:GetPos() + Vector(0, 0, 60))
		local a = math.Clamp((150 - d) / 40, 0, 1)
		if a > 0 then
			cam.Start3D2D(ent:LocalToWorld(Vector(2, 0, 80.5)), ang, 0.05)
				local txt = (KvnMairie.GuichetEtatCivil and KvnMairie.GuichetEtatCivil(ent)) and "Changer de nom ou de tenue" or "Déposer un sac"
				local f = O.Police("fort", 26)
				surface.SetFont(f)
				local tw = surface.GetTextSize(txt)
				local l = tw + 86
				draw.RoundedBox(22, -l / 2, -22, l, 44, Color(10, 31, 38, 220 * a))
				draw.RoundedBox(9, -l / 2 + 10, -15, 30, 30, Color(255, 209, 102, 255 * a))
				draw.SimpleText("E", O.Police("titre", 20), -l / 2 + 25, 0, Color(10, 31, 38, 255 * a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText(txt, f, -l / 2 + 52, 0, Color(244, 247, 243, 255 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			cam.End3D2D()
		end
	end
end

function G.Dessiner(ent)
	local b = banquier(ent)
	if not IsValid(b) then ent:DrawModel() return end

	local nom = SEQUENCES[ent.kvnSeq]
	local seq = b:LookupSequence(nom)
	if seq and seq >= 0 then
		if b:GetSequence() ~= seq then b:ResetSequence(seq) end
		local duree = math.max(b:SequenceDuration(seq), 1) * 1.35
		local c = (CurTime() - ent.kvnDebutSeq) / duree
		if c >= 1 then
			ent.kvnDebutSeq = CurTime()
			ent.kvnSeq = ent.kvnSeq % #SEQUENCES + 1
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
		ty = math.sin(CurTime() * 0.23) * 12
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
	if EyePos():DistToSqr(ent:GetPos()) < 900 * 900 then enseigne(ent, cible == LocalPlayer()) end
end


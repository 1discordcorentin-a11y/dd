-- oink.industries
-- lua source: addons/kvn_pnj/lua/kvn_pnj/cl_rendu.lua






local C = KvnPnj.Config
local R = {}
KvnPnj.Rendu = R

local SEQUENCES = { "idle_all_01", "idle_all_02" }
local SECOURS = { "idle_subtle", "idle_passive", "idle" }
local PORTEE_REGARD = 260
local PORTEE_ETIQUETTE, PORTEE_ETIQUETTE_PLEINE = 380, 320
local ECHELLE_ETIQUETTE = 0.05

local ENCRE = Color(10, 31, 38, 215)
local CRAIE = Color(244, 247, 243)
local LAGON = Color(127, 232, 220)
local ALERTE = Color(240, 106, 90)



local ouvert = { hopital = true, armurier = true, coffre = true, kevlar = true }
local LIGNES = {
	hopital = { oui = "E · soins à " .. KvnPnj.Prix(C.PrixSoin), non = "Fermé : un médecin est en ville" },
	armurier = { oui = "E · armes, 25 % plus cher", non = "Fermé : un vendeur d'armes est en ville" },
	coffre = { oui = "E · ton coffre personnel", non = "E · ton coffre personnel" },
	kevlar = { oui = "E · recharge ton kevlar de la boutique", non = "E · recharge ton kevlar de la boutique" },
}
timer.Create("kvn_pnj_etiquettes", 1, 0, function()
	local moi = LocalPlayer()
	if not IsValid(moi) then return end
	ouvert.hopital = KvnPnj.NombreMedecins(moi) == 0
	ouvert.armurier = KvnPnj.Vendeurs() == 0
end)

surface.CreateFont("KvnPnj.EtiqNom", { font = "Kaven Titre", size = 50, weight = 400, antialias = true, extended = true })
surface.CreateFont("KvnPnj.EtiqEtat", { font = "Kaven Texte Fort", size = 38, weight = 400, antialias = true, extended = true })

local function modeleValide(m)
	return isstring(m) and m ~= "" and util.IsValidModel(m) and not string.find(string.lower(m), "error", 1, true)
end

local function modeleDe(ent)
	local m = ent:GetModel()
	if modeleValide(m) then return m end
	local g = C.Genres[ent.KvnPnjGenre]
	for _, x in ipairs(g and g.modeles or {}) do
		if modeleValide(x) then return x end
	end
	return "models/player/kleiner.mdl"
end

local function perso(ent)
	local m = modeleDe(ent)
	local b = ent.kvnPerso
	if IsValid(b) and ent.kvnPersoModele == m then return b end
	if IsValid(b) then b:Remove() end
	b = ClientsideModel(m, RENDERGROUP_OPAQUE)
	if not IsValid(b) then return nil end
	b:SetNoDraw(true)
	ent.kvnPerso, ent.kvnPersoModele = b, m
	ent.kvnSeq, ent.kvnDebut = 1, CurTime() - math.Rand(0, 3)
	ent.kvnYaw, ent.kvnPitch = 0, 0
	local seqs = {}
	for _, nom in ipairs(SEQUENCES) do
		local s = b:LookupSequence(nom)
		if s and s >= 0 then seqs[#seqs + 1] = s end
	end
	if #seqs == 0 then
		for _, nom in ipairs(SECOURS) do
			local s = b:LookupSequence(nom)
			if s and s >= 0 then
				seqs[1] = s
				break
			end
		end
	end
	ent.kvnSeqs = seqs
	return b
end

function R.Retirer(ent)
	if IsValid(ent.kvnPerso) then ent.kvnPerso:Remove() end
	ent.kvnPerso = nil
end


local function clientProcheCalcul(ent)
	local meilleur, dm
	local tete = ent:GetPos() + Vector(0, 0, 64)
	for _, p in ipairs(player.GetAll()) do
		if p:Alive() and not p:GetNoDraw() then
			local d = p:EyePos():DistToSqr(tete)
			if d < PORTEE_REGARD * PORTEE_REGARD and (not dm or d < dm)
				and (p:GetPos() - ent:GetPos()):GetNormalized():Dot(ent:GetForward()) > -0.2 then
				meilleur, dm = p, d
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

local function etiquette(ent, b)
	local genre = ent.KvnPnjGenre
	local g, lignes = C.Genres[genre], LIGNES[genre]
	if not (g and lignes) then return end
	local d = EyePos():Distance(ent:GetPos() + Vector(0, 0, 60))
	local a = math.Clamp((PORTEE_ETIQUETTE - d) / (PORTEE_ETIQUETTE - PORTEE_ETIQUETTE_PLEINE), 0, 1)
	if a <= 0 then return end
	local haut = ent:GetPos() + Vector(0, 0, 84)
	local tete = b:LookupBone("ValveBiped.Bip01_Head1")
	local p = tete and b:GetBonePosition(tete)
	if p then haut.z = p.z + 18 end
	local estOuvert = ouvert[genre]
	local etat = estOuvert and lignes.oui or lignes.non
	surface.SetFont("KvnPnj.EtiqNom")
	local ln = surface.GetTextSize(g.nom)
	surface.SetFont("KvnPnj.EtiqEtat")
	local le = surface.GetTextSize(etat)
	local l = math.max(ln, le) + 64
	cam.Start3D2D(haut, Angle(0, EyeAngles().y - 90, 90), ECHELLE_ETIQUETTE)
		surface.SetAlphaMultiplier(a)
		draw.RoundedBox(26, -l / 2, -58, l, 116, ENCRE)
		draw.SimpleText(g.nom, "KvnPnj.EtiqNom", 0, -20, CRAIE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(etat, "KvnPnj.EtiqEtat", 0, 26, estOuvert and LAGON or ALERTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		surface.SetAlphaMultiplier(1)
	cam.End3D2D()
end

function R.Dessiner(ent)
	local b = perso(ent)
	if not IsValid(b) then
		ent:DrawModel()
		return
	end

	local seqs = ent.kvnSeqs
	local seq = seqs[ent.kvnSeq] or seqs[1]
	if seq then
		if b:GetSequence() ~= seq then b:ResetSequence(seq) end
		local duree = math.max(b:SequenceDuration(seq), 1) * 1.35
		local c = (CurTime() - ent.kvnDebut) / duree
		if c >= 1 then
			ent.kvnDebut = CurTime()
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
		local a = (ent:WorldToLocal(cible:EyePos()) - Vector(0, 0, 64)):Angle()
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
	if EyePos():DistToSqr(ent:GetPos()) < PORTEE_ETIQUETTE * PORTEE_ETIQUETTE then etiquette(ent, b) end
	if not ent.kvnBornes then
		ent.kvnBornes = true
		ent:SetRenderBounds(Vector(-24, -24, 0), Vector(24, 24, 96))
	end
end


-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/87-terminal.lua












local T = KAVEN.Terminal
local N = KAVEN.Net
local C = KAVEN.Charte



N.Recevoir("kvn.terminal.pnj", function(d)
	if d.genre == "boutique" then
		if KAVEN.Boutique and KAVEN.Boutique.Ouvrir then KAVEN.Boutique.Ouvrir({}, "pnj_terminal") end
	elseif d.genre == "recompenses" then
		if KvnRec and KvnRec.Menu and KvnRec.Menu.Ouvrir then KvnRec.Menu.Ouvrir() end
	elseif d.genre == "reglement" then
		if T.OuvrirReglement then T.OuvrirReglement() end
	end
end)



local function polices()
	surface.CreateFont("KvnTerm.EtiqNom", { font = "Kaven Titre", size = 50, weight = 400, antialias = true, extended = true })
	surface.CreateFont("KvnTerm.EtiqLigne", { font = "Kaven Texte Fort", size = 34, weight = 400, antialias = true, extended = true })
	surface.CreateFont("KvnTerm.Compteur", { font = "Kaven Titre", size = 96, weight = 400, antialias = true, extended = true })
	surface.CreateFont("KvnTerm.CompteurMot", { font = "Kaven Texte Moyen", size = 40, weight = 400, antialias = true, extended = true })
end
polices()

hook.Add("Kaven_PolicesRefaites", "kaven_terminal", function() polices() end)

local ENCRE = Color(10, 31, 38, 215)
local LISERE = Color(127, 232, 220, 60)



local SEQUENCES = { "idle_all_01", "idle_all_02" }
local SECOURS = { "idle_subtle", "idle_passive", "idle" }
local PORTEE_REGARD = 260
local PORTEE_ETIQUETTE, PORTEE_PLEINE = 380, 320
local ECHELLE = 0.05

local function modeleValide(m)
	return isstring(m) and m ~= "" and util.IsValidModel(m) and not string.find(string.lower(m), "error", 1, true)
end

local function modeleDe(ent)
	local m = ent:GetModel()
	if modeleValide(m) then return m end
	local g = T.Pnj[ent:GetNW2String("genre")]
	for _, x in ipairs(g and g.modeles or {}) do
		if modeleValide(x) then return x end
	end
	return "models/player/group01/male_07.mdl"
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
			if s and s >= 0 then seqs[1] = s break end
		end
	end
	ent.kvnSeqs = seqs
	return b
end

function T.RetirerPnj(ent)
	if IsValid(ent.kvnPerso) then ent.kvnPerso:Remove() end
	ent.kvnPerso = nil
end

local function clientProcheCalcul(ent)
	local meilleur, dm
	local tete = ent:GetPos() + Vector(0, 0, 64)
	for _, p in ipairs(player.GetAll()) do

		if p:Alive() and not p:GetNoDraw() and p:GetMoveType() ~= MOVETYPE_NOCLIP and p:GetColor().a > 0 and not (p.sam_get_nwvar and p:sam_get_nwvar("cloaked") == true) then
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
	local g = T.Pnj[ent:GetNW2String("genre")]
	if not g then return end
	local d = EyePos():Distance(ent:GetPos() + Vector(0, 0, 60))
	local a = math.Clamp((PORTEE_ETIQUETTE - d) / (PORTEE_ETIQUETTE - PORTEE_PLEINE), 0, 1)
	if a <= 0 then return end
	local haut = ent:GetPos() + Vector(0, 0, 84)
	local tete = b:LookupBone("ValveBiped.Bip01_Head1")
	local p = tete and b:GetBonePosition(tete)
	if p then haut.z = p.z + 18 end
	surface.SetFont("KvnTerm.EtiqNom")
	local ln = surface.GetTextSize(g.nom)
	surface.SetFont("KvnTerm.EtiqLigne")
	local ll = surface.GetTextSize(g.ligne)
	local l = math.max(ln, ll) + 72
	cam.Start3D2D(haut, Angle(0, EyeAngles().y - 90, 90), ECHELLE)
		surface.SetAlphaMultiplier(a)
		draw.RoundedBox(28, -l / 2, -60, l, 120, ENCRE)
		draw.RoundedBox(1, -l / 2 + 28, -60, l - 56, 2, LISERE)
		draw.SimpleText(g.nom, "KvnTerm.EtiqNom", 0, -20, C.Craie, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(g.ligne, "KvnTerm.EtiqLigne", 0, 28, C.TurquoiseClair, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		surface.SetAlphaMultiplier(1)
	cam.End3D2D()
end

function T.DessinerPnj(ent)
	local b = perso(ent)
	if not IsValid(b) then ent:DrawModel() return end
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
		local an = (ent:WorldToLocal(cible:EyePos()) - Vector(0, 0, 64)):Angle()
		ty = math.Clamp(math.NormalizeAngle(an.y), -60, 60)
		tp = math.Clamp(math.NormalizeAngle(an.p), -30, 30)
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



local nombres = { mairie = 0, riche = 0, indus = 0, port = 0 }
local recu = false
N.Recevoir("kvn.terminal.quartiers", function(d)
	for _, nom in ipairs(T.Ordre) do nombres[nom] = math.max(0, math.floor(tonumber(d[nom]) or 0)) end
	recu = true
end)

local PORTEE_COMPTEUR = 1800
local textes = {}
local vus = {}

hook.Add("PostDrawTranslucentRenderables", "kaven_terminal_compteurs", function(profondeur, ciel)
	if profondeur or ciel or not recu or not T.Present() then return end
	local oeil = EyePos()
	if not T.DansTerminal(oeil) then return end
	local d = T.Donnees()
	for _, nom in ipairs(T.Ordre) do
		local po = d.portails[nom]
		local cpt = po and po.compteur
		if cpt and oeil:DistToSqr(cpt.pos) < PORTEE_COMPTEUR * PORTEE_COMPTEUR then
			local n = nombres[nom]
			if vus[nom] ~= n then
				vus[nom] = n
				textes[nom] = n > 1 and "joueurs en ce moment" or "joueur en ce moment"
			end
			local couleur = T.Couleurs[nom] or C.Turquoise



			surface.SetFont("KvnTerm.Compteur")
			local ln, hn = surface.GetTextSize(tostring(n))
			surface.SetFont("KvnTerm.CompteurMot")
			local lm, hmot = surface.GetTextSize(textes[nom])
			local lp = math.max(ln, lm) + 90
			cam.Start3D2D(cpt.pos, Angle(0, cpt.lacet + 90, 90), 0.32)
				draw.RoundedBox(40, -lp / 2, -hn - 18, lp, hn + hmot + 44, ENCRE)
				draw.SimpleText(tostring(n), "KvnTerm.Compteur", 0, 0, couleur, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
				draw.SimpleText(textes[nom], "KvnTerm.CompteurMot", 0, 8, C.CraieFaible, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
			cam.End3D2D()
		end
	end
end)


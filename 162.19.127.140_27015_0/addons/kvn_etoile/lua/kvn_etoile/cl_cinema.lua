-- oink.industries
-- lua source: addons/kvn_etoile/lua/kvn_etoile/cl_cinema.lua











local E = KvnEtoile
local C = E.Config
local T = E.T
local L = E.Lieux
local D = E.D

local scene = nil

local function enScene() return scene ~= nil and CurTime() < scene.debut + scene.duree end

hook.Add("HUDShouldDraw", "KvnEtoile_Scene", function(nom)
	if enScene() and nom ~= "CHudGMod" then return false end
end)


hook.Add("PreDrawViewModel", "KvnEtoile_Scene", function()
	if enScene() then return true end
end)



hook.Add("KavenCacherRecherche", "KvnEtoile", function()
	if enScene() then return true end
	if E.Etat.phase == "casse" and E.MonRole and E.MonRole() == "braqueur" then return true end
end)



local function bandes(f)
	local h = math.floor(ScrH() * 0.11 * math.Clamp(f, 0, 1))
	surface.SetDrawColor(0, 0, 0, 255)
	surface.DrawRect(0, 0, ScrW(), h)
	surface.DrawRect(0, ScrH() - h, ScrW(), h)
	return h
end



local fige = Material("pp/colour")

E.SurMoment.intro = function(t)




	if not E.MonRole() then return end
	E.Son("sirene")
	if E.MonRole() ~= "braqueur" then return end
	local membres = {}
	for _, m in ipairs(t.equipe or {}) do membres[#membres + 1] = m end
	scene = { genre = "intro", debut = CurTime(), duree = t.duree or C.Alerte, membres = membres, nomEquipe = t.nomEquipe }
	E.Musique("alerte")
end


local function joueurDe(nom)
	for _, m in ipairs(E.Etat.equipe or {}) do
		if m.nom == nom then
			local p = Entity(m.e or 0)
			if IsValid(p) and p:IsPlayer() then return p end
		end
	end
	return nil
end

local function introCourant()
	local n = #scene.membres
	if n == 0 then return nil, 0 end
	local part = scene.duree / n
	local i = math.min(n, math.floor((CurTime() - scene.debut) / part) + 1)

	if scene.dernierFige ~= i then
		scene.dernierFige = i
		E.Son("fige")
	end
	return scene.membres[i], (CurTime() - scene.debut - (i - 1) * part) / part, i
end

hook.Add("CalcView", "KvnEtoile_Scene", function(ply, origine, angles, fov)
	if not enScene() then return end
	if scene.genre == "intro" then
		local m = introCourant()
		local p = m and joueurDe(m.nom)
		if not IsValid(p) then return end
		local tete = p:LookupBone("ValveBiped.Bip01_Head1")
		local centre = tete and p:GetBonePosition(tete) or (p:GetPos() + Vector(0, 0, 64))
		local face = p:GetAngles().y




		local cam, mieux = nil, -1
		for _, haut in ipairs({ 4, 30 }) do
			for _, ecart in ipairs({ 0, 40, -40, 80, -80, 120, -120, 160, -160 }) do
				local y = face + ecart
				local cible = centre + Angle(0, y, 0):Forward() * 62 + Angle(0, y + 90, 0):Forward() * 18 + Vector(0, 0, haut)
				local tr = util.TraceHull({ start = centre, endpos = cible, filter = p, mask = MASK_SOLID,
					mins = Vector(-5, -5, -5), maxs = Vector(5, 5, 5) })

				local note = tr.Fraction - math.abs(ecart) / 2000
				if note > mieux then cam, mieux = tr.HitPos, note end
				if tr.Fraction >= 0.99 then break end
			end
			if mieux >= 0.9 then break end
		end
		return { origin = cam, angles = (centre - cam):Angle(), fov = 48, drawviewer = true }
	elseif scene.genre == "vol" then
		local pos, ang = E.PositionHelico()


		if not pos then return scene.derniereVue end
		local f = (CurTime() - scene.debut) / scene.duree
		local cote = Angle(0, ang.y - 120 + f * 40, 0):Forward()
		local voulu = pos + cote * 420 + Vector(0, 0, 120 - f * 40)
		local tr = util.TraceHull({ start = pos + Vector(0, 0, 40), endpos = voulu, mask = MASK_SOLID_BRUSHONLY,
			mins = Vector(-8, -8, -8), maxs = Vector(8, 8, 8) })
		local cam = tr.HitPos
		scene.derniereVue = { origin = cam, angles = (pos + Vector(0, 0, 40) - cam):Angle(), fov = 70, drawviewer = false }
		return scene.derniereVue
	end
end)


E.CoupeVol = 0.5
hook.Add("RenderScreenspaceEffects", "KvnEtoile_Vol", function()
	if not enScene() or scene.genre ~= "vol" then return end
	local t = CurTime() - scene.debut
	local f = t / (scene.vol or C.Vol)
	local noir = 0
	if L.helico and L.helico.descente then noir = math.Clamp(1 - math.abs(f - E.CoupeVol) / 0.07, 0, 1) end
	noir = math.max(noir, math.Clamp((t - (scene.vol or C.Vol) + 0.6) / 0.6, 0, 1))
	if noir <= 0 then return end
	DrawColorModify({
		["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
		["$pp_colour_brightness"] = -noir, ["$pp_colour_contrast"] = 1 - noir, ["$pp_colour_colour"] = 1,
		["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
	})
end)

hook.Add("RenderScreenspaceEffects", "KvnEtoile_Scene", function()
	if not enScene() or scene.genre ~= "intro" then return end
	local _, f = introCourant()

	local flash = math.max(0, 1 - (f or 1) * 6)
	DrawColorModify({
		["$pp_colour_addr"] = 0.04 * flash, ["$pp_colour_addg"] = 0.04 * flash, ["$pp_colour_addb"] = 0.04 * flash,
		["$pp_colour_brightness"] = 0.02 + flash * 0.12,
		["$pp_colour_contrast"] = 1.25, ["$pp_colour_colour"] = 0.15,
		["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
	})
end)

local function carteBraqueur(m, f)
	local w, h = ScrW(), ScrH()
	local c = D.CouleurMasque(m.masque)
	local entree = math.Clamp(f * 5, 0, 1)
	local x = D.S(120) - (1 - entree) * D.S(400)
	local y = h * 0.62

	draw.NoTexture()
	surface.SetDrawColor(D.Encre)
	surface.DrawPoly({ { x = x - D.S(30) + D.S(8), y = y + D.S(8) }, { x = x + D.S(720) + D.S(8), y = y + D.S(8) },
		{ x = x + D.S(680) + D.S(8), y = y + D.S(150) + D.S(8) }, { x = x - D.S(70) + D.S(8), y = y + D.S(150) + D.S(8) } })
	surface.SetDrawColor(c)
	surface.DrawPoly({ { x = x - D.S(30), y = y }, { x = x + D.S(720), y = y }, { x = x + D.S(680), y = y + D.S(150) },
		{ x = x - D.S(70), y = y + D.S(150) } })
	local masque = E.Config.Masques[m.masque or 0]
	D.Texte(string.upper(m.nom or "?"), D.Police("titre", 64), x, y + D.S(6), D.Blanc, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, D.S(5))
	D.Texte((masque and masque.nom or "") .. "  ·  " .. (m.gang or ""), D.Police("fort", 26), x + D.S(4), y + D.S(96),
		D.Encre, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 0)
end



local banniere = nil
E.SurMoment.alerte = function(t)
	if not E.MonRole() then return end
	banniere = { titre = t.titre, sous = t.sous, a = CurTime(), duree = 7 }
	if E.MonRole() ~= "braqueur" then E.Son("alerte_ville") end
end

local function dessinerBanniere()
	if not banniere then return end
	local f = (CurTime() - banniere.a) / banniere.duree
	if f >= 1 then banniere = nil return end
	local entree = math.Clamp(f * 8, 0, 1)
	local sortie = math.Clamp((1 - f) * 8, 0, 1)
	local a = 255 * math.min(entree, sortie)
	local w = D.S(620)
	local h = D.S(96)
	local x = ScrW() / 2 - w / 2
	local y = D.S(150) - (1 - entree) * D.S(30)
	draw.RoundedBox(D.S(14), x + D.S(5), y + D.S(5), w, h, Color(7, 17, 27, a))
	draw.RoundedBox(D.S(14), x, y, w, h, Color(D.RougeSombre.r, D.RougeSombre.g, D.RougeSombre.b, a))
	draw.RoundedBoxEx(D.S(14), x, y, w, D.S(8), Color(D.Rouge.r, D.Rouge.g, D.Rouge.b, a), true, true, false, false)
	D.Texte(banniere.titre, D.Police("titre", 38), ScrW() / 2, y + D.S(16), Color(255, 255, 255, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	draw.SimpleText(banniere.sous, D.Police("fort", 20), ScrW() / 2, y + h - D.S(14), Color(255, 220, 220, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
end



local cabine = nil
E.SurMoment.cabine = function(t)
	cabine = { sens = t.sens, a = CurTime(), duree = t.duree or C.Ascenseur }
	E.Son("cabine")
	util.ScreenShake(LocalPlayer():GetPos(), 1.2, 8, cabine.duree, 200)
	timer.Simple(cabine.duree - 0.4, function() E.Son("ding") end)
end

local function dessinerCabine()
	if not cabine then return end
	local f = (CurTime() - cabine.a) / cabine.duree
	if f >= 1 then cabine = nil return end
	local etages = cabine.sens == "bas" and { "0", "-1", "-2", "-3" } or { "-3", "-2", "-1", "0" }
	local i = math.min(#etages, math.floor(f * #etages) + 1)
	local w, h = D.S(200), D.S(150)
	local x, y = ScrW() / 2 - w / 2, D.S(60)
	D.Panneau(x, y, w, h, D.Or)
	D.Texte(cabine.sens == "bas" and "▼" or "▲", D.Police("titre", 22), ScrW() / 2, y + D.S(16), D.Or, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, D.S(2))
	D.Texte(etages[i], D.Police("titre", 72), ScrW() / 2, y + h - D.S(10), D.Blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, D.S(4))
end



E.SurMoment.assaut = function(t)
	local pos = t.pos and Vector(t.pos.x, t.pos.y, t.pos.z) or L.casino.centre
	E.Son("explosion", pos, 140, 1, 90)
	local moi = LocalPlayer()

	if E.MonRole() or moi:GetPos():DistToSqr(pos) < 2500 * 2500 then util.ScreenShake(moi:GetPos(), 8, 60, 1.6, 300) end
	if E.MonRole() then banniere = { titre = "ASSAUT !", sous = "La police entre dans le casino.", a = CurTime(), duree = 4 } end
	if E.MonRole() == "braqueur" then E.Musique("fuite") end
end

E.SurMoment.caisse = function()
	E.Son("caisse", L.casino.porte_caisse, 85)
end

E.SurMoment.porte = function()
	E.Son("porte_toit")
end

E.SurMoment.approche = function()
	E.Son("carte")
	chat.AddText(D.Or, "[Le Cerveau] ", D.Blanc, "Masques en place. Entrez dans le casino, je m'occupe du reste.")
end

E.SurMoment.abord = function()
	E.Son("porte_toit")
end

E.SurMoment.rendu = function(t)
	chat.AddText(D.Bleu, "[Police] ", D.Blanc, (t.qui or "?") .. " se rend.")
end

E.SurMoment.saisie = function(t)
	E.Son("carte")
	chat.AddText(D.Bleu, "[Police] ", D.Blanc, (t.qui or "?") .. " saisit un sac : " .. E.Argent(t.valeur) .. ".")
end

E.SurMoment.helico = function(t)
	if t.etat ~= "approche" then return end
	local role = E.MonRole()
	if role == "braqueur" then
		chat.AddText(D.Or, "[Le Cerveau] ", D.Blanc, "L'hélico arrive. Montez sur le toit !")
	elseif role == "police" then


		chat.AddText(D.Bleu, "[Gendarmerie] ", D.Blanc, "Un hélico arrive sur le toit du casino ! On y monte par l'escalier de secours, à côté du coffre.")
	end
end



local helico, rotor, queue, souffle, sonHelico = nil, nil, nil, nil, nil

local function catmull(p0, p1, p2, p3, t)
	local t2, t3 = t * t, t * t * t
	return 0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t2 + (-p0 + 3 * p1 - 3 * p2 + p3) * t3)
end

local function surChemin(points, f)
	local n = #points
	if n == 0 then return nil end
	if n == 1 then return points[1] end
	f = math.Clamp(f, 0, 1)
	local s = f * (n - 1)
	local i = math.min(n - 1, math.floor(s) + 1)
	local t = s - (i - 1)
	local p0 = points[math.max(1, i - 1)]
	local p1, p2 = points[i], points[i + 1]
	local p3 = points[math.min(n, i + 2)]
	return catmull(p0, p1, p2, p3, t)
end


function E.PositionHelico()
	local h = E.Etat.helico or {}
	local H = L.helico or {}
	local aire = L.toit and L.toit.aire
	if not aire or not h.a then return nil end
	local t = CurTime() - h.a

	local m = E.Modele("helico")
	local rep = m and C.HelicoReperes and C.HelicoReperes[m]
	local hauteur = rep and rep.hauteur * (rep.echelle or 1) or (m and string.find(m, "kaven", 1, true) and 0 or 90)
	local ici = aire.pos + Vector(0, 0, hauteur)
	if h.etat == "approche" then
		local f = 1 - (1 - math.Clamp(t / C.HelicoApproche, 0, 1)) ^ 2
		local pts = table.Copy(H.approche or {})
		if #pts > 0 then pts[#pts] = ici end
		local p = surChemin(pts, f)
		local p2 = surChemin(pts, math.min(1, f + 0.02))
		local dir = (p2 - p)
		local ang = dir:LengthSqr() > 1 and Angle(math.Clamp(dir:Length() * 0.3, 0, 14), dir:Angle().y, 0) or aire.ang
		return p, ang
	elseif h.etat == "pose" then
		return ici + Vector(0, 0, math.sin(CurTime() * 1.3) * 3), aire.ang
	elseif h.etat == "depart" then
		if t > C.Vol then return nil end
		local f = math.Clamp(t / C.Vol, 0, 1)



		local pts, g, dernier
		if H.descente and f >= E.CoupeVol then
			pts = table.Copy(H.descente)
			g = 1 - (1 - (f - E.CoupeVol) / (1 - E.CoupeVol)) ^ 2
			dernier = true
		else
			pts = table.Copy(H.depart or {})
			if #pts > 0 then pts[1] = ici end
			g = (H.descente and f / E.CoupeVol or f) ^ 1.6
		end
		local p = surChemin(pts, g)
		local p2 = surChemin(pts, math.min(1, g + 0.02))
		local dir = p2 - p
		local penche = dernier and 8 or 18
		local ang = dir:LengthSqr() > 1 and Angle(math.Clamp(dir:Length() * 0.3, 0, penche), dir:Angle().y, 0) or aire.ang
		if dernier and dir:Length2DSqr() < 4 then ang = Angle(0, (L.planque and L.planque.ang or aire.ang).y, 0) end
		return p, ang
	end
	return nil
end

local function arreterHelico()
	if IsValid(helico) then helico:Remove() end
	if IsValid(rotor) then rotor:Remove() end
	if IsValid(queue) then queue:Remove() end
	if sonHelico then sonHelico:Stop() end
	helico, rotor, queue, sonHelico = nil, nil, nil, nil
	if souffle then souffle:Finish() souffle = nil end
end

hook.Add("Think", "KvnEtoile_Helico", function()
	local pos, ang = E.PositionHelico()
	if not pos then
		if helico then arreterHelico() end
		return
	end
	if not IsValid(helico) then
		local m = E.Modele("helico")
		if not m then return end
		helico = ClientsideModel(m, RENDERGROUP_OPAQUE)
		if not IsValid(helico) then return end
		local seq = helico:LookupSequence("idle")
		if seq and seq >= 0 then helico:ResetSequence(seq) end

		local rep = C.HelicoReperes and C.HelicoReperes[m]
		helico.KvnReperes = rep
		if rep and rep.couleur then helico:SetColor(rep.couleur) end
		if rep and rep.echelle then helico:SetModelScale(rep.echelle) end
		local r = rep and rep.rotor or E.Modele("helico_rotor")
		if r then rotor = ClientsideModel(r, rep and RENDERGROUP_TRANSLUCENT or RENDERGROUP_OPAQUE) end
		local q = rep and rep.queue or E.Modele("helico_queue")
		if q then queue = ClientsideModel(q, rep and RENDERGROUP_TRANSLUCENT or RENDERGROUP_OPAQUE) end
		if rep and rep.couleur then
			if IsValid(rotor) then rotor:SetColor(rep.couleur) end
			if IsValid(queue) then queue:SetColor(rep.couleur) end
		end
		if rep and rep.echelle then
			if IsValid(rotor) then rotor:SetModelScale(rep.echelle) end
			if IsValid(queue) then queue:SetModelScale(rep.echelle) end
		end
		local f = E.FichierSon("helico")
		if f then
			sonHelico = CreateSound(helico, f)
			sonHelico:SetSoundLevel(100)
			sonHelico:PlayEx(math.Clamp(E.VolumeSons() * 1.5, 0, 1), 100)
		end
	end
	helico:SetPos(pos)
	helico:SetAngles(ang)
	helico:FrameAdvance(FrameTime())

	local H = L.helico or {}
	local rep = helico.KvnReperes
	local k = rep and rep.echelle or 1
	if IsValid(rotor) then
		local p = LocalToWorld(rep and rep.posRotor * k or H.rotor or Vector(0, 0, 96), angle_zero, pos, ang)
		local a = Angle(ang.p, ang.y, ang.r)
		a:RotateAroundAxis(a:Up(), (CurTime() * 1400) % 360)
		rotor:SetPos(p)
		rotor:SetAngles(a)
	end
	if IsValid(queue) then
		local p = LocalToWorld(rep and rep.posQueue * k or H.queue or Vector(-260, 0, 80), angle_zero, pos, ang)
		local a = Angle(ang.p, ang.y, ang.r)
		a:RotateAroundAxis(a:Right(), (CurTime() * 2600) % 360)
		queue:SetPos(p)
		queue:SetAngles(a)
	end

	local moi = LocalPlayer()
	local d2 = moi:GetPos():DistToSqr(pos)
	if d2 < 700 * 700 and pos.z - moi:GetPos().z < 500 then
		util.ScreenShake(moi:GetPos(), 1.5 * (1 - math.sqrt(d2) / 700), 20, 0.2, 100)
		if not souffle then souffle = ParticleEmitter(pos) end
		if souffle and math.random() < 0.6 then
			local sol = util.TraceLine({ start = pos, endpos = pos - Vector(0, 0, 600), mask = MASK_SOLID_BRUSHONLY }).HitPos + Vector(0, 0, 4)
			local p = souffle:Add("particle/smokesprites_000" .. math.random(1, 9), sol + VectorRand() * 60)
			if p then
				local dir = VectorRand()
				dir.z = 0
				p:SetVelocity(dir:GetNormalized() * math.Rand(260, 480) + Vector(0, 0, 20))
				p:SetDieTime(1.4)
				p:SetStartAlpha(70)
				p:SetEndAlpha(0)
				p:SetStartSize(20)
				p:SetEndSize(90)
				p:SetColor(170, 160, 150)
				p:SetAirResistance(60)
			end
		end
	elseif souffle then
		souffle:Finish()
		souffle = nil
	end
end)



E.SurMoment.vol = function(t)

	scene = { genre = "vol", debut = CurTime(), duree = (t.duree or C.Vol) + 1, vol = t.duree or C.Vol }
	E.Musique("victoire")
end

local arrivee = nil
E.SurMoment.arrivee = function(t)
	arrivee = { part = t.part or 0, total = t.total or 0, a = CurTime() }
	E.Son("victoire")
end

local function dessinerArrivee()
	if not arrivee then return end
	local f = (CurTime() - arrivee.a) / 6
	if f >= 1 then arrivee = nil return end
	local a = 255 * math.min(1, (1 - f) * 5)
	local cx, cy = ScrW() / 2, ScrH() * 0.4
	local w, h = D.S(520), D.S(170)
	D.Panneau(cx - w / 2, cy - h / 2, w, h, D.Or, a)
	D.Texte("TA PART", D.Police("titre", 22), cx, cy - h / 2 + D.S(18), Color(255, 255, 255, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, D.S(2))
	D.Texte("+" .. E.Argent(arrivee.part), D.Police("titre", 64), cx, cy + D.S(10), Color(D.Or.r, D.Or.g, D.Or.b, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, D.S(4))
	draw.SimpleText("Butin total : " .. E.Argent(arrivee.total) .. ". Tu es recherché : fais-toi oublier.", D.Police("fort", 17),
		cx, cy + h / 2 - D.S(16), Color(220, 230, 230, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
end



local une = nil
E.SurMoment.une = function(t)
	local moi = LocalPlayer()
	local implique = false
	for _, n in ipairs(t.noms or {}) do if n.sid == moi:SteamID64() then implique = true end end
	for _, n in ipairs(t.police or {}) do if n == moi:Nick() then implique = true end end
	if not implique and not E.MonRole() then return end
	une = { t = t, a = CurTime(), grande = false, duree = implique and 9 or 8 }
	E.Son("carte")
	if implique and not t.reussi then
		local police = E.MonRole() == "police"
		E.Son(police and "victoire" or "echec")
		E.Musique(police and "victoire" or "echec")
	end
	timer.Simple(t.reussi and 2 or 16, function() if not enScene() then E.Musique(nil) end end)
end

local papier = Color(238, 232, 214)
local function dessinerUne()
	if not une then return end
	local f = (CurTime() - une.a) / une.duree
	if f >= 1 then une = nil return end
	local t = une.t
	local entree = math.Clamp(f * 7, 0, 1)
	local sortie = math.Clamp((1 - f) * 7, 0, 1)
	local a = 255 * math.min(entree, sortie)
	local w = une.grande and D.S(640) or D.S(380)
	local h = une.grande and D.S(400) or D.S(230)
	local x = une.grande and (ScrW() / 2 - w / 2) or (ScrW() - w - D.S(24))
	local y = une.grande and (ScrH() * 0.18) or D.S(120)
	y = y + (1 - entree) * D.S(40)
	local k = une.grande and 1 or 0.6
	draw.RoundedBox(D.S(6), x + D.S(6), y + D.S(6), w, h, Color(7, 17, 27, a))
	draw.RoundedBox(D.S(6), x, y, w, h, Color(papier.r, papier.g, papier.b, a))
	local encre = Color(24, 24, 28, a)
	draw.SimpleText("LE JOURNAL DE LA VILLE", D.Police("titre", math.floor(26 * k)), x + w / 2, y + D.S(14 * k), encre, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	surface.SetDrawColor(encre)
	surface.DrawRect(x + D.S(20 * k), y + D.S(52 * k), w - D.S(40 * k), math.max(1, D.S(3 * k)))
	local titre = t.reussi and "ILS ONT DÉCROCHÉ L'ÉTOILE" or "CASSE RATÉ À L'ÉTOILE"
	draw.SimpleText(titre, D.Police("titre", math.floor(40 * k)), x + w / 2, y + D.S(64 * k), t.reussi and Color(170, 30, 30, a) or Color(30, 70, 150, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	local min, sec = math.floor((t.duree or 0) / 60), (t.duree or 0) % 60
	local sous = t.reussi and (E.Argent(t.montant) .. " envolés en " .. min .. " min " .. string.format("%02d", sec))
		or "La gendarmerie a tenu. Le butin est rentré au coffre."
	draw.SimpleText(sous, D.Police("fort", math.floor(22 * k)), x + w / 2, y + D.S(118 * k), encre, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

	local liste = {}
	if t.reussi then
		for _, n in ipairs(t.noms or {}) do if n.abord then liste[#liste + 1] = { n.nom, D.CouleurMasque(n.masque) } end end
	else
		for _, n in ipairs(t.police or {}) do liste[#liste + 1] = { n, D.Bleu } end
	end
	local ly = y + D.S(160 * k)
	for i, n in ipairs(liste) do
		if i > (une.grande and 8 or 4) then break end
		local col = (i - 1) % 2
		local lig = math.floor((i - 1) / 2)
		local lx = x + D.S(40 * k) + col * (w / 2 - D.S(20 * k))
		local yy = ly + lig * D.S(40 * k)
		draw.RoundedBox(D.S(8 * k), lx, yy + D.S(4 * k), D.S(16 * k), D.S(16 * k), Color(n[2].r, n[2].g, n[2].b, a))
		draw.SimpleText(n[1], D.Police("fort", math.floor(22 * k)), lx + D.S(26 * k), yy, encre)
	end
end



hook.Add("HUDPaint", "KvnEtoile_Cinema", function()
	if (E.PageActive and E.PageActive()) then
		E.HUDCache = enScene()
		if not E.HUDCache and scene then scene = nil end
		banniere, cabine, arrivee, une = nil, nil, nil, nil
		return
	end
	if enScene() then
		E.HUDCache = true
		local f = (CurTime() - scene.debut) / scene.duree
		local hb = bandes(math.min(1, f * 6, (1 - f) * 6))
		if scene.genre == "intro" then
			local m, g = introCourant()
			if m then carteBraqueur(m, g) end
			D.Texte(T.titre, D.Police("titre", 28), ScrW() / 2, hb / 2, D.Or, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, D.S(3))
		elseif scene.genre == "vol" then
			D.Texte(T.titre, D.Police("titre", 54), ScrW() / 2, ScrH() - hb / 2, D.Or, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, D.S(4))
		end
	else
		if scene then scene = nil end
		E.HUDCache = false
	end
	dessinerBanniere()
	dessinerCabine()
	dessinerArrivee()
	dessinerUne()
end)


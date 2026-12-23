-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/domaines/boite/cl_club.lua















KvnEntreprises = KvnEntreprises or {}
local E = KvnEntreprises
local BT = E.Boite
local CM = E.Commandes
if not (BT and BT.cl) then return end
local C = E.Config
local CB = C.Boite
local LC = CB.lieux.club
local OP = BT.OP
local S = BT.cl
local K = BT.K
local A = BT.ANIMS
local floor, min, max, abs, Clamp, sin, cos = math.floor, math.min, math.max, math.abs, math.Clamp, math.sin, math.cos

local VOLUME = CreateClientConVar("kvn_ent_boite_musique", "0.6", true, false, "Volume de la musique du club (0 : coupée)", 0, 1)


if BT.clClub then
	for _, d in pairs(BT.clClub.decks or {}) do if IsValid(d.ch) then d.ch:Stop() end end
	for _, m in pairs(BT.clClub.decor or {}) do if IsValid(m) then m:Remove() end end
	for _, l in pairs(BT.clClub.pub or {}) do for _, m in pairs(l) do if IsValid(m) then m:Remove() end end end
end
timer.Remove("KvnEnt_BoiteClub")
hook.Remove("PostDrawTranslucentRenderables", "KvnEnt_BoiteLumieres")
hook.Remove("PostDrawOpaqueRenderables", "KvnEnt_BoiteDecor")
hook.Remove("PostPlayerDraw", "KvnEnt_BoiteEtincelle")
hook.Remove("EntityNetworkedVarChanged", "KvnEnt_BoiteEtincelle")
BT.clClub = { decks = {}, decor = {}, manquants = {}, actif = false, etincelles = {} }
local CC = BT.clClub

local function dansLeClub()
	local p = LocalPlayer()
	return IsValid(p) and BT.Dans(p:GetPos(), LC.boite)
end



local function arreterDeck(cle)
	local d = CC.decks[cle]
	if d and IsValid(d.ch) then d.ch:Stop() end
	CC.decks[cle] = nil
end


local function jouer(cle, n, debut, pos)
	local d = CC.decks[cle]
	if n == 0 then if d then arreterDeck(cle) end return end
	if d and d.n == n and abs(d.debut - debut) < 0.01 and d.casque == (pos == nil) then return end
	arreterDeck(cle)
	local p = BT.Piste(n)
	if not p or CC.manquants[n] then return end
	if not file.Exists(p.fichier, "GAME") then
		CC.manquants[n] = true
		MsgC(Color(255, 159, 67), "[Entreprises] musique du club absente : " .. p.fichier .. "\n")
		return
	end
	local nouveau = { n = n, debut = debut, casque = pos == nil }
	CC.decks[cle] = nouveau
	sound.PlayFile(p.fichier, pos and "3d noplay noblock" or "noplay noblock", function(ch)
		if not IsValid(ch) then CC.manquants[n] = true return end
		if CC.decks[cle] ~= nouveau then ch:Stop() return end
		nouveau.ch = ch
		if pos then
			ch:SetPos(pos)
			ch:Set3DFadeDistance(400, CC.materiel >= 1 and 2600 or 1800)
		end
		ch:EnableLooping(true)
		ch:SetVolume(0)
		ch:SetTime(BT.PosPiste(p, debut, CurTime()), true)
		ch:Play()
	end)
end

local CIBLE = {}

local function mixer(x, pos)
	local volume = VOLUME:GetFloat()
	if volume <= 0 then arreterDeck("A") arreterDeck("B") return end
	jouer("A", x.a or 0, x.debutA or 0, pos)
	jouer("B", x.b or 0, x.debutB or 0, pos)
	local f = Clamp((x.fondu or 0) / 8, 0, 1)
	CIBLE.A, CIBLE.B = cos(f * math.pi / 2), sin(f * math.pi / 2)
	for cle, d in pairs(CC.decks) do
		local ch = d.ch
		if IsValid(ch) then
			d.vol = (CIBLE[cle] or 0) * volume * (x.filtre and 0.45 or 1)
			ch:SetVolume(d.vol)
			ch:SetPlaybackRate(x.filtre and 1.02 or 1)

			if RealTime() > (d.cale or 0) then
				d.cale = RealTime() + 4
				local p = BT.Piste(d.n)
				local voulu = BT.PosPiste(p, d.debut, CurTime())
				local ecart = abs(ch:GetTime() - voulu)
				if ecart > 0.25 and ecart < p.duree - 0.25 and not ch:IsBlockStreamed() then ch:SetTime(voulu, true) end
			end
		end
	end
end



local LUEUR = Material("sprites/light_glow02_add")
local LASER = Material("sprites/physbeama")
local FUMEE = Material("particle/smokesprites_0001")
local CPOS, CPOS2 = Vector(), Vector()
local DEFAUT = { Color(255, 70, 160), Color(150, 110, 255), Color(80, 200, 255), Color(127, 232, 220), Color(255, 209, 102) }
local FUMEE_C = Color(200, 190, 230, 60)
local BLANC = Color(255, 255, 255)
local ETINCELLE = Color(255, 224, 160)
local SPOT = Color(255, 255, 255)
local HAUT = Vector(0, 0, 1)

local function palette(sono)
	local th = sono:GetTheme()
	local t = th > 0 and CB.soiree.themes[th]
	return t and t.couleurs or DEFAUT
end

local function lumieres(sono)
	local t = CurTime()
	local mat = sono:GetMateriel()
	local COUL = palette(sono)
	local p = BT.Piste(sono:GetFondu() >= 4 and sono:GetPisteB() or sono:GetPisteA())
	local debut = sono:GetFondu() >= 4 and sono:GetDebutB() or sono:GetDebutA()
	local beat = p and (BT.PosPiste(p, debut, t) % p.temps) / p.temps or 0


	render.SetMaterial(LUEUR)
	local b = LC.boule
	local zs = LC.piste.centre.z + 1.5
	local vif = 0.55 + 0.45 * (1 - beat) * (1 - beat)
	for i = 1, 18 do
		local r = 110 + (i % 4) * 70
		local a = t * 0.32 + i * 0.349 + (i % 4) * 0.9
		CPOS:SetUnpacked(b.x + cos(a) * r, b.y + sin(a) * r * 0.8, zs)
		local c = COUL[(i % #COUL) + 1]
		SPOT.r, SPOT.g, SPOT.b, SPOT.a = c.r, c.g, c.b, 255 * vif
		render.DrawQuadEasy(CPOS, HAUT, 18, 12, SPOT, a * 57.3)
	end
	CPOS:SetUnpacked(b.x, b.y, b.z)
	render.DrawSprite(CPOS, 60 + (1 - beat) * 40, 60 + (1 - beat) * 40, BLANC)
	local effet, age = sono:GetEffet(), t - sono:GetEffetT()
	local s = sono:GetPos()
	if effet == 1 and age < 3 then
		render.SetMaterial(LASER)
		for i = 1, 8 do
			local a = t * 2 + i * 0.785
			CPOS:SetUnpacked(s.x, s.y, s.z + 90)
			CPOS2:SetUnpacked(LC.piste.centre.x + cos(a) * 500, LC.piste.centre.y + sin(a) * 340, LC.piste.centre.z)
			render.DrawBeam(CPOS, CPOS2, 4, 0, 1, COUL[(i % #COUL) + 1])
		end
	elseif effet == 3 and age < 2.4 then
		render.SetMaterial(LUEUR)
		for i = 1, 4 do
			CPOS:SetUnpacked(LC.piste.centre.x + cos(t + i) * 300, LC.piste.centre.y + sin(t * 1.3 + i) * 200, LC.piste.centre.z + 4)
			render.DrawSprite(CPOS, 220, 220, COUL[(i - 1) % #COUL + 1])
		end
	end

	local drop = t - sono:GetDrop()
	if drop >= 0 and drop < 4 then
		render.SetMaterial(FUMEE)
		for i = 1, 6 do
			CPOS:SetUnpacked(s.x - 120 - i * 60, s.y + sin(i * 1.7) * 160, s.z + 20 + drop * 12)
			render.DrawSprite(CPOS, 180 + drop * 30, 140 + drop * 20, FUMEE_C)
		end
	end

	if mat >= 5 and drop >= 0 and drop < 3 then
		render.SetMaterial(LUEUR)
		for cote = -1, 1, 2 do
			for i = 1, 12 do
				local h = ((t * 6 + i * 0.3) % 1) * 120
				CPOS:SetUnpacked(s.x - 30, s.y + cote * 90 + sin(i * 2.3) * 8, s.z + h)
				render.DrawSprite(CPOS, 6, 6, COUL[#COUL])
			end
		end
	end
end




local function lumiereDynamique(sono)
	local t = CurTime()
	local effet, age = sono:GetEffet(), t - sono:GetEffetT()
	local drop = t - sono:GetDrop()
	local strobo = effet == 3 and age < 1.6 and (floor(age * 14) % 2 == 0)
	local flash = drop >= 0 and drop < 0.4
	local d = DynamicLight(sono:EntIndex())
	if not d then return end
	d.pos = LC.boule
	if strobo or flash then
		d.r, d.g, d.b, d.brightness, d.size = 255, 255, 255, 3, 1100
	else
		local pal = palette(sono)
		local p = BT.Piste(sono:GetFondu() >= 4 and sono:GetPisteB() or sono:GetPisteA())
		local debut = sono:GetFondu() >= 4 and sono:GetDebutB() or sono:GetDebutA()
		local pos = p and BT.PosPiste(p, debut, t) or t
		local temps = p and (pos % p.temps) / p.temps or 0.5
		local mesure = p and floor(pos / p.mesure) or floor(t * 0.5)
		local c = pal[(mesure % #pal) + 1]
		local coup = 1 - temps
		d.r, d.g, d.b, d.brightness, d.size = c.r, c.g, c.b, 0.7 + 0.9 * coup * coup, 900
	end
	d.decay = 2000
	d.dietime = t + 0.3
end





local TABLES = { LC.salons[1], LC.salons[2], LC.table_piste }
local DECOR_POS = {}
local FLUTE_DEC = { Vector(6, 9, 0), Vector(-6, 9, 0), Vector(6, -9, 0), Vector(-6, -9, 0) }

local function posTable(i)
	if DECOR_POS[i] then return DECOR_POS[i] end
	local t = TABLES[i]
	DECOR_POS[i] = Vector(t.centre.x, t.centre.y, t.table.pos.z + t.table.haut)
	return DECOR_POS[i]
end
BT.PosTable = posTable



local function dessinerTable(i)
	local p = posTable(i)
	CC.decor = CC.decor or {}
	local m = CC.decor[i]
	if not IsValid(m) then
		m = ClientsideModel(BT.Modele(C.Modeles.boite.seau), RENDERGROUP_OPAQUE)
		if not IsValid(m) then return end
		m:SetNoDraw(true)
		CC.decor[i] = m
	end
	if i == 3 then
		local t = CC.decor.table3
		if not IsValid(t) then
			t = ClientsideModel(BT.Modele(C.Modeles.boite.table_piste), RENDERGROUP_OPAQUE)
			if IsValid(t) then t:SetNoDraw(true) CC.decor.table3 = t end
		end
		if IsValid(t) then
			t:SetPos(TABLES[3].table.pos)
			t:SetupBones()
			t:DrawModel()
		end
	end
	m:SetPos(p)
	m:SetupBones()
	m:DrawModel()
	local lum = 0.95
	for _, d in ipairs(FLUTE_DEC) do
		CPOS:SetUnpacked(p.x + d.x, p.y + d.y, p.z)
		BT.DessinerFlute(CPOS, lum)
	end
end
BT.DessinerTableDressee = dessinerTable







local PUB = { danseurs = {}, invites = {} }
CC.pub = PUB
local MODELES_PUB
local function modelesPublics()
	if MODELES_PUB then return MODELES_PUB end
	local l, T = {}, C.Modeles.boite.tenues
	for _, k in ipairs({ "soiree", "costume", "decontracte" }) do for _, m in ipairs(T[k] or {}) do l[#l + 1] = m end end
	MODELES_PUB = l
	return l
end

local function pnjPublic(liste, i, mdl)
	local m = liste[i]
	if IsValid(m) and m.kvnMdl ~= mdl then m:Remove() m = nil end
	if not IsValid(m) then
		m = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
		if not IsValid(m) then return nil end
		m:SetNoDraw(true)
		m.kvnMdl = mdl
		liste[i] = m
	end
	return m
end

local function viderPublic()
	for _, l in pairs(PUB) do
		for k, m in pairs(l) do if IsValid(m) then m:Remove() end l[k] = nil end
	end
end

local function sceneLocale(genre) return S.scene ~= nil and S.scene.genre == genre end

local function sallePublique(sono, n, bits, alpha)
	local l = modelesPublics()
	local g = sono:GetGraine()
	if alpha < 1 then render.SetBlend(alpha) end

	if not sceneLocale("club") then
		local drop = CurTime() - sono:GetDrop()
		local vit = (drop >= 0 and drop < 2.5) and 1.8 or 1
		for i = 1, min(n, #LC.piste.danse) do
			local m = pnjPublic(PUB.danseurs, i, l[(g + i * 7) % #l + 1])
			if m then BT.DessinerPnj(m, LC.piste.danse[i], 0, A.danse, i * 1.3, vit, true) end
		end
	end


	if not S.scene then
		local k0 = 0
		for i = 1, 3 do
			if floor(bits / 2 ^ (i - 1)) % 2 == 1 then
				local tb = TABLES[i]
				for k, pl in ipairs(tb.places) do
					k0 = k0 + 1
					local m = pnjPublic(PUB.invites, k0, l[(g + 3 + k0 * 3) % #l + 1])
					if m then
						if pl.assis then BT.DessinerAssis(m, pl.pos, pl.lacet, k0)
						else BT.DessinerPnj(m, pl.pos, pl.lacet, k == 2 and A.danse or A.repos, k0, 1, true) end
					end
				end
			end
		end
	end
	render.SetBlend(1)
end

local function decor(profondeur, ciel)
	if profondeur or ciel then return end
	local sono = CC.sono
	if not IsValid(sono) then return end

	local fin = CC.finT and Clamp(1 - (RealTime() - CC.finT) / CC.FONDU_FIN, 0, 1) or 1
	local bits = CC.finT and (CC.decorAvant or 0) or sono:GetDecor()
	for i = 1, 3 do
		if floor(bits / 2 ^ (i - 1)) % 2 == 1 then dessinerTable(i) end
	end
	local n = CC.finT and (CC.danseursAvant or 0) or sono:GetDanseurs()
	if n > 0 or bits > 0 then sallePublique(sono, n, bits, fin) end
end



local MAIN = Vector()
local function etincelles(ply)
	if not CC.etincelles[ply] then return end
	local os = ply:LookupBone("ValveBiped.Bip01_R_Hand")
	local p = os and ply:GetBonePosition(os)
	if not p then return end
	render.SetMaterial(LUEUR)
	local t = CurTime() * 14
	for i = 1, 5 do
		local a = t + i * 1.7
		MAIN:SetUnpacked(p.x + cos(a) * 2.5, p.y + sin(a) * 2.5, p.z + 12 + (a % 3) * 2.5)
		render.DrawSprite(MAIN, 9, 9, ETINCELLE)
	end
end

hook.Add("EntityNetworkedVarChanged", "KvnEnt_BoiteEtincelle", function(ent, nom, _, v)
	if nom ~= "kvn_ent_boite_etincelle" or not IsValid(ent) or not ent:IsPlayer() then return end
	CC.etincelles[ent] = v == true or nil
	for p in pairs(CC.etincelles) do if not IsValid(p) then CC.etincelles[p] = nil end end
	if next(CC.etincelles) then hook.Add("PostPlayerDraw", "KvnEnt_BoiteEtincelle", etincelles)
	else hook.Remove("PostPlayerDraw", "KvnEnt_BoiteEtincelle") end
end)




local function casque()
	local m = S.mix
	return m and m.casque and S.scene and (S.scene.genre == "club" or S.scene.genre == "vip")
end

local function eteindre()
	arreterDeck("A")
	arreterDeck("B")
	CC.finT = nil
	if CC.actif then
		hook.Remove("PostDrawTranslucentRenderables", "KvnEnt_BoiteLumieres")
		hook.Remove("PostDrawOpaqueRenderables", "KvnEnt_BoiteDecor")
		CC.actif = false
	end
	viderPublic()
end



CC.FONDU_FIN = 2.5
local function fonduFin()
	if not CC.finT then
		if not CC.actif then return false end
		CC.finT = RealTime()
	end
	local f = 1 - (RealTime() - CC.finT) / CC.FONDU_FIN
	if f <= 0 then return false end
	for _, d in pairs(CC.decks) do if IsValid(d.ch) then d.ch:SetVolume((d.vol or 0) * f) end end
	return true
end

local SX = {}
local function tic()
	local sono = CC.sono
	if casque() then

		CC.materiel = 0
		S.mix.fondu = BT.FonduCasque(S.mix)
		mixer(S.mix, nil)
		if not CC.actif and IsValid(sono) then CC.actif = true hook.Add("PostDrawOpaqueRenderables", "KvnEnt_BoiteDecor", decor) end
		return
	end
	if not IsValid(sono) then eteindre() timer.Remove("KvnEnt_BoiteClub") return end

	if sono:IsDormant() then eteindre() timer.Remove("KvnEnt_BoiteClub") return end
	if not dansLeClub() then eteindre() return end
	if sono:GetMode() == 0 then
		if not fonduFin() then eteindre() end
		return
	end
	CC.finT = nil
	CC.danseursAvant, CC.decorAvant = sono:GetDanseurs(), sono:GetDecor()
	CC.materiel = sono:GetMateriel()
	SX.a, SX.debutA, SX.b, SX.debutB = sono:GetPisteA(), sono:GetDebutA(), sono:GetPisteB(), sono:GetDebutB()
	SX.fondu, SX.filtre = sono:GetFondu(), sono:GetFiltre()
	CC.pos = CC.pos or (sono:GetPos() + Vector(0, 0, 60))
	mixer(SX, CC.pos)
	if not CC.actif then
		CC.actif = true
		hook.Add("PostDrawTranslucentRenderables", "KvnEnt_BoiteLumieres", function(profondeur, ciel)
			if profondeur or ciel then return end
			if IsValid(CC.sono) then
				lumieres(CC.sono)
				lumiereDynamique(CC.sono)
			end
		end)
		hook.Add("PostDrawOpaqueRenderables", "KvnEnt_BoiteDecor", decor)
	end
end

BT.ClubTic = function() tic() end

function BT.ClubSono(sono)
	CC.sono = sono
	CC.pos = nil
	if not timer.Exists("KvnEnt_BoiteClub") then timer.Create("KvnEnt_BoiteClub", 0.25, 0, tic) end
end

function BT.ClubSonoPartie(sono)
	if CC.sono ~= sono then return end
	eteindre()
	CC.sono = nil
	if not casque() then timer.Remove("KvnEnt_BoiteClub") end
end

for _, s in ipairs(ents.FindByClass("kvn_ent_boite_sono")) do BT.ClubSono(s) end




hook.Add("NotifyShouldTransmit", "KvnEnt_BoiteClub", function(ent, oui)
	if ent ~= CC.sono then return end
	if oui then
		if not timer.Exists("KvnEnt_BoiteClub") then timer.Create("KvnEnt_BoiteClub", 0.25, 0, tic) end
	elseif not casque() then
		eteindre()
		timer.Remove("KvnEnt_BoiteClub")
	end
end)



function BT.SurCabine(ent)
	local m = ent.kvnCabMdl
	if m == nil then
		local mdl = string.lower(ent:GetModel() or "")
		m = string.find(mdl, "table_mixage", 1, true) ~= nil or string.find(mdl, "reciever01b", 1, true) ~= nil
		ent.kvnCabMdl = m
	end
	return m
end

function BT.DessinerCabine(ent, genre)
	local cfg = CB.cabine
	local meuble = ent.kvnCabine
	if meuble == nil then
		local M = C.Modeles.boite
		local mdl = BT.Modele(genre == "sono" and M.cabine or M.cabine_petite)
		meuble = mdl and ClientsideModel(mdl, RENDERGROUP_OPAQUE) or false
		if meuble then
			meuble:SetNoDraw(true)
			meuble:SetMaterial(cfg.matiere)
		end
		ent.kvnCabine = meuble
		ent:SetRenderBounds(Vector(-30, -52, 0), Vector(30, 52, cfg.haut + 20))
	end
	local pos = ent:GetPos()
	if not ent.kvnCabPos or ent.kvnCabPos ~= pos then
		ent.kvnCabPos = Vector(pos)
		ent.kvnCabAng = ent:GetAngles()
		ent.kvnCabMeuble = ent:LocalToWorld(cfg.decalage)
		ent.kvnCabDessus = pos + ent:GetUp() * cfg.haut
		local l = (cfg.larges[genre] or 48) / 2 - 2
		local x = cfg.profondeur / 2
		ent.kvnCabN1, ent.kvnCabN2 = Vector(x - 0.4, -l, cfg.haut - 5), Vector(x + 0.6, l, cfg.haut - 3.5)
	end
	if IsValid(meuble) then
		meuble:SetPos(ent.kvnCabMeuble)
		meuble:SetAngles(ent.kvnCabAng)
		meuble:SetupBones()
		meuble:DrawModel()
		render.SetColorMaterial()
		render.DrawBox(ent.kvnCabPos, ent.kvnCabAng, ent.kvnCabN1, ent.kvnCabN2, cfg.neon)
	end
	ent:SetRenderOrigin(ent.kvnCabDessus)
	ent:SetupBones()
	ent:DrawModel()
	ent:SetRenderOrigin()
end

function BT.RetirerCabine(ent)
	if IsValid(ent.kvnCabine) then ent.kvnCabine:Remove() end
	ent.kvnCabine = nil
end

local POS, ANG = Vector(), Angle()
local FOND = Color(10, 8, 22, 235)
local NEON = Color(255, 70, 160)
local MENTHE = Color(127, 232, 220)
local PISTE = Color(36, 34, 66)

function BT.DessinerSono(sono)
	local base = sono:GetPos()
	if EyePos():DistToSqr(base) > 700 * 700 then return end
	local mode = sono:GetMode()
	if mode == 0 then return end
	local n = sono:GetFondu() >= 4 and sono:GetPisteB() or sono:GetPisteA()
	local p = BT.Piste(n)
	if sono.kvnPiste ~= n or sono.kvnNom ~= sono:GetNomClub() then
		sono.kvnPiste, sono.kvnNom = n, sono:GetNomClub()
		sono.kvnL2 = sono:GetNomClub() .. (p and (" · " .. p.nom) or "")
	end
	local a = sono:GetAngles()


	local av = CB.cabine.profondeur / 2 + CB.cabine.decalage.x + 0.6
	local f = a:Forward()
	POS:SetUnpacked(base.x + f.x * av, base.y + f.y * av, base.z + CB.cabine.haut * 0.55)
	ANG:SetUnpacked(0, a.y + 90, 90)
	cam.Start3D2D(POS, ANG, 0.12)
		draw.RoundedBox(12, -360, -120, 720, 240, FOND)
		draw.SimpleText(sono.kvnL2 or "", "KvnEnt.Boite.BulleP", 0, -40, K.creme, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.RoundedBox(8, -300, 48, 600, 22, PISTE)
		draw.RoundedBox(8, -300, 48, 600 * Clamp(sono:GetAmbiance() / 100, 0, 1), 22, MENTHE)
	cam.End3D2D()
	if sono:GetMateriel() >= 4 and p then
		local debut = sono:GetFondu() >= 4 and sono:GetDebutB() or sono:GetDebutA()
		local beat = (BT.PosPiste(p, debut, CurTime()) % p.temps) / p.temps
		POS:SetUnpacked(base.x + 70, base.y, base.z + 150)
		ANG:SetUnpacked(0, a.y + 90, 90)
		local pal = palette(sono)
		cam.Start3D2D(POS, ANG, 0.25)
			draw.RoundedBox(0, -400, -200, 800, 400, FOND)
			for i = 0, 15 do
				local h = 60 + abs(sin(i * 0.9 + CurTime() * 3)) * 200 * (1 - beat * 0.6)
				draw.RoundedBox(0, -390 + i * 49, 190 - h, 40, h, pal[(i % #pal) + 1])
			end
			draw.SimpleText(sono:GetNomClub(), "KvnEnt.Boite.Titre3D", 0, -140, K.creme, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		cam.End3D2D()
	end
end



local CLUB = {}
BT.Dessins.club = CLUB
local VIP = {}
BT.Dessins.vip = VIP
local TENUES = { "costume", "soiree", "decontracte", "travail" }


local function lireFile()
	local n = net.ReadUInt(4)
	local liste = {}
	for i = 1, n do
		local c = { mdl = net.ReadString(), femme = net.ReadBool(), tenue = TENUES[net.ReadUInt(3)] or "decontracte", ivre = net.ReadBool(),
			casquette = net.ReadBool() }
		c.m = BT.ModeleClient(c.mdl)
		c.idx = i
		liste[i] = c
	end
	return liste
end


local PRECHARGES
local function precharger()
	if PRECHARGES then return end
	PRECHARGES = true
	local sons = C.Modeles.boite.sons
	for _, s in ipairs({ sons.drop, sons.foule, sons.raye, sons.cordon, sons.etincelle, sons.eteinte, sons.bouchon }) do
		if isstring(s) and util.PrecacheSound then util.PrecacheSound(s) end
	end
end

function CLUB.scene(genre)
	precharger()
	if genre == 2 then
		local sc = { genre = "club", code = net.ReadUInt(3), double = net.ReadBool(), discret = net.ReadBool(), filtre = net.ReadBool(), B = net.ReadUInt(3) }
		sc.id = net.ReadUInt(16)
		if S.scene and S.scene.id ~= sc.id then S.Vider() end
		sc.file = lireFile()
		S.scene = sc
		S.tete = 1
	elseif genre == 3 then
		local sc = { genre = "vip", theme = net.ReadUInt(3), annoncee = net.ReadBool(), A = net.ReadUInt(3), B = net.ReadUInt(3) }
		sc.id = net.ReadUInt(16)
		if S.scene and S.scene.id ~= sc.id and S.scene.genre ~= "vip" then S.Vider() end
		sc.tables = {}
		for i = 1, net.ReadUInt(2) do
			local tb = { point = net.ReadVector(), invites = {} }
			for k = 1, 2 do
				local mdl = net.ReadString()
				tb.invites[k] = { m = BT.ModeleClient(mdl), pos = net.ReadVector(), lacet = net.ReadUInt(9), assis = net.ReadBool(),
					t = CurTime() + k * 0.7 }
			end
			sc.tables[i] = tb
		end
		local avant = S.scene
		if avant and avant.genre == "vip" and avant.file then sc.file = avant.file end
		S.scene = sc
	end
end

VIP.scene = CLUB.scene
BT.Lecteurs = BT.Lecteurs or {}


BT.LECTEURS[OP.PROGRAMME] = function()
	local ok, msg, action, theme, debut = net.ReadBool(), net.ReadString(), net.ReadUInt(2), net.ReadUInt(3), net.ReadFloat()
	hook.Run("KvnEnt_BoiteProgramme", ok, msg, action, theme, debut)
end

local lireScene = BT.LECTEURS[OP.SCENE]
BT.LECTEURS[OP.SCENE] = function()
	local avant = S.scene
	lireScene()
	if avant and avant.genre == "vip" and S.scene and S.scene.genre == "club" and avant ~= S.scene then
		avant.file, avant.code, avant.double = S.scene.file, S.scene.code, S.scene.double
		S.scene = avant
		S.tete = 1
	end
end

BT.LECTEURS[OP.FILE] = function()
	S.tete = net.ReadUInt(4)
	local dernier = net.ReadUInt(4)
	local decision = net.ReadUInt(2)
	local juste = net.ReadBool()
	S.porte_t = net.ReadFloat()
	local sc = S.scene
	local c = sc and sc.file and sc.file[dernier]
	if c then
		c.decision, c.decT, c.juste = decision, CurTime(), juste
		if decision == 1 then BT.Son(C.Modeles.boite.sons.cordon, LC.sas.cordon) end
	end
end

BT.LECTEURS[OP.MIX] = function()
	local x = S.mix or {}
	S.mix = x
	local avantPhase = x.phase
	x.phase = net.ReadUInt(3)
	x.piste = net.ReadUInt(4)
	x.debut = net.ReadFloat()
	x.suivante = net.ReadUInt(4)
	x.marque = net.ReadFloat()
	x.humeur = net.ReadUInt(2)
	x.propositions = {}
	for i = 1, net.ReadUInt(2) do x.propositions[i] = net.ReadUInt(4) end
	x.casque = net.ReadBool()
	x.a, x.debutA = net.ReadUInt(4), net.ReadFloat()
	x.b, x.debutB = net.ReadUInt(4), net.ReadFloat()
	x.fondu_t = net.ReadFloat()
	x.vers = net.ReadUInt(1)
	local evt = net.ReadUInt(3)
	x.filtre = net.ReadBool()

	if evt > 0 then
		x.evt, x.evtT = evt, CurTime()
		local sons = C.Modeles.boite.sons
		if evt == 2 then BT.Son(sons.raye, EyePos()) elseif evt == 3 then BT.Son(sons.drop, EyePos()) BT.Son(sons.foule, LC.piste.centre) end
		if evt == 1 and x.phase == 4 then BT.Son(sons.foule, LC.piste.centre) end
	end
	if x.casque and not timer.Exists("KvnEnt_BoiteClub") then timer.Create("KvnEnt_BoiteClub", 0.25, 0, tic) end
	x.phaseAvant = avantPhase
end

BT.LECTEURS[OP.VIP] = function()
	local v = S.vip or { tables = {} }
	S.vip = v
	for i = 1, net.ReadUInt(2) do
		local tb = v.tables[i] or {}
		v.tables[i] = tb
		local avant = tb.genre
		tb.dresse = net.ReadBool()
		tb.genre = net.ReadUInt(2)
		tb.fin = net.ReadFloat()
		tb.duree = net.ReadFloat()
		tb.issue = net.ReadUInt(2)

		if avant and avant > 0 and tb.genre == 0 and tb.issue == 1 then tb.serviT = CurTime() end
	end
	v.portees = net.ReadUInt(2)
	v.magnum = net.ReadBool()
	v.invites = net.ReadUInt(4)
	v.joueurs = {}
	for i = 1, net.ReadUInt(3) do v.joueurs[i] = { pos = net.ReadVector(), nom = net.ReadString() } end
	v.servies, v.n = net.ReadUInt(4), net.ReadUInt(4)
end


function BT.FonduCasque(x)
	if not x or not x.fondu_t or x.fondu_t <= 0 then return 0 end
	local p = Clamp((CurTime() - x.fondu_t) / 4, 0, 1)
	return x.vers == 1 and p * 8 or (1 - p) * 8
end



local VQ = Vector()
local QA = Angle()

local function posFile(i, tete)
	local r = i - tete
	if r == 0 then return LC.sas.cordon end
	return LC.sas.file[r]
end

local lePong = BT.LePong



local SORTIE_REFUS = { Vector(), Vector(), Vector() }
local ENTREE_CLUB = { Vector(), Vector() }

local function dessinerFile(sc, now)
	local tete = S.tete or 1
	local SAS = LC.sas
	for i, c in ipairs(sc.file or {}) do
		if IsValid(c.m) then
			if c.decision and c.decision > 0 then

				local age = now - (c.decT or now)
				local fache = c.decision == 2 and age < 1.1
				local de = c.posAff or SAS.cordon
				local pts
				if c.decision == 1 then
					pts = ENTREE_CLUB
					pts[1]:SetUnpacked(de.x, de.y, de.z)
					pts[2]:Set(SAS.porte_club)
				else
					pts = SORTIE_REFUS
					pts[1]:SetUnpacked(de.x, de.y, de.z)
					pts[2]:SetUnpacked(de.x - 14, SAS.couloir_y, de.z)
					pts[3]:Set(SAS.sortie)
				end
				local t = Clamp((age - (fache and 1.1 or 0.2)) / (c.decision == 1 and 2.4 or 3.4), 0, 1)
				if t < 1 then
					local p, lacet = lePong(pts, t, VQ)
					if t > 0.72 then render.SetBlend(1 - (t - 0.72) / 0.28) end
					BT.DessinerPnj(c.m, p, fache and 0 or lacet, fache and A.fache or A.marche, c.decT, 1, true)
					render.SetBlend(1)
				end
			elseif i >= tete then
				local cible = posFile(i, tete)
				if cible then

					if not c.posAff then
						local dehors = S.fileVue == true
						c.posAff = dehors and Vector(SAS.arrivee.x, cible.y, cible.z) or Vector(cible.x, cible.y, cible.z)
						c.vuT = dehors and now or (now - 1)
					end
					local d = cible.x - c.posAff.x
					local pas = FrameTime() * 110
					local marche = abs(d) > 1
					if marche then c.posAff.x = c.posAff.x + Clamp(d, -pas, pas) end
					local roulis = c.ivre and sin(now * 2.1 + i) * (sc.discret and 3 or 6) or 0
					local a = Clamp((now - c.vuT) / 0.6, 0, 1)
					if a < 1 then render.SetBlend(a) end
					BT.DessinerPnj(c.m, c.posAff, 0, marche and A.marche or A.repos, i, 1, true, roulis)
					render.SetBlend(1)
				end
			end
		end
	end
	S.fileVue = true
end


local function etiquetteCordon(sc, now)
	local c = sc.file and sc.file[S.tete or 1]
	if not c or c.decision or not c.posAff then return end
	if abs(c.posAff.x - LC.sas.cordon.x) > 2 then return end
	local eye = EyePos()
	VQ:SetUnpacked(c.posAff.x, c.posAff.y, c.posAff.z + 86)
	QA:SetUnpacked(0, (eye - VQ):Angle().y + 90, 90)
	local t = CB.tenues_noms[c.tenue] or ""
	if c.casquette then t = t .. " · casquette" end
	cam.Start3D2D(VQ, QA, 0.06)
		surface.SetFont("KvnEnt.Boite.Bulle")
		local w = surface.GetTextSize(t) + 60
		draw.RoundedBox(20, -w / 2, -34, w, 68, K.encre)
		draw.SimpleText(t, "KvnEnt.Boite.Bulle", 0, 0, K.creme, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		if c.ivre and not sc.discret and (now % 2.2) < 1.1 then
			draw.SimpleText("Hic !", "KvnEnt.Boite.Bulle", w / 2 + 30, -40, K.orange, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	cam.End3D2D()
end


local function panneau(sc)
	local P = LC.sas.panneau
	local dc = CB.dress_codes[sc.code or 1]
	QA:SetUnpacked(0, P.lacet + 90, 90)
	cam.Start3D2D(P.pos, QA, P.echelle or 0.1)
		draw.RoundedBox(24, -380, -140, 760, 280, K.encre)
		surface.SetDrawColor(255, 70, 160, 220)
		surface.DrawOutlinedRect(-380, -140, 760, 280, 4)
		draw.SimpleText("CE SOIR", "KvnEnt.Boite.PanneauP", 0, -92, NEON, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(dc.nom, "KvnEnt.Boite.Panneau", 0, -18, K.creme, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(sc.double and "Pas de casquette · Pas d'ivres" or "Pas d'ivres", "KvnEnt.Boite.PanneauP", 0, 66, K.jaune,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end




local DANSE_POS = LC.piste.danse

local function dessinerDanseurs(sc, now)
	local x = S.mix
	local n = 0
	local evt, evtT = x and x.evt, x and x.evtT or -9
	local age = now - evtT
	for _, c in ipairs(sc.file or {}) do
		if c.decision == 1 and now - (c.decT or now) > 3 and IsValid(c.m) then
			n = n + 1
			local p = DANSE_POS[n]
			if not p then break end
			local noms, t0, boucle, vit = A.danse, c.idx, true, 1
			if age < 2 and evt == 1 then noms, t0, boucle = A.leve, evtT, false
			elseif age < 1.6 and (evt == 2 or evt == 4) then noms, t0 = A.fache, evtT
			elseif age < 2.5 and evt == 3 then vit = 1.8 end
			if x and x.phase == 4 then noms, t0, boucle = A.leve, evtT, false end

			local a = Clamp((now - (c.decT or now) - 3) / 0.6, 0, 1)
			if a < 1 then render.SetBlend(a) end
			BT.DessinerPnj(c.m, p, 0, noms, t0, vit, boucle)
			render.SetBlend(1)
		end
	end
end



local DA = Angle()
local function disques(sc, now)
	local x = S.mix
	if not x or x.phase ~= 1 then return end
	local eye = EyePos()
	if eye:DistToSqr(LC.sono.pos) > 400 * 400 then return end
	for i, n in ipairs(x.propositions or {}) do
		local p = BT.Piste(n)
		local pos = LC.disques[i]
		if p and pos then


			local dx, dy, dz = eye.x - pos.x, eye.y - pos.y, eye.z - pos.z
			local elev = math.deg(math.atan2(dz, math.sqrt(dx * dx + dy * dy)))
			DA:SetUnpacked(0, math.deg(math.atan2(dy, dx)) + 90, Clamp(90 - elev, 15, 90))
			local vise = S.viseDisque == i
			cam.Start3D2D(pos, DA, 0.015)
				draw.RoundedBox(18, -300, -150, 600, 300, vise and K.encre or K.encreF)
				if vise then surface.SetDrawColor(K.jaune) surface.DrawOutlinedRect(-300, -150, 600, 300, 5) end
				draw.SimpleText(p.nom, "KvnEnt.Boite.Bulle", 0, -78, vise and K.jaune or K.creme, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText(p.style .. " · " .. p.bpm .. " BPM", "KvnEnt.Boite.BulleP", 0, -18, K.creme, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				for e = 1, 3 do
					draw.RoundedBox(6, -90 + (e - 1) * 66, 40, 54, 54, e <= p.energie and (p.energie == 3 and K.corail or (p.energie == 2 and K.jaune or K.menthe)) or K.piste)
				end
				draw.SimpleText(p.energie == 3 and "Lourd" or (p.energie == 2 and "Groove" or "Doux"), "KvnEnt.Boite.BulleP", 0, 122,
					K.creme, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			cam.End3D2D()
		end
	end
end


local HUM = Vector(LC.piste.max.x - 330, LC.piste.centre.y, LC.piste.centre.z + 118)
local function humeur(sc)
	local x = S.mix
	if not x or x.phase == 0 or x.phase == 4 or not BT.Humeurs then return end
	local t = BT.Humeurs[x.humeur or 2] or ""
	local eye = EyePos()
	QA:SetUnpacked(0, (eye - HUM):Angle().y + 90, 90)

	cam.Start3D2D(HUM, QA, 0.12 * Clamp(eye:Distance(HUM) / 260, 1, 3))
		surface.SetFont("KvnEnt.Boite.Panneau")
		local w = surface.GetTextSize(t) + 80
		draw.RoundedBox(30, -w / 2, -56, w, 112, K.encre)
		draw.SimpleText(t, "KvnEnt.Boite.Panneau", 0, 0, x.humeur == 3 and K.corail or (x.humeur == 1 and K.menthe or K.jaune), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end
BT.Humeurs = BT.Humeurs or { "On souffle un peu…", "On veut du groove !", "On veut du lourd !" }

function CLUB.monde(sc)

	local now = CurTime()
	dessinerFile(sc, now)
	dessinerDanseurs(sc, now)
end

function CLUB.translucide(sc)
	local now = CurTime()
	if EyePos():DistToSqr(LC.sas.patron) < 900 * 900 then
		panneau(sc)
		etiquetteCordon(sc, now)
	end
	disques(sc, now)
	humeur(sc)
end



local H = CM.HUD
local SOURIS = { "Il entre", "Refusé" }


local function reponsesSouris(L)
	local k = L.k
	surface.SetFont(H.Pol.prompt)
	local w1 = surface.GetTextSize(SOURIS[1]) + 2 * 14 * k + 22 * k
	local w2 = surface.GetTextSize(SOURIS[2]) + 2 * 14 * k + 22 * k
	local gap = 16 * k
	local tot = w1 + gap + w2
	local y = L.H - 96 * k - 40 * k - 16 * k - 44 * k
	local x = L.W / 2 - tot / 2
	for i, w in ipairs({ w1, w2 }) do
		H.Panneau(x, y, w, 44 * k, 1, true)
		H.Image(i == 1 and "souris_g" or "souris_d", x + 14 * k, y + 22 * k - 10 * k, 15 * k, 20 * k, H.K.c100, 1)
		H.Texte(SOURIS[i], H.Pol.prompt, x + 14 * k + 22 * k, y + 22 * k, i == 1 and H.K.sarcelle or H.K.corail, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		x = x + w + gap
	end
end


local function rappelPorte(sc)
	local x, y, w, dispo, k = BT.PlaceSousCarte()
	if not x then return end
	local dc = CB.dress_codes[sc.code or 1]
	local h = 14 * k + 22 * k + 20 * k + 14 * k
	if h > dispo then return end
	H.Panneau(x, y, w, h, 1)
	S._porteT = S._porteT or {}
	if S._porteT.code ~= sc.code or S._porteT.w ~= w then
		S._porteT.code, S._porteT.w = sc.code, w
		S._porteT.t1, S._porteT.p1 = H.Ajuster("Ce soir · " .. dc.nom, { H.Pol.ligne, H.Pol.pied }, w - 28 * k)
		S._porteT.t2 = sc.double and "Pas de casquette, pas d'ivres" or "Pas d'ivres"
	end
	H.Texte(S._porteT.t1, S._porteT.p1, x + 14 * k, y + 14 * k, H.K.jaune, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	H.Texte(S._porteT.t2, H.Pol.pied, x + 14 * k, y + 14 * k + 24 * k, H.K.c66, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	BT.Zone("porte", x, y, w, h)
end

local HUMEUR_BANDE = { "La piste : on souffle un peu", "La piste : du groove !", "La piste : du lourd !" }


local function bande(sc)
	local x = S.mix
	local L = CM.cl and CM.cl.L
	if not (x and L) or x.phase == 0 or x.phase == 4 then return end
	local k = L.k
	local W, Hh = L.W, L.H
	local w, h = floor(720 * k), floor(84 * k)
	local bx, by = floor(W / 2 - w / 2), floor(Hh - 96 * k - 40 * k - 18 * k - h)
	H.Panneau(bx, by, w, h, 1)
	local p = BT.Piste(x.piste)
	if not p then return end
	local now = CurTime()
	local x0 = bx + w * 0.28
	local fen = 6
	local px = (w * 0.68) / fen
	local ty = by + 44 * k

	local t1 = now + fen
	local k0 = math.ceil((now - 1.4 - x.debut) / p.temps)
	for kk = k0, k0 + 200 do
		local tb = x.debut + kk * p.temps
		if tb > t1 then break end
		local xx = x0 + (tb - now) * px
		if xx >= bx + 10 * k then
			local fort = kk % 4 == 0
			surface.SetDrawColor(244, 247, 243, fort and 150 or 60)
			surface.DrawRect(xx - (fort and 1.5 or 0.5) * k, ty - (fort and 14 or 8) * k, (fort and 3 or 1) * k, (fort and 28 or 16) * k)
		end
	end

	if (x.phase == 2 or x.phase == 3) and x.marque and x.marque > 0 then
		local reste = x.marque - now
		if reste > fen - 0.3 then
			S._bandeT = S._bandeT or {}
			local n = math.ceil(reste)
			if S._bandeT.n ~= n or S._bandeT.p ~= x.phase then
				S._bandeT.n, S._bandeT.p = n, x.phase
				S._bandeT.s = (x.phase == 3 and "DROP dans " or "Enchaîne dans ") .. n .. " s"
			end
			H.Texte(S._bandeT.s, H.Pol.pied, bx + w - 12 * k, by + h - 8 * k, x.phase == 3 and H.K["or"] or H.K.sarcelle,
				TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
		end
		local xx = x0 + (x.marque - now) * px
		if xx >= bx and xx <= bx + w then
			local drop = x.phase == 3
			local c = drop and H.K["or"] or H.K.sarcelle
			surface.SetDrawColor(c.r, c.g, c.b, 255)
			surface.DrawRect(xx - 3 * k, ty - 18 * k, 6 * k, 36 * k)
			H.Texte(drop and "DROP" or "ENCHAÎNE", H.Pol.pied, xx, ty + 20 * k, c, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		end
	end

	surface.SetDrawColor(255, 209, 102, 255)
	surface.DrawRect(x0 - 1.5 * k, by + 8 * k, 3 * k, h - 16 * k)

	H.Texte(p.nom, H.Pol.pied, bx + 12 * k, by + 6 * k, H.K.c66, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	if x.filtre then H.Texte("FILTRE", H.Pol.pied, bx + w - 12 * k, by + 6 * k, H.K["or"], TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
	elseif x.phase == 1 or x.phase == 2 then

		local hum = x.humeur or 2
		H.Texte(HUMEUR_BANDE[hum] or "", H.Pol.pied, bx + w - 12 * k, by + 6 * k, hum == 3 and H.K.corail or (hum == 1 and H.K.sarcelle or H.K.jaune),
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
	end

	local age = now - (x.evtT or -9)
	if age < 0.9 and x.evt then
		local t = ({ "PROPRE !", "RAYÉ", "DROP !", "RATÉ", "TENSION…" })[x.evt]
		local c = (x.evt == 2 or x.evt == 4) and H.K.corail or (x.evt == 3 and H.K["or"] or H.K.sarcelle)
		if t then H.Texte(t, H.Pol.titre, bx + w / 2, by + 4 * k, c, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1 - age / 0.9) end
	end
	BT.Zone("bande", bx, by - 30 * k, w, h + 30 * k)
end

local CIBLES_D = {}
function CLUB.hud(sc)
	local L = CM.cl and CM.cl.L
	if not L then return end
	local m = CM.cl.m
	local domaine = m and m.type == CM.TYPES.interagir and m.cibles and #m.cibles == 0
	S.viseDisque = nil
	if domaine and S.mix and S.mix.phase == 1 then

		for i = #CIBLES_D, 1, -1 do CIBLES_D[i] = nil end
		for i, pos in ipairs(LC.disques) do CIBLES_D[i] = { pos = pos, rayon = 8, portee = 90 } end
		local ply = LocalPlayer()
		local i = CM.Meilleure(ply:EyePos(), ply:GetAimVector(), CIBLES_D, 6, 90)
		if i and S.mix.propositions[i] then
			S.viseDisque = i
			local p = BT.Piste(S.mix.propositions[i])
			BT.PromptSurSouris(LC.disques[i], "Choisir « " .. (p and p.nom or "") .. " »")
		end
	end

	if domaine and S.mix and (S.mix.phase or 0) > 0 then
		BT.RepereSi(LC.dj, "Cabine DJ", 200)
		BT.HudBande(sc)
	elseif domaine and sc.file and (S.tete or 1) <= #sc.file then
		BT.RepereSi(LC.sas.patron, "Le cordon", 240)
		BT.HudPorte(sc, L)
	end
end

function CLUB.vider()
	if S.mix and S.mix.casque then arreterDeck("A") arreterDeck("B") end
	S.mix, S.vip, S.tete, S.fileVue = nil, nil, nil, nil
end
VIP.vider = CLUB.vider

local PROMPT_S = { verbe = "", touche = 2, tenir = 0, acquis = 0 }

function BT.PromptSurSouris(pos, v)
	local L = CM.cl and CM.cl.L
	if not (L and L.zPrompt) then return end
	PROMPT_S.pos, PROMPT_S.verbe = pos, v
	H.Prompt(CM.cl, L, PROMPT_S)
end

BT.HudBande = bande
BT.HudDresscode, BT.HudSouris = rappelPorte, reponsesSouris
function BT.HudPorte(sc, L)
	BT.HudDresscode(sc)
	BT.HudSouris(L)
end



local function dessinerInvites(sc, now)
	local v = S.vip

	local sono = CC.sono
	local publiques = (CC.actif and IsValid(sono) and sono:GetMode() ~= 0) and sono:GetDecor() or 0
	for i, tb in ipairs(sc.tables or {}) do
		local st = v and v.tables[i]
		local fete = st and st.serviT and now - st.serviT < 3
		for k, inv in ipairs(tb.invites) do


			if inv.assis then BT.DessinerAssis(inv.m, inv.pos, inv.lacet, inv.t)
			else BT.DessinerPnj(inv.m, inv.pos, inv.lacet, fete and A.leve or (k == 2 and A.danse or A.repos), fete and st.serviT or inv.t, 1, not fete) end
		end



		if st and st.dresse and floor(publiques / 2 ^ (i - 1)) % 2 == 0 then BT.DessinerTableDressee(i) end
	end
end

local function commandes(sc, now)
	local v = S.vip
	if not v then return end
	local eye = EyePos()
	for i, tb in ipairs(sc.tables or {}) do
		local st = v.tables[i]
		if st and st.genre and st.genre > 0 then

			VQ:SetUnpacked(tb.point.x, tb.point.y, tb.point.z + 40)
			QA:SetUnpacked(0, (eye - VQ):Angle().y + 90, 90)
			local reste = Clamp((st.fin - now) / max(1, st.duree), 0, 1)
			local t = st.genre == 2 and "Magnum" or "Champagne"
			cam.Start3D2D(VQ, QA, 0.07)
				surface.SetFont("KvnEnt.Boite.Bulle")
				local w = max(surface.GetTextSize(t), 160) + 60
				draw.RoundedBox(22, -w / 2, -46, w, 84, K.encre)
				surface.SetDrawColor(K["or"])
				surface.DrawOutlinedRect(-w / 2, -46, w, 84, 3)
				draw.SimpleText(t, "KvnEnt.Boite.Bulle", 0, -12, K["or"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				local bw = w - 48
				draw.RoundedBox(4, -bw / 2, 20, bw, 8, K.piste)
				draw.RoundedBox(4, -bw / 2, 20, max(8, bw * reste), 8, reste > 0.5 and K.menthe or (reste > 0.25 and K.jaune or K.corail))
			cam.End3D2D()
		end
	end
end

function VIP.monde(sc)
	local now = CurTime()
	dessinerInvites(sc, now)
	if sc.file then dessinerFile(sc, now) end
end

function VIP.translucide(sc)
	local now = CurTime()
	commandes(sc, now)
	if sc.file and EyePos():DistToSqr(LC.sas.patron) < 900 * 900 then

		local sc2 = sc.porteTheme or { discret = false }
		sc.porteTheme = sc2
		sc2.code, sc2.double, sc2.file = sc.code, sc.double, sc.file
		panneau(sc2)
		etiquetteCordon(sc2, now)
	end

	if S.vip and S.vip.portees > 0 and (not BT.Vivant or BT.Vivant()) then
		local ang = EyeAngles()
		local e, f, r, u = EyePos(), ang:Forward(), ang:Right(), ang:Up()
		local px, py, pz = e.x + f.x * 18 + r.x * 9 - u.x * 4, e.y + f.y * 18 + r.y * 9 - u.y * 4, e.z + f.z * 18 + r.z * 9 - u.z * 4
		render.SetMaterial(LUEUR)
		local t = CurTime() * 14
		for i = 1, 4 do
			local a = t + i * 1.7
			MAIN:SetUnpacked(px + cos(a) * 1.2, py + sin(a) * 1.2, pz + (a % 3) * 1.1)
			render.DrawSprite(MAIN, 4, 4, ETINCELLE)
		end
	end
end

local TXT_VIP = {}
local NOMS_TABLES = { LC.salons[1].nom, LC.salons[2].nom, LC.table_piste.nom }

function BT.HudVip(sc)
	local v = S.vip
	local x, y, w, dispo, k = BT.PlaceSousCarte()
	if not (x and v) then return end
	local n = #(sc.tables or {})
	local lh = 22 * k
	local h = 14 * k + (n + 1) * lh + 12 * k
	if h > dispo then lh = max(15 * k, (dispo - 26 * k) / (n + 1)) h = 14 * k + (n + 1) * lh + 12 * k end
	if h > dispo + 0.5 then return end
	H.Panneau(x, y, w, h, 1)
	local now = CurTime()
	local yy = y + 14 * k
	local noms = NOMS_TABLES
	for i = 1, n do
		local st = v.tables[i] or {}
		local etat, c
		if not st.dresse then etat, c = "à dresser", H.K.c66
		elseif st.genre and st.genre > 0 then
			local r = max(0, math.ceil(st.fin - now))
			etat, c = (st.genre == 2 and "Magnum" or "Champagne") .. " · " .. r .. " s", r < 15 and H.K.corail or H.K.jaune


		elseif st.issue == 1 then etat, c = "servie", H.K.sarcelle
		elseif st.issue == 2 then etat, c = "commande perdue", H.K.corail
		else etat, c = "prête", H.K.c66 end
		TXT_VIP[i] = TXT_VIP[i] or {}
		local cle = noms[i] .. etat
		if TXT_VIP[i].cle ~= cle then TXT_VIP[i].cle = cle TXT_VIP[i].s = noms[i] .. " : " .. etat end
		H.Texte(TXT_VIP[i].s, H.Pol.ligne, x + 14 * k, yy + lh / 2, c, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		yy = yy + lh
	end
	local inv = v.invites or 0
	TXT_VIP.pied = TXT_VIP.pied or {}
	local cle = tostring(inv) .. ":" .. tostring(v.portees) .. tostring(v.magnum) .. ":" .. tostring(v.servies) .. ":" .. w
	if TXT_VIP.pied.cle ~= cle then
		TXT_VIP.pied.cle = cle
		local main = v.portees > 0 and ((v.magnum and "Magnum" or "Champagne") .. (v.portees > 1 and " ×2" or "")) or "Mains libres"


		local s = "Servies " .. (v.servies or 0) .. "/" .. (v.n or 0)
			.. (inv > 0 and (" · Invités " .. inv .. " +" .. floor(inv * CB.vip.invite_part * 100 + 0.5) .. " %") or "") .. " · " .. main
		TXT_VIP.pied.s, TXT_VIP.pied.p = H.Ajuster(s, { H.Pol.pied }, w - 28 * k)
	end
	H.Texte(TXT_VIP.pied.s, TXT_VIP.pied.p or H.Pol.pied, x + 14 * k, yy + lh / 2, inv > 0 and H.K["or"] or H.K.c66, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	BT.Zone("vip", x, y, w, h)
end

local CIBLES_V = {}
function VIP.hud(sc)
	local L = CM.cl and CM.cl.L
	if not L then return end
	local m = CM.cl.m
	local domaine = m and m.type == CM.TYPES.interagir and m.cibles and #m.cibles == 0
	if domaine and sc.file and (S.tete or 1) <= #sc.file then
		BT.RepereSi(LC.sas.patron, "Le cordon", 240)
		return BT.HudPorte(sc, L)
	end
	if not domaine or not S.vip then return end
	BT.HudVip(sc)

	local v = S.vip
	local attend, genre, finA, iA
	for i, tb in ipairs(sc.tables or {}) do
		local st = v.tables[i]
		if st and st.genre and st.genre > 0 and (not attend or st.fin < finA) then attend, genre, finA, iA = tb, st.genre, st.fin, i end
	end
	if attend then
		if v.portees == 0 then
			BT.RepereSi(genre == 2 and (BT.MagnumVise or LC.comptoir.magnum.pos) or (BT.SeauVise or LC.comptoir.seau.pos),
				genre == 2 and "Magnum" or "Seau à champagne", 90)
		else
			BT.RepereSi(attend.point, NOMS_TABLES[iA], 110)
		end
	end

	for i = #CIBLES_V, 1, -1 do CIBLES_V[i] = nil end
	CIBLES_V[1] = { pos = BT.SeauVise or LC.comptoir.seau.pos, rayon = 12, portee = 110, t = "Prendre une bouteille" }

	local veutMagnum = v.magnum
	for i = 1, #(sc.tables or {}) do if v.tables[i] and v.tables[i].genre == 2 then veutMagnum = true end end
	if veutMagnum then
		CIBLES_V[2] = { pos = BT.MagnumVise or LC.comptoir.magnum.pos, rayon = 12, portee = 110, t = "Prendre un magnum" }
	end
	for i, tb in ipairs(sc.tables or {}) do
		CIBLES_V[#CIBLES_V + 1] = { pos = tb.point, rayon = 26, portee = 140, t = "Servir la table" }
	end
	local ply = LocalPlayer()
	local i = CM.Meilleure(ply:EyePos(), ply:GetAimVector(), CIBLES_V, 6, 110)
	if i then BT.PromptSur(CIBLES_V[i].pos, CIBLES_V[i].t) end
end


hook.Add("NetworkEntityCreated", "KvnEnt_BoiteSeau", function(e)
	if not IsValid(e) or e:GetClass() ~= "kvn_ent_boite_poste" then return end
	timer.Simple(0.5, function()
		if not IsValid(e) then return end
		local g = e:GetGenre()
		if g == "seau" then BT.SeauVise = e:GetPos() + Vector(0, 0, 14) elseif g == "magnum" then BT.MagnumVise = e:GetPos() + Vector(0, 0, 14) end
	end)
end)


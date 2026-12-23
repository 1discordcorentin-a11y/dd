-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/cl_commandes.lua










KvnEntreprises = KvnEntreprises or {}
local E = KvnEntreprises
local CM = E.Commandes
if not CM then return end


local CROCHETS = { { "HUDPaint", "KvnEnt_Cmd" }, { "PostDrawTranslucentRenderables", "KvnEnt_Cmd" }, { "PlayerBindPress", "KvnEnt_Cmd" },
	{ "PostPlayerDraw", "KvnEnt_CmdPorte" }, { "OnScreenSizeChanged", "KvnEnt_Cmd" }, { "EntityNetworkedVarChanged", "KvnEnt_CmdPorte" } }
for _, h in ipairs(CROCHETS) do hook.Remove(h[1], h[2]) end
if CM.cl then
	for _, o in pairs(CM.cl.objets or {}) do if IsValid(o.csm) then o.csm:Remove() end end
	if IsValid(CM.cl.porteCsm) then CM.cl.porteCsm:Remove() end
	for _, m in pairs(CM.cl.pool or {}) do if IsValid(m) then m:Remove() end end
end
CM.cl = { objets = {}, gains = {}, porteurs = {}, pool = {}, _t = {}, anims = {} }
local S = CM.cl
local CF = E.Config.Commandes
local OP, EVT = CM.OP, CM.EVT
local floor, min, max, Clamp = math.floor, math.min, math.max, math.Clamp




CM.SONS = {
	prise = { "garrysmod/ui_click.wav", 0.35 },
	geste = { "garrysmod/ui_return.wav", 0.45 },
	etape = { "garrysmod/content_downloaded.wav", 0.45 },
	erreur = { "common/wpn_denyselect.wav", 0.45 },
	bien = { "garrysmod/save_load4.wav", 0.5 },
	parfait = { "garrysmod/save_load3.wav", 0.55 },
	rate = { "buttons/button8.wav", 0.4 },
	gain = { "ambient/levels/labs/coinslot1.wav", 0.35 },
	record = { "garrysmod/content_downloaded.wav", 0.5 },
	avertir = { "buttons/blip1.wav", 0.4 },
}
local function son(nom)
	local s = CM.SONS[nom]
	local p = LocalPlayer()
	if s and IsValid(p) then p:EmitSound(s[1], 60, 100, s[2], CHAN_STATIC) end
end
CM.Son = son



local function retirerObjet(o)
	if IsValid(o.csm) then o.csm:Remove() end
end

local function viderObjets()
	for id, o in pairs(S.objets) do retirerObjet(o) S.objets[id] = nil end
	for i = #S.anims, 1, -1 do S.anims[i] = nil end
end


local function poserObjets(liste)
	local vus = {}
	for _, x in ipairs(liste) do
		vus[x.id] = true
		local o = S.objets[x.id]
		if o and o.modele ~= x.modele then retirerObjet(o) o = nil end
		if not o then
			o = { id = x.id, modele = x.modele }
			o.csm = ClientsideModel(x.modele, RENDERGROUP_OPAQUE)
			if IsValid(o.csm) then
				o.csm:SetPos(x.pos)
				o.csm:SetAngles(x.ang)


				o.csm:SetModelScale(1, 0)
			end
			S.objets[x.id] = o
		end
		local c = o.csm
		if IsValid(c) then
			c:SetSkin(x.skin or 0)
			c:SetAngles(x.ang)
			c:SetNoDraw(x.style == CM.STYLE.CACHE)

			o.coul = o.coul or Color(255, 255, 255, 255)
			local cl = x.couleur
			if x.style == CM.STYLE.PLACE then
				c:SetRenderMode(RENDERMODE_TRANSCOLOR)
				o.coul.r, o.coul.g, o.coul.b, o.coul.a = 34, 201, 190, 70
			else
				c:SetRenderMode(RENDERMODE_NORMAL)
				o.coul.r, o.coul.g, o.coul.b, o.coul.a = cl and cl[1] or 255, cl and cl[2] or 255, cl and cl[3] or 255, 255
			end
			c:SetColor(o.coul)
			if x.anim then
				S.anims[#S.anims + 1] = { csm = c, de = c:GetPos(), vers = x.anim.vers, t0 = RealTime(), duree = x.anim.duree, fondu = x.anim.fondu,
					coul = o.coul }
			else
				c:SetPos(x.pos)
			end
		end
		o.style = x.style
	end
	for id, o in pairs(S.objets) do
		if not vus[id] then retirerObjet(o) S.objets[id] = nil end
	end
end

local function animer()
	local now = RealTime()
	for i = #S.anims, 1, -1 do
		local a = S.anims[i]
		local p = Clamp((now - a.t0) / a.duree, 0, 1)
		if IsValid(a.csm) then
			local e = p * p * (3 - 2 * p)
			a.csm:SetPos(LerpVector(e, a.de, a.vers))
			if a.fondu then

				a.csm:SetRenderMode(RENDERMODE_TRANSALPHA)
				a.coul.a = floor(255 * (1 - p))
				a.csm:SetColor(a.coul)
				if p >= 1 then a.csm:SetNoDraw(true) end
			end
		end
		if p >= 1 then table.remove(S.anims, i) end
	end
end



local function lireCibles()
	local n = net.ReadUInt(CM.BITS.CIBLES)
	local cs = {}
	for i = 1, n do
		cs[i] = { oid = net.ReadUInt(CM.BITS.OBJ), pos = net.ReadVector(), rayon = net.ReadUInt(8), portee = net.ReadUInt(10),
			verbe = net.ReadString(), touche = net.ReadUInt(2), tenir = net.ReadFloat(), acquis = net.ReadFloat(), choix = net.ReadBool() }
	end
	return cs
end

local function lireObjets()
	local nm = net.ReadUInt(CM.BITS.MODELES)
	local modeles = {}
	for i = 1, nm do modeles[i] = net.ReadString() end
	local n = net.ReadUInt(CM.BITS.OBJ)
	local liste = {}
	for i = 1, n do
		local x = { id = net.ReadUInt(CM.BITS.OBJ) }
		x.modele = modeles[net.ReadUInt(CM.BITS.MODELES)] or "models/error.mdl"
		x.pos = net.ReadVector()
		x.ang = net.ReadAngle()
		x.style = net.ReadUInt(2)
		x.skin = net.ReadUInt(5)
		if net.ReadBool() then x.couleur = { net.ReadUInt(8), net.ReadUInt(8), net.ReadUInt(8) } end
		if net.ReadBool() then x.anim = { vers = net.ReadVector(), duree = net.ReadFloat(), fondu = net.ReadBool() } end
		liste[i] = x
	end
	return liste
end

local function lireEtat()
	local m = { id = net.ReadUInt(CM.BITS.ID), titre = net.ReadString() }
	m.i = net.ReadUInt(CM.BITS.ETAPE)
	m.n = net.ReadUInt(CM.BITS.ETAPE)
	m.type = net.ReadUInt(CM.BITS.ETAPE)
	m.etat = net.ReadUInt(2)
	m.consigne = net.ReadString()
	m.compteur = net.ReadString()
	local chrono = net.ReadFloat()
	m.chrono = chrono ~= 0 and chrono or nil
	local j = net.ReadUInt(8)
	local pente = net.ReadFloat()
	local jnom = net.ReadString()
	if j ~= 255 then m.jauge = { v = j, pente = pente, nom = jnom, t = CurTime() } end
	m.ench = net.ReadUInt(3)
	m.cumul = net.ReadUInt(32)
	if net.ReadBool() then
		m.pastille = { texte = net.ReadString(), net.ReadUInt(8), net.ReadUInt(8), net.ReadUInt(8) }
		m.pastille.coul = Color(m.pastille[1], m.pastille[2], m.pastille[3], 255)
	end
	local nb = net.ReadUInt(2)
	if nb > 0 then
		m.barres = {}
		for i = 1, nb do m.barres[i] = { texte = net.ReadString(), v = net.ReadUInt(7) } end
	end
	if net.ReadBool() then m.repere = { pos = net.ReadVector(), etiquette = net.ReadString(), vehicule = net.ReadBool() } end
	m.cibles = lireCibles()
	m.porte = net.ReadString()
	local objets = net.ReadBool() and lireObjets() or nil
	local evt = net.ReadUInt(3)
	local a, b
	if evt == EVT.GAIN then a, b = net.ReadVector(), net.ReadUInt(32)
	elseif evt == EVT.ERREUR or evt == EVT.AVERTIR then a = net.ReadString()
	elseif evt == EVT.NOUVEAU then a, b = net.ReadString(), net.ReadString()
	elseif evt == EVT.POSE then a = net.ReadVector() end
	m.etapeTexte = m.i .. "/" .. m.n

	if #m.cibles == 2 and m.cibles[1].touche == CM.TOUCHE.CLIC_G and m.cibles[2].touche == CM.TOUCHE.CLIC_D and m.cibles[1].choix then
		m.souris = { m.cibles[1].verbe, m.cibles[2].verbe }
	end
	return m, objets, evt, a, b
end

local LECTEURS = {}

LECTEURS[OP.ETAT] = function()
	local m, objets, evt, a, b = lireEtat()
	local avant = S.m
	if not avant or avant.id ~= m.id then
		S.mApparu = RealTime()
		S.cumulAffiche = 0
		S.r, S.f = nil, nil
		viderObjets()
	end
	S.m = m
	if objets then poserObjets(objets) end
	local now = RealTime()
	if evt == EVT.GAIN then
		S.gains[#S.gains + 1] = { pos = a, texte = "+" .. E.Somme(b), t = now }
		while #S.gains > 8 do table.remove(S.gains, 1) end
		son("geste")
	elseif evt == EVT.ERREUR then
		S.erreurT = now
		son("erreur")
	elseif evt == EVT.ETAPE then
		son("etape")
	elseif evt == EVT.NOUVEAU then
		S.nouveau = { titreTexte = "Nouveau · " .. (a or ""), texte = b or "", t = now }
	elseif evt == EVT.PRISE then
		son("prise")
	elseif evt == EVT.POSE then
		son("geste")
	elseif evt == EVT.AVERTIR then
		S.erreurT = now
		son("avertir")
	end

	S.tenue = nil
end

LECTEURS[OP.RECAP] = function()
	local r = { id = net.ReadUInt(CM.BITS.ID), note = net.ReadUInt(3), titre = net.ReadString(), gain = net.ReadUInt(32),
		lignes = net.ReadString(), xp = net.ReadUInt(16), ench_avant = net.ReadUInt(3), ench_apres = net.ReadUInt(3),
		temps = net.ReadFloat(), record = net.ReadFloat(), nouveau = net.ReadBool(), phrase = net.ReadString(), montee = net.ReadBool() }
	r.t = RealTime()
	r.xpTexte = "+" .. r.xp .. " XP"
	r.e1Texte = "Enchaînement " .. CM.Ench(r.ench_avant)
	r.e2Texte = CM.Ench(r.ench_apres)


	r.depuis = S.m and math.floor(math.max(S.cumulAffiche or 0, S.m.cumul or 0)) or 0
	local tps = CM.Chrono(r.temps)
	if r.nouveau then r.recordTexte = "Nouveau record ! " .. tps
	elseif r.record > 0 then r.recordTexte = tps .. " · record " .. CM.Chrono(r.record)
	else r.recordTexte = tps end
	S.r = r
	S.m = nil
	S.nouveau = nil


	son(r.note == 4 and "parfait" or (r.note == 1 and "rate" or "bien"))
	if r.gain > 0 then timer.Simple(0.25, function() son("gain") end) end
	if r.nouveau then timer.Simple(1.0, function() son("record") end) end
end

LECTEURS[OP.FIN] = function()
	net.ReadUInt(CM.BITS.ID)
	local texte = net.ReadString()
	S.m = nil
	S.nouveau = nil
	viderObjets()
	S.f = texte ~= "" and { texte = texte, t = RealTime() } or nil
end

LECTEURS[OP.PUCE] = function()
	local p = { genre = net.ReadUInt(3), texte = net.ReadString() }
	if net.ReadBool() then p.pos = net.ReadVector() end
	p.t = net.ReadFloat()
	p.recu = RealTime()
	S.puce = p.genre ~= CM.PUCE.RIEN and p or nil
end



local dessiner, monde, touches

local function actif()
	return S.m ~= nil or S.r ~= nil or S.f ~= nil or S.puce ~= nil or S.nouveau ~= nil or #S.gains > 0 or S.ext ~= nil
end


function CM.Rafraichir()
	local H = CM.HUD
	if actif() then
		if H and not H.polices then H.Polices() H.polices = true end
		if H then H.Images() end
		hook.Add("HUDPaint", "KvnEnt_Cmd", dessiner)
		hook.Add("OnScreenSizeChanged", "KvnEnt_Cmd", function() if CM.HUD then CM.HUD.Polices() end S.L = nil end)
		S.L = nil
	else
		hook.Remove("HUDPaint", "KvnEnt_Cmd")
		hook.Remove("OnScreenSizeChanged", "KvnEnt_Cmd")
		S.L = nil
	end
	local m = S.m
	local choix = m and m.cibles and m.cibles[1] and m.cibles[1].choix and not m.souris
	if choix then hook.Add("PostDrawTranslucentRenderables", "KvnEnt_Cmd", monde) else hook.Remove("PostDrawTranslucentRenderables", "KvnEnt_Cmd") end
	if m then hook.Add("PlayerBindPress", "KvnEnt_Cmd", touches) else hook.Remove("PlayerBindPress", "KvnEnt_Cmd") end

	local porte = m and m.porte ~= "" and m.porte or nil
	if porte then
		if not IsValid(S.porteCsm) or S.porteModele ~= porte then
			if IsValid(S.porteCsm) then S.porteCsm:Remove() end
			S.porteCsm = ClientsideModel(porte, RENDERGROUP_OPAQUE)
			S.porteModele = porte
			if IsValid(S.porteCsm) then S.porteCsm:SetNoDraw(true) end
		end
	elseif IsValid(S.porteCsm) then
		S.porteCsm:Remove()
		S.porteCsm, S.porteModele = nil, nil
	end
end













CM.EXT = { arrivee = 250, vie = 600, meme = 300 }

local function dansUnLieu()
	local IC = E.InstanceClient
	return IC ~= nil and IC.dans == true
end


function CM.RepereExterne(pos, nom, quoi)
	if not isvector(pos) then return end
	S.ext = { pos = pos, etiquette = isstring(nom) and nom ~= "" and nom or nil, quoi = quoi == "guidage" and "guidage" or "y_aller",
		fin = RealTime() + CM.EXT.vie, dans = dansUnLieu() }
	S.L = nil
	CM.Rafraichir()
end


function CM.RetirerRepereExterne(quoi)
	if not S.ext or (quoi and S.ext.quoi ~= quoi) then return end
	S.ext = nil
	timer.Simple(0, CM.Rafraichir)
end


local function extValide(ply)
	local x = S.ext
	if not x then return false end
	if not ply:Alive() or RealTime() > x.fin or dansUnLieu() ~= x.dans or (x.quoi == "guidage" and S.m)
		or ply:GetPos():DistToSqr(x.pos) < CM.EXT.arrivee * CM.EXT.arrivee then
		S.ext = nil
		return false
	end
	return true
end


hook.Add("KvnEnt_OrdiOuvert", "KvnEnt_CmdRepere", function(bureau)
	if IsValid(bureau) then CM.RetirerRepereExterne("guidage") end
end)

net.Receive(CM.NET, function()
	local op = net.ReadUInt(CM.BITS.OP)
	local f = LECTEURS[op]
	if f then f() end
	CM.Rafraichir()
end)



local menusT, menusOuverts = 0, false



function CM.PleinEcran()
	if hook.Run("HUDShouldDraw", "KvnEntreprises") == false then return true end
	if gui.IsGameUIVisible() then return true end
	local now = RealTime()
	if now >= menusT then
		menusT = now + 0.2
		local Me = KAVEN and KAVEN.Menus
		local Fo = KAVEN and KAVEN.Forge
		menusOuverts = (Me and isfunction(Me.Nouveau) and Me.Nouveau(nil, nil) ~= nil)
			or (istable(Fo) and (Fo.Phase == "charging" or Fo.Phase == "burst"))
			or hook.Run("KvnEnt_PleinEcran") == true
	end
	return menusOuverts == true
end






local trV, trR = { mask = MASK_PLAYERSOLID_BRUSHONLY or 81931 }, {}
trV.output = trR
local function vu(o, p)
	if not util.TraceLine then return true end
	trV.start, trV.endpos = o, p
	util.TraceLine(trV)
	return not trR.Hit or (trR.Fraction or 0) >= 0.97 or (trR.HitPos ~= nil and trR.HitPos:DistToSqr(p) < 576)
end


local function visee(m, ply)
	if not m.cibles[1] or m.souris then return nil end
	local o, d = ply:EyePos(), ply:GetAimVector()
	local i = CM.Meilleure(o, d, m.cibles, CF.rayon_vise, CF.portee)
	if i and not vu(o, m.cibles[i].pos) then return nil end
	return i and m.cibles[i] or nil
end



function CM.CibleVisee()
	local m = S.m
	local ply = LocalPlayer()
	if not (m and IsValid(ply)) then return nil end
	return visee(m, ply)
end

dessiner = function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	if S.ext and not extValide(ply) and not actif() then timer.Simple(0, CM.Rafraichir) return end
	if CM.PleinEcran() then return end


	if not ply:Alive() then return end
	local H = CM.HUD
	local W, Hh = ScrW(), ScrH()
	if not S.L or S.L.W ~= W or S.L.H ~= Hh then S.L = H.Disposer(S, W, Hh) end
	local L = S.L
	local now, ct = RealTime(), CurTime()
	if #S.anims > 0 then animer() end
	H.ZoneVille(L)
	local m = S.m
	if m then

		if (S.cumulAffiche or 0) < m.cumul then
			S.cumulAffiche = math.min(m.cumul, (S.cumulAffiche or 0) + max(1, m.cumul - (S.cumulAffiche or 0)) * FrameTime() / 0.15)
		end

		if ply:KeyDown(IN_RELOAD) then
			S.abandonT = S.abandonT or now
			S.abandonP = Clamp((now - S.abandonT) / CF.abandon_tenir_s, 0, 1)
		else
			S.abandonT, S.abandonP = nil, 0
		end
		H.Carte(S, L, now, ct)
		if S.nouveau and L.nouveau and not H.Nouveau(S, L, now) then S.nouveau = nil S.L = nil end
		local cible = visee(m, ply)


		local rp = m.repere
		if not cible and (rp or S.ext) then
			local eye = EyePos()
			local ang = EyeAngles()
			if rp then
				H.Repere(S, L, rp.pos, rp.etiquette, rp.vehicule, eye, ang:Right(), ang:Up(), ply:GetPos():Distance(rp.pos))
			else
				H.Repere(S, L, S.ext.pos, S.ext.etiquette, false, eye, ang:Right(), ang:Up(), ply:GetPos():Distance(S.ext.pos))
			end
		else
			S._boiteRepere, S._boiteFleche = nil, nil
			local zr = L.zRepere
			zr[1], zr[2], zr[3], zr[4] = 0, 0, 0, 0
		end
		if cible then
			H.Prompt(S, L, cible)

			if cible.tenir > 0 then
				local tenu = 0
				if ply:KeyDown(IN_USE) then
					if not S.tenue or S.tenue.c ~= cible then S.tenue = { c = cible, t0 = now } end
					tenu = now - S.tenue.t0
				elseif S.tenue then
					cible.acquis = min(cible.tenir, cible.acquis + (now - S.tenue.t0))
					S.tenue = nil
				end
				local p = (cible.acquis + tenu) / cible.tenir
				if p > 0 then H.Arc(W / 2, Hh / 2, 28 * L.k, p, H.K.jaune, 1) end
			end
		else
			S._boitePrompt = nil
			local zp = L.zPrompt
			zp[1], zp[2], zp[3], zp[4] = 0, 0, 0, 0
		end
		if L.souris then H.Souris(S, L) end
		if L.compteur then H.Compteur(S, L) end
		if L.porte and IsValid(S.porteCsm) then

			local lacet = EyeAngles().y
			local d = math.AngleDifference(lacet, S.lacet or lacet)
			S.lacet = (S.lacet or lacet) + d * min(1, FrameTime() * 6)
			H.Porte(S.porteCsm, L.porte, Clamp(-d * 0.6, -12, 12) * L.k)
		end
		if #S.gains > 0 then H.Gains(S, L, now) end
	else
		if S.f and L.fin and not H.Fin(S, L, now) then S.f = nil S.L = nil end
		if S.r and L.recap and not H.Recap(S, L, now) then S.r = nil S.L = nil viderObjets() end
		if S.puce and L.puce and not S.r then

			if S.puce.genre == CM.PUCE.OFFRE and ply:KeyDown(IN_RELOAD) then
				S.offreT = S.offreT or now
				S.offreP = Clamp((now - S.offreT) / (CF.accepter_tenir_s or 1), 0, 1)
			else
				S.offreT, S.offreP = nil, 0
			end
			local d = S.puce.pos and ply:GetPos():Distance(S.puce.pos) or nil
			H.Puce(S, L, now, ct, d)
			if S.puce.pos and S.puce.genre == CM.PUCE.REJOINDRE then
				local ang = EyeAngles()


				local x = S.ext
				local nom = x and x.pos:DistToSqr(S.puce.pos) < CM.EXT.meme * CM.EXT.meme and x.etiquette or nil
				H.Repere(S, L, S.puce.pos, nom, false, EyePos(), ang:Right(), ang:Up(), d)
				S.extFait = true
			end
		end

		if S.ext and not S.extFait and not S.r then
			local ang = EyeAngles()
			H.Repere(S, L, S.ext.pos, S.ext.etiquette, false, EyePos(), ang:Right(), ang:Up(), ply:GetPos():Distance(S.ext.pos))
		end
		S.extFait = nil
		if #S.gains > 0 then H.Gains(S, L, now) end
	end
	if not actif() then timer.Simple(0, CM.Rafraichir) end
end


local PLAQUE_ANG = Angle()
monde = function(profondeur, ciel)
	if ciel or not S.m then return end
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	local H = CM.HUD
	local m = S.m
	local vise = visee(m, ply)
	local eye = EyePos()
	for _, c in ipairs(m.cibles) do
		if c.choix then
			local yaw = (eye - c.pos):Angle().y
			PLAQUE_ANG:SetUnpacked(0, yaw + 90, 90)
			local avance = c == vise and 0.4 or 0
			local dir = (eye - c.pos):GetNormalized()
			cam.Start3D2D(c.pos + dir * avance, PLAQUE_ANG, 0.06)
				surface.SetFont(H.Pol.plaque)
				local tw = surface.GetTextSize(c.verbe)
				local w, h = tw + 64, 72
				local a = c == vise and 1 or 0.66
				if not H.Neuf("verre_pastille", -w / 2, -h / 2, w, h, a, 2) then draw.RoundedBox(16, -w / 2, -h / 2, w, h, Color(15, 42, 51, 230 * a)) end
				surface.SetAlphaMultiplier(a)
				draw.SimpleText(c.verbe, H.Pol.plaque, 0, 0, c == vise and H.K.jaune or H.K.c100, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				surface.SetAlphaMultiplier(1)
			cam.End3D2D()
		end
	end
end


local BLOQUES = { invnext = true, invprev = true, lastinv = true, slot1 = true, slot2 = true, slot3 = true, slot4 = true, slot5 = true, slot6 = true }
touches = function(ply, bind, presse)
	if not presse or not S.m then return end
	local w = ply:GetActiveWeapon()
	if not (IsValid(w) and w:GetClass() == CF.outil) then return end
	local b = string.gsub(string.lower(bind), "^%+", "")
	if BLOQUES[b] then return true end
end





local function dessinerPorteurs(p)
	if p == LocalPlayer() then return end
	local modele = S.porteurs[p:SteamID64() or ""]
	if not modele then return end
	local m = S.pool[modele]
	if not IsValid(m) then
		m = ClientsideModel(modele, RENDERGROUP_OPAQUE)
		if not IsValid(m) then return end
		m:SetNoDraw(true)
		S.pool[modele] = m
	end
	local os = p:LookupBone("ValveBiped.Bip01_R_Hand")
	local og = p:LookupBone("ValveBiped.Bip01_L_Hand")
	local pd = os and p:GetBonePosition(os)
	local pg = og and p:GetBonePosition(og)
	local a = p:GetAngles()
	local pos = (pd and pg) and (pd + pg) * 0.5 + a:Forward() * 6 or p:GetPos() + a:Forward() * 18 + Vector(0, 0, 42)
	m:SetPos(pos)
	m:SetAngles(Angle(0, a.y, 0))
	m:DrawModel()
end




net.Receive("kvn_ent_porteurs", function()
	local t = {}
	for _ = 1, net.ReadUInt(7) do
		local sid, m = net.ReadString(), net.ReadString()
		if sid ~= "" and m ~= "" then t[sid] = m end
	end
	S.porteurs = t
	if next(t) then hook.Add("PostPlayerDraw", "KvnEnt_CmdPorte", dessinerPorteurs)
	else hook.Remove("PostPlayerDraw", "KvnEnt_CmdPorte") end
end)



CM.Ordre = nil


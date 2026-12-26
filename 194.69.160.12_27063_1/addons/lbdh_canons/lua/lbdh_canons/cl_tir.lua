-- oink.industries
-- lua source: addons/lbdh_canons/lua/lbdh_canons/cl_tir.lua
-- LBDH Canons, client : sons de tir (proche / lointain / écho, retard d/v), effets Lua de
-- bouche, recul (cl_recul.lua), programmation de la culasse, réglages du joueur, réception du
-- tir hors PVS.

local C = LBDH_CANONS
local IsValid, CurTime, EyePos, EyeVector = IsValid, CurTime, EyePos, EyeVector
local math, table, timer, sound, util = math, table, timer, sound, util
local Vector, Angle, EffectData = Vector, Angle, EffectData

-- Réglages du joueur (enregistrés chez lui, jamais envoyés au serveur) ---------------------
C.CV = C.CV or {}
C.CV.fx = CreateClientConVar("lbdh_canons_fx", "2", true, false,
	"Effets de tir des canons : 0 = Gredwitch seul, 1 = allege, 2 = complet", 0, 2)
C.CV.sons = CreateClientConVar("lbdh_canons_sons", "1", true, false,
	"Sons de tir des canons : 0 = Gredwitch, 1 = LBDH (lot 2 s'il est installe), 2 = LBDH lot 1 force", 0, 2)
-- 26/10 : spectaculaire (C) par défaut, sa demande « plus d'effets quand on tire, tout » ; nouveau nom de réglage pour que
-- l'ancienne valeur enregistrée (B, posée par les séances de captures) ne la masque pas
C.CV.variante = CreateClientConVar("lbdh_canons_intensite", "C", true, false,
	"Variante visuelle des tirs : A (sobre, photos d'epoque), B (appuyee), C (spectaculaire)")
C.CV.debug = CreateClientConVar("lbdh_canons_debug", "0", false, false,
	"Trace l'axe des bouches (debugoverlay, demande developer 1)", 0, 1)

function C.FXMode() return math.Clamp(C.CV.fx:GetInt(), 0, 2) end
function C.SonsMode() return math.Clamp(C.CV.sons:GetInt(), 0, 2) end

-- Variante en cours (une variante peut être imposée le temps d'un tir de diagnostic)
function C.Variante()
	if C.VarianteForcee then return C.VarianteForcee end
	local k = string.upper(string.sub(C.CV.variante:GetString() or "C", 1, 1))
	return C.Variantes[k] or C.Variantes.C
end

-- Clé de l'état sonore pour lequel les CSoundPatch d'une pièce ont été construits
function C.CleSons(p)
	if p and C.Actif() and C.SonsMode() > 0 and not (p.sons and p.sons.garder_gredwitch) then return 1 end
	return 0
end

-- Erreurs des couches LBDH : jamais bloquantes pour le tir Gredwitch, affichées au plus toutes les 10 s
local derniereErreur = -1e9
function C.Erreur(err)
	if CurTime() - derniereErreur < 10 then return end
	derniereErreur = CurTime()
	ErrorNoHalt("[lbdh_canons] " .. tostring(err) .. "\n")
end

-- Son muet : remplace le tir Gredwitch des Cannon et Mortar quand LBDH joue les siens.
local function rien() end
C.MUET = C.MUET or {
	Play = rien, PlayEx = rien, Stop = rien, ChangeVolume = rien, ChangePitch = rien,
	SetSoundLevel = rien, FadeOut = rien, SetDSP = rien,
	IsPlaying = function() return false end,
	GetSoundLevel = function() return 0 end,
	GetVolume = function() return 0 end,
	GetPitch = function() return 100 end,
}

-- Plafonds de performance ----------------------------------------------------------------
-- Les particules longues sont comptées par lots {fin, n}, purgés à la demande : ni Think ni minuteur par particule.
local lots = { longues = {} }
local vivantes = { longues = 0 }

local function purger(genre)
	local t, l = CurTime(), lots[genre]
	local i = 1
	while i <= #l do
		if l[i][1] <= t then
			vivantes[genre] = vivantes[genre] - l[i][2]
			table.remove(l, i)
		else
			i = i + 1
		end
	end
	if vivantes[genre] < 0 then vivantes[genre] = 0 end
	return vivantes[genre]
end

-- Réserve jusqu'à n particules de durée de vie <= duree ; rend le nombre accordé.
function C.Reserver(n, duree)
	local genre = "longues"
	n = math.floor(n or 0)
	if n <= 0 then return 0 end
	local plafond = C.PLAFOND_LONGUES
	local libre = plafond - purger(genre)
	local a = math.min(n, math.max(libre, 0))
	if a > 0 then
		local l = lots[genre]
		l[#l + 1] = { CurTime() + (duree or 5), a }
		vivantes[genre] = vivantes[genre] + a
	end
	return a
end

function C.Vivantes() return purger("longues") end

-- Au plus PLAFOND_SONS_LOIN sons lointains lancés par fenêtre de 0,5 s, toutes pièces confondues
-- (n = nombre de sound.Play de la couche : 2 pour l'écho)
local quota = { debut = 0, n = 0 }
function C.QuotaSonLoin(n)
	n = n or 1
	local t = CurTime()
	if t - quota.debut > C.FENETRE_SONS_LOIN then
		quota.debut, quota.n = t, 0
	end
	if quota.n + n > C.PLAFOND_SONS_LOIN then return false end
	quota.n = quota.n + n
	return true
end

-- Palier d'effet selon la distance à l'œil : -1 = rien (derrière la caméra), 0 complet ... 3 lueur seule
function C.Palier(pos)
	local eye = EyePos()
	local dv = pos - eye
	local d = dv:Length()
	if d > C.PALIERS.derriere and dv:Dot(EyeVector()) < 0 then return -1, d end
	if d < C.PALIERS.complet then return 0, d end
	if d < C.PALIERS.allege then return 1, d end
	if d < C.PALIERS.lointain then return 2, d end
	return 3, d
end

-- Précache des PCF non précachées par Gredwitch (fait au premier tir : gred.Precache doit être passé avant)
local precache = false
function C.PrecacheFX()
	if precache then return end
	precache = true
	for _, nom in ipairs(C.PCF_A_PRECACHER) do PrecacheParticleSystem(nom) end
	for _, p in pairs(C.P) do
		local s = p.sons or {}
		for _, f in ipairs(s.tir or {}) do util.PrecacheSound(f) end
	end
	C.PrecacheSons()
end

-- Précache des fichiers du lot 2 installés (tir, rechargement, impacts) : une fois, à l'entrée en jeu, pour que le
-- premier coup ne charge pas son fichier en jouant
local sonsPrecaches = false
function C.PrecacheSons()
	if sonsPrecaches then return end
	sonsPrecaches = true
	local vus = {}
	local function pc(f)
		if isstring(f) and not vus[f] and C.SonExiste(f) then
			vus[f] = true
			util.PrecacheSound(f)
		end
	end
	for _, p in pairs(C.P) do
		local l2 = p.sons and p.sons.lot2
		if l2 then
			for _, f in ipairs(l2.proche or {}) do pc(f) end
			for _, f in ipairs(l2.lointain or {}) do pc(f) end
			for _, q in pairs(l2.queue or {}) do
				for _, f in ipairs(q) do pc(f) end
			end
		end
		for _, f in pairs(p.recharge_lot2 or {}) do pc(f) end
	end
	for _, I in pairs(C.Impacts or {}) do
		for _, champ in ipairs({ "proche", "moyen", "loin" }) do
			for _, f in ipairs(I[champ] or {}) do pc(f) end
		end
	end
	for _, f in pairs(C.Arrivees or {}) do pc(f) end
	for _, liste in pairs(C.Vol and C.Vol.departs or {}) do for _, f in ipairs(liste) do pc(f) end end
	for _, liste in pairs(C.Vol and C.Vol.arrivees or {}) do for _, f in ipairs(liste) do pc(f) end end
	for _, f in pairs(C.Vol and C.Vol.tenus or {}) do pc(f) end
	for _, liste in pairs(C.Retombees or {}) do
		if istable(liste) then for _, f in ipairs(liste) do pc(f) end end
	end
end
hook.Add("InitPostEntity", "lbdh_canons_precache_sons", function() C.PrecacheSons() end)

-- Existence d'un son (lot 2), mise en cache : file.Exists une fois par chemin
local existe = {}
function C.SonExiste(chemin)
	local e = existe[chemin]
	if e == nil then
		e = file.Exists("sound/" .. chemin, "GAME")
		existe[chemin] = e
	end
	return e
end

-- Sous-liste des fichiers réellement installés (le lot 2 peut n'en livrer qu'une partie),
-- en cache par liste ; clés faibles : un rechargement de sh_profils ne garde pas les anciennes.
local filtres = setmetatable({}, { __mode = "k" })
function C.Existants(liste)
	if not liste then return {} end
	local r = filtres[liste]
	if r == nil then
		r = {}
		for _, f in ipairs(liste) do
			if C.SonExiste(f) then r[#r + 1] = f end
		end
		filtres[liste] = r
	end
	return r
end

-- Oublie le cache (banc, ou contenu monté en cours de partie)
function C.OublierSons()
	existe = {}
	filtres = setmetatable({}, { __mode = "k" })
end

local function lot2Pret(p)
	local l2 = p.sons and p.sons.lot2
	if not l2 or C.SonsMode() == 2 then return false end
	return #C.Existants(l2.proche) > 0 and #C.Existants(l2.lointain) > 0
end

local function auHasard(liste)
	if not liste or #liste == 0 then return nil end
	return liste[math.random(1, #liste)]
end

local function differer(t, f)
	if t <= 0 then f() else timer.Simple(t, f) end
end

-- Écho : au moins 2 des 4 traces horizontales de 3000 u touchent (village, relief). En cache par case de 512 u.
local DIRS = { Vector(1, 0, 0), Vector(-1, 0, 0), Vector(0, 1, 0), Vector(0, -1, 0) }
local HAUT = Vector(0, 0, 64)
local cacheEcho, nEcho = {}, 0
function C.Echo(pos)
	local cle = math.floor(pos.x / 512) .. ":" .. math.floor(pos.y / 512) .. ":" .. math.floor(pos.z / 512)
	local r = cacheEcho[cle]
	if r ~= nil then return r end
	local depart = pos + HAUT
	local touches = 0
	local tr = { start = depart, mask = MASK_SOLID_BRUSHONLY }
	for i = 1, 4 do
		tr.endpos = depart + DIRS[i] * 3000
		local res = util.TraceLine(tr)
		if res.Hit and not res.HitSky then touches = touches + 1 end
	end
	r = touches >= 2
	if nEcho > 512 then cacheEcho, nEcho = {}, 0 end
	cacheEcho[cle] = r
	nEcho = nEcho + 1
	return r
end

local function typeQueue(pos)
	local carte = string.lower(game.GetMap() or "")
	if C.Echo(pos) then
		for _, q in ipairs(C.QueueCartes) do
			if string.find(carte, q.motif, 1, true) then return q.type end
		end
		return "village"
	end
	return "plaine"
end

-- Son de tir d'un canon ou d'un mortier (position monde de la bouche) ----------------------
-- Lot 1 : variante '^' au hasard, retardée de d/v ; le moteur dose lui-même proche/lointain
-- (voies gauche/droite). Lot 2 (si installé) : fondu à puissance constante entre fichiers mono.
C.DernierSon = C.DernierSon or {}

-- Tirs tendus récents (antichars, C.Vol.SANS_VOL) : cl_impacts.lua ne fait pas « voler » l'obus qui en sort
C.TirsTendus = C.TirsTendus or {}
function C.TirTendu(pos, t)
	local liste = C.TirsTendus
	for i = #liste, 1, -1 do
		local r = liste[i]
		if math.abs(t - r.t) < 1 and r.pos:DistToSqr(pos) < 360000 then return true end   -- 1 s, 600 u
		if CurTime() - r.t > 3 then table.remove(liste, i) end
	end
	return false
end

function C.JouerSonTir(p, pos, horsPVS)
	if C.Vol and C.Vol.SANS_VOL and C.Vol.SANS_VOL[p.famille] then
		local liste = C.TirsTendus
		liste[#liste + 1] = { pos = pos, t = CurTime() }
		if #liste > 16 then table.remove(liste, 1) end
	end
	local s = p.sons
	if not s or s.garder_gredwitch then return end
	local d = EyePos():Distance(pos)
	local t = d / C.VITESSE_SON
	if t < 0.03 then t = 0 end
	local D1, D2 = p.D1 or 2000, p.D2 or 6000
	-- 26/10 (banc enregistré) : joué avec une portée moteur de 140, le son sortait ~10 dB plus bas qu'à portée 0, même à
	-- 60 u de l'oreille (« on entend pas assez », puis « aucun son »). Portée 0 comme le tir Gredwitch d'origine
	-- (CreateSound niveau 0) : le moteur ne touche plus au volume, la distance est dosée ici (retard d/v, fondu
	-- proche → lointain, et cette baisse douce : moitié à 10 000 u, plancher 0,3 au-delà de 28 000 u).
	local att = math.Clamp(math.sqrt(2500 / math.max(d, 2500)), 0.3, 1)
	local NIV = C.NIVEAU_SON_TIR
	local vol = (s.vol or 1) * (C.VOLUME_TIR or 1)
	local pitch = math.random(96, 104)
	local info = { classe = p.classe, d = math.Round(d), t = math.Round(t, 2), hors_pvs = horsPVS == true, couches = {} }

	-- au-delà de D2, la couche principale compte dans le quota des sons lointains
	if d > D2 and not C.QuotaSonLoin() then
		info.couches[1] = "coupe (quota de sons lointains)"
		C.DernierSon = info
		return
	end

	if lot2Pret(p) then
		local k = math.Clamp((d - D1) / math.max(D2 - D1, 1), 0, 1)
		local vProche, vLoin = math.cos(k * math.pi / 2), math.sin(k * math.pi / 2)
		local fp, fl = auHasard(C.Existants(s.lot2.proche)), auHasard(C.Existants(s.lot2.lointain))
		differer(t, function()
			if vProche > 0.02 then sound.Play(fp, pos, NIV, pitch, vol * vProche * att) end
			if vLoin > 0.02 then sound.Play(fl, pos, NIV, pitch, vol * vLoin * att) end
		end)
		info.couches[#info.couches + 1] = string.format("lot2 proche %.2f %s / lointain %.2f %s", vProche, fp, vLoin, fl)
		if d > D1 and C.QuotaSonLoin() then
			local q = s.lot2.queue and s.lot2.queue[typeQueue(pos)]
			local fq = q and auHasard(C.Existants(q))
			if fq then
				differer(t + 0.1, function() sound.Play(fq, pos, NIV, 100, vol * 0.5 * att) end)
				info.couches[#info.couches + 1] = "queue " .. fq
			end
		elseif d <= D1 then
			-- 27/10 (« faut rajouter un peu d'écho au départ ») : près de la pièce aussi, le coup revient du décor
			-- (même queue HLL plaine / bocage / village, plus bas et un peu après)
			local q = s.lot2.queue and s.lot2.queue[typeQueue(pos)]
			local fq = q and auHasard(C.Existants(q))
			if fq then
				differer(t + 0.22, function() sound.Play(fq, pos, NIV, math.random(96, 102), vol * 0.38 * att) end)
				info.couches[#info.couches + 1] = "echo proche " .. fq
			end
		end
	else
		local f = auHasard(s.tir)
		if not f then return end
		differer(t, function() sound.Play(f, pos, NIV, pitch, vol * att) end)
		info.couches[#info.couches + 1] = "lot1 " .. f
		-- couche lointaine (mortiers : même fichier, plus grave), en fondu au-delà de D1
		if s.tir_loin and d > D1 then
			local k = math.Clamp((d - D1) / math.max(D2 - D1, 1), 0, 1)
			local vL = math.sin(k * math.pi / 2) * (s.tir_loin.vol or 0.5) * att
			if vL > 0.02 and C.QuotaSonLoin() then
				differer(t, function() sound.Play(s.tir_loin.fichier, pos, NIV, s.tir_loin.pitch or 80, vL) end)
				info.couches[#info.couches + 1] = string.format("lointain %.2f", vL)
			end
		end
		-- écho simple : même variante, deux fois, plus bas et plus grave
		if d > D1 and C.Echo(pos) and C.QuotaSonLoin(2) then
			differer(t + 0.35, function() sound.Play(f, pos, NIV, 90, vol * 0.25 * att) end)
			differer(t + 0.9, function() sound.Play(f, pos, NIV, 85, vol * 0.12 * att) end)
			info.couches[#info.couches + 1] = "echo x2"
		end
	end
	-- 27/10 : l'obus qui s'éloigne (souffle + frottement de l'air), entendu près de la pièce ; pas pour les mortiers (leur
	-- obus a son sifflement d'arrivée) ni les lance-roquettes (la roquette porte son propre son)
	local V = C.Vol
	if V and p.famille ~= "mortier" and p.famille ~= "lance_roquettes" and not (V.SANS_VOL and V.SANS_VOL[p.famille])
		and d < V.DEPART_PORTEE then
		local fd = auHasard(C.Existants(V.departs[C.ClasseDepart(p.calibre)]))
		local vD = vol * att * (1 - d / V.DEPART_PORTEE)
		if fd and vD > 0.02 then
			differer(t + 0.05, function() sound.Play(fd, pos, NIV, math.random(95, 105), vD) end)
			info.couches[#info.couches + 1] = string.format("depart %.2f %s", vD, fd)
		end
	end
	C.DernierSon = info
end

-- Bouches ------------------------------------------------------------------------------
-- Axe le plus proche de la verticale parmi les 6 de l'attache (mortier : le tube monte toujours)
local function axeMontant(a)
	local f, u, r = a:Forward(), a:Up(), a:Right()
	local best = u
	for _, c in ipairs({ f, -f, u, -u, r, -r }) do
		if c.z > best.z then best = c end
	end
	return best
end

-- Position monde et axe de tir d'une bouche (même calcul que FireCannon / FireMG de Gredwitch :
-- FireCannon retranche Angle(AddShootAngle, -90, 0), FireMG n'ajoute que ShootAngleOffset)
function C.PositionBouche(ent, m)
	local mz = ent.TurretMuzzles and ent.TurretMuzzles[m]
	if not mz then return ent:GetPos(), ent:GetForward() end
	local pos = ent:LocalToWorld(mz.Pos)
	local ang = ent:LocalToWorldAngles(mz.Ang) + (ent.ShootAngleOffset or Angle(0, -90, 0))
	if ent.EmplacementType ~= "MG" then ang = ang + Angle(-(tonumber(ent.AddShootAngle) or 0), 90, 0) end
	local dir = ang:Forward()
	-- Mortier : FireMortar ne se sert pas de cet axe ; si le calcul des canons ne monte pas, on
	-- prend l'axe de l'attache le plus vertical (à vérifier en jeu avec lbdh_canons_debug 1)
	if ent.EmplacementType == "Mortar" and dir.z < 0.3 then dir = axeMontant(ent:LocalToWorldAngles(mz.Ang)) end
	if C.CV.debug:GetBool() then
		debugoverlay.Line(pos, pos + dir * 200, 3, Color(255, 60, 30), true)
		debugoverlay.Cross(pos, 8, 3, Color(255, 255, 255), true)
	end
	return pos, dir
end

-- Bouche(s) qui viennent de tirer : 0 = toutes (tir simultané)
function C.BoucheTiree(ent)
	local n = ent.TurretMuzzles and #ent.TurretMuzzles or 0
	if n <= 1 then return 1 end
	if not ent.Sequential then return 0 end
	if ent.EmplacementType == "MG" then
		-- côté client, PreFire tourne pour les MG : la bouche courante a déjà avancé
		local m = (ent._CurrentMuzzle or 2) - 1
		if m < 1 then m = n end
		return m
	end
	-- Cannon à bouches alternées : le client n'avance jamais la bouche ; le serveur nous la donne
	if ent.LBDH_BoucheT and CurTime() - ent.LBDH_BoucheT < 1 and ent.LBDH_BoucheServeur then
		ent.LBDH_BoucheT = nil
		local m = math.Clamp(ent.LBDH_BoucheServeur, 1, n)
		ent.LBDH_Bouche = m
		return m
	end
	local m = (ent.LBDH_Bouche or 0) % n + 1
	ent.LBDH_Bouche = m
	return m
end

-- Attache de la bouche m (pour une PCF qui suit le tube), dans l'ordre de InitAttachmentsCL
function C.AttacheBouche(ent, m)
	if not ent.LBDH_Attaches then
		local l = {}
		for _, a in pairs(ent:GetAttachments() or {}) do
			if string.StartWith(a.name, "muzzle") then l[#l + 1] = ent:LookupAttachment(a.name) end
		end
		ent.LBDH_Attaches = l
	end
	return ent.LBDH_Attaches[m] or 0
end

-- Effet Lua de tir sur une bouche
function C.EffetTir(ent, p, v, pos, dir, m, fx, forcerPalier)
	local palier = forcerPalier or C.Palier(pos)
	if palier < 0 then return end
	if fx == 1 and palier < 1 then palier = 1 end
	C.PrecacheFX()
	local ed = EffectData()
	if IsValid(ent) then
		ed:SetEntity(ent)
		ed:SetAttachment(C.AttacheBouche(ent, m))
	end
	ed:SetOrigin(pos)
	ed:SetNormal(dir)
	ed:SetScale(p.echelle or 1)
	local flags = 2
	if p.frein then flags = flags + 1 end
	if (v.onde or 0) > 0 then flags = flags + 4 end
	if p.fumee_longue then flags = flags + 8 end
	ed:SetFlags(flags)
	ed:SetMagnitude(palier)
	ed:SetRadius(v.index)
	ed:SetColor(C.EFFET[p.effet] or 1)
	ed:SetMaterialIndex(math.Round((p.poussiere or 1) * 10))
	ed:SetHitBox(p.signature_index or 0)   -- signature de la pièce (C.Signatures)
	util.Effect("lbdh_canon_tir", ed, true, true)
end

-- Fumée de culasse au moment où Gredwitch éjecte la douille (t0 + AnimPlayTime + TimeToEjectShell)
function C.ProgrammerCulasse(ent, p, m, v)
	if not IsValid(ent) or ent.EmplacementType ~= "Cannon" or p.effet == "lance_roquettes" then return end
	if not ent.TurretEjects or not ent.TurretEjects[1] then return end
	local delai = (ent.AnimPlayTime or 1) + (ent.TimeToEjectShell or 0.2)   -- ShellEjectTime (forge) n'est lu nulle part
	if delai < 0 then delai = 0 end
	timer.Simple(delai, function()
		if not IsValid(ent) then return end
		local ej = ent.TurretEjects[m] or ent.TurretEjects[1]
		if not ej then return end
		local pos = ent:LocalToWorld(ej.Pos)
		local palier = C.Palier(pos)
		if palier < 0 or palier >= 2 then return end
		local ed = EffectData()
		ed:SetOrigin(pos)
		ed:SetNormal(ent:LocalToWorldAngles(ej.Ang):Forward())
		ed:SetScale(p.echelle or 1)
		ed:SetMagnitude(palier)
		ed:SetRadius(v.index)
		util.Effect("lbdh_canon_culasse", ed, true, true)
	end)
end

-- PCF de bouche (variantes B et C) : comme gred_particle_emp_muzzle, mais sur la bonne bouche
function C.PCFBouche(ent, p, m)
	local nom = p.pcf_bouche
	if nom == false then return end
	nom = nom or ent.MuzzleEffect
	if not isstring(nom) then return end
	local mz = ent.TurretMuzzles and ent.TurretMuzzles[m]
	if not mz then return end
	ParticleEffect(nom, ent:LocalToWorld(mz.Pos), ent:LocalToWorldAngles(mz.Ang), nil)
end

local Z_CANON = Vector(0, 0, 10)
local ANG_SOL = Angle(90, 0, 0)
local function fumeeSolGredwitch(ent)
	if not gred or not gred.Particles then return end
	local ed = EffectData()
	ed:SetOrigin(ent:GetPos() - (ent.EmplacementType == "Mortar" and vector_origin or Z_CANON))
	ed:SetAngles(ANG_SOL)
	ed:SetFlags(table.KeyFromValue(gred.Particles, "gred_mortar_explosion_smoke_ground") or 0)
	util.Effect("gred_particle_simple", ed)
end
C.FumeeSolGredwitch = fumeeSolGredwitch

-- Tir complet d'un canon / mortier : son LBDH, effets, culasse. Utilisé par OnShoot et par le diagnostic.
function C.TirCanon(ent, p, v, fx, opts)
	opts = opts or {}
	local m = opts.bouche or C.BoucheTiree(ent)
	local liste = {}
	if m == 0 then
		for i = 1, #ent.TurretMuzzles do liste[i] = i end
	else
		liste[1] = m
	end
	local pos1 = C.PositionBouche(ent, liste[1])
	if opts.son ~= false and C.SonsMode() > 0 then C.JouerSonTir(p, pos1, false) end
	if fx > 0 and opts.effet ~= false then
		for _, mm in ipairs(liste) do
			local pos, dir = C.PositionBouche(ent, mm)
			if opts.pcf_gredwitch then C.PCFBouche(ent, p, mm) end
			C.EffetTir(ent, p, v, pos, dir, mm, fx, opts.palier)
		end
		if opts.fumee_sol_gredwitch then fumeeSolGredwitch(ent) end
		if opts.culasse ~= false then C.ProgrammerCulasse(ent, p, liste[1], v) end
	end
	-- recul de la pièce et tremblement des vues (même sans effet visuel : on sent le coup derrière soi)
	if fx > 0 and opts.recul ~= false and C.Recul then C.Recul(ent, p, v, { tireur = opts.tireur }) end
	ent.LBDH_DernierTir = CurTime()
	return liste
end

-- Surcharges des méthodes Gredwitch (posées par sh_patch.lua) ------------------------------

function C.ReloadSoundsCL(self, ...)
	local orig = self.LBDH_OrigReloadSoundsCL
	if orig then orig(self, ...) end

	local p = C.Profil(self)
	local cle = C.CleSons(p)
	self.LBDH_EtatSons = cle
	if cle == 0 then return end
	local sons = self.sounds
	if not istable(sons) then return end

	if self.EmplacementType ~= "MG" then
		-- le tir Gredwitch se tait : LBDH joue proche, lointain et écho
		if sons.shoot and sons.shoot ~= C.MUET then sons.shoot:Stop() end
		sons.shoot = C.MUET
	end
end

-- Cannon / Mortar avec effets LBDH : l'OnShoot d'origine (cl_init.lua:434-474), sans ses visuels
-- quand la variante n'en veut pas.
local function onShootCanon(self, p, v)
	self.PlayStopSound = true
	local sons = self.sounds
	if istable(sons) then
		if sons.stop then sons.stop:Stop() elseif sons.shoot then sons.shoot:Stop() end
		if sons.shoot then sons.shoot:Play() end   -- muet si LBDH joue le son
	end
	self.ShouldDoRecoil = true
	self.LastShoot = CurTime()
end

function C.OnShootCL(self, ...)
	local orig = self.LBDH_OrigOnShoot
	local p = C.Profil(self)
	if not p or not C.Actif() then
		if orig then return orig(self, ...) end
		return
	end
	-- l'interrupteur ou un réglage a changé depuis la création des sons : on les refait
	if self.LBDH_EtatSons ~= C.CleSons(p) and isfunction(self.ReloadSounds) then self:ReloadSounds() end

	-- déjà entendu par le message hors PVS (entité dormante) : ne pas doubler
	if self.LBDH_HorsPVST and CurTime() - self.LBDH_HorsPVST < 0.5 then
		self.LBDH_HorsPVST = nil
		if orig then return orig(self, ...) end
		return
	end

	local fx = C.FXMode()
	local v = C.Variante()
	if self.EmplacementType == "MG" then   -- aucune MG n'a de profil : sécurité
		if orig then return orig(self, ...) end
		return
	end
	if fx == 0 then
		if orig then orig(self, ...) end
	else
		onShootCanon(self, p, v)
	end

	local ok, err = pcall(C.TirCanon, self, p, v, fx, {
		pcf_gredwitch = v.pcf_gredwitch, fumee_sol_gredwitch = v.fumee_sol_gredwitch,
	})
	if not ok then C.Erreur(err) end
end

-- Tir entendu hors PVS ------------------------------------------------------------------
net.Receive("lbdh_canons_tir", function()
	local idx = net.ReadUInt(13)
	local pi = net.ReadUInt(7)
	local bouche = net.ReadUInt(3)
	local pos = Vector(net.ReadInt(17), net.ReadInt(17), net.ReadInt(17))
	if not C.Actif() then return end
	local p = C.ParIndex[pi]
	if not p then return end
	local ent = Entity(idx)
	if IsValid(ent) and ent.IsEmplacement and not ent:IsDormant() then
		-- la pièce est chez nous : l'OnShoot Gredwitch arrive juste derrière, il fera tout
		ent.LBDH_BoucheServeur = bouche
		ent.LBDH_BoucheT = CurTime()
		return
	end
	if IsValid(ent) then ent.LBDH_HorsPVST = CurTime() end
	if C.SonsMode() > 0 then
		local ok, err = pcall(C.JouerSonTir, p, pos, true)
		if not ok then C.Erreur(err) end
	end
end)

-- Un réglage change : refaire les sons des pièces posées
local function refaireSons()
	if C.PatcherInstances then C.PatcherInstances(true) end
end
cvars.AddChangeCallback("lbdh_canons_sons", function() refaireSons() end, "lbdh_canons")


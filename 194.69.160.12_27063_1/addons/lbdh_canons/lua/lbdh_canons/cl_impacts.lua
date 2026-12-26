-- oink.industries
-- lua source: addons/lbdh_canons/lua/lbdh_canons/cl_impacts.lua
-- LBDH Canons, client : explosions des obus et sifflement d'arrivée des obus de canon (27/10, ses retours « il faut
-- augmenter le son de l'explosion de l'impact, il est vraiment pas fort » et « il doit y avoir du son dans les airs avant
-- que ça explose et retombe »).
--
-- Explosions : sv_impacts.lua donne à Gredwitch un fichier muet par jeu (C.ImpactsMuets) ; Gredwitch le joue (niveau 112,
-- secousse de l'écran) et annonce l'explosion par le hook GredExplosion, où l'on joue la vraie prise au niveau 0 : volume
-- plein jusqu'à C.IMPACT_DIST.ref, puis en racine de la distance, avec le retard du son (même loi que le tir, cl_tir.lua).
--
-- Arrivée : chaque obus Gredwitch (base_shell) est suivi ; quand il redescend après au moins ARRIVEE_VOL_MIN s de vol, on
-- prédit son point de chute (vitesse mesurée image par image, pesanteur du moteur) ; si l'on est à moins de ARRIVEE_PORTEE
-- de ce point, le sifflement part pour finir à l'impact, et s'arrête si l'obus éclate plus tôt (bâtiment, arbre).
-- Les obus de mortier, que Gredwitch fait tomber à la verticale, gardent leur sifflement (C.Arrivees).
--
-- Vol tenu : près de la pièce au départ, le frottement d'air de l'obus joue jusqu'à l'explosion (voir tenir()).

local C = LBDH_CANONS
local IsValid, CurTime, EyePos = IsValid, CurTime, EyePos
local math, hook, timer, sound = math, hook, timer, sound
local Vector = Vector

local function auHasard(liste)
	if not liste or #liste == 0 then return nil end
	return liste[math.random(1, #liste)]
end

-- Explosions -------------------------------------------------------------------------------
local muets = {}
for jeu, f in pairs(C.ImpactsMuets or {}) do muets[f] = jeu end

-- convar de Gredwitch, creee par son autorun client qui passe APRES le notre : lue a l'explosion
local cvVolGred
local function volGred()
	cvVolGred = cvVolGred or GetConVar("gred_cl_explosionvolume")
	return cvVolGred and math.Clamp(cvVolGred:GetFloat(), 0, 2) or 1
end

-- 29/10 : sans nos prises (contenu pas encore recu), Gredwitch n'a joue que le fichier muet : on rejoue
-- le son Gredwitch d'origine du meme palier (base_shell/init.lua, sons DoI) plutot qu'une explosion muette
local REPLI = { proche = "_close", moyen = "", loin = "_dist" }

hook.Add("GredExplosion", "lbdh_canons_impacts", function(e1, pos)
	local jeu = muets[e1]
	if not jeu or not isvector(pos) then return end
	local I = C.Impacts and C.Impacts[jeu]
	if not I then return end
	local D = C.IMPACT_DIST
	local d = EyePos():Distance(pos)
	if d > D.coupe then return end
	local palier = d < D.proche and "proche" or (d < D.moyen and "moyen" or "loin")
	local f = auHasard(C.Existants(I[palier])) or ("explosions/doi_generic_0" .. math.random(1, 4) .. REPLI[palier] .. ".wav")
	local vol = math.Clamp(math.sqrt(D.ref / math.max(d, D.ref)), D.plancher, 1)
	vol = vol * volGred()
	local pitch = math.random(95, 104)
	local t = d > 400 and d / C.VITESSE_SON or 0
	if t > 0 then
		timer.Simple(t, function() sound.Play(f, pos, 0, pitch, vol) end)
	else
		sound.Play(f, pos, 0, pitch, vol)
	end
	-- 28/10 (« il faut plusieurs sons à l'explosion ») : la terre qui retombe, autre prise au hasard, de près seulement
	local R = C.Retombees
	if R and d < R.PORTEE then
		local fr = auHasard(C.Existants(R[jeu]))
		if fr then
			local vr = R.VOL * (1 - d / R.PORTEE) * volGred()
			timer.Simple(t + math.Rand(0.15, 0.35), function() sound.Play(fr, pos, 0, math.random(92, 106), vr) end)
		end
	end
end)

-- Arrivée des obus de canon ---------------------------------------------------------------
local V = C.Vol or {}
local suivis = {}
local nSuivis = 0
local thinkPose = false
local durees = {}

local function duree(f)
	local d = durees[f]
	if d == nil then
		d = SoundDuration(f) or 0
		durees[f] = d
	end
	return d
end

local function finir(shell, s)
	suivis[shell] = nil
	nSuivis = nSuivis - 1
end

-- prise dont la durée tient dans le temps restant avant l'impact (la plus longue possible)
local function choisir(liste, reste)
	local ok, best = {}, 0
	for _, f in ipairs(liste) do
		local d = duree(f)
		if d > 0 and d <= reste + 0.1 then
			ok[#ok + 1] = f
			best = math.max(best, d)
		end
	end
	if #ok == 0 then return nil end
	-- les plus longues d'abord (à 0,15 s près) : le crescendo commence plus tôt
	local r = {}
	for _, f in ipairs(ok) do if duree(f) >= best - 0.15 then r[#r + 1] = f end end
	return auHasard(r)
end

-- Vol tenu (5e tour, « quand tu tires, jusqu'à l'explosion, il n'y a rien entre les deux ») : près de la pièce au départ,
-- le frottement d'air de l'obus (C.Vol.tenus) joue du départ à l'explosion ; son volume suit la distance à l'obus
-- (racine, plancher TENU_PLANCHER : on l'entend jusqu'au bout) et sa hauteur descend comme un son qui s'éloigne.
local tenus = 0

local function couperTenu(s, fondu)
	if s.vs then
		s.vs:FadeOut(fondu)
		s.vs = nil
		tenus = tenus - 1
	end
end

local function tenir(s, shell, now, eye)
	if not s.vs then
		if s.tenu_pret and tenus < V.TENU_MAX then
			s.tenu_pret = false
			-- obus d'antichar (tir tendu) : pas de frottement d'air qui traîne après le coup (28/10)
			if C.TirTendu and C.TirTendu(s.p0, s.t0) then return end
			local f = V.tenus and V.tenus[C.ClasseDepart(s.cal)]
			local lp = LocalPlayer()
			if f and C.SonExiste(f) and IsValid(lp) then
				s.vs = CreateSound(lp, f)
				s.vs:SetSoundLevel(0)
				s.vs:PlayEx(0, 100)
				tenus = tenus + 1
			end
		end
		return
	end
	local age = now - s.t0
	local d = math.max(eye:Distance(shell:GetPos()), 1)
	local v = V.TENU_VOL * math.max(V.TENU_PLANCHER, math.min(1, math.sqrt(V.TENU_REF / d)))
	v = v * math.Clamp((age - 0.15) / 0.6, 0, 1)   -- le souffle du départ couvre la première demi-seconde
	s.vs:ChangeVolume(v, 0.05)
	s.vs:ChangePitch(100 - 16 * math.min(age / 4, 1), 0.05)
end

local function siffler(shell, s, f, retard, distance)
	local vol = (1 - distance / V.ARRIVEE_PORTEE) ^ 1.3
	if vol < 0.03 then return end
	timer.Simple(math.max(retard, 0), function()
		if not IsValid(shell) then return end   -- déjà éclaté
		local lp = LocalPlayer()
		if not IsValid(lp) then return end
		couperTenu(s, 0.5)   -- l'arrivée prend le relais du vol
		local snd = CreateSound(lp, f)
		snd:SetSoundLevel(0)
		snd:PlayEx(vol, math.random(97, 103))
		s.son = snd
		s.finSon = CurTime() + duree(f) + 0.1
	end)
end

local function etape()
	local now = CurTime()
	local eye = EyePos()
	local g = 600
	if physenv and physenv.GetGravity then g = math.max(-physenv.GetGravity().z, 1) end
	for shell, s in pairs(suivis) do
		if not IsValid(shell) then
			-- l'obus a éclaté : on coupe le vol, et un sifflement qui aurait encore à jouer (choc avant le point prévu)
			couperTenu(s, 0.12)
			if s.son and now < s.finSon - 0.25 then s.son:FadeOut(0.06) end
			finir(shell, s)
		elseif now - s.t0 > 60 then
			couperTenu(s, 1)
			finir(shell, s)
		elseif not s.mortier then
			local pos = shell:GetPos()
			local dt = now - s.tp
			if dt > 0.005 and pos ~= s.pp then
				local v = (pos - s.pp) / dt
				if not s.v then
					-- premier pas : obus de mortier (chute verticale) → rien, il a son sifflement
					local L = v:Length()
					if v.z < -0.7 * L then s.mortier = true end
					s.v = v
				else
					s.v = s.v * 0.5 + v * 0.5
				end
				s.pp, s.tp = pos, now
				local vz = s.v.z
				if not s.mortier and not s.fait and vz < 0 and now - s.t0 > V.ARRIVEE_VOL_MIN then
					local sol = eye.z - 64
					local dz = pos.z - sol
					if dz > 0 then
						local reste = (vz + math.sqrt(vz * vz + 2 * g * dz)) / g
						local chute = Vector(pos.x + s.v.x * reste, pos.y + s.v.y * reste, sol)
						local dh = math.sqrt((chute.x - eye.x) ^ 2 + (chute.y - eye.y) ^ 2)
						local liste = C.Existants(V.arrivees[s.jeu])
						local dmax = 0
						for _, f in ipairs(liste) do dmax = math.max(dmax, duree(f)) end
						if dh > V.ARRIVEE_PORTEE * 1.5 then
							-- loin de nous : on regardera encore (la trajectoire se précise en descendant)
						elseif reste <= dmax + 0.05 then
							s.fait = true
							if dh < V.ARRIVEE_PORTEE then
								local f = choisir(liste, reste)
								if f then siffler(shell, s, f, reste - duree(f), dh) end
							end
						end
					end
				end
			end
			if not s.mortier and s.v then tenir(s, shell, now, eye) end
		end
	end
	if nSuivis <= 0 then
		hook.Remove("Think", "lbdh_canons_arrivee")
		thinkPose = false
	end
end

hook.Add("OnEntityCreated", "lbdh_canons_arrivee", function(ent)
	if not IsValid(ent) or ent:GetClass() ~= "base_shell" then return end
	if not V.arrivees or not C.Actif() or C.SonsMode() == 0 then return end
	timer.Simple(0, function()
		if not IsValid(ent) or suivis[ent] then return end
		local cal = tonumber(ent.GetCaliber and ent:GetCaliber()) or 75
		local pos = ent:GetPos()
		suivis[ent] = { t0 = CurTime(), tp = CurTime(), pp = pos, p0 = pos, cal = cal, jeu = cal > 130 and "lourd" or "obus",
			tenu_pret = EyePos():Distance(pos) < V.DEPART_PORTEE }
		nSuivis = nSuivis + 1
		if not thinkPose then
			hook.Add("Think", "lbdh_canons_arrivee", etape)
			thinkPose = true
		end
	end)
end)


-- oink.industries
-- lua source: addons/lbdh_canons/lua/lbdh_canons/cl_recul.lua
-- LBDH Canons, client : recul et tremblement au tir (sa demande du 25/10 : « que ça tremble, du
-- recul en fonction du canon »). Trois couches, toutes réglées par le profil (C.Reculs, recul_k) :
--   * la pièce entière roule en arrière, roues qui tournent, puis revient lentement comme poussée par les
--     servants (27/10 : « pas de recul du canon avec les roues qui devraient bouger en arrière ») ; par-dessus,
--     un à-coup (rebond, petit saut des antichars) et la vibration du tube. Matrice de rendu (EnableMatrix
--     « RenderMultiply ») de chaque partie, côté client seulement, retirée à la fin : rien n'est déplacé côté
--     serveur (la pièce reste gelée, les collisions ne bougent pas). Remplace le décalage d'os du 25/10 ;
--   * la vue des joueurs proches tremble (util.ScreenShake, intensité selon le calibre et la distance) ;
--   * le servant reçoit un coup de recul dans sa vue de visée (View enveloppée, voir sh_patch.lua)
--     et un tremblement plus fort.
-- Un seul Think, posé le temps des reculs en cours, retiré ensuite.

local C = LBDH_CANONS
local IsValid, CurTime, LocalPlayer, EyePos = IsValid, CurTime, LocalPlayer, EyePos
local math, util, hook = math, util, hook
local Vector, Angle, Matrix = Vector, Angle, Matrix

local actifs = {}
local thinkPose = false

local ROULE_ALLER = 0.13   -- s : la pièce part en arrière
local ROULE_ARRET = 0.3    -- s : elle reste reculée avant que les servants la ramènent

-- Montée en une quinzaine de millisecondes, puis retour amorti (0 à t = 0 et à t = duree)
local function courbe(t, duree)
	if t <= 0 or t >= duree then return 0 end
	return (1 - math.exp(-t / 0.012)) * math.exp(-t / (duree * 0.3))
end
C.CourbeRecul = courbe

-- Part du roulage parcourue (0 à 1) : départ sec, arrêt, retour en douceur
local function roulage(t, retour)
	if t <= 0 then return 0 end
	if t < ROULE_ALLER then
		local u = 1 - t / ROULE_ALLER
		return 1 - u * u
	end
	t = t - ROULE_ALLER - ROULE_ARRET
	if t <= 0 then return 1 end
	if t >= retour then return 0 end
	local u = t / retour
	return 1 - u * u * (3 - 2 * u)
end
C.RoulageRecul = roulage

local function remettre(r)
	for _, e in ipairs(r.parts) do
		if IsValid(e) then e:DisableMatrix("RenderMultiply") end
	end
end

-- Centre et rayon des roues (repère du modèle), d'après la boîte du modèle : l'essieu est au milieu.
-- Train à deux essieux (Long Tom : boîte deux fois plus longue que haute) : une seule matrice ferait
-- tourner tout le train autour du milieu, les roues se soulevaient au tir (son retour du 16/12) ;
-- on ne le fait alors que reculer, sans rotation (rend nil).
local function geometrieRoues(e)
	local mn, mx = e:GetModelBounds()
	if not mn then return Vector(0, 0, 0), 20 end
	if (mx.x - mn.x) > 1.4 * (mx.z - mn.z) then return nil end
	local c = (mn + mx) * 0.5
	return Vector(c.x, 0, c.z), math.max(4, (mx.z - mn.z) * 0.5)
end

local function etape()
	local now = CurTime()
	local encore = false
	for ent, r in pairs(actifs) do
		local t = now - r.t0
		if not IsValid(ent) or t >= r.fin then
			remettre(r)
			actifs[ent] = nil
		else
			encore = true
			local k = courbe(t, r.duree)
			local h = 0
			if t < r.duree_saut then h = r.saut * math.sin(math.pi * t / r.duree_saut) end
			local dRoule = r.roule * roulage(t, r.roule_retour)
			local off = r.dir * (dRoule + r.recul * k) + Vector(0, 0, h)
			local f = r.vibre * math.exp(-t / 0.09)
			for _, e in ipairs(r.parts) do
				if IsValid(e) then
					local o = off
					if e == ent and f > 0.02 then
						o = o + Vector(math.Rand(-f, f), math.Rand(-f, f), math.Rand(-f, f) * 0.5)
					end
					-- décalage exprimé dans le repère du modèle de la partie
					local loc = e:WorldToLocal(e:GetPos() + o)
					local m = Matrix()
					m:SetTranslation(loc)
					if e == r.roues and r.centre then
						-- roues : rotation autour de l'essieu (axe Y du modèle, comme la contrainte Axis de Gredwitch),
						-- d'un angle = distance roulée le long de l'avant des roues / rayon
						local av = e:WorldToLocal(e:GetPos() + r.dir * dRoule).x
						m:Translate(r.centre)
						m:Rotate(Angle(math.deg(av / r.rayon), 0, 0))
						m:Translate(-r.centre)
					end
					e:EnableMatrix("RenderMultiply", m)
				end
			end
		end
	end
	if not encore then
		hook.Remove("Think", "lbdh_canons_recul")
		thinkPose = false
	end
end

-- Recul d'une pièce qui vient de tirer. opts.tireur = true : jouer aussi le coup du servant (diagnostic).
function C.Recul(ent, p, v, opts)
	if not IsValid(ent) or C.FXMode() == 0 then return end
	local r0 = p.recul
	if not r0 then return end
	opts = opts or {}
	local kv = (v and v.recul) or 1
	local pos = ent:GetPos()
	local eye = EyePos()
	local d = pos:Distance(eye)

	-- tremblement de la vue des joueurs proches (le moteur le dose selon la distance au point)
	local amp = math.Clamp(r0.secousse * kv, 0, 16)
	if amp > 0.2 and d < r0.rayon * 1.2 then
		util.ScreenShake(pos, amp, r0.freq, r0.duree * 1.1, r0.rayon)
	end

	-- servant : coup de recul dans sa vue de visée, tremblement plus fort
	local lp = LocalPlayer()
	local tireur = opts.tireur or (IsValid(lp) and ent.GetShooter and ent:GetShooter() == lp)
	if tireur then
		local dirT = ent:GetForward()
		local _, axe = C.PositionBouche(ent, 1)
		if axe then dirT = -axe end
		ent.LBDH_Coup = {
			t0 = CurTime(), duree = r0.duree, tireur = r0.tireur * kv,
			lacet = math.Rand(-0.35, 0.35) * r0.tireur * kv, roulis = math.Rand(-0.5, 0.5) * r0.tireur * kv,
			recul = r0.recul * kv, dir = dirT, fov = math.min(r0.tireur * kv * 0.6, 6),
		}
		util.ScreenShake(eye, math.Clamp(r0.tireur_secousse * kv, 0, 16), r0.freq, r0.duree, 64)
	end

	-- recul visible de la pièce (pas au-delà de 8000 u : personne ne le verrait)
	if d > 8000 or ((r0.roule or 0) <= 0 and r0.recul <= 0 and r0.saut == 0 and r0.vibre <= 0) then return end
	local _, axe = C.PositionBouche(ent, 1)
	local dir = Vector(-(axe and axe.x or 0), -(axe and axe.y or 0), 0)
	if dir:LengthSqr() < 0.01 then
		dir = -ent:GetForward()
		dir.z = 0
	end
	dir:Normalize()

	local ancien = actifs[ent]
	if ancien then remettre(ancien) end
	local roule, retour = (r0.roule or 0) * kv, r0.roule_retour or 1.5
	local r = {
		t0 = CurTime(), duree = r0.duree, duree_saut = r0.duree_saut, dir = dir,
		roule = roule, roule_retour = retour,
		recul = r0.recul * kv, saut = r0.saut * kv, vibre = r0.vibre * kv,
		parts = C.Parties(ent),
	}
	r.fin = math.max(r.duree, r.duree_saut, roule > 0 and (ROULE_ALLER + ROULE_ARRET + retour) or 0)
	local roues = ent.GetWheels and ent:GetWheels()
	if IsValid(roues) and roule > 0 then
		r.roues = roues
		r.centre, r.rayon = geometrieRoues(roues)
	end
	actifs[ent] = r
	if not thinkPose then
		hook.Add("Think", "lbdh_canons_recul", etape)
		thinkPose = true
	end
end

-- Vue du servant (View de gred_emp_base enveloppée par sh_patch.lua) : quand la pièce rend sa
-- propre vue (viseur), on y ajoute le coup de recul ; sinon la vue normale du joueur reçoit le
-- tremblement du moteur (util.ScreenShake ci-dessus). Ne rend une vue que si l'original en rend une.
function C.ViewCL(self, ply, pos, angles, fov)
	local orig = self.LBDH_OrigView
	local vue
	if orig then vue = orig(self, ply, pos, angles, fov) end
	local k = self.LBDH_Coup
	if not k then return vue end
	local t = CurTime() - k.t0
	if t >= k.duree then
		self.LBDH_Coup = nil
		return vue
	end
	if istable(vue) then
		local f = courbe(t, k.duree)
		if vue.angles then vue.angles = vue.angles + Angle(-k.tireur * f, k.lacet * f, k.roulis * f) end
		if vue.origin then vue.origin = vue.origin + k.dir * (k.recul * 0.5 * f) end
		if vue.fov then vue.fov = vue.fov - k.fov * f end
	end
	return vue
end

-- Nombre de reculs en cours (diagnostic)
function C.ReculsEnCours()
	local n = 0
	for _ in pairs(actifs) do n = n + 1 end
	return n
end


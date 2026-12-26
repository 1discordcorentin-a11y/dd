-- oink.industries
-- lua source: addons/lbdh_canons/lua/lbdh_canons/cl_diag.lua
-- LBDH Canons, client : diagnostic et rejeu SANS servant, pour les captures des ébauches.
--
--   LBDH_CANONS.Diag.Rejouer(cible, variante, options)  -> rejoue son + effet + culasse + recul d'une pièce
--                                                          (variante "A", "B", "C", ou "G" = Gredwitch actuel ;
--                                                          options.tireur = true : coup de recul du servant)
--   LBDH_CANONS.Diag.Sequence(cible, intervalle, liste) -> G, A, B puis C sur la même pièce
--   LBDH_CANONS.Diag.Essai(cible)                       -> son à 0, 50, 150, 500, 1500 m simulés
--   LBDH_CANONS.Diag.Info(cible)                        -> état complet dans la console
-- cible = entité, numéro d'entité, nom de classe (la plus proche), ou nil (pièce visée, sinon la
-- plus proche à moins de 3000 u). Rien n'est affiché à l'écran (captures propres) : tout va dans
-- la console. Chaque tir lance hook.Run("LBDH_CanonsDiagTir", ent, cle_variante, CurTime()) pour
-- caler une capture (instants conseillés : LBDH_CANONS.Diag.INSTANTS secondes après le tir).

local C = LBDH_CANONS
C.Diag = C.Diag or {}
local D = C.Diag
local IsValid, CurTime, EyePos = IsValid, CurTime, EyePos

D.INSTANTS = { 0.03, 0.12, 0.4, 1.5, 4, 8 }   -- flamme, souffle, anneau au sol, fumée, nuages, traîne

local function dire(...)
	MsgC(Color(210, 160, 50), "[lbdh_canons] ", color_white, string.format(...), "\n")
end

local function piece(e)
	if not IsValid(e) then return nil end
	if e.IsEmplacement then return e end
	if e.GetGredEMPBaseENT then
		local b = e:GetGredEMPBaseENT()
		if IsValid(b) and b.IsEmplacement then return b end
	end
	return nil
end

local function plusProche(filtre, rayon)
	local eye, best, bd = EyePos(), nil, rayon and rayon * rayon or math.huge
	for _, e in ents.Iterator() do
		if IsValid(e) and e.IsEmplacement and (not filtre or e:GetClass() == filtre) then
			local d = e:GetPos():DistToSqr(eye)
			if d < bd then best, bd = e, d end
		end
	end
	return best
end

function D.Cible(arg)
	if isentity(arg) then return piece(arg) end
	local n = tonumber(arg)
	if n then return piece(Entity(n)) end
	if isstring(arg) and arg ~= "" then return plusProche(arg) end
	local lp = LocalPlayer()
	if IsValid(lp) then
		local e = piece(lp:GetEyeTrace().Entity)
		if e then return e end
	end
	return plusProche(nil, 3000)
end

local function variante(cle)
	if isstring(cle) then
		local v = C.Variantes[string.upper(string.sub(cle, 1, 1))]
		if v then return v end
	end
	return C.Variante()
end

local function estVariante(a)
	return isstring(a) and #a == 1 and (C.Variantes[string.upper(a)] ~= nil or string.upper(a) == "G")
end

-- Référence « G » : le tir Gredwitch d'aujourd'hui (son et PCF d'origine, sans couche LBDH),
-- pour le montrer à côté des variantes A, B et C.
local REF_GREDWITCH = { cle = "G", nom = "G - Gredwitch actuel (reference)" }
local function rejouerGredwitch(ent, o)
	if o.son ~= false and isstring(ent.ShootSound) then
		if ent.EmplacementType == "MG" then
			-- un seul patch par pièce, Stop/Play à chaque coup comme Gredwitch (pas de voix empilées en rafale)
			local s = ent.LBDH_DiagPatchG
			if not s then
				s = CreateSound(ent, ent.ShootSound)
				if s then s:SetSoundLevel(80) end
				ent.LBDH_DiagPatchG = s
			end
			if s then
				s:Stop()
				s:Play()
			end
		else
			local s = CreateSound(ent, ent.ShootSound)
			if s then
				s:SetSoundLevel((ent.EmplacementType == "Cannon" and not ent.IsRocketLauncher) and 0 or 160)
				s:Play()
				timer.Simple(8, function() s:Stop() end)
			end
		end
	end
	if o.effet ~= false then
		local ed = EffectData()
		ed:SetEntity(ent)
		if ent.Sequential then
			util.Effect("gred_particle_emp_muzzle", ed)
		else
			for _ in pairs(ent.TurretMuzzles or {}) do util.Effect("gred_particle_emp_muzzle", ed) end
		end
		if ent.EmplacementType ~= "MG" then C.FumeeSolGredwitch(ent) end
	end
end

local function preparer(ent)
	if ent.TurretMuzzles and ent.TurretMuzzles[1] then return end
	ent.TurretMuzzles = ent.TurretMuzzles or {}
	ent.TurretEjects = ent.TurretEjects or {}
	if ent.InitAttachmentsCL then
		local ok, err = pcall(ent.InitAttachmentsCL, ent)
		if not ok then dire("attaches illisibles : %s", tostring(err)) end
	end
end

-- Rejoue le tir d'une pièce, sans servant ni munition, sans toucher à son état Gredwitch.
-- options : son (true), effet (true), culasse (true), recul (true), tireur (false), bouche (n),
--           palier (0..3 forcé), nuit (0..1 forcé pour la flamme et la lumière), fx (2)
function D.Rejouer(arg, cle, options)
	local o = options or {}
	local ent = D.Cible(arg)
	if not ent then dire("aucune piece trouvee (visez-la ou donnez son numero)") return nil end
	local p = C.Profil(ent)
	if not p then dire("%s n'a pas de profil LBDH (%s)", ent:GetClass(), C.HorsChamp[ent:GetClass()] or "hors champ") return nil end
	preparer(ent)
	if isstring(cle) and string.upper(cle) == "G" then
		local okG, errG = pcall(rejouerGredwitch, ent, o)
		if not okG then dire("erreur : %s", tostring(errG)) return nil end
		hook.Run("LBDH_CanonsDiagTir", ent, "G", CurTime())
		dire("tir rejoue : %s [%d] reference Gredwitch", ent:GetClass(), ent:EntIndex())
		return { entite = ent:EntIndex(), classe = ent:GetClass(), variante = "G" }
	end
	local v = variante(cle)
	local fx = o.fx or 2
	local nuit = o.nuit
	if nuit == nil then nuit = D.NuitDiag end
	C.VarianteForcee, C.NuitForcee = v, nuit
	local ok, err = pcall(function()
		local sons = ent.sounds
		if o.son ~= false and C.SonsMode() == 0 and istable(sons) and sons.shoot and sons.shoot ~= C.MUET then
			sons.shoot:Stop()
			sons.shoot:Play()   -- son Gredwitch quand lbdh_canons_sons vaut 0
		end
		C.TirCanon(ent, p, v, fx, {
			son = o.son, effet = o.effet, culasse = o.culasse, bouche = o.bouche, palier = o.palier,
			pcf_gredwitch = v.pcf_gredwitch, fumee_sol_gredwitch = v.fumee_sol_gredwitch,
			recul = o.recul, tireur = o.tireur,
		})
	end)
	C.VarianteForcee, C.NuitForcee = nil, nil
	if not ok then dire("erreur : %s", tostring(err)) return nil end
	hook.Run("LBDH_CanonsDiagTir", ent, v.cle, CurTime())
	local r = { entite = ent:EntIndex(), classe = ent:GetClass(), variante = v.cle, son = C.DernierSon }
	dire("tir rejoue : %s [%d] variante %s", r.classe, r.entite, v.cle)
	return r
end

-- Référence Gredwitch puis les trois variantes sur la même pièce (intervalle en secondes, 12 par
-- défaut : les nuages lents de A vivent jusqu'à 12 s, un intervalle plus court mélange les fumées)
function D.Sequence(arg, intervalle, liste, options)
	local ent = D.Cible(arg)
	if not ent then dire("aucune piece trouvee") return end
	intervalle = tonumber(intervalle) or 12
	liste = liste or { "G", "A", "B", "C" }
	for i, cle in ipairs(liste) do
		timer.Simple((i - 1) * intervalle, function()
			if IsValid(ent) then D.Rejouer(ent, cle, options) end
		end)
	end
	dire("sequence %s sur %s [%d], un tir toutes les %d s", table.concat(liste, " "), ent:GetClass(), ent:EntIndex(), intervalle)
end

-- Son de la pièce à des distances simulées (le moteur dose les voies '^' selon la vraie distance)
function D.Essai(arg)
	local ent = D.Cible(arg)
	if not ent then dire("aucune piece trouvee") return end
	local p = C.Profil(ent)
	if not p then dire("pas de profil") return end
	local dir = ent:GetPos() - EyePos()
	if dir:LengthSqr() < 1 then dir = EyeVector() end
	dir:Normalize()
	local metres = { 0, 50, 150, 500, 1500 }
	local t = 0
	for i, m in ipairs(metres) do
		local u = m / 0.01905
		timer.Simple(t, function()
			local pos = EyePos() + dir * math.max(u, 1)
			C.JouerSonTir(p, pos, false)
			dire("essai a %d m (%d u), retard %.2f s : %s", m, math.Round(u), u / C.VITESSE_SON,
				table.concat((C.DernierSon and C.DernierSon.couches) or {}, " ; "))
		end)
		t = t + 4 + u / C.VITESSE_SON
	end
end

function D.Info(arg)
	local ent = D.Cible(arg)
	if not ent then dire("aucune piece trouvee") return end
	local p = C.Profil(ent)
	local classe = ent:GetClass()
	dire("--- %s [%d] ---", classe, ent:EntIndex())
	dire("interrupteur serveur : %s ; fx %d ; sons %d ; variante %s", tostring(C.Actif()), C.FXMode(), C.SonsMode(), C.Variante().cle)
	if not p then dire("pas de profil LBDH : %s", C.HorsChamp[classe] or "hors champ") return end
	preparer(ent)
	local pos = C.PositionBouche(ent, 1)
	local palier, d = C.Palier(pos)
	dire("profil : %s ; famille %s (%s) ; echelle %.2f ; frein %s ; poussiere %.1f", p.nom, p.famille, p.type, p.echelle or 1, tostring(p.frein), p.poussiere or 1)
	dire("distance %d u (%.0f m) ; retard du son %.2f s ; palier d'effet %d ; D1 %d / D2 %d", math.Round(d), d * 0.01905, d / C.VITESSE_SON, palier, p.D1, p.D2)
	local s = p.sons or {}
	if s.garder_gredwitch then
		dire("son : Gredwitch garde (%s)", tostring(ent.ShootSound))
	else
		dire("son lot 1 : %s (niveau %d)", table.concat(s.tir or {}, ", "), s.niveau or 140)
		local l2 = s.lot2
		if l2 then dire("lot 2 : %s -> %s", l2.proche[1], (C.SonExiste(l2.proche[1]) and "PRESENT" or "absent, repli lot 1")) end
	end
	local sons = ent.sounds
	dire("CSoundPatch du tir : %s ; etat construit %s", (istable(sons) and sons.shoot == C.MUET) and "MUET (LBDH joue)" or "Gredwitch", tostring(ent.LBDH_EtatSons))
	if p.recharge then
		dire("rechargement (serveur) : %s / %s / %s ; AnimPlayTime %.2f ; ShellLoadTime %s ; TimeToEjectShell %s",
			p.recharge.ouverture, p.recharge.obus, p.recharge.fermeture, ent.AnimPlayTime or 0, tostring(ent.ShellLoadTime), tostring(ent.TimeToEjectShell))
		local seq = ent:LookupSequence("reload")
		if seq and seq >= 0 then dire("sequence 'reload' : %.2f s (fermeture a +%.2f s)", ent:SequenceDuration(seq), ent:SequenceDuration(seq) - 0.6) end
	end
	dire("bouches : %d ; ejections : %d ; Sequential %s ; MuzzleEffect %s ; PCF B/C %s", #(ent.TurretMuzzles or {}), #(ent.TurretEjects or {}),
		tostring(ent.Sequential), tostring(ent.MuzzleEffect), p.pcf_bouche == false and "aucune" or tostring(p.pcf_bouche or ent.MuzzleEffect))
	dire("particules longues vivantes %d / %d ; reculs en cours %d", C.Vivantes("longues"), C.PLAFOND_LONGUES, C.ReculsEnCours and C.ReculsEnCours() or 0)
	if p.recul then
		local r = p.recul
		dire("recul : %.1f u en %.2f s, saut %.1f u, vibration %.1f u ; vue : secousse %.1f (rayon %d u), servant %.1f deg",
			r.recul, r.duree, r.saut, r.vibre, r.secousse, math.Round(r.rayon), r.tireur)
	end
	local taille = file.Size("sound/gred_emp/common/88mm.wav", "GAME") or -1
	dire("88mm.wav : %d octets -> %s", taille, taille == 710562 and "STEREO (3774949645) actif" or (taille == 355432 and "MONO (MS1) actif" or "inconnu"))
	if C.DernierSon and C.DernierSon.classe then
		dire("dernier son : %s a %d u, retard %.2f s : %s", C.DernierSon.classe, C.DernierSon.d or 0, C.DernierSon.t or 0, table.concat(C.DernierSon.couches or {}, " ; "))
	end
	for i = 1, #(ent.TurretMuzzles or {}) do
		local bp, bd = C.PositionBouche(ent, i)
		debugoverlay.Line(bp, bp + bd * 300, 8, Color(255, 60, 30), true)
		debugoverlay.Text(bp + bd * 300, "bouche " .. i, 8, false)
	end
end

function D.Liste()
	local eye = EyePos()
	for _, e in ents.Iterator() do
		if IsValid(e) and e.IsEmplacement then
			local p = C.Profil(e)
			dire("[%d] %s - %s - %d u", e:EntIndex(), e:GetClass(), p and p.nom or "sans profil", math.Round(e:GetPos():Distance(eye)))
		end
	end
end

local AIDE = [[
lbdh_canons_diag info [cible]                      etat de la piece visee
lbdh_canons_diag tir [G|A|B|C] [cible]             rejoue le tir (son, effet, culasse, recul) sans servant ; G = Gredwitch actuel
lbdh_canons_diag servant [A|B|C] [cible]           idem, avec le coup de recul du servant dans votre vue
lbdh_canons_diag sequence [cible] [intervalle]     G, A, B puis C (12 s par defaut)
lbdh_canons_diag essai [cible]                     son a 0, 50, 150, 500, 1500 m simules
lbdh_canons_diag nuit [0..1|off]                   force la nuit des effets (flamme, lumiere)
lbdh_canons_diag liste                             pieces posees et leurs numeros
cible = numero d'entite ou nom de classe ; sinon la piece visee, ou la plus proche]]

concommand.Add("lbdh_canons_diag", function(ply, cmd, args)
	local sous = string.lower(args[1] or "info")
	if sous == "info" then
		D.Info(args[2])
	elseif sous == "tir" then
		if estVariante(args[2]) then D.Rejouer(args[3], args[2]) else D.Rejouer(args[2], args[3]) end
	elseif sous == "servant" then
		if estVariante(args[2]) then D.Rejouer(args[3], args[2], { tireur = true }) else D.Rejouer(args[2], args[3], { tireur = true }) end
	elseif sous == "sequence" then
		D.Sequence(args[2], args[3])
	elseif sous == "essai" then
		D.Essai(args[2])
	elseif sous == "nuit" then
		local n = tonumber(args[2])
		D.NuitDiag = n and math.Clamp(n, 0, 1) or nil
		dire("nuit forcee pour les tirs rejoues : %s", tostring(D.NuitDiag))
	elseif sous == "liste" then
		D.Liste()
	else
		print(AIDE)
	end
end, nil, "Diagnostic des effets et sons de tir LBDH (lbdh_canons_diag aide)")

-- nom de la spec (section 10) : rejoue la couche son de la pièce visée à des distances simulées
concommand.Add("lbdh_canons_essai", function(ply, cmd, args) D.Essai(args[1]) end, nil,
	"LBDH Canons : son de la piece visee a 0, 50, 150, 500 et 1500 m simules")


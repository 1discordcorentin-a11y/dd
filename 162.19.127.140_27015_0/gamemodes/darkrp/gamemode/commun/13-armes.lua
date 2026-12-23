-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/13-armes.lua


















































































KAVEN.Armes = KAVEN.Armes or {}
local A = KAVEN.Armes







A.Degats = {


	arc9_go_ak47 = { 27, 19, 1000, 5000 },
	arc9_go_m4a4 = { 26, 18, 1000, 5000 },
	arc9_go_m4a1 = { 26, 18, 1000, 5000 },


	arc9_go_famas = { 25, 17, 1000, 5000 },
	arc9_go_galilar = { 26, 18, 1000, 5000 },
	arc9_go_galil = { 26, 18, 1000, 5000 },
	arc9_go_aug = { 27, 19, 1000, 5000 },
	arc9_go_sg556 = { 28, 20, 1000, 5000 },
	arc9_go_scar17 = { 27, 19, 1000, 5000 },
	arc9_go_m249 = { 22, 15, 1000, 5000 },
	arc9_go_negev = { 21, 15, 1000, 5000 },



	arc9_go_mac10 = { 24, 7, 200, 1000 },
	arc9_go_mp9 = { 24, 7, 200, 1000 },
	arc9_go_akimbo_mp9 = { 24, 7, 200, 1000 },
	arc9_go_mp7 = { 24, 8, 250, 1100 },
	arc9_go_mp5 = { 24, 8, 250, 1100 },
	arc9_go_mp5sd = { 24, 8, 250, 1100 },


	arc9_go_ump = { 26.4, 9.9, 300, 1300 },
	arc9_go_p90 = { 24, 7, 200, 1000 },
	arc9_go_bizon = { 24, 7, 200, 1000 },

	arc9_go_glock = { 17, 10, 500, 2500 },
	arc9_go_elite_single = { 17, 10, 500, 2500 },
	arc9_go_elite = { 17, 10, 500, 2500 },
	arc9_go_usp = { 21, 13, 600, 3000 },
	arc9_go_p2000 = { 21, 13, 600, 3000 },
	arc9_go_p250 = { 21, 12, 500, 2500 },
	arc9_go_fiveseven = { 17, 11, 600, 3500 },
	arc9_go_cz75 = { 15, 9, 400, 2000 },
	arc9_go_tec9 = { 17, 10, 400, 2000 },





	arc9_go_deagle = { 54, 54, 700, 3500 },
	arc9_go_r8 = { 55, 35, 700, 3000 },


	arc9_go_nova = { 16, 2, 150, 900 },
	arc9_go_sawedoff = { 18, 2, 120, 700 },
	arc9_go_akimbo_sawnoff = { 18, 2, 120, 700 },
	arc9_go_xm1014 = { 12, 2, 150, 900 },
	arc9_go_mag7 = { 18, 2, 150, 900 },
	arc9_go_m3 = { 14, 2, 150, 900 },

	arc9_go_scout = { 75, 60, 3000, 12000 },
	arc9_go_ssg08 = { 75, 60, 3000, 12000 },
	arc9_go_awp = { 125, 110, 3000, 12000 },
	arc9_go_scar20 = { 36, 28, 2500, 9000 },
	arc9_go_g3sg1 = { 36, 28, 2500, 9000 },
	arc9_go_g1sg3 = { 36, 28, 2500, 9000 },

	arc9_go_zeus = { 40, 0 }, arc9_go_akimbo_taser = { 40, 0 },
}


A.EchelleInconnue = 0.7





A.Corps = {
	[HITGROUP_HEAD] = 2, [HITGROUP_CHEST] = 1, [HITGROUP_STOMACH] = 0.9,
	[HITGROUP_LEFTARM] = 0.75, [HITGROUP_RIGHTARM] = 0.75,
	[HITGROUP_LEFTLEG] = 0.6, [HITGROUP_RIGHTLEG] = 0.6,
}



A.Chargeurs = {
	arc9_go_m4a1 = 30,
}







A.Chargeurs40 = {
	go_mag_extended_ak47 = 10,
	csgo_aug_mag_40 = 10,
	csgo_m4a1_mag_30 = 10,
	go_mag_extended_m4 = 10,
	csgo_famas_mag_long = 15,
}
A.Chargeurs40Prix = { ReloadTimeMult = 1.1, AimDownSightsTimeMult = 1.05 }

function A.PoserChargeurs40()
	local n = 0
	for nom, ajout in pairs(A.Chargeurs40) do
		local t = ARC9 and ARC9.Attachments and ARC9.Attachments[nom]
		if istable(t) then
			t.KavenOrigine40 = t.KavenOrigine40 or { t.ClipSizeAdd, t.ReloadTimeMult, t.AimDownSightsTimeMult }
			t.ClipSizeAdd = ajout
			t.ReloadTimeMult = A.Chargeurs40Prix.ReloadTimeMult
			t.AimDownSightsTimeMult = A.Chargeurs40Prix.AimDownSightsTimeMult
			n = n + 1
		end
	end
	return n
end





A.Rafales = {
	arc9_go_famas = 666,
}












A.Recul = {
	arc9_go_famas = { rafaleCommeAuto = true },
}













A.ReculFusils = {
	Classes = { arc9_go_ak47 = true, arc9_go_aug = true, arc9_go_famas = true, arc9_go_galil = true, arc9_go_galilar = true,
		arc9_go_m4a1 = true, arc9_go_m4a4 = true, arc9_go_scar17 = true, arc9_go_sg556 = true },
	Profil = {
		Recoil = 0.61, RecoilUp = 1.3, RecoilSide = 1.4, RecoilSeed = 38965, RecoilPerShot = 0.33, RecoilMax = 1,
		RecoilDissipationRate = 5, RecoilResetTime = 0, RecoilAutoControl = 3, RecoilAutoControlMultShooting = 0.25,
		RecoilMultRecoil = 1, RecoilMultSights = 1, RecoilMultCrouch = 0.7, RecoilMultHipFire = 1,
		RecoilKick = 1, RecoilKickSights = 1, RecoilKickCrouch = 1,
	},

	Visuel = { arc9_go_m4a4 = { VisualRecoilPunchSights = -2.5 } },
}
local RECUL_RAFALE = { "RecoilMult", "RecoilMultRecoil" }









A.ReculEnPlus = 1.2









































A.ReculRafale = {
	Motif = { 0, 0, -4, -6, -6, -4, 0, 8, 14, 18, 18, 18, 18, 16, 10, -8, -18, -22, -24, -24, -24, -24, -22, -16, -6, 10, 18, 22, 22, 18 },

	Suite = { -10, -18, -22, -22, -18, -10, 10, 18, 22, 22, 18, 10 },



	Armes = {
		arc9_go_ak47 = { 0.7127, 0.9389 }, arc9_go_aug = { 0.7127, 0.9389 },
		arc9_go_m4a1 = { 0.7127, 0.9389 }, arc9_go_m4a4 = { 0.7714, 1.0076 }, arc9_go_famas = { 0.7560, 0.9874 },
		arc9_go_galil = { 0.7127, 0.9389 }, arc9_go_galilar = { 0.7127, 0.9389 }, arc9_go_scar17 = { 0.7127, 0.9389 }, arc9_go_sg556 = { 0.7127, 0.9389 },
		arc9_go_ump = { 0.8373, 0.5345 }, arc9_go_mp9 = { 1.1847, 1.2960 }, arc9_go_mac10 = { 0.9160, 0.9946 },
		arc9_go_mp7 = { 0.8013, 0.8798 }, arc9_go_mp5sd = { 1.4176, 1.5565 },
	},
}




function A.DirectionRafale(arme, dir)
	local RR = A.ReculRafale
	local k = (isfunction(arme.GetBurstCount) and arme:GetBurstCount() or 0) + 1
	local m = RR.Motif
	if k <= #m then return m[k] end
	local s = RR.Suite
	return s[(k - #m - 1) % #s + 1]
end
A.AccessoiresRecul = 0.2



local function reculHerite(st)
	local b = st.Base
	for _ = 1, 8 do
		local s = isstring(b) and weapons.GetStored(b)
		if not s then return nil end
		local v = s.KavenRecoil
		if v == nil then v = rawget(s, "Recoil") end
		if isnumber(v) then return v end
		b = s.Base
	end
end



function A.PoserDegats()
	local base = weapons.GetStored("arc9_base")
	if not base then return 0 end
	base.BodyDamageMults = table.Copy(A.Corps)
	local n = 0
	for _, w in ipairs(weapons.GetList()) do
		local classe = w.ClassName
		if isstring(classe) and string.StartWith(classe, "arc9_go_") then
			local st = weapons.GetStored(classe)
			if st and isnumber(st.DamageMax) then
				st.KavenOrigine = st.KavenOrigine or { st.DamageMax, st.DamageMin or st.DamageMax }
				local d = A.Degats[classe]
				st.KavenPortee = st.KavenPortee or { st.RangeMin, st.RangeMax }
				if d then
					st.DamageMax, st.DamageMin = d[1], d[2]


					st.RangeMin, st.RangeMax = d[3] or st.KavenPortee[1], d[4] or st.KavenPortee[2]
				else
					st.DamageMax = math.Round(st.KavenOrigine[1] * A.EchelleInconnue, 1)
					st.DamageMin = math.Round(st.KavenOrigine[2] * A.EchelleInconnue, 1)
				end


				if st.BodyDamageMults then st.BodyDamageMults = table.Copy(A.Corps) end
				st.KavenChargeur = st.KavenChargeur or st.ClipSize
				st.ClipSize = A.Chargeurs[classe] or st.KavenChargeur

				local recul = A.Recul[classe]

				if not A.ReculFusils.Classes[classe] then
					if st.KavenRecoil == nil then st.KavenRecoil = st.Recoil or false end
					local origine = recul and recul.Recoil or st.KavenRecoil or reculHerite(st)
					st.Recoil = origine and origine * A.ReculEnPlus or nil
				end

				if istable(st.Firemodes) then
					for _, m in ipairs(st.Firemodes) do
						if istable(m) and isnumber(m.Mode) and m.Mode > 1 then
							if m.KavenRPM == nil then m.KavenRPM = m.RPM or false end
							m.RPM = A.Rafales[classe] or m.KavenRPM or nil
							m.KavenRecul = m.KavenRecul or {}
							for _, cle in ipairs(RECUL_RAFALE) do
								if m.KavenRecul[cle] == nil then m.KavenRecul[cle] = m[cle] or false end
								if recul and recul.rafaleCommeAuto then m[cle] = nil else m[cle] = m.KavenRecul[cle] or nil end
							end
						end
					end
				end
				n = n + 1
			end
		end
	end
	return n
end



A.PrixSkin = 75000


A.PrixDefaut = 10000

A.Prix = {
	{ "perk_headshot", 37500 }, { "perk_last", 37500 },
	{ "_ammo", 19000 },

	{ "_supp", 19000 }, { "silencer", 19000 },
	{ "_optic", 15000 }, { "_scope", 15000 }, { "_sight", 15000 },
	{ "_perk", 25000 },
	{ "_mag", 12500 },
	{ "_muzzle", 10000 },
	{ "_barrel", 10000 }, { "_slide", 10000 }, { "reciever", 10000 }, { "receiver", 10000 },
	{ "_stock", 7500 }, { "_grip", 7500 },
	{ "_tac", 6000 }, { "laser", 6000 }, { "light", 6000 },
	{ "_rail", 4000 },
}





A.Interdits = {
	csgo_skin_deagle_admin = true,
	csgo_ammo_ap = true,
	csgo_ammo_fra = true,
	csgo_ammo_he = true,
	csgo_perk_headshot = true,
	csgo_perk_last = true,
	csgo_m4_mag_20 = true,


	csgo_scar20_mag_20_auto = true, csgo_scar20_mag_30_auto = true,


	csgo_ammo_sg_slug = true, csgo_ammo_sg_triple = true, csgo_ammo_sg_rebounder = true,
	csgo_ammo_sg_frag = true, csgo_ammo_sg_frag_x4 = true, csgo_ammo_sg_bird = true,
	csgo_ammo_sg_flechette = true,








	go_ubgl_m203 = true, go_ubgl_m203_sight = true, go_ubgl_mass26 = true, go_ubgl_xm1014 = true,
	go_supp_shitvo_ubgl = true,
	csgo_ammo_sg_bird_ubgl = true, csgo_ammo_sg_flechette_ubgl = true, csgo_ammo_sg_frag_ubgl = true,
	csgo_ammo_sg_frag_x4_ubgl = true, csgo_ammo_sg_magnum_ubgl = true, csgo_ammo_sg_rebounder_ubgl = true,
	csgo_ammo_sg_slug_ubgl = true, csgo_ammo_sg_triple_ubgl = true,


	csgo_ammo_exacto = true, csgo_ammo_hr_seeker = true, csgo_ammo_hr = true, csgo_ammo_sg_magnum = true,


	csgo_glock_slide_auto = true, csgo_elite_slide_raffica = true, csgo_perk_burst = true, csgo_mp5_mag_10mm = true,


	csgo_perk_rapidfire = true, csgo_perk_bolt = true, csgo_elite_slide_p38 = true,

	csgo_perk_cowboy = true,

	csgo_ak47_mag_545 = true, csgo_ak47_mag_545_ext = true, csgo_ak47_mag_556 = true, csgo_ak47_mag_556_ext = true,
	csgo_m4_mag_25_9 = true, csgo_m4_mag_32_9 = true, csgo_aug_mag_1 = true, csgo_aug_mag_2 = true,
	csgo_ump_mag_30_9 = true,



	csgo_ak47_mag_50 = true, csgo_m4a1_mag_50 = true,
	csgo_mac10_mag_50 = true, csgo_glock_mag_32 = true, csgo_deagle_mag_extend = true, csgo_elite_mag_24 = true,
	csgo_scout_mag_10 = true, csgo_nova_mag_8 = true, csgo_sawedoff_mag_7 = true, csgo_awp_mag_15 = true,



	csgo_mac10_barrel_long = true, csgo_ump_barrel_long = true, csgo_sawedoff_barrel_ext = true,
	csgo_xm1014_barrel_long = true, csgo_m3_barrel_long = true, csgo_m4_barrel_sniper = true,
}







function A.Abusif(t, nom)
	local cats = t.Category
	cats = isstring(cats) and { cats } or (istable(cats) and cats or {})
	for _, c in ipairs(cats) do
		if isstring(c) and string.find(c, "ubgl", 1, true) then return "sous le canon" end
	end
	if t.UBGL or string.find(nom, "ubgl", 1, true) then return "sous le canon" end
	if t.BulletGuidance or t.RicochetSeeking or (tonumber(t.RicochetChanceOverride) or 0) >= 1 then return "balles guidees" end
	if t.ExplosionDamageOverride or t.ExplosionDamage or t.ExplosionDamageAdd or t.ShootEnt then return "explosif" end
	if (tonumber(t.ArmorPiercingAdd) or 0) > 0 or t.InfiniteAmmo or t.BottomlessClip then return "perforant" end
	if (tonumber(t.DamageMaxMult) or 1) > 1 or (tonumber(t.DamageMinMult) or 1) > 1 or (tonumber(t.DamageMaxAdd) or 0) > 0
		or (tonumber(t.DamageMinAdd) or 0) > 0 or (tonumber(t.HeadshotDamageMult) or 1) > 1
		or t.DamageMaxMultEmpty or t.DamageMinMultEmpty then return "bonus de degats" end
	if (tonumber(t.RPMMult) or 1) > 1 or (tonumber(t.RPMAdd) or 0) > 0 or (tonumber(t.CycleTimeMult) or 1) < 1 then return "cadence" end
	local modes = t.FiremodesOverride or t.Firemodes
	if istable(modes) then
		for _, m in pairs(modes) do
			if istable(m) and m.Mode and m.Mode ~= 1 then return "tir automatique" end
		end
	end
	if t.NumOverride or (tonumber(t.NumMult) or 1) > 1 or (tonumber(t.NumAdd) or 0) > 0 then return "plombs" end
	return nil
end

local function categories(t)
	local c = t.Category
	if isstring(c) then return { c } end
	return istable(c) and c or {}
end

local function commence(texte, debut) return string.sub(texte, 1, #debut) == debut end


function A.Rarete(t)
	return tonumber(string.match(t.Folder or "", "/(%d)%)"))
end



function A.Classer()
	if not (ARC9 and ARC9.Attachments) then return 0 end
	A.Infos = {}



	local origine = {}
	local function marquer(att, classe)
		origine[att] = origine[att] or {}
		origine[att][classe] = true
	end
	local function parcourir(slots, classe)
		for _, s in pairs(slots or {}) do
			if istable(s) then
				if isstring(s.Installed) then marquer(s.Installed, classe) end
				if isstring(s.Integral) then marquer(s.Integral, classe) end
				parcourir(s.SubAttachments, classe)
			end
		end
	end
	for _, w in ipairs(weapons.GetList()) do
		if isstring(w.ClassName) and string.StartWith(w.ClassName, "arc9_") then
			local st = weapons.GetStored(w.ClassName)
			parcourir(st.Attachments, w.ClassName)
			for _, a in pairs(istable(st.DefaultAttachments) and st.DefaultAttachments or {}) do
				if isstring(a) then marquer(a, w.ClassName) end
			end
		end
	end
	local vendus = 0
	for nom, t in pairs(ARC9.Attachments) do
		if isstring(nom) and istable(t) then
			local info = {}
			local cats = categories(t)
			local skin, cosmetique = false, false
			for _, c in ipairs(cats) do
				if commence(c, "go_skins") then skin = c end
				if c == "universal_camo" or c == "stickers" or c == "charm" or c == "gunscreen" or c == "killcounter" then cosmetique = true end
			end
			if commence(nom, "camo_") or commence(nom, "sticker_") or commence(nom, "charm_") or commence(nom, "arc9_stat_") then
				cosmetique = true
			end
			info.origine = origine[nom]
			if A.Interdits[nom] then
				info.interdit = true
			elseif not origine[nom] and A.Abusif(t, nom) then

				info.interdit = true
			elseif string.find(nom, "holdstyle", 1, true) then
				info.libre = true
			elseif skin then





				info.cosmetique = true
			elseif cosmetique then
				info.cosmetique = true
			else
				info.prix = A.PrixDefaut
				for _, p in ipairs(A.Prix) do
					if string.find(nom, p[1], 1, true) then info.prix = p[2] break end
				end
			end
			if info.prix then vendus = vendus + 1 end
			A.Infos[nom] = info

			if isstring(t.InvAtt) and not A.Infos[t.InvAtt] then A.Infos[t.InvAtt] = info end





			if t.Free and not info.libre then
				t.KavenFree = true
				t.Free = nil
			end
		end
	end
	return vendus
end









function A.CacherInterdits()
	if not (ARC9 and isfunction(ARC9.GetAttsForCats)) then return false end
	A.VraiGetAttsForCats = A.VraiGetAttsForCats or ARC9.GetAttsForCats
	local vrai = A.VraiGetAttsForCats
	ARC9.GetAttsForCats = function(...)
		local liste = vrai(...)
		local infos = A.Infos
		if not (infos and istable(liste)) then return liste end
		local garde = {}
		for _, att in ipairs(liste) do
			local info = infos[att]
			if not (info and info.interdit) then garde[#garde + 1] = att end
		end
		return garde
	end
	return true
end

local function estVIP(ply)
	if not IsValid(ply) then return false end
	if ply:IsSuperAdmin() then return true end
	local KR = KAVEN.Roles
	local g = KR and KR.Grade and KR.Grade(ply)
	return g ~= nil and (g.genre == "vip" or g.genre == "staff")
end
A.EstVIP = estVIP



function A.ToutAccessoires(ply)

	local V = KAVEN.VIP
	if V and V.A then return V.A(ply, "accessoires") end
	return estVIP(ply) or (IsValid(ply) and ply:GetNWBool("kvn_tous_accessoires", false))
end


function A.Possede(arme, att)
	if not IsValid(arme) then return false end
	return string.find("," .. arme:GetNW2String("kvn_atts", "") .. ",", "," .. att .. ",", 1, true) ~= nil
end



function A.Etat(ply, att, arme)
	local info = A.Infos and A.Infos[att]
	if not info then return "libre" end
	if info.interdit then return "interdit" end
	if info.libre then return "libre" end

	arme = arme or (IsValid(ply) and ply:GetActiveWeapon())



	local Cs = KAVEN.Caisses
	if info.cosmetique and Cs and Cs.APossede then
		if Cs.APossede(ply, att) then return "libre" end
		if Cs.EstCompteur(att) and Cs.StatTrakSur(ply, arme) then return "libre" end
	end
	if info.origine and IsValid(arme) and info.origine[arme:GetClass()] then return "libre" end


	local NV = KAVEN.Niveaux
	if NV and NV.SkinPossede and NV.SkinPossede(ply, att) then return "libre" end




	local V = KAVEN.VIP
	if V and V.A then
		if V.A(ply, info.cosmetique and "skins" or "accessoires") then return "libre" end
	elseif A.ToutAccessoires(ply) then
		return "libre"
	end

	if A.Possede(arme, att) then return "libre" end
	if info.prix then return "achat", info.prix end
	return "vip"
end









hook.Add("ARC9_PlayerGetAtts", "kaven_armes", function(ply, att, arme)
	if A.Etat(ply, att, IsValid(arme) and arme or nil) == "libre" then return 99 end
	if CLIENT then
		local info = A.Infos and A.Infos[att]
		if info and info.cosmetique and not info.interdit then return 1 end
	end
	return 0
end)



hook.Add("ARC9_Hook_BlockAttachment", "kaven_armes", function(_, data)
	if istable(data) and A.Infos and A.Infos[data.att] and A.Infos[data.att].interdit then return false end
end)














function A.PoserRangement()
	local base = weapons.GetStored("arc9_base")
	if not base then return false end
	local vrai = A.VraiRangement or base.Holster
	A.VraiRangement = vrai
	A.Rangement = function(self, wep)
		local owner = self:GetOwner()
		if IsValid(wep) and wep ~= self and IsValid(owner) and owner:IsPlayer() and (SERVER or owner == LocalPlayer())
			and IsValid(self:GetVM()) and self:GetHolsterTime() == 0
			and not (self.NoHolsterOnPrimed and self:GetGrenadePrimed()) and not self:GetGrenadeRecovering() then
			self:SetInSights(false)
			self:ToggleUBGL(false)
			self:SetCycleFinishTime(0)



			self:SetHolsterTime(CurTime() - 1)
		end
		return vrai(self, wep)
	end
	base.Holster = A.Rangement

	for _, e in ipairs(ents.GetAll()) do
		if e.ARC9 and e.IsWeapon and e:IsWeapon() then e.Holster = A.Rangement end
	end
	return true
end













A.RechargementsTactiques = A.RechargementsTactiques or {}
function A.PoserRechargementComplet()
	local n = 0
	for _, s in ipairs(weapons.GetList()) do
		local classe = s.ClassName
		local w = classe and weapons.GetStored(classe)
		local anims = w and rawget(w, "Animations")
		if istable(anims) and string.sub(classe, 1, 5) == "arc9_" then
			local cles = {}
			for cle in pairs(anims) do
				if isstring(cle) and string.sub(cle, 1, 6) == "reload" and not string.find(cle, "empty", 1, true) then cles[#cles + 1] = cle end
			end
			for _, cle in ipairs(cles) do
				local vide = anims["reload_empty" .. string.sub(cle, 7)]
				local tactique = anims[cle]
				if istable(vide) and istable(tactique) and not tactique.KavenComplet then
					A.RechargementsTactiques[classe .. "|" .. cle] = A.RechargementsTactiques[classe .. "|" .. cle] or tactique
					local complet = table.Copy(vide)
					complet.KavenComplet = true
					anims[cle] = complet
					n = n + 1
				end
			end
		end
	end
	return n
end









local function vitesseNeutre(t)
	if not istable(t) then return 0 end
	local n = 0
	for cle, v in pairs(t) do
		if isstring(cle) and isnumber(v) and string.sub(cle, 1, 5) == "Speed" then
			local neutre = string.find(cle, "Add", 6, true) and 0 or 1
			if v ~= neutre then t[cle] = neutre n = n + 1 end
		end
	end
	return n
end

function A.PoserVitesse()
	local n = vitesseNeutre(weapons.GetStored("arc9_base"))
	for _, s in ipairs(weapons.GetList()) do
		local classe = s.ClassName
		if isstring(classe) and weapons.IsBasedOn(classe, "arc9_base") then n = n + vitesseNeutre(weapons.GetStored(classe)) end
	end
	for _, att in pairs(ARC9 and ARC9.Attachments or {}) do n = n + vitesseNeutre(att) end

	for _, w in ipairs(ents.GetAll()) do
		if w.ARC9 and isfunction(w.InvalidateCache) then w:InvalidateCache() end
	end


	A.VitesseNeutre = A.VerifierVitesseNeutre()
	return n
end











local function vitesseSure(t, prof, vus)
	if not istable(t) or vus[t] or prof > 4 then return true end
	vus[t] = true
	for cle, v in pairs(t) do
		if isstring(cle) and string.sub(cle, 1, 5) == "Speed" then
			if isfunction(v) then return false end
			if isnumber(v) and v ~= (string.find(cle, "Add", 6, true) and 0 or 1) then return false end
		end
		if istable(v) and cle ~= "BaseClass" and not vitesseSure(v, prof + 1, vus) then return false end
	end
	return true
end

function A.VerifierVitesseNeutre()
	local cv = GetConVar("arc9_modifiers")
	if cv and cv:GetString() ~= "" then return false end
	for nom in pairs(hook.GetTable()) do
		if isstring(nom) and string.sub(nom, 1, 10) == "ARC9_Speed" then return false end
	end
	if not vitesseSure(weapons.GetStored("arc9_base"), 0, {}) then return false end
	for _, s in ipairs(weapons.GetList()) do
		local classe = s.ClassName
		if isstring(classe) and weapons.IsBasedOn(classe, "arc9_base") and not vitesseSure(weapons.GetStored(classe), 0, {}) then
			return false
		end
	end
	for _, att in pairs(ARC9 and ARC9.Attachments or {}) do
		if not vitesseSure(att, 0, {}) then return false end
	end
	return true
end


hook.Add("ARC9_LoadAttachment", "kaven_vitesse_neutre", function() A.VitesseNeutre = false end)
cvars.AddChangeCallback("arc9_modifiers", function() A.VitesseNeutre = false end, "kaven_vitesse_neutre")


























A.Precision = {
	actif = true,
	visee = 0.65,
	sprint = 0.6,
	enLAir = 0.04,

	Lunette = { arc9_go_awp = true, arc9_go_scout = true, arc9_go_ssg08 = true, arc9_go_scar20 = true,
		arc9_go_g3sg1 = true, arc9_go_g1sg3 = true },

	Hanche = { arc9_go_r8 = true, arc9_go_akimbo_r8 = true },




	HancheBase = { fusil = 0.04, pm = 0.03, pistolet = 0.025 },
	HancheMarche = { fusil = 0.045, pm = 0.035, pistolet = 0.035 },
	Familles = {
		arc9_go_mac10 = "pm", arc9_go_mp9 = "pm", arc9_go_akimbo_mp9 = "pm", arc9_go_mp7 = "pm", arc9_go_mp5 = "pm",
		arc9_go_mp5sd = "pm", arc9_go_ump = "pm", arc9_go_p90 = "pm", arc9_go_bizon = "pm",
		arc9_go_glock = "pistolet", arc9_go_elite_single = "pistolet", arc9_go_elite = "pistolet", arc9_go_usp = "pistolet",
		arc9_go_p2000 = "pistolet", arc9_go_p250 = "pistolet", arc9_go_fiveseven = "pistolet", arc9_go_cz75 = "pistolet",
		arc9_go_tec9 = "pistolet", arc9_go_deagle = "pistolet", arc9_go_r8 = "pistolet", arc9_go_zeus = "pistolet",
		arc9_go_akimbo_glock = "pistolet", arc9_go_akimbo_usp = "pistolet", arc9_go_akimbo_p250 = "pistolet",
		arc9_go_akimbo_fiveseven = "pistolet", arc9_go_akimbo_cz75 = "pistolet", arc9_go_akimbo_deagle = "pistolet",
		arc9_go_akimbo_r8 = "pistolet", arc9_go_akimbo_taser = "pistolet",
	},
}



A.PrecOrigines = A.PrecOrigines or setmetatable({}, { __mode = "k" })
local RIEN = A.PrecRien or {}
A.PrecRien = RIEN

local function noter(t, cle, v)
	local O = A.PrecOrigines
	local o = O[t]
	if not o then o = {} O[t] = o end
	if o[cle] == nil then
		local avant = rawget(t, cle)
		o[cle] = avant == nil and RIEN or avant
	end
	rawset(t, cle, v)
end

local function remettre(t)
	local o = A.PrecOrigines[t]
	if not o then return end
	for cle, v in pairs(o) do
		if v == RIEN then rawset(t, cle, nil) else rawset(t, cle, v) end
	end
	A.PrecOrigines[t] = nil
end


local function reglagesArme(classe, w)
	local P = A.Precision
	local r = {}

	local up, upAlea = tonumber(w.RecoilUp), tonumber(w.RecoilRandomUp)
	if up and upAlea then r.RecoilUp = up + upAlea / 2 end
	r.RecoilRandomUp, r.RecoilRandomSide = 0, 0

	local RF = A.ReculFusils
	if RF.Classes[classe] then
		for cle, v in pairs(RF.Profil) do r[cle] = v end
		for cle, v in pairs(RF.Visuel[classe] or {}) do r[cle] = v end
		r.Recoil = RF.Profil.Recoil * A.ReculEnPlus
	end


	local RR = A.ReculRafale.Armes[classe]
	if RR then
		r.RecoilUp = (r.RecoilUp or tonumber(w.RecoilUp) or 1) * RR[1]
		r.RecoilSide = (r.RecoilSide or tonumber(w.RecoilSide) or 1) * RR[2]
		r.RecoilAutoControlMultShooting = 0
		r.RecoilMultRecoil = 1
		r.Hook_ModifyRecoilDir = A.DirectionRafale
	end
	r.PhysicalVisualRecoil = false
	r.DamageRand = 0
	r.HoldBreathTime = 0
	r.FreeAimRadius = 0
	for cle, v in pairs(w) do
		if isstring(cle) and isnumber(v) and string.sub(cle, 1, 4) == "Sway" and not string.find(cle, "Mult", 5, true) then r[cle] = 0 end
	end
	r.Sway = 0
	if isnumber(w.AimDownSightsTime) then r.AimDownSightsTime = w.AimDownSightsTime * P.visee end
	if isnumber(w.SprintToFireTime) then r.SprintToFireTime = w.SprintToFireTime * P.sprint end

	if (tonumber(w.Num) or 1) > 1 then return r end
	for cle, v in pairs(w) do
		if isstring(cle) and isnumber(v) and string.sub(cle, 1, 6) == "Spread" and not string.find(cle, "Mult", 7, true)
			and not string.find(cle, "UBGL", 7, true) then
			if cle == "SpreadAddMidAir" then
				r[cle] = math.min(v, P.enLAir)
			elseif P.Lunette[classe] then

				if cle == "SpreadAddRecoil" or cle == "SpreadAddSights" or cle == "Spread" then r[cle] = 0 end
			elseif cle ~= "SpreadAddRecoil" and cle ~= "SpreadAddHipFire" then
				r[cle] = 0
			end
		end
	end
	if P.Lunette[classe] then return r end




	local fam = P.Familles[classe] or "fusil"
	r.SpreadAddHipFire = math.max(P.HancheBase[fam], P.Hanche[classe] and (tonumber(w.SpreadAddHipFire) or 0) or 0)
	r.KavenMarcheHanche = P.HancheMarche[fam]
	r.SpreadHookHipFire = A.HancheMarche
	r.RecoilModifierCapSights = 0
	return r
end




function A.HancheMarche(w, spread)
	local v = w.KavenMarcheHanche
	local o = w:GetOwner()
	if not (v and isnumber(spread) and IsValid(o) and o:IsPlayer()) then return end
	local max = o:GetWalkSpeed()
	if max <= 0 then return end
	return spread + v * math.min(o:GetAbsVelocity():Length2D(), max) / max
end




local FAMILLES = { "Spread", "RecoilRandom", "Sway", "DamageRand", "FreeAimRadius" }




local function reglagesReculAccessoire(t)
	local k, r = A.AccessoiresRecul, {}
	if not isnumber(k) or k >= 1 then return r end
	for cle, v in pairs(t) do
		if isstring(cle) and isnumber(v) and (string.sub(cle, 1, 6) == "Recoil" or string.sub(cle, 1, 12) == "VisualRecoil") then
			local exclu = false
			for _, mot in ipairs({ "Random", "PerShot", "Max", "Dissipation", "ResetTime", "ModifierCap", "Seed", "LookupTable" }) do
				if string.find(cle, mot, 1, true) then exclu = true break end
			end
			if not exclu then
				if string.find(cle, "Mult", 1, true) then r[cle] = 1 + (v - 1) * k
				elseif string.find(cle, "Add", 1, true) then r[cle] = v * k end
			end
		end
	end
	return r
end
local function reglagesAccessoire(t)
	local r = {}
	for cle, v in pairs(t) do
		if isstring(cle) and isnumber(v) and not string.find(cle, "UBGL", 1, true) then
			for _, famille in ipairs(FAMILLES) do
				if string.sub(cle, 1, #famille) == famille then
					local reste = string.sub(cle, #famille + 1)
					if (string.find(reste, "Mult", 1, true) and v > 1) or (string.find(reste, "Add", 1, true) and v > 0) then r[cle] = true end
					break
				end
			end
		end
	end
	if t.PhysicalVisualRecoil then r.PhysicalVisualRecoil = true end
	return r
end



function A.PoserPrecision()
	local P = A.Precision
	local classes = {}
	for _, s in ipairs(weapons.GetList()) do
		local classe = s.ClassName
		local st = isstring(classe) and string.StartWith(classe, "arc9_go_") and classe ~= "arc9_go_base" and weapons.GetStored(classe)
		if st then
			remettre(st)
			classes[#classes + 1] = classe
		end
	end
	local atts = ARC9 and ARC9.Attachments or {}
	for _, t in pairs(atts) do
		if istable(t) then remettre(t) end
	end
	local n, cles = 0, {}
	for _, classe in ipairs(classes) do
		local w = weapons.Get(classe)

		if w and isstring(w.Ammo) and w.Ammo ~= "" and not w.Throwable and not w.PrimaryBash and isnumber(w.DamageMax) then
			cles[classe] = {}
			if P.actif then
				local st = weapons.GetStored(classe)
				for cle, v in pairs(reglagesArme(classe, w)) do
					noter(st, cle, v)
					cles[classe][cle] = true
				end
				n = n + 1
			end
		end
	end
	if P.actif then
		for _, t in pairs(atts) do
			if istable(t) then
				for cle in pairs(reglagesAccessoire(t)) do noter(t, cle, nil) end
				for cle, v in pairs(reglagesReculAccessoire(t)) do noter(t, cle, v) end
			end
		end
	end


	local touchees = A.PrecisionCles or {}
	for classe, l in pairs(cles) do
		touchees[classe] = touchees[classe] or {}
		for cle in pairs(l) do touchees[classe][cle] = true end
	end
	A.PrecisionCles = touchees
	for _, e in ipairs(ents.GetAll()) do
		local l = e.ARC9 and e.IsWeapon and e:IsWeapon() and touchees[e:GetClass()]
		if l then
			local frais = weapons.Get(e:GetClass())
			for cle in pairs(l) do e[cle] = frais[cle] end
			if isfunction(e.InvalidateCache) then e:InvalidateCache() end
		end
	end
	return n
end













local function empreinte(fn, fichier, debut, fin)
	if not isfunction(fn) then return false end
	local i = debug.getinfo(fn, "S")
	return i ~= nil and string.EndsWith(i.short_src or "", fichier) and i.linedefined == debut and i.lastlinedefined == fin
end

local function graineDuTir(self)
	local o = self:GetOwner()
	local c = IsValid(o) and o:IsPlayer() and o:GetCurrentCommand()
	return c and c:CommandNumber() or engine.TickCount()
end

local function tirPartage(U)
	local gpv, bulletPhysics, bulletPhysicsshotguns = U.swepGetProcessedValue, U.bulletPhysics, U.bulletPhysicsshotguns
	local black, minphysrange, sp, fireBullets = U.black, U.minphysrange, U.sp, U.fireBullets
	local function direction(seed, ang, spread)
		local ang2 = Angle(ang)
		local a = util.SharedRandom("arc9_physbullet", 0, 360, seed)
		local angleRand = Angle(math.sin(a), math.cos(a), 0)
		angleRand:Mul(spread * util.SharedRandom("arc9_physbullet2", 0, 45, seed) * 1.4142135623730)
		ang2:Add(angleRand)
		return ang2:Forward()
	end
	return function(self, pos, ang, spread)
		if gpv(self, "ShootEnt", true) then return self:ShootRocket() end
		local shouldtracer = self:ShouldTracer()
		local bullettbl = {}
		if not shouldtracer then bullettbl.Color = black end
		local tr = shouldtracer and 1 or 0
		bullettbl.Size = gpv(self, "TracerSize", true)
		local numm = gpv(self, "Num")
		if numm <= 0 then return end
		local owner = self:GetOwner()
		local ownernpc = IsValid(owner) and owner:IsNPC()
		local alwayphys = gpv(self, "AlwaysPhysBullet", true)
		local shouldphys = (alwayphys or (bulletPhysics:GetBool() and not ownernpc)) and not (gpv(self, "NeverPhysBullet", true) or (numm > 2 and not bulletPhysicsshotguns:GetBool()))
		if alwayphys then return self:ShootPhysBulletBinding(pos, ang, spread, bullettbl, numm) end
		if owner:IsPlayer() then owner:LagCompensation(true) end
		local veh = owner:IsPlayer() and owner:GetVehicle() or NULL
		local graine = graineDuTir(self)
		if gpv(self, "UseDispersion", true) then
			local seed = 1337 + self:EntIndex() + graine
			local a = util.SharedRandom("arc9_physbullet3", 0, 360, seed)
			local angleRand = Angle(math.sin(a), math.cos(a), 0)
			angleRand:Mul(math.max(gpv(self, "DispersionSpread"), 0) * util.SharedRandom("arc9_physbullet4", 0, 45, seed) * 1.4142135623730)
			ang:Add(angleRand)
		end
		local distance = not shouldphys and gpv(self, "Distance") or minphysrange
		local rangecheck = false
		self.TracerCancelled = false
		if sp and SERVER then self:CallOnClient("SPAddTracer") end
		fireBullets.Damage = 2
		fireBullets.Force = gpv(self, "ImpactForce", true) / numm
		fireBullets.Tracer = tr
		fireBullets.TracerName = gpv(self, "TracerEffect", true)
		fireBullets.Num = 1
		fireBullets.Src = pos
		fireBullets.Spread = Vector()
		fireBullets.HullSize = gpv(self, "HullSize", true)
		fireBullets.IgnoreEntity = veh
		fireBullets.Distance = distance
		fireBullets.Callback = function(att, btr, dmg)
			rangecheck = true
			local range = distance * btr.Fraction
			dmg:SetDamage(gpv(self, "DamageMax", true))
			self.Penned = 0
			self:AfterShotFunction(btr, dmg, range, gpv(self, "Penetration", true), {})
		end
		for i = 1, numm do
			fireBullets.Dir = direction(i + self:EntIndex() + graine, ang, spread)
			owner:FireBullets(fireBullets)
		end
		if owner:IsPlayer() then owner:LagCompensation(false) end
		if shouldphys and not rangecheck then
			if sp and SERVER then self:CallOnClient("SPCancelTracer") end
			self.TracerCancelled = true
			self:ShootPhysBulletBinding(pos, ang, spread, bullettbl, numm)
		end
	end
end

function A.PoserTirPartage()
	local base = weapons.GetStored("arc9_base")
	if not base then return false end
	local vrai = A.VraiTir or base.DoProjectileAttack
	if not empreinte(vrai, "arc9_base/sh_shoot.lua", 633, 748) then
		MsgC(KAVEN.Charte.Turquoise, "[KAVEN] armes : le tir d'ARC9 a change (sh_shoot.lua), graine partagee NON posee.\n")
		return false
	end
	A.VraiTir = vrai
	if not A.TirPartage then
		local U = {}
		for i = 1, 60 do
			local nom, v = debug.getupvalue(vrai, i)
			if not nom then break end
			U[nom] = v
		end
		for _, nom in ipairs({ "swepGetProcessedValue", "bulletPhysics", "bulletPhysicsshotguns", "black", "minphysrange", "fireBullets" }) do
			if U[nom] == nil then
				MsgC(KAVEN.Charte.Turquoise, "[KAVEN] armes : variable « " .. nom .. " » introuvable dans le tir d'ARC9, graine partagee NON posee.\n")
				return false
			end
		end
		U.sp = U.sp == true
		A.TirPartage = tirPartage(U)
	end
	local tir = A.Precision.actif and A.TirPartage or vrai
	base.DoProjectileAttack = tir

	for _, e in ipairs(ents.GetAll()) do
		if e.ARC9 and e.IsWeapon and e:IsWeapon() then e.DoProjectileAttack = tir end
	end
	return tir == A.TirPartage
end

function A.Poser()
	A.PoserVitesse()
	A.PoserRangement()
	A.PoserRechargementComplet()
	local precises = A.PoserPrecision()
	A.PoserTirPartage()
	local n = A.PoserDegats()
	A.PoserChargeurs40()
	local vendus = A.Classer()
	A.CacherInterdits()
	local interdits = 0
	for _, info in pairs(A.Infos or {}) do if info.interdit then interdits = interdits + 1 end end
	MsgC(KAVEN.Charte.Turquoise, string.format("[KAVEN] armes : %d arme(s) calibree(s), %d sans hasard, %d accessoire(s) a vendre, %d interdit(s).\n", n, precises, vendus, interdits))
end
hook.Add("InitPostEntity", "kaven_armes", function() A.Poser() end)
hook.Add("OnReloaded", "kaven_armes", function() A.Poser() end)



local N = KAVEN.Net


N.Declarer("kvn.arme.acheter", {
	cadence = 2,
	champs = {
		{ nom = "att", type = "chaine", max = 96 },
	},
})


N.Declarer("kvn.arme.liste", {
	champs = {
		{ nom = "liste", type = "chaine", max = 16000 },
		{ nom = "dernier", type = "chaine", max = 96 },
	},
})









hook.Add("KeyPress", "kaven_armes_securite", function(ply, touche)
	if touche ~= IN_USE or not ply:KeyDown(IN_SPEED) then return end
	local arme = ply:GetActiveWeapon()
	if IsValid(arme) and arme.ARC9 and isfunction(arme.ToggleSafety) then arme:ToggleSafety() end
end)


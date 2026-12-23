-- oink.industries
-- lua source: addons/kvn_pompiers/lua/kvn_pompiers/cl_feux.lua















local C = KvnPompiers.Config


local FLAMMES = {
	petit = { "env_fire_tiny", "env_fire_small", "env_fire_medium" },
	moyen = { "env_fire_small", "env_fire_medium", "env_fire_large" },


	grand = { "env_fire_small", "env_fire_medium", "env_fire_large" },
}
local VOITURE = { "fire_small_01", "fire_medium_01", "burning_vehicle" }
local FUMEE = { batiment = "smoke_large_01", voiture = "smoke_burning_engine_01" }
local BRAISES = "env_embers_medium"
local VAPEUR = "steam_train"
local FUMEE_FIN = "smoke_medium_01"

game.AddParticles("particles/fire_01.pcf")
game.AddParticles("particles/train_steam.pcf")
for _, l in pairs(FLAMMES) do for _, n in ipairs(l) do PrecacheParticleSystem(n) end end
for _, n in ipairs(VOITURE) do PrecacheParticleSystem(n) end
for _, n in pairs(FUMEE) do PrecacheParticleSystem(n) end
for _, n in ipairs({ BRAISES, VAPEUR, FUMEE_FIN }) do PrecacheParticleSystem(n) end

local SONS = { "ambient/fire/fire_small_loop1.wav", "ambient/fire/fire_med_loop1.wav", "ambient/fire/fire_big_loop1.wav" }
for _, s in ipairs(SONS) do util.PrecacheSound(s) end

local cvEffets = CreateClientConVar("kvn_pompiers_effets", "2", true, false,
	"Effets des incendies : 2 = complets, 1 = réduits, 0 = fumée seule", 0, 2)

local PRES, MOYEN, LUMIERE = 2600, 7000, 2600




local etats = setmetatable({}, { __mode = "k" })
KvnPompiers.EtatsFeux = etats

local function lireFoyers(ent, e)
	local genre = ent:GetNW2Int("kvnp_genre", 1)
	e.genre = genre == 2 and "voiture" or "batiment"
	if e.genre == "voiture" then
		local v = ent:GetNW2Entity("kvnp_veh")
		e.veh = IsValid(v) and v or nil
		if not e.foyers and e.veh then
			e.foyers = {}
			for i, f in ipairs(KvnPompiers.FoyersVoiture(e.veh)) do
				e.foyers[i] = { loc = f.loc, taille = f.taille, i = 0, palier = 0, pos = e.veh:LocalToWorld(f.loc) }
			end
		end
	elseif not e.foyers then
		local lieu = KvnPompiers.Lieu(ent:GetNW2String("kvnp_lieu", ""))
		if not lieu then return end
		e.lieu = lieu
		e.foyers = {}
		for i, f in ipairs(lieu.foyers) do e.foyers[i] = { pos = f.pos, taille = f.taille, i = 0, palier = 0 } end
	end
end

local function arreter(sys)
	if sys and sys:IsValid() then sys:StopEmission(false, false) end
end

local function bouffee(nom, pos)
	local p = CreateParticleSystemNoEntity(nom, pos)
	if p and p:IsValid() then
		timer.Simple(4, function() if p:IsValid() then p:StopEmission(false, false) end end)
	end
end

local function couperTout(e, fin)
	for _, f in ipairs(e.foyers or {}) do
		arreter(f.sys)
		f.sys, f.palier = nil, 0
		if fin == 1 and f.i > 0 then bouffee(VAPEUR, f.pos) end
		if fin == 2 and f.i > 0 then bouffee(FUMEE_FIN, f.pos) end
	end
	arreter(e.fumee) e.fumee = nil
	arreter(e.braises) e.braises = nil
	if e.son then e.son:FadeOut(2) e.son = nil end
end



local function palierDe(i, actuel)

	if i <= 0 then return 0 end
	local p = i < 0.35 and 1 or (i < 0.7 and 2 or 3)
	if actuel == 2 and i >= 0.31 and i < 0.74 then return 2 end
	if actuel == 1 and i < 0.39 then return 1 end
	if actuel == 3 and i >= 0.66 then return 3 end
	return p
end

local classement = {}
local CREATIONS_MAX = 3
local creations = 0
local function majFeu(ent, e, oeil, budget)
	lireFoyers(ent, e)
	if not e.foyers then return end
	local fin = ent:GetNW2Int("kvnp_fin", 0)
	if fin ~= 0 then
		if not e.fini then
			e.fini = true
			couperTout(e, fin)
		end
		return
	end

	local chaine = ent:GetNW2String("kvnp_f", "")
	if chaine ~= e.chaine then
		e.chaine = chaine
		for n, f in ipairs(e.foyers) do
			local i = KvnPompiers.IntensiteDe(chaine, n)

			if f.i > 0 and i <= 0 and f.sys then bouffee(VAPEUR, f.pos) end
			f.i = i
		end
	end
	if e.veh and IsValid(e.veh) then
		for _, f in ipairs(e.foyers) do f.pos = e.veh:LocalToWorld(f.loc) end
	end
	local centre = e.lieu and e.lieu.centre or (e.veh and IsValid(e.veh) and e.veh:WorldSpaceCenter()) or ent:GetPos()
	e.centre = centre
	local d = oeil:Distance(centre)
	local reglage = cvEffets:GetInt()
	local pres, moyen = PRES * budget, MOYEN * budget
	local niveau = reglage == 0 and 3 or (d < pres and 1 or (d < moyen and 2 or 3))
	if reglage == 1 and niveau == 1 then niveau = 2 end
	e.niveau, e.distance = niveau, d


	local nClasse = 0
	for n, f in ipairs(e.foyers) do
		if f.i > 0 then nClasse = nClasse + 1 classement[nClasse] = n end
	end
	for k = nClasse + 1, #classement do classement[k] = nil end
	table.sort(classement, function(a, b) return e.foyers[a].i > e.foyers[b].i end)


	local limite = reglage == 1 and (niveau <= 2 and 2 or 0) or (niveau == 1 and 8 or (niveau == 2 and 3 or 0))
	local total, fort, centreLum = 0, 0, nil
	for rang, n in ipairs(classement) do
		local f = e.foyers[n]
		total = total + f.i
		if f.i > fort then fort, centreLum = f.i, f.pos end
		f.voulu = rang <= limite
	end
	for _, f in ipairs(e.foyers) do
		local p = (f.i > 0 and f.voulu) and palierDe(f.i, f.palier) or 0
		if p ~= f.palier then
			arreter(f.sys)
			f.sys = nil
			if p > 0 then
				local nom = (e.genre == "voiture" and VOITURE or (FLAMMES[f.taille] or FLAMMES.moyen))[p]


				if creations < CREATIONS_MAX then
					creations = creations + 1
					f.sys = CreateParticleSystemNoEntity(nom, f.pos)
				else
					p = 0
				end
			end
			f.palier = p
		elseif f.sys and e.veh then
			f.sys:SetControlPoint(0, f.pos)
		end
	end
	e.total, e.fort, e.centreLum = total, fort, centreLum

	if centreLum then
		e.posLum = e.posLum or Vector()
		e.posLum:Set(centreLum)
		e.posLum.z = e.posLum.z + 36
	end




	local veutFumee = fort > 0.3
	local ouFumee = (e.lieu and e.lieu.repere) or (centreLum or centre)
	if veutFumee and not (e.fumee and e.fumee:IsValid()) then
		e.fumee = CreateParticleSystemNoEntity(FUMEE[e.genre], ouFumee + (e.lieu and Vector(0, 0, 10) or Vector(0, 0, 40)))
	elseif not veutFumee and e.fumee then
		arreter(e.fumee) e.fumee = nil
	elseif e.fumee and centreLum and not e.lieu then
		e.fumee:SetControlPoint(0, centreLum + Vector(0, 0, 40))
	end

	local veutBraises = niveau == 1 and reglage == 2 and fort > 0.6 and e.genre == "batiment"
	if veutBraises and not (e.braises and e.braises:IsValid()) then
		e.braises = CreateParticleSystemNoEntity(BRAISES, centreLum)
	elseif not veutBraises and e.braises then
		arreter(e.braises) e.braises = nil
	end

	if niveau <= 2 and total > 0 then
		local idx = fort < 0.35 and 1 or (fort < 0.7 and 2 or 3)
		if not e.son or e.sonIdx ~= idx then
			if e.son then e.son:FadeOut(1.2) end
			e.son = CreateSound(ent, SONS[idx])
			e.son:SetSoundLevel(idx == 3 and 85 or 78)
			e.son:PlayEx(0, 100)
			e.sonIdx = idx
		end
		e.son:ChangeVolume(math.Clamp(0.35 + total * 0.25, 0.35, 1), 0.5)
	elseif e.son then
		e.son:FadeOut(1.5)
		e.son = nil
	end
end

local budget = 1
local moyenneImage = 0.016
local prochaineMaj = 0
hook.Add("Think", "KvnPompiers_Feux", function()
	if next(KvnPompiers.Feux) == nil then return end
	moyenneImage = moyenneImage * 0.97 + RealFrameTime() * 0.03
	local t = RealTime()
	if t < prochaineMaj then return end
	prochaineMaj = t + 0.2
	creations = 0


	budget = moyenneImage > 0.022 and 0.5 or (moyenneImage < 0.017 and 1 or budget)


	local p = LocalPlayer()
	local oeil = IsValid(p) and p:EyePos() or EyePos()
	for ent in pairs(KvnPompiers.Feux) do
		if IsValid(ent) then
			local e = etats[ent]
			if not e then e = {} etats[ent] = e end
			local ok, err = pcall(majFeu, ent, e, oeil, budget)
			if not ok then ErrorNoHalt("[Kaven Pompiers] feu à l'écran : " .. tostring(err) .. "\n") end
		end
	end
end)

hook.Add("KvnPompiers_FeuParti", "KvnPompiers_Feux", function(ent)
	local e = etats[ent]
	if e then couperTout(e, e.fini and 0 or 2) etats[ent] = nil end
end)






local ORANGE = Color(255, 128, 48)
hook.Add("Think", "KvnPompiers_Lumieres", function()
	if next(KvnPompiers.Feux) == nil or cvEffets:GetInt() < 2 then return end
	local proche, dmin = nil, LUMIERE * budget
	for ent in pairs(KvnPompiers.Feux) do
		local e = etats[ent]
		if e and e.posLum and not e.fini and e.distance and e.distance < dmin and e.fort > 0 then proche, dmin = ent, e.distance end
	end
	if not proche then return end
	local e = etats[proche]
	local dl = DynamicLight(4096 + 77)
	if not dl then return end
	local t = CurTime()
	local vacille = 0.82 + 0.1 * math.sin(t * 11.3) + 0.08 * math.sin(t * 23.7)
	dl.pos = e.posLum
	dl.r, dl.g, dl.b = ORANGE.r, ORANGE.g, ORANGE.b
	dl.brightness = (1.2 + e.fort * 1.6) * vacille
	dl.size = 180 + math.min(e.total, 3) * 70
	dl.decay = 2000
	dl.dietime = t + 0.15
	dl.style = 0
end)


-- oink.industries
-- lua source: addons/kvn_optimisation/lua/autorun/client/kvn_perf_joueur.lua







































if SERVER then
	AddCSLuaFile()
	return
end

local VERSION = "7"














local RETIRES = {
	{ "arc9_muzzle_others", "0", "1" },
	{ "arc9_lod_distance", "0.3", "1" },
	{ "arc9_cheapscopes", "1", "0" },
}
local REGLAGES = {
	{ "gmod_mcore_test", "1" },
	{ "mat_queue_mode", "2" },
	{ "cl_threaded_bone_setup", "1" },
	{ "r_threaded_particles", "1" },
	{ "r_queued_ropes", "1" },
	{ "studio_queue_mode", "1" },
	{ "snd_async_fullyasync", "1" },





	{ "cl_detaildist", "1500", plafond = true },







	{ "cl_updaterate", "66" },
	{ "cl_cmdrate", "66" },



	{ "cl_interp", cadence = true },
	{ "cl_interp_ratio", "2" },
	{ "rate", "1048576", plancher = true },


	{ "snd_mix_async", "1" }, { "voice_gain_max", "20", plancher = true },















	{ "arc9_killfeed_dynamic", "0" },



	{ "r_shadowmaxrendered", "8" },
	{ "arc9_fx_adsblur_new", "0" },







	{ "arc9_fx_adsblur_bleeding", "0" },
	{ "arc9_drawprojectedlights", "0" },



	{ "snap_gcboost", "0" },



	{ "arc9_eject_fx", "0" },













}

local COOKIE_FAIT, COOKIE_AVANT = "kaven_perf_applique", "kaven_perf_avant"


KAVEN_CORRECTIFS = KAVEN_CORRECTIFS or {}
local K = KAVEN_CORRECTIFS
K.perfActif = cookie.GetString(COOKIE_FAIT) ~= "non"




local MULTICOEUR = { gmod_mcore_test = true, mat_queue_mode = true, cl_threaded_bone_setup = true,
	r_threaded_particles = true, r_queued_ropes = true, studio_queue_mode = true }


local COOKIE_MC_REFUS, COOKIE_MC_ESSAI, COOKIE_MC_RENDU = "kaven_perf_mc_refus", "kaven_perf_mc_essai", "kaven_perf_mc_rendu"
local ESSAI_S = 45
local CALME_MAX_S = 180


local mc = { pret = false, choisi = false, essai = false }



if K.perfPremiereVenue == nil then K.perfPremiereVenue = (cookie.GetString(COOKIE_FAIT) or "") == "" end



local essaiMort = cookie.GetString(COOKIE_MC_ESSAI)
if essaiMort and essaiMort ~= "" then
	K.perfPlantage = essaiMort
	cookie.Set(COOKIE_MC_REFUS, essaiMort)
	cookie.Delete(COOKIE_MC_RENDU)
	cookie.Delete(COOKIE_MC_ESSAI)
end

local function refuse()
	local r = cookie.GetString(COOKIE_MC_REFUS)
	return r ~= nil and r ~= ""
end


local function multicoeurPermis()
	if mc.choisi then return true end
	if cookie.GetString(COOKIE_FAIT) == "non" or K.perfPremiereVenue then return false end
	return not refuse()
end
K.MulticoeurPermis = multicoeurPermis









K.cadence = 66
local function interpCadence()
	return string.format("%.4f", 2 / math.max(K.cadence or 66, 20))
end
local pasInterp = 1
local function relireCadence()
	if IsConCommandBlocked and IsConCommandBlocked("cl_interp") then return end
	local cv = GetConVar("cl_interp")
	if not cv then return end
	if K.perfActif then

		if not K.perfPose then return end
		local v = interpCadence()
		if cv:GetString() ~= v then RunConsoleCommand("cl_interp", v) end
	else
		pasInterp = -pasInterp
		RunConsoleCommand("cl_interp", string.format("%.4f", math.max(0, cv:GetFloat() + pasInterp * 0.0001)))
	end
end
net.Receive("kvn_cadence", function()
	local c = net.ReadUInt(8)
	if c < 20 or c > 100 then return end
	local avant = K.cadenceRecue
	K.cadenceRecue = true
	if avant and c == K.cadence then return end
	local changee = c ~= K.cadence
	K.cadence = c

	if changee and (avant or K.perfActif) then relireCadence() end
end)













local EAU = CreateClientConVar("kaven_eau_simple", "1", true, false, "Mode performance : eaux de la carte en reflets simples (0 pour garder leurs reflets complets).")



local function materiauxEau()
	local f = file.Open("maps/" .. game.GetMap() .. ".bsp", "rb", "GAME")
	if not f then return {} end
	local noms = {}
	pcall(function()
		if f:Read(4) ~= "VBSP" then return end
		f:Seek(8 + 43 * 16)
		local ofs, long = f:ReadLong(), f:ReadLong()
		if not ofs or not long or long <= 0 or long > 4000000 or ofs <= 0 or ofs + long > f:Size() then return end
		f:Seek(ofs)
		local donnees = f:Read(long) or ""
		for nom in string.gmatch(donnees, "[^%z]+") do
			if string.find(string.lower(nom), "water", 1, true) then noms[#noms + 1] = nom end
		end
	end)
	f:Close()
	return noms
end

local function eau(actif)
	if actif and EAU:GetBool() then
		if K.eauOrigine then return end
		K.eauOrigine = {}
		for _, nom in ipairs(materiauxEau()) do
			local m = Material(nom)
			if m and not m:IsError() and string.find(string.lower(m:GetShader() or ""), "water", 1, true) then
				local re = m:GetInt("$reflectentities") or 0
				if re ~= 0 then
					K.eauOrigine[m] = re
					m:SetInt("$reflectentities", 0)
					K.eauModifiees = (K.eauModifiees or 0) + 1
				end
			end
		end
	elseif K.eauOrigine then
		for m, re in pairs(K.eauOrigine) do m:SetInt("$reflectentities", re) end
		K.eauOrigine = nil
		K.eauModifiees = 0
	end
end
cvars.AddChangeCallback("kaven_eau_simple", function(_, _, v)
	if not K.perfActif then return end
	if tonumber(v) == 0 then eau(false) else eau(true) end
end, "kaven_perf_joueur")





CreateClientConVar("kaven_armes_visibles", "1", true, false, "Armes des gendarmes visibles sur leur personnage (0 pour les cacher)")





local function permise(nom)
	return not (IsConCommandBlocked and IsConCommandBlocked(nom))
end

local function rendreRetires()
	local sauve = util.JSONToTable(cookie.GetString(COOKIE_AVANT) or "") or {}
	for _, r in ipairs(RETIRES) do
		local cv = GetConVar(r[1])
		if cv and permise(r[1]) and cv:GetString() == r[2] then
			local v = sauve[r[1]] or r[3]
			if v ~= r[2] then RunConsoleCommand(r[1], v) end
		end
	end
end




local function finEssai(sortie)
	mc.essai = false
	timer.Remove("kaven_perf_mc_pose")
	timer.Remove("kaven_perf_mc_essai")
	cookie.Delete(COOKIE_MC_ESSAI)
	if sortie then sql.Query("DELETE FROM cookies WHERE key = " .. SQLStr(COOKIE_MC_ESSAI)) end
end



local function essayerMulticoeur(groupe, moment)
	if mc.essai then return end
	local noms = {}
	for _, g in ipairs(groupe) do noms[#noms + 1] = g[1] end
	mc.essai = true
	cookie.Set(COOKIE_MC_ESSAI, os.time() .. "|" .. tostring(moment or "?") .. "|" .. table.concat(noms, ","))
	timer.Create("kaven_perf_mc_pose", 1, 1, function()
		if not multicoeurPermis() then finEssai() return end
		for _, g in ipairs(groupe) do
			local cv = GetConVar(g[1])
			if cv and cv:GetString() ~= g[2] then RunConsoleCommand(g[1], g[2]) end
		end
		timer.Create("kaven_perf_mc_essai", ESSAI_S, 1, function() finEssai() end)
	end)
end




local function rendreMulticoeur()
	if cookie.GetString(COOKIE_MC_RENDU) then return end
	cookie.Set(COOKIE_MC_RENDU, tostring(os.time()))
	timer.Create("kaven_perf_mc_rendre", 1, 1, function()
		local sauve = util.JSONToTable(cookie.GetString(COOKIE_AVANT) or "") or {}
		for _, r in ipairs(REGLAGES) do
			local cv, v = GetConVar(r[1]), sauve[r[1]]
			if MULTICOEUR[r[1]] and cv and v and permise(r[1]) and cv:GetString() == r[2] and v ~= r[2] then
				RunConsoleCommand(r[1], v)
			end
		end
	end)
end


local function appliquer(bavard, moment)
	local avant, change, groupe = {}, 0, {}

	local avecMC = mc.pret and multicoeurPermis()
	for _, r in ipairs(REGLAGES) do
		local cv = GetConVar(r[1])
		if cv and permise(r[1]) and (avecMC or not MULTICOEUR[r[1]]) then
			avant[r[1]] = cv:GetString()
			local viser = r[2]
			if r.cadence then viser = interpCadence() end
			if r.plafond and cv:GetFloat() <= tonumber(r[2]) then viser = cv:GetString() end
			if r.plancher and cv:GetFloat() >= tonumber(r[2]) then viser = cv:GetString() end
			if cv:GetString() ~= viser then
				if MULTICOEUR[r[1]] then
					groupe[#groupe + 1] = { r[1], viser }
				else
					RunConsoleCommand(r[1], viser)
				end
				change = change + 1
			end
		end
	end
	if #groupe > 0 then essayerMulticoeur(groupe, moment) end


	local sauve = util.JSONToTable(cookie.GetString(COOKIE_AVANT) or "") or {}
	for k, v in pairs(avant) do
		if sauve[k] == nil then sauve[k] = v end
	end
	cookie.Set(COOKIE_AVANT, util.TableToJSON(sauve))
	cookie.Set(COOKIE_FAIT, VERSION)
	K.perfActif = true
	K.perfPose = true
	eau(true)

	if bavard and change > 0 then
		chat.AddText(Color(34, 201, 190), "[KAVEN] ", Color(244, 247, 243),
			"Mode performance activé : plus d'images par seconde et moins de saccades. ",
			Color(170, 185, 190), "Pour l'enlever, écris ", Color(255, 209, 102), "!perf off",
			Color(170, 185, 190), " dans le chat.")
	end
	return change
end



local CHARGEMENTS = { { "PostRender", "kvn_accueil_reste" }, { "PostRender", "kvn_accueil_express" },
	{ "Think", "kaven_prechauffe" }, { "PostRender", "kaven_prechauffe_monde" } }
local function accueilActif()
	local E = KvnAccueil and KvnAccueil.Ecran
	return E ~= nil and isfunction(E.Actif) and E.Actif() == true
end
local function chargementEnCours()
	if accueilActif() then return true end
	local h = hook.GetTable()
	for _, c in ipairs(CHARGEMENTS) do
		if h[c[1]] and h[c[1]][c[2]] ~= nil then return true end
	end
	return false
end



local function auCalme()
	local debut = RealTime()
	timer.Create("kaven_perf_mc_calme", 1, 0, function()
		if cookie.GetString(COOKIE_FAIT) == "non" then timer.Remove("kaven_perf_mc_calme") return end
		if chargementEnCours() and RealTime() - debut < CALME_MAX_S then return end
		timer.Remove("kaven_perf_mc_calme")
		if multicoeurPermis() then
			mc.pret = true
			appliquer(false, "arrivee")
		elseif refuse() then
			rendreMulticoeur()
		end
	end)
end



local function direPlantage()
	if not K.perfPlantage or K.perfPlantageDit then return end
	K.perfPlantageDit = true
	timer.Simple(5, function()
		if util.NetworkStringToID("kvn_perf_plantage") == 0 then return end
		net.Start("kvn_perf_plantage")
		net.WriteString(jit and jit.arch or "?")
		net.WriteString(BRANCH or "?")
		net.WriteString(VERSION)
		net.WriteString(string.sub(K.perfPlantage, 1, 160))
		net.SendToServer()
	end)
	local debut, fini = RealTime(), false
	timer.Create("kaven_perf_mc_dire", 1, 0, function()
		if accueilActif() and RealTime() - debut < 60 then return end
		if not fini then fini = true return end
		timer.Remove("kaven_perf_mc_dire")
		chat.AddText(Color(34, 201, 190), "[KAVEN] ", Color(244, 247, 243),
			"Ton jeu plantait avec le rendu multicœur : on l'a coupé pour toi. ",
			Color(255, 209, 102), "!perf on", Color(244, 247, 243), " pour le remettre.")
	end)
end










local COOKIE_OMBRES = "kaven_ombres_avant"
local function remettreOmbres()
	local avant = cookie.GetString(COOKIE_OMBRES)
	if avant and avant ~= "" then
		RunConsoleCommand("r_shadows", avant)
		cookie.Delete(COOKIE_OMBRES)
	end
end
local function ombres()
	if cookie.GetString(COOKIE_FAIT) == "non" then return end

	if K.fluide and K.fluide.actif then return end
	local lp = LocalPlayer()
	local cv = GetConVar("r_shadows")
	if not (IsValid(lp) and cv) then return end
	local p, n = lp:GetPos(), 0
	for _, ply in player.Iterator() do
		if ply ~= lp and not ply:IsDormant() and ply:GetPos():DistToSqr(p) < 6250000 then n = n + 1 end
	end
	local coupees = cookie.GetString(COOKIE_OMBRES)
	if not coupees and n > 30 and cv:GetString() ~= "0" then
		cookie.Set(COOKIE_OMBRES, cv:GetString())
		RunConsoleCommand("r_shadows", "0")
	elseif coupees and n < 20 then
		remettreOmbres()
	end
end








local ACCUEIL = {
	particules = { { "rope_smooth", "0" } },
	sons = { { "snd_async_fullyasync", "1" } },
	impacts = { { "r_decals", "512" }, { "r_drawflecks", "0" }, commande = "r_cleardecals" },


	debris = { { "props_break_max_pieces", "4" }, { "cl_show_splashes", "0" }, { "cl_detaildist", "1500", plafond = true } },
}
K.accueilOrigines = K.accueilOrigines or {}


function K.ReglagesAccueil(etape)
	local liste = ACCUEIL[etape]
	if not liste then return 0 end
	local n = 0
	for _, r in ipairs(liste) do
		local cv = GetConVar(r[1])
		if cv and permise(r[1]) and not cv:IsFlagSet(FCVAR_CHEAT) then
			local ancienne = cv:GetString()
			local viser = r[2]
			if r.plafond and cv:GetFloat() <= tonumber(r[2]) then viser = ancienne end
			if ancienne ~= viser then
				if K.accueilOrigines[r[1]] == nil then K.accueilOrigines[r[1]] = ancienne end
				RunConsoleCommand(r[1], viser)
				n = n + 1
			end
		end
	end
	if liste.commande and permise(liste.commande) then RunConsoleCommand(liste.commande) end
	return n
end

local function rendreAccueil()
	for nom, v in pairs(K.accueilOrigines) do
		local cv = GetConVar(nom)
		if cv and permise(nom) and cv:GetString() ~= v then RunConsoleCommand(nom, v) end
	end
	K.accueilOrigines = {}
end

local function retirer()
	timer.Remove("kaven_perf_veille")
	timer.Remove("kaven_perf_ombres")
	timer.Remove("kaven_perf_mc_calme")
	mc.pret, mc.choisi = false, false
	finEssai()
	remettreOmbres()
	local avant = util.JSONToTable(cookie.GetString(COOKIE_AVANT) or "") or {}
	for _, r in ipairs(REGLAGES) do
		local v = avant[r[1]]
		if v and GetConVar(r[1]) and permise(r[1]) then RunConsoleCommand(r[1], v) end
	end

	rendreAccueil()

	local O = KvnAccueil and KvnAccueil.Opti
	if O and isfunction(O.Couper) then O.Couper() end
	cookie.Set(COOKIE_FAIT, "non")
	K.perfActif = false
	K.perfPose = false
	eau(false)
	chat.AddText(Color(34, 201, 190), "[KAVEN] ", Color(244, 247, 243),
		"Mode performance retire : tes anciens reglages sont revenus. ",
		Color(170, 185, 190), "Pour le remettre : ", Color(255, 209, 102), "!perf on")
end






local function veiller()
	timer.Create("kaven_perf_ombres", 2, 0, ombres)
	timer.Create("kaven_perf_veille", 60, 0, function()
		if cookie.GetString(COOKIE_FAIT) == "non" then timer.Remove("kaven_perf_veille") return end
		appliquer(false, "veille")
	end)
end





local function remettre()
	cookie.Delete(COOKIE_MC_REFUS)
	cookie.Delete(COOKIE_MC_RENDU)

	local O = KvnAccueil and KvnAccueil.Opti
	if O and isfunction(O.Remettre) then O.Remettre() end
	mc.pret, mc.choisi = true, true
	timer.Remove("kaven_perf_mc_calme")
	appliquer(true, "perf_on")
	veiller()
end

hook.Add("InitPostEntity", "kaven_perf_joueur", function()

	timer.Simple(2, function()
		if util.NetworkStringToID("kvn_cadence") == 0 then return end
		net.Start("kvn_cadence")
		net.SendToServer()
	end)

	remettreOmbres()

	direPlantage()
	local fait = cookie.GetString(COOKIE_FAIT)




	if fait == "non" then return end
	if fait and fait ~= "" and fait ~= VERSION then rendreRetires() end


	timer.Simple(8, function()
		appliquer(false, "arrivee")
		auCalme()
	end)
	veiller()
end)



hook.Add("ShutDown", "kaven_perf_joueur", function()
	if mc.essai then finEssai(true) end
	rendreAccueil()
end)

concommand.Add("kaven_perf", function(_, _, args)
	if args[1] == "0" or args[1] == "off" then retirer() else remettre() end
end)





local lumiereDerniere = -30
local function lumiere()
	if CurTime() - lumiereDerniere < 30 then
		chat.AddText(Color(170, 185, 190), "Lumiere deja rechargee il y a moins de 30 s.")
		return
	end
	lumiereDerniere = CurTime()
	render.RedownloadAllLightmaps(false)
	chat.AddText(Color(170, 185, 190), "Lumiere de la carte rechargee.")
end
concommand.Add("kaven_lumiere", function() lumiere() end)

hook.Add("OnPlayerChat", "kaven_perf_joueur", function(ply, texte)
	if ply ~= LocalPlayer() then return end
	local t = string.lower(string.Trim(texte or ""))
	if t == "!perf off" then retirer() return true end
	if t == "!perf on" or t == "!perf" then remettre() return true end
	if t == "!lumiere" or t == "!lumière" then lumiere() return true end
end)











local sonDernier = -10
local function relancerSon(dire)
	if not permise("snd_restart") then return end
	if CurTime() - sonDernier < 10 then return end
	sonDernier = CurTime()
	RunConsoleCommand("snd_restart")
	if dire then chat.AddText(Color(170, 185, 190), "Son du jeu relancé.") end
end
hook.Add("InitPostEntity", "kaven_perf_son", function() timer.Simple(1, function() relancerSon(false) end) end)
hook.Add("OnPlayerChat", "kaven_perf_son", function(ply, texte)
	if ply ~= LocalPlayer() then return end
	local t = string.lower(string.Trim(texte or ""))
	if t == "!son" then relancerSon(true) return true end
end)










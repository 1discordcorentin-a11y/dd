-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/15-mains.lua









if util.IsValidModel("models/atuvi/nypd_swat_06.mdl") then
	player_manager.AddValidModel("GIGN (Devox)", "models/atuvi/nypd_swat_06.mdl")
	player_manager.AddValidHands("GIGN (Devox)", "models/atuvi/arms/nypd_swat_chandswh.mdl", 0, "00000000")
end



if util.IsValidModel("models/kaven/psig/psig.mdl") and util.IsValidModel("models/atuvi/arms/nypd_swat_chandswh.mdl") then
	player_manager.AddValidModel("PSIG (KAVEN)", "models/kaven/psig/psig.mdl")
	player_manager.AddValidHands("PSIG (KAVEN)", "models/atuvi/arms/nypd_swat_chandswh.mdl", 0, "00000000")
end


















local GANTS = { "models/weapons/c_arms_combine.mdl", 0, "00000000" }


local COSTUME = { "models/weapons/c_arms_dod.mdl", 0, "00000000" }
local TAILLEUR = { "models/weapons/c_arms_chell.mdl", 0, "10000000" }

local PAR_MODELE = {}
local function ajouter(liste, mains)
	for _, m in ipairs(liste) do PAR_MODELE[string.lower(m)] = mains end
end
local function suite(format, premier, dernier)
	local t = {}
	for i = premier, dernier do t[#t + 1] = string.format(format, i) end
	return t
end





ajouter(suite("models/suits/male_%02d_mayor.mdl", 1, 9), COSTUME)
ajouter(suite("models/player/tuxmale_%02dplayer.mdl", 1, 9), COSTUME)
ajouter(suite("models/humans/mafia/male_%02d.mdl", 1, 9), COSTUME)





for _, braqueur in ipairs({ "dallas", "chains", "hoxton", "wolf" }) do
	ajouter({ "models/player/pd2_" .. braqueur .. "_p.mdl" }, COSTUME)
end


ajouter({ "models/player/anon/anon.mdl" }, COSTUME)



ajouter({ "models/humangrunt/bo2/secserv_pm.mdl" }, GANTS)




ajouter({ "models/fiileri/characters/tesv_primenightingale.mdl" }, GANTS)


ajouter({ "models/player/fortnite_horror_v9/art.mdl" }, { "models/weapons/fortnite_horror/art_hands.mdl", 0, "0" })



ajouter({ "models/players/mj_vp_jonathan.mdl" }, { "models/players/vp_jonathan_arms.mdl", 0, "00000000" })
ajouter({ "models/player/axelnoir/resident_evil_5/nativepc_mt/image/archive/event/ev100_03/sheva_alomar_pm.mdl" },
	{ "models/player/axelnoir/resident_evil_5/nativepc_mt/image/archive/event/ev100_03/c_arms_sheva_alomar.mdl", 0, "00000000" })


ajouter({ "models/dorkports/black_powder_red_earth/characters/ember_assaulter/grunt_pm.mdl" },
	{ "models/dorkports/black_powder_red_earth/characters/ember_assaulter/grunt_vm.mdl", 0, "00000000" })




local function ledoux(bras)
	return util.IsValidModel(bras) and bras or "models/weapons/c_arms_ldxmk.mdl"
end
ajouter({ "models/player/ledoux/ledoux_famille.mdl" }, { "models/weapons/c_arms_ldxmk.mdl", 0, "0000000" })
ajouter({ "models/player/ledoux/ledoux_chef.mdl" }, { ledoux("models/weapons/c_arms_ldxmc.mdl"), 0, "0000000" })
ajouter({ "models/player/ledoux/ledoux_souschef.mdl" }, { ledoux("models/weapons/c_arms_ldxms.mdl"), 0, "0000000" })
ajouter({ "models/player/ledoux/ledoux_femme.mdl" }, { ledoux("models/weapons/c_arms_ldxfk.mdl"), 0, "0000000" })
ajouter({ "models/player/ledoux/ledoux_femme_chef.mdl" }, { ledoux("models/weapons/c_arms_ldxfc.mdl"), 0, "0000000" })
ajouter({ "models/player/ledoux/ledoux_femme_souschef.mdl" }, { ledoux("models/weapons/c_arms_ldxfs.mdl"), 0, "0000000" })


ajouter({ "models/wick_chapter2/wick_chapter2.mdl" }, { "models/wick_chapter2/wick_chapter2_c_arms.mdl", 0, "00000000" })


ajouter({ "models/arty/mgsdelta/ocelot unit/grunt_pm.mdl" }, { "models/arty/mgsdelta/ocelot unit/grunt_vm.mdl", 0, "00" })

ajouter({ "models/bala/chaosmerchant.mdl" }, { "models/bala/cm_arms.mdl", 0, "00000000" })


ajouter({ "models/code_gs/vendetta/vendettaplayer.mdl" }, { "models/weapons/c_arms_cstrike.mdl", 0, "00000000" })


ajouter({ "models/player/bobert/akmharley.mdl" }, { "models/weapons/akmharley/akmharley_arms.mdl", 0, "00000000" })









ajouter(suite("models/player/cripz/slow_%d.mdl", 1, 3), { "models/weapons/c_arms_bare/c_arms_bare.mdl", 1, "0" })
ajouter(suite("models/player/bloodz/slow_%d.mdl", 1, 3), { "models/weapons/c_arms_bare/c_arms_bare.mdl", 1, "0" })
ajouter({ "models/sentry/gtav/salvagang/salbosspm.mdl", "models/sentry/gtav/salvagang/salgoon1pm.mdl",
	"models/sentry/gtav/salvagang/salgoon2pm.mdl", "models/sentry/gtav/salvagang/salgoon3pm.mdl" },
	{ "models/weapons/c_arms_bare/c_arms_bare.mdl", 0, "0" })

local function poserMains()
	for modele, mains in pairs(PAR_MODELE) do
		local nom = player_manager.TranslateToPlayerModelName(modele)
		if nom == "kleiner" then



			local dossier = string.GetFileFromFilename(string.GetPathFromFilename(modele):sub(1, -2))
			nom = "kaven_" .. dossier .. "_" .. string.gsub(string.GetFileFromFilename(modele), "%.mdl$", "")
			player_manager.AddValidModel(nom, modele)
		end
		player_manager.AddValidHands(nom, mains[1], mains[2], mains[3])
	end
end
poserMains()





local function sansSelecteur() hook.Remove("PlayerSetHandsModel", "lf_fe_hands_select2") end
sansSelecteur()


hook.Add("InitPostEntity", "kaven_mains", function() poserMains() sansSelecteur() end)



KAVEN.Mains = KAVEN.Mains or {}
KAVEN.Mains.Gants = { model = GANTS[1], skin = GANTS[2], body = GANTS[3] }
KAVEN.Mains.Manche = { model = COSTUME[1], skin = COSTUME[2], body = COSTUME[3] }
function KAVEN.Mains.Repli(ply)
	local metier = RPExtraTeams and RPExtraTeams[ply:Team()]
	if metier and metier.category == "Police" then return KAVEN.Mains.Gants end
	return KAVEN.Mains.Manche
end


local N = KAVEN.Net
if N and N.Declarer and not N.Spec("kvn.mains.absentes") then
	N.Declarer("kvn.mains.absentes", {
		cadence = 1,
		champs = { { nom = "modele", type = "chaine", max = 160 } },
	})
end






















if SERVER then

	local PAR_DEFAUT = {
		["models/weapons/c_arms_citizen.mdl"] = true,
		["models/weapons/c_arms_refugee.mdl"] = true,
	}

	local function femme(modele)
		modele = string.lower(modele)
		return string.find(modele, "female", 1, true) or string.find(modele, "_f.mdl", 1, true)
			or string.find(modele, "/f_", 1, true)
	end


	local existe = {}
	local function trouve(modele)
		if existe[modele] == nil then existe[modele] = util.IsValidModel(modele) end
		return existe[modele]
	end

	function KAVEN.Mains.Pour(ply)
		local modele = ply:GetModel()
		local info = player_manager.TranslatePlayerHands(player_manager.TranslateToPlayerModelName(modele))
		local repli = KAVEN.Mains.Repli(ply)



		local bk = KAVEN.BrasKaven and KAVEN.BrasKaven.Pour and KAVEN.BrasKaven.Pour(ply)
		if bk and trouve(bk.model) and not (ply.KavenMainsAbsentes and ply.KavenMainsAbsentes[bk.model]) then return bk end

		if repli == KAVEN.Mains.Gants then return repli end
		if not info or not isstring(info.model) then return repli end
		local mains = string.lower(info.model)

		if not trouve(info.model) or (ply.KavenMainsAbsentes and ply.KavenMainsAbsentes[mains]) then return repli end
		if not PAR_DEFAUT[mains] then return info end
		if femme(modele) then return info end
		return repli
	end





	local BRAS_DES_PACKS = {
		"models/player/voikanaa/kazuma_kiryu_arms.mdl",
		"models/tchaek/agents_pon/agents_arms.mdl",
		"models/tchaek/agents_pon/white_arms.mdl",
	}
	local manquent = {}
	for _, m in ipairs(BRAS_DES_PACKS) do
		if not trouve(m) then manquent[#manquent + 1] = string.GetFileFromFilename(m) end
	end
	if #manquent > 0 then
		MsgN("[KAVEN] mains : " .. table.concat(manquent, ", ") .. " absents des packs, mains de repli du metier.")
	end

	function GM:PlayerSetHandsModel(ply, ent)
		local info = KAVEN.Mains.Pour(ply)
		if not info then return end
		ent:SetModel(info.model)
		ent:SetSkin(info.skin)
		ent:SetBodyGroups(info.body)
	end




	hook.Add("PlayerSpawn", "kaven_mains_tenue", function(ply)
		timer.Simple(0.6, function()
			if IsValid(ply) and ply:Alive() and IsValid(ply:GetHands()) then ply:SetupHands() end
		end)
	end)




	local function signale(ply, d)
		local h = ply:GetHands()
		if not IsValid(h) then return end
		local m = string.lower(d.modele or "")
		if m == "" or string.lower(h:GetModel() or "") ~= m then return end
		if m == KAVEN.Mains.Gants.model or m == KAVEN.Mains.Manche.model then return end
		ply.KavenMainsAbsentes = ply.KavenMainsAbsentes or {}
		if not ply.KavenMainsAbsentes[m] and table.Count(ply.KavenMainsAbsentes) >= 16 then return end
		ply.KavenMainsAbsentes[m] = true
		local info = KAVEN.Mains.Pour(ply)
		if string.lower(info.model) == m then info = KAVEN.Mains.Repli(ply) end
		h:SetModel(info.model)
		h:SetSkin(info.skin)
		h:SetBodyGroups(info.body)
	end


	local function brancher()
		local m = N and N.Messages and N.Messages["kvn.mains.absentes"]
		if m and not m.handler and N.Recevoir then N.Recevoir("kvn.mains.absentes", signale) end
	end
	if N and N.Recevoir then brancher() else hook.Add("PostGamemodeLoaded", "kaven_mains_reseau", function() brancher() end) end
end






if CLIENT then
	local present, dits = {}, {}
	local derniere, dernierModele
	timer.Create("kaven_mains_garde", 1, 0, function()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end
		local h = ply:GetHands()
		if not IsValid(h) then return end
		local m = h:GetModel()
		if h == derniere and m == dernierModele then return end
		derniere, dernierModele = h, m
		if not isstring(m) or not string.EndsWith(m, ".mdl") then return end
		local cle = string.lower(m)
		if present[cle] == nil then present[cle] = file.Exists(m, "GAME") end
		if present[cle] or (dits[cle] or 0) >= 3 then return end
		dits[cle] = (dits[cle] or 0) + 1
		if N and N.Envoyer then N.Envoyer("kvn.mains.absentes", { modele = cle }) end
	end)
end


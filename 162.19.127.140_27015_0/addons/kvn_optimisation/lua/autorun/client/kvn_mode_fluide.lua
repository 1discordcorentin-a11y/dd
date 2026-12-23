-- oink.industries
-- lua source: addons/kvn_optimisation/lua/autorun/client/kvn_mode_fluide.lua















if SERVER then
	AddCSLuaFile()
	return
end

KAVEN_CORRECTIFS = KAVEN_CORRECTIFS or {}
local K = KAVEN_CORRECTIFS

local COOKIE_ETAT, COOKIE_AVANT, COOKIE_PROPOSE = "kaven_fluide", "kaven_fluide_avant", "kaven_fluide_propose"
local SEUIL_FPS, DUREE_S = 40, 180
local SEMAINE = 7 * 24 * 3600

local REGLAGES = {
	{ "r_shadows", "0" },
	{ "cl_detaildist", "900", plafond = true },
	{ "mat_bloomscale", "0" },
	{ "r_lod", "1", plancher = true },
}

local function permise(nom)
	return GetConVar(nom) ~= nil and not (IsConCommandBlocked and IsConCommandBlocked(nom))
end

local function vert() return Color(34, 201, 190) end
local BLANC, GRIS, JAUNE = Color(244, 247, 243), Color(170, 185, 190), Color(255, 209, 102)

K.fluide = K.fluide or { actif = cookie.GetString(COOKIE_ETAT) == "oui" }
local F = K.fluide

local function appliquer()
	local avant = util.JSONToTable(cookie.GetString(COOKIE_AVANT) or "") or {}

	local ombresFoule = cookie.GetString("kaven_ombres_avant")
	if avant.r_shadows == nil and ombresFoule and ombresFoule ~= "" then avant.r_shadows = ombresFoule end
	for _, r in ipairs(REGLAGES) do
		if permise(r[1]) then
			local cv = GetConVar(r[1])
			if avant[r[1]] == nil then avant[r[1]] = cv:GetString() end
			local viser = r[2]
			if r.plafond and cv:GetFloat() <= tonumber(r[2]) then viser = cv:GetString() end
			if r.plancher and cv:GetFloat() >= tonumber(r[2]) then viser = cv:GetString() end
			if cv:GetString() ~= viser then RunConsoleCommand(r[1], viser) end
		end
	end
	cookie.Set(COOKIE_AVANT, util.TableToJSON(avant))
	cookie.Set(COOKIE_ETAT, "oui")
	F.actif = true
end

local function retirer()
	local avant = util.JSONToTable(cookie.GetString(COOKIE_AVANT) or "") or {}
	for _, r in ipairs(REGLAGES) do
		local v = avant[r[1]]
		if v and permise(r[1]) then RunConsoleCommand(r[1], v) end
	end
	cookie.Delete(COOKIE_AVANT)
	cookie.Set(COOKIE_ETAT, "non")
	F.actif = false
end




local images, echantillons = 0, {}
hook.Add("PreRender", "kaven_fluide", function() images = images + 1 end)

local function proposer(fps)
	local n = tonumber(cookie.GetString(COOKIE_PROPOSE .. "_n") or "0") or 0
	cookie.Set(COOKIE_PROPOSE, tostring(os.time()))
	cookie.Set(COOKIE_PROPOSE .. "_n", tostring(n + 1))
	F.propose = fps
	local texte = "Ton jeu tourne a " .. fps .. " images/s. Ecris !fluide : jusqu'a deux fois plus d'images, graphismes un peu simplifies."
	if KvnNotif and KvnNotif.Ajouter then
		KvnNotif.Ajouter({ genre = "info", label = "Mode fluide", texte = texte, duree = 12 })
	end
	chat.AddText(vert(), "[KAVEN] ", BLANC, "Ton jeu tourne a " .. fps .. " images/s. ", GRIS, "Ecris ", JAUNE, "!fluide",
		GRIS, " pour le mode fluide : jusqu'a deux fois plus d'images, graphismes un peu simplifies.")
end

local function peutProposer()
	if F.actif or cookie.GetString(COOKIE_ETAT) == "non" then return false end
	if (tonumber(cookie.GetString(COOKIE_PROPOSE .. "_n") or "0") or 0) >= 3 then return false end
	local der = tonumber(cookie.GetString(COOKIE_PROPOSE) or "0") or 0
	return os.time() - der > SEMAINE
end

timer.Create("kaven_fluide", 1, 0, function()
	local n = images
	images = 0
	local lp = LocalPlayer()
	if not IsValid(lp) or not lp:Alive() or not system.HasFocus() or vgui.CursorVisible() or gui.IsGameUIVisible()
		or lp:GetPos().z < -150 then return end
	echantillons[#echantillons + 1] = n
	if #echantillons > DUREE_S then table.remove(echantillons, 1) end
	if #echantillons < DUREE_S or not peutProposer() then return end
	local t = table.Copy(echantillons)
	table.sort(t)
	local med = t[math.ceil(#t / 2)]
	if med < SEUIL_FPS then
		proposer(med)
		echantillons = {}
	end
end)



local function activer()
	if F.actif then
		chat.AddText(vert(), "[KAVEN] ", GRIS, "Le mode fluide est deja actif. Pour l'enlever : ", JAUNE, "!fluide off")
		return
	end
	appliquer()
	chat.AddText(vert(), "[KAVEN] ", BLANC, "Mode fluide active. ", GRIS, "Pour l'enlever : ", JAUNE, "!fluide off")
	chat.AddText(vert(), "[KAVEN] ", GRIS, "Encore plus fluide : dans Options > Video > Avance, mets le ", BLANC, "HDR",
		GRIS, " et l'", BLANC, "anticrenelage", GRIS, " sur Aucun.")
end
local function desactiver()
	retirer()
	chat.AddText(vert(), "[KAVEN] ", BLANC, "Mode fluide retire : tes reglages d'avant sont revenus.")
end

concommand.Add("kaven_fluide", function(_, _, args)
	if args[1] == "0" or args[1] == "off" then desactiver() else activer() end
end)

hook.Add("OnPlayerChat", "kaven_fluide", function(ply, texte)
	if ply ~= LocalPlayer() then return end
	local t = string.lower(string.Trim(texte or ""))
	if t == "!fluide" or t == "!fluide on" then activer() return true end
	if t == "!fluide off" then desactiver() return true end
end)



hook.Add("InitPostEntity", "kaven_fluide", function()
	if cookie.GetString(COOKIE_ETAT) == "oui" then timer.Simple(10, appliquer) end
end)


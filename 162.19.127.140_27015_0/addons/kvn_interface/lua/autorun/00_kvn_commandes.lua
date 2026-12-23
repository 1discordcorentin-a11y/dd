-- oink.industries
-- lua source: addons/kvn_interface/lua/autorun/00_kvn_commandes.lua





















if SERVER then AddCSLuaFile() return end

KAVEN = KAVEN or {}
KAVEN.Commandes = KAVEN.Commandes or {}
local KC = KAVEN.Commandes






KC.Reserve = {

	kaven_logs = "staff", kaven_journal = "staff",




	kaven_ac = "direction",

	kaven_tirage = "fondateurs", kaven_annonce = "admin", kaven_presse_staff = "staff",

	kaven_tickets = "staff",

	atmos_cl_savesv = "event", atmos_cl_resetsv = "event",


	kaven_f4 = "dev", kaven_f4_version = "dev", kaven_f4_reload = "dev", kvn_profil_mesure = "dev",
	kaven_hud = "dev", kaven_hud_version = "dev", kaven_columns_version = "dev",
	kaven_level_version = "dev", kaven_level_test = "dev", kaven_level_demo = "dev", kaven_level_demo_stop = "dev",
	kaven_menuc = "dev", kaven_menuc_version = "dev",
	kaven_tab = "dev", kaven_tab_version = "dev", kaven_tab_perf = "dev",
	kaven_perf_start = "dev", kaven_perf_stop = "dev", kaven_perf_status = "dev",
	kvn_correctifs_client = "dev", kaven_prechauffe = "dev", kaven_polices = "dev", kaven_polices_attente = "dev",
	kaven_essai_notif = "dev", kaven_voix_etat = "dev", kaven_zones = "dev", kaven_zones_voir = "dev",
	kvn_guide_voir = "dev", kvn_guide_tout = "dev", kvn_guide_etat = "dev", kvn_guide_raz = "dev", kvn_guide_nouveau = "dev",
	kaven_ecrans_etat = "dev", kaven_ecrans_redessiner = "dev",
	kaven_decouverte_apercu = "dev", kaven_meth_apercu = "dev",
	kvn_annonces_demo = "dev", kaven_annonce_demo = "dev", kvn_notifs_demo = "dev",
	kvn_chasseur_demo_menu = "dev", kvn_chasseur_demo_hud = "dev", kvn_combat_demo_f3 = "dev", kvn_combat_direct_info = "dev",
	kvn_police_demo_hud = "dev", kvn_police_demo_moment = "dev", kvn_police_demo_fermer = "dev",
	kvn_rec_menu_demo = "dev", kvn_rec_rappel_demo = "dev", kvn_rec_serie_demo = "dev",
	kvn_graphismes_comparer = "dev", kvn_mallette_regler = "dev", kvn_pompiers_galon_regler = "dev", kvn_tel_diag = "dev",
}




KC.Joueur = {
	kaven_perf = true, kaven_tab_retry = true, kaven_caisses = true, kaven_presse = true, kaven_perm = true,
	kaven_wl_menu = true, kvn_guide_aide = true, kvn_police_radio_touche = true, kvn_police_radio_couper_touche = true,
	kaven_tablette = true, kvn_telephone = true, kvn_tel_page = true, kvn_carte_refaire = true,
	kaven_contenu_reparer = true, kaven_64bits = true, atmos_cl_reset = true,
}



local PREFIXES = { "kaven_", "kvn_", "kcap_" }
local MOTIFS = { "demo", "apercu", "version", "diag", "test", "reload", "regler", "mesure", "_etat" }

function KC.Niveau(nom)
	nom = string.lower(tostring(nom or ""))
	if KC.Joueur[nom] then return nil end
	if KC.Reserve[nom] then return KC.Reserve[nom] end
	if string.sub(nom, 1, 16) == "kvn_police_demo_" then return "dev" end
	local notre = false
	for _, p in ipairs(PREFIXES) do
		if string.sub(nom, 1, #p) == p then notre = true break end
	end
	if not notre then return nil end
	for _, m in ipairs(MOTIFS) do
		if string.find(nom, m, 1, true) then return "dev" end
	end
	return nil
end

local LISTES = {
	fondateurs = { superadmin = true, fondateur = true },
	direction = { superadmin = true, fondateur = true, gerant = true, responsable = true },
	admin = { superadmin = true, fondateur = true, gerant = true, responsable = true, sadmin = true, admin = true },
	staff = { superadmin = true, fondateur = true, gerant = true, responsable = true, sadmin = true, admin = true,
		moderateur = true, modotest = true, helper = true, dev = true, animateur = true,
		modoplus = true,
		devassist = true },
	dev = { superadmin = true, fondateur = true, dev = true },
}



local function rang(p)
	local ST = KAVEN.Staff
	if ST and ST.Rang then return ST.Rang(p) end
	return string.lower(p.GetUserGroup and p:GetUserGroup() or "user")
end

function KC.Peut(niveau)
	local p = LocalPlayer()
	if not IsValid(p) then return false end
	if niveau == "staff" then
		local ST = KAVEN.Staff
		if ST and ST.EstStaff then return ST.EstStaff(p) == true end
	elseif niveau == "event" then
		local E = KAVEN.Event
		if E and E.Peut then return E.Peut(p) == true end
		return false
	end
	local l = LISTES[niveau]
	return l ~= nil and l[rang(p)] == true
end



KC.Attente = KC.Attente or {}
KC.Inscrites = KC.Inscrites or {}
if not KC.Origine then KC.Origine = concommand.Add end


local function poser(n, force)
	local c = KC.Attente[n]
	if not c then return end
	local ok = KC.Peut(c.niveau)
	if ok and (force or not KC.Inscrites[n]) then
		KC.Origine(c.nom, c.fn, c.complete, c.aide, c.flags)
		KC.Inscrites[n] = true
	elseif not ok and KC.Inscrites[n] then
		concommand.Remove(c.nom)
		KC.Inscrites[n] = nil
	end
end


if not KC.Enveloppe or concommand.Add ~= KC.Enveloppe then
	KC.Enveloppe = function(nom, fn, complete, aide, flags)
		local niveau = isstring(nom) and KC.Niveau(nom) or nil
		if not niveau then return KC.Origine(nom, fn, complete, aide, flags) end
		local n = string.lower(nom)
		KC.Attente[n] = { nom = nom, fn = fn, complete = complete, aide = aide, flags = flags, niveau = niveau }
		poser(n, true)
	end
	concommand.Add = KC.Enveloppe
end




local derniere = nil
function KC.Verifier()
	local p = LocalPlayer()
	if not IsValid(p) then return end
	local cle = rang(p) .. (KC.Peut("staff") and "+s" or "") .. (KC.Peut("event") and "+e" or "")
	if cle == derniere then return end
	derniere = cle
	for n in pairs(KC.Attente) do poser(n) end
end

hook.Add("InitPostEntity", "kvn_commandes", function() KC.Verifier() end)
timer.Create("kvn_commandes", 5, 0, function() KC.Verifier() end)


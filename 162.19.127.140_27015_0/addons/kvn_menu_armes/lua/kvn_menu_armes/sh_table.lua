-- oink.industries
-- lua source: addons/kvn_menu_armes/lua/kvn_menu_armes/sh_table.lua











KVN_MA = KVN_MA or {}
local M = KVN_MA
M.Version = 3



M.ArmesGerees = { arc9_go_ak47 = true, arc9_go_deagle = true }
M.Toutes = true





M.Elites = {
	{ id = "csgo_optic_barska",    nom = "Barska",    article = "viseur_barska",    prix = 1150 },
	{ id = "csgo_optic_cmore",     nom = "C-More",    article = "viseur_cmore",     prix = 1190 },
	{ id = "csgo_optic_2x_kobra",  nom = "Kobra x2",  article = "viseur_kobra_x2",  prix = 1210 },
	{ id = "csgo_optic_kobra",     nom = "Kobra",     article = "viseur_kobra",     prix = 1240 },
	{ id = "csgo_optic_2x_okp",    nom = "OKP-7 x2",  article = "viseur_okp7_x2",   prix = 1250 },
	{ id = "csgo_optic_okp",       nom = "OKP-7",     article = "viseur_okp7",      prix = 1280 },
	{ id = "csgo_optic_2x_eotech", nom = "EOTech x2", article = "viseur_eotech_x2", prix = 1380 },
	{ id = "csgo_optic_eotech",    nom = "EOTech",    article = "viseur_eotech",    prix = 1420 },
}
M.EliteParId = {}
for _, e in ipairs(M.Elites) do M.EliteParId[e.id] = e end

















M.Genres = {
	{ id = "skin",        nom = "Skin" },
	{ id = "viseur",      nom = "Viseur" },
	{ id = "bouche",      nom = "Bouche" },
	{ id = "canon",       nom = "Canon" },
	{ id = "souscanon",   nom = "Poignée" },
	{ id = "laser",       nom = "Laser" },
	{ id = "chargeur",    nom = "Chargeur" },
	{ id = "crosse",      nom = "Crosse" },
	{ id = "munitions",   nom = "Munitions", autres = true },
	{ id = "bonus",       nom = "Bonus", autres = true },
	{ id = "poignee",     nom = "Poignée arrière", autres = true },
	{ id = "autocollant", nom = "Autocollant", autres = true, image = true },
	{ id = "camo",        nom = "Camo", autres = true, image = true },
	{ id = "breloque",    nom = "Breloque", autres = true },
	{ id = "vue",         nom = "Vue", autres = true },
	{ id = "autre",       nom = nil, autres = true },
}
M.GenreParId, M.GenreRang = {}, {}
for i, g in ipairs(M.Genres) do M.GenreParId[g.id] = g M.GenreRang[g.id] = i end

local function commence(t, d) return string.sub(t, 1, #d) == d end
local function finit(t, f) return #t >= #f and string.sub(t, -#f) == f end
local function contient(t, m) return string.find(t, m, 1, true) ~= nil end


function M.GenreDeCategorie(c)
	if not isstring(c) then return nil end
	if commence(c, "go_skins") then return "skin" end
	if contient(c, "killcounter") or contient(c, "gunscreen") then return false end
	if contient(c, "rail_optic") then return false end
	if contient(c, "sticker") then return "autocollant" end
	if contient(c, "camo") then return "camo" end
	if contient(c, "charm") then return "breloque" end
	if contient(c, "_view") then return "vue" end
	if contient(c, "optic") or contient(c, "sights") then return "viseur" end
	if commence(c, "muzzle") or c == "silencers" or contient(c, "supp") then return "bouche" end
	if contient(c, "barrel") or contient(c, "slide") or contient(c, "reciever") or contient(c, "receiver") then return "canon" end
	if c == "csgo_rail_tac" or commence(c, "csgo_tac") then return "laser" end
	if c == "grip" or commence(c, "grip_") or c == "csgo_rail_ub" then return "souscanon" end
	if contient(c, "stock") or c == "csgo_tube" then return "crosse" end
	if contient(c, "mag") then return "chargeur" end
	if finit(c, "_grip") then return "poignee" end
	if commence(c, "go_ammo") then return "munitions" end
	if commence(c, "go_perk") then return "bonus" end
	return nil
end



function M.GenreDe(cats)
	local cache = false
	for _, c in ipairs(cats) do
		local g = M.GenreDeCategorie(c)
		if g then return g end
		if g == false then cache = true end
	end
	if cache or #cats == 0 then return false end
	return "autre"
end



function M.NomDeCase(genre, cats, nomArc9)
	local g = M.GenreParId[genre]
	return (g and g.nom) or nomArc9 or "?"
end


function M.GenreMontre(genre)
	local g = M.GenreParId[genre]
	return g ~= nil and not g.cache
end





M.Noms = {
	go_muzzle_akm = "Frein AK", go_muzzle_ar15 = "Frein AR", go_muzzle_uzi = "Frein PM", go_muzzle_p226 = "Frein pistolet",
	csgo_deagle_s = "Silencieux DE",
	csgo_mp7_iron2 = "Mire rabattue",
	go_grip_laser = "Tir instinctif",
	go_mag_extended_ak47 = "40 balles",
	csgo_ammo_tracer_col = "Traçantes", csgo_ammo_subsonic = "Subsoniques",
	csgo_ak47_barrel_long = "Long (RPK)", csgo_ak47_barrel_tactical = "Tactique", csgo_ak47_barrel_short = "Court",
	csgo_deagle_c = "Compensateur", csgo_deagle_c_2 = "Compensateur long", csgo_deagle_barrel = "Canon long",
	go_tac_laser_genpistol = "Laser Gen", go_tac_laser_genras_laser = "Laser GenRas", go_tac_laser_genras_flashight = "Lampe GenRas",
	go_tac_laser_m3x = "Lampe M3X",
	csgo_perk_melee_lounge = "Estocade", csgo_perk_quickdraw = "Dégainage", csgo_perk_fastreload = "Rechargement",
	csgo_perk_light = "Châssis léger", csgo_perk_diver = "Plongée",
	csgo_optic_rmr_rifle = "RMR haut", csgo_optic_rmr2_rifle = "RMR haut 2", csgo_optic_trijicon = "RMR bas",
	csgo_optic_rmr3_rifle = "SRO haut", csgo_optic_trijicon_alt = "SRO bas",
	csgo_optic_t1 = "T1 haut", csgo_optic_t1_lp = "T1 bas",
}






M.SeuilFiltres = 12


function M.Grossissement(t)
	return tonumber(t.RTScopeMagnification) or tonumber(t.RTScopeMagnificationMin) or 1
end

M.Filtres = {
	viseur = {
		{ id = "tous", nom = "Tous" },
		{ id = "x1", nom = "Points rouges", test = function(t) return M.Grossissement(t) < 1.5 end },
		{ id = "zoom", nom = "Zoom", test = function(t) local g = M.Grossissement(t) return g >= 1.5 and g < 5 end },
		{ id = "lunette", nom = "Lunettes", test = function(t) return M.Grossissement(t) >= 5 end },
		{ id = "elite", nom = "Élite", test = function(t, att) return M.EliteParId[att] ~= nil end },
	},
	bouche = {
		{ id = "tous", nom = "Tous" },
		{ id = "sil", nom = "Silencieux", test = function(t) return t.Silencer == true end },
		{ id = "frein", nom = "Freins", test = function(t) return t.Silencer ~= true end },
	},
}



function M.Mention(genre, t)
	if genre ~= "viseur" then return nil end
	local a, b = tonumber(t.RTScopeMagnificationMin), tonumber(t.RTScopeMagnificationMax)
	local function n(x) return (string.gsub(string.format("%g", x), "%.", ",")) end
	if a and b and b > a then return "x" .. n(a) .. "-" .. n(b) end
	local g = M.Grossissement(t)
	if g >= 1.5 then return "x" .. n(g) end
	return nil
end


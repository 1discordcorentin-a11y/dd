-- oink.industries
-- lua source: addons/lbdh_gred_patch/lua/autorun/entites_retirees.lua
-- Pieces d'artillerie et entites remplacees par les pieces Panpito (MAJ de fin octobre).
--
-- Le lua de ces classes vit encore dans des packs Workshop (Military Stuff 1 3751994347, Gredwitch's
-- Emplacement Pack 3774949645) tant qu'ils ne sont pas republies sans elles. En attendant, on les rend
-- invisibles et impossibles a faire apparaitre :
--   * Spawnable / AdminSpawnable a false : elles sortent du menu de spawn (client) ;
--   * PlayerSpawnSENT refuse leur apparition par le menu ;
--   * une entite de ces classes creee autrement (duplicateur, ancienne sauvegarde, outil) est retiree
--     au tick suivant, avec un message en console serveur.
-- L'outil d'emplacement et la console d'artillerie ne les listent deja plus (custom_emplacementtool,
-- limule_ww2_artillery_computer). Une fois les packs republies, cette liste ne sert plus a rien.
--
-- Vagues 1 a 3 (24-25/10, branche feat/tri-gredwitch) : pieces modernes, hors camps US/DE, DCA Gredwitch.
-- Vague 4 (sa demande du 25/10, Q5 ; rappel du 29/10 « les nouvelles remplacent les anciennes ») : pieces
-- Gredwitch classiques et anciennes pieces LBDH, remplacees par les Panpito (liste classes_retirees.txt de
-- forge-simfphys/sources_jeux/goh).
-- La KwK Gredwitch et les mitrailleuses US/DE (MG34, MG42, BAR, M1919, M2) restent.

if SERVER then AddCSLuaFile() end

local RETIREES = {}
for _, c in ipairs({
	-- vague 1 : pieces modernes
	"gred_emp_2a65", "gred_emp_m777", "gred_emp_artemis30", "gred_emp_phalanx", "gred_emp_m61", "gred_emp_zsu23",
	"gred_emp_zpu4_1949", "gred_emp_m134", "gred_emp_gau19", "gred_emp_kord", "gred_emp_rpk", "gred_emp_m60",
	"gred_emp_m240b", "gred_emp_fnmag", "gred_emp_mg3",
	-- vague 2 : hors camps US/DE
	"gred_emp_zis2", "gred_emp_zis3", "gred_emp_pm41", "gred_emp_dshk", "gred_emp_zpu4_1931", "gred_emp_3inchmortar",
	"gred_emp_bren", "gred_emp_vickers", "gred_emp_breda35", "gred_emp_mg15", "gred_emp_mg15_alt", "gred_emp_mg81z",
	-- vague 3 : DCA Gredwitch et PaK 43 Gredwitch
	"gred_emp_flak36", "gred_emp_flak37", "gred_emp_flak38", "gred_emp_flak40z", "gred_emp_flakvierling38",
	"gred_emp_bofors", "gred_emp_pak43",
	-- vague 4 : remplacees par les pieces Panpito
	"gred_emp_pak38", "gred_emp_pak40", "gred_emp_lefh18", "gred_emp_grw34", "gred_emp_6pdr", "gred_emp_m5",
	"gred_emp_m2a1", "gred_emp_m1mortar", "gred_emp_nebelwerfer", "gred_emp_gpf155",
	"gred_emp_lbdh_pak43_88", "gred_emp_lbdh_sfh18_150", "gred_emp_lbdh_m114_155", "gred_emp_lbdh_m1_57",
	"gred_emp_lbdh_k18_170", "gred_emp_lbdh_pak40_75", "gred_emp_lbdh_goh_pak40_75_test",
	-- PaK 40 remorquable LVS : remplacee par la PaK 40 Panpito (29/10, sa demande)
	"lvs_trailer_pak40",
	-- 04/11 (sa remarque : « tu avais enleve le bon Long Tom, celui qui reste est bugge ») : le Long Tom forge (M59
	-- WARNO, gred_emp_lbdh_long_tom_155) revient, le Long Tom Panpito part
	"gred_emp_panpito_longtom_155",
}) do RETIREES[c] = true end

LBDH_EntitesRetirees = RETIREES

-- Demarrage a froid : les entites s'enregistrent apres les autorun, on refuse tout simplement leur
-- enregistrement (meme methode que le retrait du Fw 190, lbdh_avions_luftwaffe.lua). Elles ne comptent
-- alors plus nulle part : menu de spawn, categories de l'outil d'emplacement, console d'artillerie.
-- Aucune entite gardee ne derive d'elles (verifie le 29/10). Le reste du fichier couvre le rechargement
-- a chaud, ou elles sont deja enregistrees.
hook.Add("PreRegisterSENT", "lbdh_entites_retirees", function(_, classe)
	if RETIREES[classe] then return false end
end)

local function Masquer()
	local n = 0
	for c in pairs(RETIREES) do
		local stock = scripted_ents.GetStored(c)
		if stock and stock.t then
			stock.t.Spawnable = false
			stock.t.AdminSpawnable = false
			n = n + 1
		end
	end
	return n
end

-- Apres le chargement des entites (Initialize), puis a l'arrivee sur la map. Rechargement a chaud :
-- Initialize ne repasse pas, on applique aussi tout de suite.
hook.Add("Initialize", "lbdh_entites_retirees", function()
	local n = Masquer()
	if SERVER then print("[lbdh_gred_patch] entites retirees masquees : " .. n) end
end)
-- Enveloppe : Masquer renvoie un nombre, ce qui couperait InitPostEntity pour tous les addons suivants
-- (essais du 29/10 : capture, F4, playermodels des jobs, FPP... ne s'initialisaient plus)
hook.Add("InitPostEntity", "lbdh_entites_retirees", function() Masquer() end)
Masquer()

if SERVER then
	hook.Add("PlayerSpawnSENT", "lbdh_entites_retirees", function(ply, classe)
		if RETIREES[classe] then return false end
	end)

	hook.Add("OnEntityCreated", "lbdh_entites_retirees", function(ent)
		if not RETIREES[ent:GetClass()] then return end
		timer.Simple(0, function()
			if not IsValid(ent) then return end
			print("[lbdh_gred_patch] entite retiree supprimee : " .. ent:GetClass())
			ent:Remove()
		end)
	end)
end


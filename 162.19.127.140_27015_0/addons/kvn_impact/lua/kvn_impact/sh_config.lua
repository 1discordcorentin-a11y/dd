-- oink.industries
-- lua source: addons/kvn_impact/lua/kvn_impact/sh_config.lua









KvnImpact = KvnImpact or {}
local C = {}
KvnImpact.Config = C





C.Couleurs = {
	craie        = Color(244, 247, 243),
	["or"]       = Color(255, 209, 102),
	acier        = Color(150, 200, 235),
	rouge        = Color(255, 58, 46),
	feu          = Color(232, 50, 42),
	encreProfond = Color(10, 31, 38),
	turquoise    = Color(34, 201, 190),
	turquoiseClair = Color(127, 232, 220),
	gris         = Color(28, 52, 60),
	grisClair    = Color(40, 70, 80),
}






C.VolumeTotal = 0.6





local K = "kaven/impact/"
C.Sons = {
	corps      = { fichiers = { K .. "touche_corps_1.wav", K .. "touche_corps_2.wav", K .. "touche_corps_3.wav" }, volume = 1.0,
		couches = 2, repli = "buttons/lightswitch2.wav", tonRepli = 135, ecart = 0.03 },
	tete       = { fichiers = { K .. "touche_tete.wav" }, volume = 1.0, couches = 2, repli = "player/headshot1.wav", ecart = 0.05 },
	teteB      = { fichiers = { K .. "touche_tete_b.wav" }, volume = 1.0, couches = 2, repli = "buttons/blip1.wav", tonRepli = 160,
		ecart = 0.05 },
	gilet      = { fichiers = { K .. "touche_gilet.wav" }, volume = 1.0, couches = 2,
		repli = "physics/plastic/plastic_box_impact_bullet1.wav", ecart = 0.03 },
	giletCasse = { fichiers = { K .. "gilet_casse.wav" }, volume = 0.75, repli = "physics/glass/glass_impact_bullet4.wav", ecart = 0.2 },
	coeur      = { fichiers = { K .. "coeur.wav" }, volume = 0.5, repli = "player/heartbeat1.wav" },
	munitions  = { fichiers = { K .. "munitions.wav" }, volume = 0.32, repli = "weapons/pistol/pistol_empty.wav", tonRepli = 150 },
	menu       = { fichiers = {}, volume = 0.5, repli = "garrysmod/ui_click.wav" },
}



C.Mix = { baisse = 0.45, duree = 0.2 }




C.Marqueur = {
	duree = 0.2,
	dureeTete = 0.3,
	dureeKill = 0.5,
}


C.Chiffres = {
	vie = 0.42,
	montee = 0.22,
	max = 14,
	saut = 22,
	places = { { 26, -14 }, { -26, -14 }, { 0, -36 }, { 34, -34 }, { -34, -34 }, { 30, 8 }, { -30, 8 }, { 16, -52 } },
}





C.Recu = { duree = 0.5, epaisseur = 190 }


C.Coeur = { seuil = 20 }






C.Reticule = {
	branche = 7,
	ecart = 4,
	epaisseur = 2,
	point = 2,
	contour = 1,
	contourAlpha = 190,
	cercle = 10,
	formes = { { "croixpoint", "Croix + point" }, { "croix", "Croix" }, { "point", "Point" }, { "cercle", "Cercle" } },
	tailles = { { 0.8, "Petit" }, { 1, "Moyen" }, { 1.3, "Grand" } },
	couleurs = {
		{ "Blanc", Color(255, 255, 255) },
		{ "Turquoise", Color(34, 201, 190) },
		{ "Orange", Color(255, 154, 82) },
		{ "Vert", Color(120, 255, 130) },
		{ "Jaune", Color(255, 232, 90) },
		{ "Rose", Color(255, 120, 210) },
	},

	outils = { weapon_physgun = true, gmod_tool = true, gmod_camera = true, weapon_physcannon = true, keys = true,
		pocket = true, weaponchecker = true, weapon_keypadchecker = true, door_ram = true, lockpick = true,
		unarrest_stick = true, arrest_stick = true, stunstick = true, med_kit = true, weapon_medkit = true,


		dab = true, facepunch = true, flip = true, frontflip = true, middlefinger = true, salute = true, surrender = true,
		zfs_knife = true },

	outilsMotifs = { "^weapon_cuff_", "^weapon_leash_", "^weapon_handcuffed", "^kvn_serflex" },

	hl2 = { weapon_pistol = true, weapon_357 = true, weapon_smg1 = true, weapon_ar2 = true, weapon_shotgun = true,
		weapon_crossbow = true, weapon_rpg = true, weapon_crowbar = true, weapon_frag = true, weapon_stunstick = true,
		weapon_slam = true, weapon_annabelle = true, weapon_alyxgun = true },
}



C.Lames = { "^csgo_", "knife", "karambit", "bayonet", "katana", "sword", "machete", "dagger", "crowbar", "fists", "_melee" }


function KvnImpact.Lame(arme, classe)
	if IsValid(arme) and (arme.IsMelee or arme.PrimaryBash or arme.IsKnife) then return true end
	classe = string.lower(classe or (IsValid(arme) and arme:GetClass()) or "")
	local base = IsValid(arme) and isstring(arme.Base) and string.lower(arme.Base) or ""
	for _, m in ipairs(C.Lames) do
		if string.find(classe, m) or string.find(base, m) then return true end
	end
	return false
end


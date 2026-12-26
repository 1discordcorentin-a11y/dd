-- oink.industries
-- lua source: addons/lbdh_lvs_patch/lua/autorun/lvs_dca_resistance.lua
-- Resistance des DCA fixes : points de vie, et vulnerabilite aux armes Gredwitch.
-- Fichier separe du Workshop : jamais ecrase par les mises a jour des addons LVS.
--
-- POURQUOI LES AVIONS NE LEUR FAISAIENT RIEN
-- -----------------------------------------
-- Les deux frameworks ne se parlaient pas. Cote LVS, un vehicule filtre les coups
-- par la FORCE du degat (lvs_base/sv_damagesystem.lua, ENT:CalcDamage) :
--
--     if dmginfo:GetDamageForce():Length() < self.DSArmorIgnoreForce
--        and not IsFireDamage then return end
--
-- Les deux DCA declarent DSArmorIgnoreForce = 3000. Or les armes Gredwitch --
-- celles des avions LFS, des chars et des emplacements -- construisent leur
-- DamageInfo sans JAMAIS appeler SetDamageForce (gredwitch base,
-- gred_autorun_sv.lua : BulletExplode et CreateExplosion posent attacker, degats,
-- position et type, rien d'autre). La force vaut donc Vector(0,0,0), longueur 0,
-- et 0 < 3000 : chaque obus repartait sans avoir retire un seul point de vie.
--
-- D'ou DSArmorIgnoreForce = 0. Ce n'est pas un reglage d'equilibrage mais la
-- SEULE valeur qui marche : toute valeur > 0 bloque l'integralite de l'arsenal
-- Gredwitch, puisqu'il arrive systematiquement a force nulle.
--
-- CE QUE CA OUVRE, ET CE QUE CA NE VIDE PAS
-- -----------------------------------------
-- Le filtre par force tombe, mais la reduction par type de degat reste : LVS
-- divise DMG_BULLET et DMG_CLUB par dix (DSArmorDamageReduction = 0.1). Les
-- balles de fusil ne font donc que griffer la piece -- environ 4 points par
-- impact, ~200 balles pour 800 PV -- la ou les obus explosifs passent en plein.
--
-- Gredwitch choisit le type au calibre (gred_autorun_sv.lua, CreateExplosion :
-- CAL_TABLE[cal] > 2 and 64 or 2) : les mitrailleuses d'aile restent en
-- DMG_BULLET et grattent, les canons de 20 mm et plus, les roquettes et les
-- bombes partent en DMG_BLAST et comptent en plein. Une passe au canon tue la
-- piece, une passe a la mitrailleuse ne suffit pas. C'est le comportement
-- recherche.
--
-- Ordres de grandeur, degats lus dans gred_autorun_shared.lua : le 30 mm du
-- BF-109 tape a 350 (trois obus pour 800 PV), le 20 mm du P-51 a 80 (dix obus),
-- et leurs mitrailleuses a 17 et 28, ramenees au dixieme (~1.7 et 2.8).

local MAX_HEALTH = 800

-- Les cinq pieces : les trois constructibles et leurs variantes du pack, que le
-- staff peut faire apparaitre. Sans les variantes, un 88 spawne a la main
-- garderait ses 5250 PV a cote d'un 88 construit a 800.
local TARGETS = {
	["lvs_trailer_flak_18_88mm"]        = true,
	["lvs_trailer_flak_18_88mm_basic"]  = true,
	["lvs_trailer_bofors_l60"]          = true,
	["lvs_trailer_bofors_l60_baseless"] = true,
	["lvs_trailer_flak"]                = true,
}

-- Partage : le serveur applique les degats, mais le client lit lui aussi
-- MaxHealth (ENT:GetMaxHP renvoie self.MaxHealth) pour tracer la jauge de vie.
-- Sans le patch cote client, une piece intacte s'afficherait a 14 % de barre.
local function PatchClass(class)
	local stored = scripted_ents.GetStored(class)

	if not stored or not stored.t then return false end

	stored.t.MaxHealth = MAX_HEALTH
	stored.t.DSArmorIgnoreForce = 0

	return true
end

-- Pieces deja posees (lua refresh en cours de partie). Les instances lisent les
-- deux champs a travers la table de classe, deja corrigee ci-dessus ; il ne
-- reste qu'a rabattre les PV courants, qui sont une variable reseau.
local function PatchSpawned(class)
	for _, ent in ipairs(ents.FindByClass(class)) do
		if IsValid(ent) and SERVER and ent.GetHP and ent.SetHP then
			if ent:GetHP() > MAX_HEALTH then
				ent:SetHP(MAX_HEALTH)
			end
		end
	end
end

local function ApplyPatch()
	local patched = 0

	for class in pairs(TARGETS) do
		if PatchClass(class) then
			PatchSpawned(class)
			patched = patched + 1
		end
	end

	return patched
end

-- Les SENT du Workshop ne sont pas forcement enregistrees quand cet autorun
-- passe : on retente jusqu'a les avoir toutes, puis on s'arrete.
local function TryApplyPatch(attempt)
	if ApplyPatch() >= table.Count(TARGETS) then return end

	if attempt < 15 then
		timer.Simple(1, function() TryApplyPatch(attempt + 1) end)
	elseif SERVER then
		ErrorNoHalt("[lbdh_lvs_patch] DCA introuvables : PV et resistance non appliques\n")
	end
end

hook.Add("InitPostEntity", "lbdh_lvs_dca_resistance", function()
	TryApplyPatch(1)
end)

TryApplyPatch(1)


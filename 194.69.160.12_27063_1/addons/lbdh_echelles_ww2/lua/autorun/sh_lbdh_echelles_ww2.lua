-- oink.industries
-- lua source: addons/lbdh_echelles_ww2/lua/autorun/sh_lbdh_echelles_ww2.lua
--[[
    Échelles WW2 pour le Ladder tool (addon Workshop 3411066267, « Retrievable Ladder Swep »).

    L'addon d'origine pose une échelle coulissante en aluminium. On garde son code, sa zone de
    montée (func_useableladder) et ses animations ; on remplace seulement ses quatre modèles par
    l'échelle bois WW2 du pack, aux mêmes cotes :
      ladder_alu, ladder_alu_short -> échelle posée, dépliée ou repliée ;
      weapon_ladder_yl             -> vue à la première personne et modèle en main.
    Aspect selon le camp (premier symbole du nom d'équipe) : ✠ skins allemandes, ✪ américaines,
    sinon classiques. Le skin est fixe par joueur : l'échelle portée et l'échelle posée ont le même.

    Modèles : LBDH PROPS PACK, models/lbdh/echelles_ww2/ ; textures de la v02
    (models/rp_construction/chantier/echelle_ww2/). Sources : Desktop\ECHELLES_WW2_v03_SWEP.
]]

LBDH_EchellesWW2 = LBDH_EchellesWW2 or {}
local E = LBDH_EchellesWW2

E.Modeles = {
	ladder_alu = "models/lbdh/echelles_ww2/ladder_ww2.mdl",
	ladder_alu_short = "models/lbdh/echelles_ww2/ladder_short_ww2.mdl",
}
E.Vue = "models/lbdh/echelles_ww2/c_ladder_ww2.mdl"
E.Monde = "models/lbdh/echelles_ww2/w_ladder_ww2.mdl"
E.Arme = "weapon_ladder_yl"

-- Skins des modèles (ordre de la v02)
E.SkinsParCamp = {
	["✠"] = { 3, 4, 5 }, -- feldgrau 1940, dunkelgelb 1943, bois huilé poinçonné WaA116
	["✪"] = { 6, 7, 8 }, -- Olive Drab, génie usé, bois verni Q.M.C.
}
E.SkinsSansCamp = { 0, 1, 2 } -- sapin neuf, bois gris délavé, pieds goudronnés

--- Skin d'un joueur : famille de son camp, et dans la famille un choix fixe tiré de son SteamID.
function E.Skin(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return E.SkinsSansCamp[1] end

	local nom = team.GetName(ply:Team()) or ""
	local famille = E.SkinsSansCamp

	for prefixe, skins in pairs(E.SkinsParCamp) do
		if string.sub(nom, 1, #prefixe) == prefixe then
			famille = skins
			break
		end
	end

	local id = ply:SteamID64() or tostring(ply:UserID())

	return famille[(tonumber(util.CRC(id)) or 0) % #famille + 1]
end

local function PatcherEntite(ent, classe)
	local modele = E.Modeles[classe]
	if modele then ent.Model = modele end
end

local function PatcherArme(swep)
	swep.ViewModel = E.Vue
	swep.WorldModel = E.Monde

	if CLIENT and not swep.LBDH_EchellesWW2 then
		swep.LBDH_EchellesWW2 = true
		local avant, apres = swep.PreDrawViewModel, swep.PostDrawViewModel

		swep.PreDrawViewModel = function(self, vm, wep, ply)
			if IsValid(vm) then vm:SetSkin(E.Skin(LocalPlayer())) end
			if avant then return avant(self, vm, wep, ply) end
		end

		-- le modèle de vue est partagé avec les autres armes : on lui rend son skin
		swep.PostDrawViewModel = function(self, vm, wep, ply)
			if IsValid(vm) then vm:SetSkin(0) end
			if apres then return apres(self, vm, wep, ply) end
		end
	end
end

for _, modele in pairs(E.Modeles) do util.PrecacheModel(modele) end
util.PrecacheModel(E.Vue)
util.PrecacheModel(E.Monde)

-- Ordre de chargement : l'addon d'échelles peut s'enregistrer avant ou après ce fichier
hook.Add("PreRegisterSENT", "lbdh_echelles_ww2", function(ent, classe)
	PatcherEntite(ent, classe)
end)

hook.Add("PreRegisterSWEP", "lbdh_echelles_ww2", function(swep, classe)
	if classe == E.Arme then PatcherArme(swep) end
end)

-- Déjà enregistré (rechargement à chaud, ou addon chargé avant) : on patche les tables stockées
for classe in pairs(E.Modeles) do
	local st = scripted_ents.GetStored(classe)
	if st and st.t then PatcherEntite(st.t, classe) end
end

do
	local arme = weapons.GetStored(E.Arme)
	if arme then PatcherArme(arme) end
end

if SERVER then
	local classes = { ladder_alu = true, ladder_alu_short = true, [E.Arme] = true }

	-- Le Ladder tool renseigne ent.Owner juste après Spawn : on lit le poseur au tick suivant
	hook.Add("OnEntityCreated", "lbdh_echelles_ww2", function(ent)
		if not classes[ent:GetClass()] then return end

		timer.Simple(0, function()
			if not IsValid(ent) then return end

			local ply = ent.Owner
			if not IsValid(ply) and ent.GetCreator then ply = ent:GetCreator() end
			if not IsValid(ply) then ply = ent:GetOwner() end

			ent:SetSkin(E.Skin(ply))
		end)
	end)

	-- Arme ramassée ou rendue (échelle reprise avec E) : modèle en main au skin du joueur
	hook.Add("WeaponEquip", "lbdh_echelles_ww2", function(wep, ply)
		if IsValid(wep) and wep:GetClass() == E.Arme then wep:SetSkin(E.Skin(ply)) end
	end)
end


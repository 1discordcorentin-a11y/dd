-- oink.industries
-- lua source: addons/kvn_hacker/lua/kvn_hacker/sh_saisie.lua











KvnHacker = KvnHacker or {}
local K = KvnHacker
local C = K.Config

local DETECTEURS = { "weaponchecker", "dsr_metal_detector" }

function K.EnvelopperFouille()
	for _, classe in ipairs(DETECTEURS) do
		local swep = weapons.GetStored(classe)
		local origine = swep and swep.GetStrippableWeapons
		if origine and not swep.KvnHackerOrigine then
			swep.KvnHackerOrigine = origine
			swep.GetStrippableWeapons = function(self, ent, rappel)
				local pc = IsValid(ent) and ent.GetWeapon and ent:GetWeapon(C.Arme)
				if IsValid(pc) then rappel(pc) end
				return origine(self, ent, function(w) if w ~= pc then rappel(w) end end)
			end
		end
	end
end

hook.Add("InitPostEntity", "KvnHacker_Fouille", function() K.EnvelopperFouille() end)
if GAMEMODE then K.EnvelopperFouille() end

if CLIENT then return end

local function contient(liste, classe)
	for k, v in pairs(liste or {}) do
		if k == classe or (istable(v) and v.class == classe) or v == classe or (IsEntity(v) and IsValid(v) and v:GetClass() == classe) then
			return true
		end
	end
	return false
end

local function dire(ply, texte)
	if KvnNotif and KvnNotif.Envoyer then KvnNotif.Envoyer(ply, "attention", texte)
	elseif DarkRP and DarkRP.notify then DarkRP.notify(ply, 0, 6, texte) end
end

hook.Add("playerWeaponsConfiscated", "KvnHacker_Saisie", function(policier, ply, saisies)
	if not (IsValid(ply) and ply:IsPlayer()) or ply:HasWeapon(C.Arme) or not contient(saisies, C.Arme) then return end

	if ply.KvnHackSaisi then return end
	ply.KvnHackSaisi = true
	K.Base.PoserSaisie(ply:SteamID64(), os.time())
	dire(ply, "La police a saisi ton PC. Rachète-le au F4 (" .. (DarkRP and DarkRP.formatMoney and DarkRP.formatMoney(C.PrixRachat) or C.PrixRachat)
		.. ") ou reprends le métier dans " .. math.floor(C.RetourSaisie / 60) .. " min.")
end)



hook.Add("KvnPolice_Confiscation", "KvnHacker_Saisie", function(policier, ply, classe)
	if not (IsValid(ply) and ply:IsPlayer()) or not isstring(classe) or string.lower(classe) ~= string.lower(C.Arme) then return end
	if ply.KvnHackSaisi then return end
	ply.KvnHackSaisi = true
	K.Base.PoserSaisie(ply:SteamID64(), os.time())
	dire(ply, "La police a saisi ton PC. Rachète-le au F4 (" .. (DarkRP and DarkRP.formatMoney and DarkRP.formatMoney(C.PrixRachat) or C.PrixRachat)
		.. ") ou reprends le métier dans " .. math.floor(C.RetourSaisie / 60) .. " min.")
end)

local function rendu(ply)
	ply.KvnHackSaisi = nil
	if K.Base.Saisie(ply:SteamID64()) > 0 then K.Base.PoserSaisie(ply:SteamID64(), 0) end
end

hook.Add("playerWeaponsReturned", "KvnHacker_Saisie", function(policier, ply, rendues)
	if IsValid(ply) and contient(rendues, C.Arme) then rendu(ply) end
end)


hook.Add("playerBoughtPistol", "KvnHacker_Rachat", function(ply, article)
	if IsValid(ply) and istable(article) and article.entity == C.Arme then rendu(ply) end
end)



function K.Loadout(ply)
	local quand = K.Base.Saisie(ply:SteamID64())
	if quand <= 0 then return end
	local reste = quand + C.RetourSaisie - os.time()
	if reste <= 0 then
		rendu(ply)
		return
	end
	ply:StripWeapon(C.Arme)
	dire(ply, "Ton PC est encore à la police : il revient dans " .. math.ceil(reste / 60) .. " min, ou rachète-le au F4.")
end


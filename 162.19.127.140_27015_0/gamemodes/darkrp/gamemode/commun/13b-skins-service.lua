-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/13b-skins-service.lua





















KAVEN.SkinsService = KAVEN.SkinsService or {}
local SS = KAVEN.SkinsService
local A = KAVEN.Armes

SS.Unites = { gn = "Gendarmerie", gign = "GIGN" }



SS.UniteMetier = { policier = "gn", commissaire = "gn", bac = "gn", gipn = "gign", colonel = "gign" }


SS.UniteCommande = { gendarme = "gn", policier = "gn", commissaire = "gn", bac = "gn", raid = "gign", psig = "gn",
	colonelgign = "gign" }
SS.Fichier = "kaven/skins_service.json"
SS.Possedes = SS.Possedes or {}




SS.BonusDegats = 8


function SS.Unite(att)
	if not isstring(att) then return nil end
	local u = string.match(att, "^kvn_skin_(%a+)_")
	return (u and SS.Unites[u]) and u or nil
end


function SS.AttPour(unite, classe)
	local court = isstring(classe) and string.match(classe, "^arc9_go_(.+)$")
	if not court then return nil end
	local att = "kvn_skin_" .. unite .. "_" .. court
	return (ARC9 and ARC9.Attachments and ARC9.Attachments[att]) and att or nil
end



function SS.UniteDe(ply)
	if not IsValid(ply) then return nil end
	if KvnPolice then
		if SERVER then
			local s = ply.KvnPolService
			return istable(s) and SS.UniteMetier[s.metier] or nil
		elseif ply == LocalPlayer() and istable(KvnPolice.Moi) then
			local s = KvnPolice.Moi.service
			return istable(s) and SS.UniteMetier[s.metier] or nil
		end
	end
	local job = RPExtraTeams and RPExtraTeams[ply:Team()]
	return job and SS.UniteCommande[job.command] or nil
end

local function sid(ply)
	return IsValid(ply) and (ply:SteamID64() or ply:SteamID()) or ""
end


function SS.Module(att)
	return isstring(att) and (string.gsub(att, "^kvn_", "")) or nil
end





function SS.Possede(ply, att)
	local u = SS.Unite(att)
	if not u then return false end


	local V = KAVEN.VIP


	local fonda
	if SERVER then
		local F = KAVEN.Fondateurs
		fonda = F ~= nil and isfunction(F.Est) and F.Est(ply) == true
	else
		fonda = IsValid(ply) and ply:IsSuperAdmin()
	end
	if fonda and not (V and V.Simule and V.Simule(ply)) then return true end
	local t = SS.Possedes[sid(ply)]
	if istable(t) and (t.tous == true or t[u] == true or t[att] == true) then return true end
	return (IsValid(ply) and V and V.Cadeaux and V.Cadeaux(ply)[SS.Module(att)] == true) or false
end


function SS.Disponible(ply, att)
	local u = SS.Unite(att)
	return u ~= nil and SS.UniteDe(ply) == u and SS.Possede(ply, att)
end





A.EtatSansService = A.EtatSansService or A.Etat
function A.Etat(ply, att, arme)
	local u = SS.Unite(att)
	if u then
		if not IsValid(ply) or SS.UniteDe(ply) ~= u then return "interdit" end
		return SS.Possede(ply, att) and "libre" or "service"
	end
	return A.EtatSansService(ply, att, arme)
end



A.ClasserSansService = A.ClasserSansService or A.Classer
function A.Classer()
	local n = A.ClasserSansService()
	for att, info in pairs(A.Infos or {}) do
		local u = SS.Unite(att)
		if u then
			info.cosmetique = nil
			info.prix = nil
			info.interdit = nil
			info.service = u
		end
	end
	return n
end



if SERVER then
	util.AddNetworkString("kaven_skins_service")

	function SS.Charger()
		local t = util.JSONToTable(file.Read(SS.Fichier, "DATA") or "") or {}
		SS.Possedes = istable(t) and t or {}
	end
	function SS.Sauver()
		file.CreateDir("kaven")
		file.Write(SS.Fichier, util.TableToJSON(SS.Possedes, true))
	end
	SS.Charger()


	function SS.Envoyer(ply)
		if not IsValid(ply) then return end
		net.Start("kaven_skins_service")
		net.WriteString(util.TableToJSON(SS.Possedes[sid(ply)] or {}))
		net.Send(ply)
	end
	hook.Add("PlayerInitialSpawn", "kaven_skins_service", function(ply)
		timer.Simple(8, function() SS.Envoyer(ply) end)
	end)


	function SS.Donner(id64, quoi, ply)
		local t = SS.Possedes[id64] or {}
		if quoi == "retirer" then
			SS.Possedes[id64] = nil
		elseif quoi == "gn" or quoi == "gign" or quoi == "tous" or SS.Unite(quoi) then
			t[quoi] = true
			SS.Possedes[id64] = t
		else
			return false
		end
		SS.Sauver()
		if IsValid(ply) then SS.Envoyer(ply) end
		return true
	end

	local function trouver(cible)
		if not isstring(cible) or cible == "" then return nil end
		for _, p in ipairs(player.GetAll()) do
			if p:SteamID64() == cible or p:SteamID() == cible then return p, p:SteamID64() end
		end
		local bas = string.lower(cible)
		for _, p in ipairs(player.GetAll()) do
			if string.find(string.lower(p:Nick()), bas, 1, true) then return p, p:SteamID64() end
		end
		if string.match(cible, "^%d%d%d%d%d%d%d%d%d%d%d%d%d%d%d%d%d$") then return nil, cible end
		return nil
	end




	concommand.Add("kaven_skins_service", function(ply, _, args)
		local function dire(s)
			if IsValid(ply) then ply:PrintMessage(HUD_PRINTCONSOLE, s) else print(s) end
		end
		if IsValid(ply) then
			local ST = KAVEN.Staff
			local rang = ST and ST.Rang and ST.Rang(ply) or string.lower(ply:GetUserGroup() or "")
			if rang ~= "fondateur" and rang ~= "superadmin" then return dire("Reserve aux fondateurs.") end
		end
		if #args < 2 then
			dire("kaven_skins_service <joueur|SteamID64> <gn|gign|tous|kvn_skin_...|retirer>")
			for id, t in pairs(SS.Possedes) do
				local l = {}
				for k, v in pairs(t) do if v then l[#l + 1] = k end end
				dire("  " .. id .. " : " .. table.concat(l, ", "))
			end
			return
		end
		local cible, id64 = trouver(args[1])
		if not id64 then return dire("Joueur introuvable : " .. tostring(args[1])) end
		if not SS.Donner(id64, args[2], cible) then return dire("Je ne connais pas « " .. tostring(args[2]) .. " ».") end
		dire(string.format("%s : %s (%s)", IsValid(cible) and cible:Nick() or id64, args[2], SS.Possedes[id64] and "donne" or "retire"))
	end)


	hook.Add("WeaponEquip", "kaven_skins_service", function(arme, ply)
		if not (IsValid(arme) and arme.ARC9 and IsValid(ply)) then return end
		timer.Simple(0, function()
			if not (IsValid(arme) and IsValid(ply) and istable(arme.Attachments)) then return end
			local retire = false
			for addr, slot in pairs(arme.Attachments) do
				if istable(slot) and SS.Unite(slot.Installed) and not SS.Disponible(ply, slot.Installed) then
					if isfunction(arme.Detach) then pcall(arme.Detach, arme, addr, true) end
					retire = true
				end
			end
			if retire and isfunction(arme.SendWeapon) then pcall(arme.SendWeapon, arme) end
		end)
	end)
end



if CLIENT then
	local poses = {}

	net.Receive("kaven_skins_service", function()
		local t = util.JSONToTable(net.ReadString() or "") or {}
		local moi = LocalPlayer()
		if IsValid(moi) then SS.Possedes[sid(moi)] = t end
		poses = {}
		hook.Run("KavenSkinsService")
	end)



	local function envelopperMenu()
		if not (ARC9 and isfunction(ARC9.GetAttsForCats)) or ARC9.GetAttsForCats == SS.GetAttsForCats then return end
		local vrai = ARC9.GetAttsForCats
		SS.GetAttsForCats = function(...)
			local liste = vrai(...)
			if not istable(liste) then return liste end
			local u = SS.UniteDe(LocalPlayer())
			local garde = {}
			for _, att in ipairs(liste) do
				local su = SS.Unite(att)
				if not su or su == u then garde[#garde + 1] = att end
			end
			return garde
		end
		ARC9.GetAttsForCats = SS.GetAttsForCats
	end



	local function envelopperAttach()
		local base = weapons.GetStored("arc9_base")
		if not base or base.KavenAttachService then return end
		base.KavenAttachService = base.Attach
		base.Attach = function(self, addr, att, ...)
			local u = SS.Unite(att)
			if u and IsValid(self) and self:GetOwner() == LocalPlayer() then
				local etat = A.Etat(LocalPlayer(), att)
				if etat ~= "libre" then

					local B = KAVEN.Boutique
					local arme = (isfunction(self.GetPrintName) and self:GetPrintName()) or self.PrintName or ""
					if etat == "service" and B and isfunction(B.Ouvrir) then
						if RealTime() >= (SS.ProchainLien or 0) then SS.ProchainLien = RealTime() + 1 B.Ouvrir({ SS.Module(att) }, "prop:skin_service") end
						notification.AddLegacy("Skin " .. SS.Unites[u] .. (arme ~= "" and (" de ton " .. arme) or "") .. " : à débloquer dans la boutique, à toi pour toujours.", NOTIFY_HINT, 4)
					else
						notification.AddLegacy(etat == "service"
							and ("Livrée " .. SS.Unites[u] .. " : réservée à ceux qui la possèdent.")
							or ("Livrée " .. SS.Unites[u] .. " : se pose en service dans cette unité seulement."), NOTIFY_HINT, 5)
					end
					return false
				end
			end
			return base.KavenAttachService(self, addr, att, ...)
		end
	end

	local function categories(t)
		local c = t and t.Category
		return isstring(c) and { c } or (istable(c) and c or {})
	end


	local function poser()
		local moi = LocalPlayer()
		if not (IsValid(moi) and ARC9 and ARC9.Attachments) then return end
		local u = SS.UniteDe(moi)
		if not u then return end
		local base = weapons.GetStored("arc9_base")
		local attacher = base and (base.KavenAttach or base.KavenAttachService or base.Attach)
		if not attacher then return end
		for _, arme in ipairs(moi:GetWeapons()) do
			if arme.ARC9 and istable(arme.Attachments) then
				local att = SS.AttPour(u, arme:GetClass())
				if att and SS.Possede(moi, att) then
					local cle = arme:EntIndex() .. ":" .. att
					if not poses[cle] then
						for addr, slot in pairs(arme.Attachments) do
							if istable(slot) and slot.Installed ~= att then
								for _, cat in ipairs(categories(slot)) do
									if table.HasValue(categories(ARC9.Attachments[att]), cat) then
										poses[cle] = true
										pcall(attacher, arme, addr, att, true)
										break
									end
								end
							end
							if poses[cle] then break end
						end
						poses[cle] = true
					end
				end
			end
		end
	end

	hook.Add("InitPostEntity", "kaven_skins_service", function()
		timer.Simple(1.5, function() envelopperMenu() envelopperAttach() end)
		timer.Create("kaven_skins_service_poser", 1, 0, poser)
	end)
	hook.Add("OnReloaded", "kaven_skins_service", function() timer.Simple(1.5, envelopperMenu) end)
	hook.Add("KavenSkinsService", "kaven_skins_service_poser", function() timer.Simple(0.2, poser) end)
end













SS.AccessoiresSepares = { go_stock_contractor = true, csgo_optic_scope_awp = true, csgo_optic_acog_2 = true }

if CLIENT then

	local function skinDe(arme)
		local atts = arme.Attachments
		if not istable(atts) then return end
		for _, slot in pairs(atts) do
			local i = istable(slot) and slot.Installed
			if isstring(i) and SS.Unite(i) then return i end
		end
	end




	local function poserAccessoire(nom, arme, modele)
		if modele.KavenAccFait then return end
		modele.KavenAccFait = true
		if not (IsValid(modele) and IsValid(arme)) then return end
		local skin = skinDe(arme)
		local t = skin and ARC9 and ARC9.Attachments and ARC9.Attachments[skin]
		local mats = t and istable(t.KavenAccessoires) and t.KavenAccessoires[nom]
		if mats then for i, m in pairs(mats) do modele:SetSubMaterial(i, m) end end
	end

	function SS.EnvelopperAccessoire(atttbl, nom)
		if not (istable(atttbl) and SS.AccessoiresSepares[nom]) or atttbl.KavenAccEnveloppe then return end
		local originale = atttbl.DrawFunc
		atttbl.DrawFunc = function(arme, modele, wm)
			if originale then originale(arme, modele, wm) end
			poserAccessoire(nom, arme, modele)
		end
		atttbl.KavenAccEnveloppe = true
	end

	local function envelopperTous()
		if not (ARC9 and ARC9.Attachments) then return end
		for nom in pairs(SS.AccessoiresSepares) do SS.EnvelopperAccessoire(ARC9.Attachments[nom], nom) end
	end

	hook.Add("ARC9_LoadAttachment", "kaven_skins_accessoires", function(atttbl, nom) SS.EnvelopperAccessoire(atttbl, nom) end)
	hook.Add("InitPostEntity", "kaven_skins_accessoires", function() envelopperTous() end)
	envelopperTous()
end


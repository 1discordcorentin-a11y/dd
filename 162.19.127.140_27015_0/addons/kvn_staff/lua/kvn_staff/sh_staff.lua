-- oink.industries
-- lua source: addons/kvn_staff/lua/kvn_staff/sh_staff.lua


local S = KvnStaff



S.RangsStaff = {
	fondateur = true, superadmin = true, gerant = true, responsable = true, sadmin = true, admin = true,
	moderateur = true, modotest = true, helper = true, dev = true, animateur = true,

	["Chef-Animateur"] = true,

	modoplus = true,

	devassist = true,
}

S.RangsFondateurs = { fondateur = true, superadmin = true }

S.Commande = "staff"
S.Etiquette = { distance = 1400, hauteur = 14 }

function S.Rang(ply)
	if not IsValid(ply) or not ply.GetUserGroup then return "user" end
	return ply:GetUserGroup() or "user"
end

function S.EstStaff(ply)
	return IsValid(ply) and S.RangsStaff[S.Rang(ply)] == true
end




function S.EstFondateur(ply)
	if not (IsValid(ply) and S.RangsFondateurs[S.Rang(ply)] == true) then return false end
	if SERVER then
		local F = KAVEN and KAVEN.Fondateurs
		return F ~= nil and isfunction(F.Est) and F.Est(ply) == true
	end
	return true
end

function S.Team()
	if TEAM_STAFF then return TEAM_STAFF end
	for i, job in pairs(RPExtraTeams or {}) do
		if job.command == S.Commande then return job.team or i end
	end
end

function S.EnService(ply)
	local t = S.Team()
	return t ~= nil and IsValid(ply) and ply:Team() == t
end





hook.Add("PlayerNoClip", "KvnStaff", function(ply)
	if S.EnService(ply) then return true end
end)





S.RangsVolLibre = { fondateur = true, superadmin = true, gerant = true, responsable = true, sadmin = true, admin = true }
S.RangsCloakLibre = { fondateur = true, superadmin = true, gerant = true, responsable = true, sadmin = true }

function S.VolInterdit(ply)
	return IsValid(ply) and not S.RangsVolLibre[S.Rang(ply)] and not S.EnService(ply)
end

function S.EnvelopperNoclipSAM()
	local t = hook.GetTable().PlayerNoClip
	local f = t and t["SAM.CanNoClip"]
	if not isfunction(f) or f == S.NoclipSAM then return end
	local origine = f

	S.NoclipSAM = function(ply, veut, ...)
		if veut ~= false and S.VolInterdit(ply) then return end
		return origine(ply, veut, ...)
	end
	hook.Add("PlayerNoClip", "SAM.CanNoClip", S.NoclipSAM)
end





function S.EnvelopperMetiers()
	for _, job in pairs(RPExtraTeams or {}) do
		if type(job) == "table" and isfunction(job.customCheck) and not job.KvnStaffCC then
			job.KvnStaffCC = job.customCheck
			job.customCheck = function(ply, ...)
				if S.EstFondateur(ply) then return true end
				return job.KvnStaffCC(ply, ...)
			end
		end
	end
end



local function dejaBAC(ply)
	if SERVER then
		local s = ply.KvnPolService
		return s ~= nil and s.metier == "bac"
	end
	local m = ply == LocalPlayer() and KvnPolice and KvnPolice.Moi
	return m and m.service and m.service.metier == "bac" or false
end

function S.EnvelopperPolice()
	local P = KvnPolice
	if not P or not isfunction(P.Raison) or P.Raison == S.RaisonPolice then return end
	S.RaisonPoliceOrigine = P.Raison
	S.RaisonPolice = function(ply, cle, ...)
		if S.EstFondateur(ply) and not (cle == "bac" and dejaBAC(ply)) then return nil end
		return S.RaisonPoliceOrigine(ply, cle, ...)
	end
	P.Raison = S.RaisonPolice
end

function S.PoserPartage()
	S.EnvelopperMetiers()
	S.EnvelopperPolice()
	S.EnvelopperNoclipSAM()
	if SERVER and S.PoserServeur then S.PoserServeur() end
end


hook.Add("PostGamemodeLoaded", "KvnStaff", function() S.PoserPartage() end)
hook.Add("InitPostEntity", "KvnStaff", function()
	S.PoserPartage()
	timer.Simple(2, function() S.PoserPartage() end)
	timer.Simple(10, function() S.PoserPartage() end)
end)
hook.Add("OnReloaded", "KvnStaff", function() timer.Simple(1, function() S.PoserPartage() end) end)

hook.Add("loadCustomDarkRPItems", "KvnStaff", function() timer.Simple(0, function() S.PoserPartage() end) end)


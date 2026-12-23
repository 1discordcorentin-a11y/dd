-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/03-protections.lua





















KAVEN.Protections = KAVEN.Protections or {}

local P = KAVEN.Protections




P.Fondateurs = { "superadmin", "fondateur" }




P.Animateurs = { "animateur", "Chef-Animateur", "devassist" }





P.ArmesVoitures = { "superadmin", "fondateur", "gerant", "responsable", "sadmin" }




P.Armes = { "superadmin", "fondateur", "gerant", "responsable", "sadmin", "animateur", "Chef-Animateur", "devassist" }




P.Voitures = { "superadmin", "fondateur", "gerant", "responsable", "sadmin", "animateur", "Chef-Animateur", "devassist" }



P.Responsables = { "superadmin", "fondateur", "gerant", "responsable" }
P.Direction  = { "superadmin", "fondateur", "gerant", "responsable", "sadmin" }
P.Admins     = { "superadmin", "fondateur", "gerant", "responsable", "sadmin", "admin" }
P.Moderation = { "superadmin", "fondateur", "gerant", "responsable", "sadmin", "admin",
	"modoplus", "moderateur", "modotest",
	"devassist" }


P.Staff      = { "superadmin", "fondateur", "gerant", "responsable", "sadmin", "admin",
	"modoplus", "moderateur", "modotest", "helper", "dev", "animateur", "Chef-Animateur",
	"devassist" }



function P.Ensemble(...)
	local t = {}
	for _, morceau in ipairs({ ... }) do
		if istable(morceau) then
			for _, g in ipairs(morceau) do t[g] = true end
		elseif isstring(morceau) then
			t[morceau] = true
		end
	end
	return t
end





function P.AppliquerAcces()
	local E = P.Ensemble

	if gProtect and gProtect.config then
		gProtect.config.SelectedLanguage = "fr"
		gProtect.config.Prefix = "[KAVEN] "
		gProtect.config.permissions = gProtect.config.permissions or {}



		gProtect.config.permissions["gProtect_Settings"] = E(P.Fondateurs)





		gProtect.config.permissions["gProtect_DashboardAccess"] = E(P.Fondateurs)


		gProtect.config.permissions["gProtect_StaffNotifications"] = E(P.Moderation)
	end

end

P.AppliquerAcces()



hook.Add("InitPostEntity", "kaven_protections_acces", P.AppliquerAcces)








































local staff = P.Ensemble(P.Staff)
local moderation = P.Ensemble(P.Moderation)




local retraitProps = P.Ensemble(P.Moderation, P.Animateurs)




function P.EstVoiture(ent)
	if not IsValid(ent) then return false end
	if ent.IsSimfphyscar then return true end
	local classe = ent:GetClass()
	if string.StartWith(classe, "gmod_sent_vehicle_fphysics") then return true end
	return ent:IsVehicle() and classe ~= "prop_vehicle_prisoner_pod"
end

local function duStaff(ply)
	return IsValid(ply) and ply:IsPlayer() and staff[ply:GetUserGroup()] == true
end


function P.VoitureDuStaff(ply, ent)
	return duStaff(ply) and P.EstVoiture(ent)
end



local function proprietaire(ent)
	local p = gProtect.GetOwner and gProtect.GetOwner(ent)
	if IsValid(p) and p:IsPlayer() then return p end
	if string.find(ent:GetNWString("gPOwner", ""), "STEAM", 1, true) then return "parti" end
	return nil
end




function P.PieceDuStaff(ply, ent)
	if not duStaff(ply) or not IsValid(ent) or ent:IsPlayer() then return false end
	if P.EstVoiture(ent) then return true end
	local p = proprietaire(ent)
	if p == nil then return false end
	if p == ply then return true end
	if gProtect.PropClasses and gProtect.PropClasses[ent:GetClass()] then
		return (SERVER and retraitProps or moderation)[ply:GetUserGroup()] == true
	end
	return true
end



function P.DestructeurDuStaff(ply, ent)
	if not P.PieceDuStaff(ply, ent) then return false end
	for _, piece in pairs(constraint.GetAllConstrainedEntities(ent) or {}) do
		if piece ~= ent and not P.PieceDuStaff(ply, piece) then return false end
	end
	return true
end







P.PermaPropsHorsCarte = P.Ensemble(P.Animateurs)

P.OutilsSurPermaProps = { permaprops = true }
function P.PermaPropDuStaff(ply, ent)
	return IsValid(ply) and IsValid(ent) and ent.PermaProps == true
		and P.PermaPropsHorsCarte[ply:GetUserGroup()] == true
end







P.CouleurPartout = P.Ensemble(P.Animateurs)
function P.CouleurDuStaff(ply)
	return IsValid(ply) and P.CouleurPartout[ply:GetUserGroup()] == true
end

local function outilEnMain(ply)
	local outil = ply.GetTool and ply:GetTool()
	return outil and outil.Mode
end




P.Originales = P.Originales or {}
P.Enveloppes = P.Enveloppes or setmetatable({}, { __mode = "k" })

local function envelopper(nom, fabrique)
	local actuelle = gProtect[nom]
	if not isfunction(actuelle) then return 0 end
	if not P.Enveloppes[actuelle] then P.Originales[nom] = actuelle end
	local enveloppe = fabrique(P.Originales[nom])
	P.Enveloppes[enveloppe] = true
	gProtect[nom] = enveloppe
	return 1
end





function P.OuvrirAuStaff()
	if not gProtect then return 0 end
	local n = 0

	n = n + envelopper("HandlePhysgunPermission", function(original)
		return function(ply, ent, ...)
			local r = original(ply, ent, ...)
			if r == true or not P.VoitureDuStaff(ply, ent) then return r end
			if istable(ent.BeingPhysgunned) and next(ent.BeingPhysgunned) ~= nil then return r end
			return true
		end
	end)

	n = n + envelopper("HandleToolgunPermissions", function(original)
		return function(ply, tr, outil, ...)
			if outil == "remover" and P.DestructeurDuStaff(ply, tr and tr.Entity) then return true end
			if P.OutilsSurPermaProps[outil] and P.PermaPropDuStaff(ply, tr and tr.Entity) then return true end
			if outil == "colour" and P.CouleurDuStaff(ply) then return true end
			return original(ply, tr, outil, ...)
		end
	end)







	n = n + envelopper("CanPropertyPermission", function(original)
		return function(ply, propriete, ent, ...)
			if propriete == "remover" and P.PieceDuStaff(ply, ent) then return true end
			return original(ply, propriete, ent, ...)
		end
	end)

	n = n + envelopper("HandlePermissions", function(original)
		return function(ply, ent, permission, ...)
			local r, detail = original(ply, ent, permission, ...)
			if r ~= false then return r, detail end
			if SERVER and permission == "gmod_tool" and outilEnMain(ply) == "remover"
				and P.DestructeurDuStaff(ply, ent) then return true end
			if SERVER and permission == "gmod_tool" and P.OutilsSurPermaProps[outilEnMain(ply) or ""]
				and P.PermaPropDuStaff(ply, ent) then return true end
			if SERVER and permission == "gmod_tool" and outilEnMain(ply) == "colour" and P.CouleurDuStaff(ply) then return true end
			if CLIENT and permission == "weapon_physgun" and P.PieceDuStaff(ply, ent) then return true end



			if CLIENT and permission == "weapon_physgun" and IsValid(ent) and ForestWorks and istable(ForestWorks.Classes)
				and ForestWorks.Classes[ent:GetClass()] and isfunction(ent.GetFWOwner) and ent:GetFWOwner() == ply then return true end
			return r, detail
		end
	end)

	return n
end





if CLIENT then
	hook.Add("InitPostEntity", "kaven_staff_affaires", function()
		timer.Simple(5, P.OuvrirAuStaff)
	end)
	if gProtect and gProtect.HandlePermissions then P.OuvrirAuStaff() end
end


-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/24k-physgun-staff.lua

























KAVEN = KAVEN or {}
KAVEN.PhysgunStaff = KAVEN.PhysgunStaff or {}
local PS = KAVEN.PhysgunStaff
local P = KAVEN.Protections

local function ensemble(liste)
	local t = {}
	for _, g in ipairs(liste or {}) do t[g] = true end
	return t
end
PS.Admins = ensemble(P and P.Admins)
PS.Staff = ensemble(P and P.Staff)
PS.Refus = PS.Refus or 0


function PS.Concerne(ply)
	if not (IsValid(ply) and ply:IsPlayer()) then return false end
	local g = ply:GetUserGroup()
	return PS.Staff[g] == true and not PS.Admins[g] and not ply:IsAdmin()
end


function PS.EnService(ply)
	return TEAM_STAFF ~= nil and ply:Team() == TEAM_STAFF
end


function PS.Protege(ent)
	if not IsValid(ent) then return false end
	if ent:IsPlayer() then return true end
	if ent.IsGlideVehicle then return true end
	if P and P.EstVoiture and P.EstVoiture(ent) then return true end
	if ent:IsVehicle() and ent.GetDriver and IsValid(ent:GetDriver()) then return true end
	if ent.KOedplayer then return true end
	return false
end

function PS.Refuse(ply, ent)
	return PS.Concerne(ply) and not PS.EnService(ply) and PS.Protege(ent)
end

local function prevenir(ply)
	if not SERVER then return end
	if CurTime() - (ply.KvnPhysgunStaffMsg or 0) < 3 then return end
	ply.KvnPhysgunStaffMsg = CurTime()
	if DarkRP and DarkRP.notify then
		DarkRP.notify(ply, 1, 4, "Pour porter un joueur ou une voiture au physgun, passe en service (métier Staff).")
	end
end

local function crochet(ply, ent)
	if PS.Refuse(ply, ent) then
		PS.Refus = PS.Refus + 1
		prevenir(ply)
		return false
	end
end

PS.Priorite = PRE_HOOK_RETURN ~= nil
if PS.Priorite then
	hook.Add("PhysgunPickup", "kaven_physgun_staff", crochet, PRE_HOOK_RETURN)
else
	hook.Add("PhysgunPickup", "kaven_physgun_staff", crochet)
end


PS.Enveloppes = PS.Enveloppes or {}
function PS.Envelopper(nom)
	local f = (hook.GetTable().PhysgunPickup or {})[nom]
	if not isfunction(f) or PS.Enveloppes[nom] == f then return false end
	local origine = f
	local env = function(ply, ent, ...)
		if PS.Refuse(ply, ent) then
			PS.Refus = PS.Refus + 1
			prevenir(ply)
			return false
		end
		return origine(ply, ent, ...)
	end
	PS.Enveloppes[nom] = env
	hook.Add("PhysgunPickup", nom, env, (nom == "SAM.CanPhysgunPlayer" and HOOK_HIGH) or nil)
	return true
end


local function upvalue(f, nom)
	if not isfunction(f) then return nil end
	for i = 1, 80 do
		local n, v = debug.getupvalue(f, i)
		if not n then return nil end
		if n == nom then return v end
	end
end
function PS.Verifier()
	local avant, apres = {}, {}
	local events = upvalue(hook.Debug, "events")
	local ev = events and events.PhysgunPickup
	if not (PS.Priorite and ev and ev[0]) then

		for _, nom in ipairs({ "SAM.CanPhysgunPlayer", "gP:PhysgunPickupLogic" }) do PS.Envelopper(nom) end
		return "sans priorite lisible : SAM et gProtect enveloppes"
	end
	local muets = { [PRE_HOOK] = true, [HOOK_MONITOR_HIGH] = true }
	local l = ev[0][1]
	for j = 1, l[0] do
		local node = l[j]
		if node.name == "kaven_physgun_staff" then break end
		if not muets[node.priority] then avant[#avant + 1] = node.name end
	end
	local post = ev[0][2]
	for j = 1, (post and post[0] or 0) do apres[#apres + 1] = post[j].name end
	for _, nom in ipairs(avant) do PS.Envelopper(nom) end
	for _, nom in ipairs(apres) do PS.Envelopper(nom) end
	if #avant == 0 and #apres == 0 then return "premier a repondre (PRE_HOOK_RETURN)" end
	return "enveloppes : " .. table.concat(avant, ", ") .. (#apres > 0 and (" ; apres le retour : " .. table.concat(apres, ", ")) or "")
end

if SERVER then

	hook.Add("InitPostEntity", "kaven_physgun_staff", function()
		timer.Simple(10, function() PS.Etat = PS.Verifier() MsgN("[KAVEN] physgun du staff : " .. PS.Etat) end)
	end)


	PS.Portes = PS.Portes or {}
	hook.Add("OnPhysgunPickup", "kaven_physgun_staff", function(ply, ent)
		if PS.Concerne(ply) and PS.Protege(ent) then PS.Portes[ply] = ent end
	end)
	hook.Add("PhysgunDrop", "kaven_physgun_staff", function(ply)
		PS.Portes[ply] = nil
	end)


	function PS.Lacher(ply)
		if not ply:HasWeapon("weapon_physgun") then return end
		local actif = ply:GetActiveWeapon()
		local enMain = IsValid(actif) and actif:GetClass() == "weapon_physgun"
		ply:StripWeapon("weapon_physgun")
		timer.Simple(0.1, function()
			if IsValid(ply) and not ply:HasWeapon("weapon_physgun") then
				ply:Give("weapon_physgun")
				if enMain then ply:SelectWeapon("weapon_physgun") end
			end
		end)
	end

	timer.Create("kaven_physgun_staff", 1, 0, function()
		for ply, ent in pairs(PS.Portes) do
			if not IsValid(ply) or not IsValid(ent) then
				PS.Portes[ply] = nil
			elseif PS.Refuse(ply, ent) then
				PS.Portes[ply] = nil
				PS.Lacher(ply)
				prevenir(ply)
			end
		end
	end)

	concommand.Add("kaven_physgun_staff", function(ply)
		if IsValid(ply) then return end
		PS.Etat = PS.Verifier()
		print(string.format("  physgun du staff sous Admin : %s ; %d refus depuis le demarrage ; %d objets portes suivis",
			PS.Etat, PS.Refus, table.Count(PS.Portes)))
	end)
end


-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/73j-voitures-traversent.lua






























KAVEN = KAVEN or {}
KAVEN.VoituresTraversent = KAVEN.VoituresTraversent or {}
local VT = KAVEN.VoituresTraversent
VT.ACTIF = true


VT.VITESSE_ON = 110
VT.VITESSE_OFF = 55

local CLE = "KvnTraverse"



local function piece(e)
	if not IsValid(e) or e:IsPlayer() then return false end
	if e:IsVehicle() or e.IsSimfphyscar then return true end
	return string.StartWith(e:GetClass(), "gmod_sent_vehicle_fphysics")
end
VT.Piece = piece


local function appliquer(e, oui)
	oui = oui == true
	if (e.KvnTraverseOui == true) == oui and e.KvnTraverseMarque then return end
	e.KvnTraverseOui = oui
	if not e.KvnTraverseMarque then
		e.KvnTraverseMarque = true
		e:SetCustomCollisionCheck(true)
	end
	e:CollisionRulesChanged()
end






local E = FindMetaTable("Entity")
VT.FireBulletsAvant = VT.FireBulletsAvant or E.FireBullets
local tirer = VT.FireBulletsAvant
VT.Balles = 0
E.FireBullets = function(ent, ...)
	VT.Balles = VT.Balles + 1
	local ok, err = pcall(tirer, ent, ...)
	VT.Balles = VT.Balles - 1
	if not ok then error(err, 2) end
end



hook.Add("ShouldCollide", "KvnVoituresTraversent", function(a, b)
	if VT.Balles > 0 then return end
	if a.KvnTraverseOui then
		if b:IsPlayer() then return false end
	elseif b.KvnTraverseOui then
		if a:IsPlayer() then return false end
	end
end)

if CLIENT then

	local function lire(e)
		if IsValid(e) and piece(e) then
			local oui = VT.ACTIF and e:GetNW2Bool(CLE, false)
			if oui or e.KvnTraverseMarque then appliquer(e, oui) end
		end
	end
	hook.Add("NetworkEntityCreated", "KvnVoituresTraversent", function(e) timer.Simple(0, function() lire(e) end) end)
	hook.Add("EntityNetworkedVarChanged", "KvnVoituresTraversent", function(e, nom, _, neuf)
		if nom ~= CLE then return end
		timer.Simple(0, function() lire(e) end)
	end)
	return
end




local function voitureDe(siege)
	if not IsValid(siege) then return nil end
	local p = siege:GetParent()
	if IsValid(p) and piece(p) then return p end
	if siege.base and IsValid(siege.base) then return siege.base end
	return siege
end


local function pieces(v)
	local l = { v }
	for _, e in ipairs(v:GetChildren()) do
		if piece(e) then l[#l + 1] = e end
	end
	if istable(v.Wheels) then
		for _, r in pairs(v.Wheels) do
			if IsValid(r) then l[#l + 1] = r end
		end
	end
	return l
end


local function pietonDedans(v)
	local mi, ma = v:WorldSpaceAABB()
	for _, e in ipairs(ents.FindInBox(mi - Vector(8, 8, 8), ma + Vector(8, 8, 8))) do
		if e:IsPlayer() and e:Alive() and not e:InVehicle() then return true end
	end
	return false
end

local function poser(v, oui)
	oui = oui and VT.ACTIF
	for _, e in ipairs(pieces(v)) do
		e:SetNW2Bool(CLE, oui)
		appliquer(e, oui)
	end
end



VT.Suivies = VT.Suivies or {}

hook.Add("PlayerEnteredVehicle", "KvnVoituresTraversent", function(ply, siege)
	local v = voitureDe(siege)
	if IsValid(v) then VT.Suivies[v] = true end
end)





function VT.Ronde()
	local occ = {}
	for _, p in ipairs(player.GetAll()) do
		if p:InVehicle() then
			local v = voitureDe(p:GetVehicle())
			if IsValid(v) then
				occ[v] = true
				VT.Suivies[v] = true
			end
		end
	end
	for v in pairs(VT.Suivies) do
		if not IsValid(v) then
			VT.Suivies[v] = nil
		else
			local oui = v.KvnTraverseOui == true
			local vitesse = v:GetVelocity():Length()
			if not oui then
				if occ[v] and VT.ACTIF and vitesse > VT.VITESSE_ON then poser(v, true) end
			elseif (not occ[v] or not VT.ACTIF or vitesse < VT.VITESSE_OFF) and not pietonDedans(v) then
				poser(v, false)
			end
			if not occ[v] and v.KvnTraverseOui ~= true then VT.Suivies[v] = nil end
		end
	end
end
timer.Create("KvnVoituresTraversent", 0.1, 0, function() VT.Ronde() end)


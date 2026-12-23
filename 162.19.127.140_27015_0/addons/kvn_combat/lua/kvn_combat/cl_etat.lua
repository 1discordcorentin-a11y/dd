-- oink.industries
-- lua source: addons/kvn_combat/lua/kvn_combat/cl_etat.lua














if SERVER then return end

KvnCombat = KvnCombat or {}
local OP = KvnCombat.OP
local R = KvnCombat.Recevoir

local ecart = 0
function KvnCombat.Maintenant()
	return os.time() + ecart
end

local function recaler(t)
	if type(t.maintenant) == "number" and t.maintenant == t.maintenant then ecart = t.maintenant - os.time() end
end


local function evenement(nom, t)
	local ok, err = pcall(hook.Run, nom, t)
	if not ok then ErrorNoHalt("[Kaven Combat] " .. nom .. " : " .. tostring(err) .. "\n") end
end

R[OP.ETAT] = function(t)
	recaler(t)
	KvnCombat.Etat = t
	evenement("KvnCombat_Etat", t)
end

R[OP.DIRECT] = function(t)
	KvnCombat.Direct = t
	evenement("KvnCombat_Direct", t)
end

R[OP.RING] = function(t)
	KvnCombat.RingEtat = t
	evenement("KvnCombat_Ring", t)
end

R[OP.ORGA] = function(t)
	recaler(t)
	KvnCombat.Orga = t
	evenement("KvnCombat_Orga", t)
end

R[OP.MOMENT] = function(t)
	KvnCombat.Moment = t
	evenement("KvnCombat_Moment", t)
end

R[OP.RETOUR] = function(t)
	KvnCombat.Retour = t
	evenement("KvnCombat_Retour", t)
end


R[OP.GESTE] = function(t)
	local i, act = tonumber(t.ent), tonumber(t.act)
	if not i or not act or i ~= i or act ~= act then return end
	local e = Entity(math.floor(i))
	if not IsValid(e) or not e:IsPlayer() then return end
	e:AnimRestartGesture(GESTURE_SLOT_CUSTOM, math.floor(act), true)
end

function KvnCombat.DemanderEtat()
	KvnCombat.Envoyer(OP.ETAT_DEMANDE, {})
end







local DELAI_DEMANDE = 5
local MINUTEUR_DEPART = "KvnCombat_EtatDepart"
local demandee = false

local function premiereDemande()
	if demandee then return end
	demandee = true
	timer.Remove(MINUTEUR_DEPART)
	KvnCombat.DemanderEtat()
end


hook.Add("InitPostEntity", "KvnCombat_Etat", function()
	timer.Simple(DELAI_DEMANDE, premiereDemande)
end)

if IsValid(LocalPlayer()) then
	premiereDemande()
else
	timer.Create(MINUTEUR_DEPART, 2, 0, function()
		if demandee then
			timer.Remove(MINUTEUR_DEPART)
		elseif IsValid(LocalPlayer()) then
			timer.Remove(MINUTEUR_DEPART)
			timer.Simple(DELAI_DEMANDE, premiereDemande)
		end
	end)
end


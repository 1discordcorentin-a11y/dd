-- oink.industries
-- lua source: addons/kvn_ferrailleur/lua/kvn_ferrailleur/cl_etat.lua








KvnFerrailleur = KvnFerrailleur or {}
local F = KvnFerrailleur
local OP = F.OP

F.Moi = F.Moi or nil
F.Signal = F.Signal or nil
F.Cible = F.Cible or nil
F.Victime = F.Victime or nil
F.Traces = F.Traces or {}

local function vec(t)
	if not t or not t.x then return nil end
	return Vector(tonumber(t.x) or 0, tonumber(t.y) or 0, tonumber(t.z) or 0)
end
F.Vec = vec



F.Recevoir[OP.ETAT] = function(t)
	local ancien = F.Moi
	t.rechargeFin = CurTime() + (tonumber(t.recharge) or 0)
	F.Moi = t
	if not t.contrat then
		F.Signal, F.Cible = nil, nil
	end
	if F.Hud and F.Hud.Etat then F.Hud.Etat(t, ancien) end
	if F.Menu and F.Menu.Etat then F.Menu.Etat(t) end
end

F.Recevoir[OP.SIGNAL] = function(t)
	F.Signal = { centre = vec(t), r = tonumber(t.r) or 1000, lieu = t.lieu, t = CurTime(), prochain = tonumber(t.prochain) }
	if F.Sons then F.Sons.Jouer("ping") end
	if F.Hud and F.Hud.MajCrochet then F.Hud.MajCrochet() end
end

F.Recevoir[OP.CIBLE] = function(t)
	local e = tonumber(t.e) or 0
	F.Cible = e > 0 and Entity(e) or nil
	if IsValid(F.Cible) and F.Sons then F.Sons.Jouer("cible") end
end

F.Recevoir[OP.INDICE] = function(t)
	if F.Hud and F.Hud.Indice then F.Hud.Indice(t.texte, t.duree) end
end

F.Recevoir[OP.MOMENT] = function(t)
	if F.Hud and F.Hud.Moment then F.Hud.Moment(t) end
end

F.Recevoir[OP.VICTIME] = function(t)
	local typ = t.type
	local v = F.Victime
	if typ == "vol" then
		F.Victime = { voiture = t.voiture, lieu = t.lieu, t = CurTime(), alarme = t.alarme == true }
		if F.Hud and F.Hud.Moment then F.Hud.Moment(t, true) end
	elseif typ == "signal" then
		F.Victime = F.Victime or { voiture = t.voiture }
		F.Victime.pos, F.Victime.lieu, F.Victime.t, F.Victime.periode = vec(t), t.lieu, CurTime(), tonumber(t.periode) or 10
		F.Victime.perdu = nil
	elseif typ == "perdu" then
		F.Victime = F.Victime or { voiture = t.voiture }
		F.Victime.pos, F.Victime.lieu, F.Victime.perdu, F.Victime.t = vec(t), t.lieu, CurTime() + 60, CurTime()
		if F.Hud and F.Hud.Moment then F.Hud.Moment(t, true) end
	elseif typ == "casse" or typ == "fin" then
		F.Victime = nil
		if F.Hud and F.Hud.Moment then F.Hud.Moment(t, true) end
	end
	if F.Hud and F.Hud.MajCrochet then F.Hud.MajCrochet() end
end

F.Recevoir[OP.POLICE] = function(t)
	local id = tonumber(t.id)
	if not id then return end
	if t.fini then
		F.Traces[id] = nil
	else
		local tr = F.Traces[id] or {}
		tr.voiture, tr.couleur, tr.lieu, tr.pos, tr.t = t.voiture or tr.voiture, t.couleur or tr.couleur, t.lieu, vec(t), CurTime()
		tr.periode = tonumber(t.periode) or tr.periode or 10
		tr.perdu = t.perdu and CurTime() + 45 or nil
		F.Traces[id] = tr
		if F.Sons and not t.perdu then F.Sons.Jouer("bip_police") end
	end
	if F.Hud and F.Hud.MajCrochet then F.Hud.MajCrochet() end
end





hook.Add("KvnPolice_Etat", "KvnFerrailleur_FinService", function(t)
	if istable(t) and t.service == nil and next(F.Traces) then
		table.Empty(F.Traces)
		if F.Hud and F.Hud.MajCrochet then F.Hud.MajCrochet() end
	end
end)


hook.Add("InitPostEntity", "KvnFerrailleur_Etat", function()
	timer.Simple(3, function() F.Envoyer(OP.ETAT_DEMANDE, {}) end)
end)




function F.Contrat()
	return F.Moi and F.Moi.contrat or nil
end


function F.VoitureCible()
	if IsValid(F.Cible) then return F.Cible end
	local moi = LocalPlayer()
	if IsValid(moi) and moi:InVehicle() and F.Contrat() and F.Contrat().demarre ~= nil then
		local v = moi:GetVehicle()
		if IsValid(v) then
			local p = v:GetParent()
			if IsValid(p) and p:IsVehicle() then v = p end
			return v
		end
	end
	return nil
end


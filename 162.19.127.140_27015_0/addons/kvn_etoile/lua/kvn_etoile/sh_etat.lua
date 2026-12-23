-- oink.industries
-- lua source: addons/kvn_etoile/lua/kvn_etoile/sh_etat.lua







local E = KvnEtoile
local C = E.Config

E.PHASES = { repos = 1, equipe = 2, approche = 3, casse = 4, fin = 5 }

function E.EtatVide()
	return {
		phase = "repos",
		t0 = 0,
		coffre = 0,
		pret = false, raison = nil,
		equipe = {},
		nomEquipe = nil,
		finPhase = nil,
		alerteA = nil,
		bouclageA = nil,
		assautA = nil,
		assautDonne = false,
		caisse = false,
		lance = { etat = 0, cumul = 0, runA = nil, surchauffes = 0 },
		ouvertureA = nil,
		helico = { etat = "absent", a = nil },
		otages = 0, relaches = 0,
		otageSortiA = nil,
		charge = nil,
		nego = nil,
		etoilePrise = false,
		fin = nil,
		records = {},
	}
end

E.Etat = E.Etat or E.EtatVide()


function E.ProgresLance(etat)
	local l = (etat or E.Etat).lance
	if not l then return 0 end
	if l.etat == 3 then return 1 end
	local s = (l.cumul or 0) + (l.runA and (CurTime() - l.runA) or 0)
	return math.Clamp(s / C.Lance, 0, 1)
end


function E.GrandChiffre(etat)
	etat = etat or E.Etat
	local T = E.T
	local maintenant = CurTime()
	if etat.phase ~= "casse" then
		if etat.phase == "approche" and etat.finPhase then return nil, math.max(0, etat.finPhase - maintenant) end
		return nil, nil
	end
	local h = etat.helico or {}
	if h.etat == "pose" and h.a then
		local fin = h.a + C.HelicoAttente
		if h.departDans then fin = math.min(fin, h.departDans) end
		return T.gc_repart, math.max(0, fin - maintenant)
	end
	if h.etat == "approche" and h.a then return T.gc_helico, math.max(0, h.a + C.HelicoApproche - maintenant) end

	if etat.assautA and not etat.assautDonne then
		local reste = etat.assautA - maintenant
		if reste > 0 then return T.gc_assaut, reste end
		return T.gc_assaut_go, 0
	end
	return nil, nil
end


function E.Chrono(s)
	s = math.max(0, math.ceil(s or 0))
	return string.format("%d:%02d", math.floor(s / 60), s % 60)
end


function E.Argent(n)
	local s = tostring(math.floor(tonumber(n) or 0)):reverse():gsub("(%d%d%d)", "%1 "):reverse()
	return (s:gsub("^ ", "")) .. " $"
end


function E.Dans(pos, boite)
	if not (pos and boite and boite.min and boite.max) then return false end
	return pos:WithinAABox(boite.min, boite.max)
end


function E.Equipier(ply, etat)
	if not IsValid(ply) then return nil end
	local i = ply:EntIndex()

	local sid = ply:SteamID64()
	for _, m in ipairs((etat or E.Etat).equipe or {}) do
		if m.e == i and (sid == nil or m.sid == nil or m.sid == sid) then return m end
	end
	return nil
end

function E.EstEquipier(ply) return E.Equipier(ply) ~= nil end


function E.CasinoFerme()
	local p = E.Etat.phase
	return p == "casse" or (p == "fin" and E.Etat.fin and (CurTime() < (E.Etat.fin.a or 0) + C.Reouverture))
end


function E.EstPolicier(ply)
	if not IsValid(ply) then return false end
	if SERVER and KvnPolice and KvnPolice.EstPolicier then return KvnPolice.EstPolicier(ply) end
	if ply.KvnPolService then return true end
	return KAVEN and KAVEN.Roles and KAVEN.Roles.EnService and KAVEN.Roles.EnService(ply) or false
end




E.CategoriesCasse = { ["criminels"] = true, ["famille"] = true, ["illégal"] = true, ["gangsters"] = true }


function E.EstIllegal(ply)
	if not IsValid(ply) or not ply.getJobTable then return false end
	local t = ply:getJobTable()
	return t ~= nil and E.CategoriesCasse[string.lower(t.category or "")] == true
end


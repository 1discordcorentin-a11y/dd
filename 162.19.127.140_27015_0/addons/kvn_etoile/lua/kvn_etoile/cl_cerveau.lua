-- oink.industries
-- lua source: addons/kvn_etoile/lua/kvn_etoile/cl_cerveau.lua






local E = KvnEtoile
local C = E.Config
local D = E.D

local file_ = {}
local enCours = nil
local dites = {}

local function braqueur() return E.MonRole() == "braqueur" end


function E.Cerveau(id, urgent, encore)
	if not braqueur() or not E.Voix or not E.Voix[id] then return end
	if dites[id] and not encore then return end
	dites[id] = true
	if urgent then table.insert(file_, 1, id) else file_[#file_ + 1] = id end

	while #file_ > 3 do table.remove(file_) end
end

hook.Add("Think", "KvnEtoile_Cerveau", function()
	if enCours and CurTime() < enCours.fin then return end
	enCours = nil
	local id = table.remove(file_, 1)
	if not id then return end
	local v = E.Voix[id]
	E.Son2D(v.f, 2)
	if E.PageRadio then E.PageRadio(v) end
	enCours = { id = id, fin = CurTime() + math.max(1.5, (v.d or 2) + 0.3) }
end)


hook.Add("HUDPaint", "KvnEtoile_Cerveau", function()
	if not enCours or E.HUDCache or (E.PageActive and E.PageActive()) then return end
	local v = E.Voix[enCours.id]
	if not v then return end
	local reste = enCours.fin - CurTime()
	local a = math.Clamp(reste * 4, 0, 1) * 255
	local y = ScrH() - D.S(290)
	local f = D.Police("fort", 21)
	surface.SetFont(f)
	local tw = surface.GetTextSize(v.t)
	local fn = D.Police("titre", 18)
	surface.SetFont(fn)
	local nw = surface.GetTextSize("LE CERVEAU")
	local w = tw + nw + D.S(60)
	local x = ScrW() / 2 - w / 2
	draw.RoundedBox(D.S(10), x + D.S(4), y + D.S(4), w, D.S(46), Color(7, 17, 27, a))
	draw.RoundedBox(D.S(10), x, y, w, D.S(46), Color(D.Fond2.r, D.Fond2.g, D.Fond2.b, math.min(a, 240)))
	draw.SimpleText("LE CERVEAU", fn, x + D.S(18), y + D.S(23), Color(D.Or.r, D.Or.g, D.Or.b, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(v.t, f, x + D.S(36) + nw, y + D.S(23), Color(255, 255, 255, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end)



local function salut(et)
	local gangs = {}
	for _, m in ipairs(et.equipe or {}) do gangs[string.lower(m.gang or "")] = true end
	local n = 0
	for _ in pairs(gangs) do n = n + 1 end
	local nom = string.lower(et.nomEquipe or "")
	if n > 1 then

		local base = {}
		for g in pairs(gangs) do base[(g:gsub("^chef ", ""))] = true end
		local k = 0
		for _ in pairs(base) do k = k + 1 end
		if k > 1 then return "g_melange" end
	end
	if nom:find("mocro", 1, true) then return "g_mocro" end
	if nom:find("yakuza", 1, true) then return "g_yakuza" end
	if nom:find("bloodz", 1, true) then return "g_bloodz" end
	if nom:find("cripz", 1, true) then return "g_cripz" end
	if nom:find("mafi", 1, true) or nom:find("parrain", 1, true) then return "g_mafia" end
	return "g_famille"
end

E.SurMoment.menu_equipe = (function(avant)
	return function(t)
		if avant then avant(t) end
		local m = E.Equipier(LocalPlayer())
		if m and m.chef then E.Cerveau("equipe") end
	end
end)(E.SurMoment.menu_equipe)

hook.Add("KvnEtoile_Moment", "KvnEtoile_Cerveau", function(quoi, t)
	if quoi == "approche" then E.Cerveau("lancer")
	elseif quoi == "intro" then
		timer.Simple((t.duree or C.Alerte) + 0.2, function()
			E.Cerveau(salut(E.Etat))
			E.Cerveau("alerte")
		end)
	elseif quoi == "bouclage" then E.Cerveau("bouclage")
	elseif quoi == "caisse" then E.Cerveau("caisse", true)
	elseif quoi == "cabine" and t.sens == "bas" then timer.Simple(t.duree or C.Ascenseur, function() E.Cerveau("descente") end)
	elseif quoi == "lance" then
		if t.etat == "pose" then E.Cerveau("lance")
		elseif t.etat == "surchauffe" then
			if dites.surchauffe then E.Cerveau("surchauffe2", true) else E.Cerveau("surchauffe", true) end
		end
	elseif quoi == "assaut" then E.Cerveau("assaut", true)
	elseif quoi == "ouverture" then

		timer.Simple(C.Ouverture * 0.6, function() E.Cerveau("ouverture") end)
		timer.Simple(C.Ouverture + 9, function() if not E.Etat.etoilePrise then E.Cerveau("etoile") end end)
	elseif quoi == "helico" then
		if t.etat == "approche" then E.Cerveau("helico_approche", true)
		elseif t.etat == "pose" then E.Cerveau("helico_pose", true) end
	elseif quoi == "nego_sonne" then E.Cerveau("nego")
	elseif quoi == "une" then
		if t.reussi then E.Cerveau("reussi", true, true) else E.Cerveau("rate", true, true) end
	end
end)


local morts = {}
E.SurEtat.cerveau = function(et, ancien)
	if et.phase == "repos" then
		dites, morts, file_ = {}, {}, {}
		return
	end
	if et.phase ~= "casse" then return end
	for _, m in ipairs(et.equipe or {}) do
		if not m.vivant and not morts[m.sid or m.nom] then
			morts[m.sid or m.nom] = true
			E.Cerveau("mort", false, true)
		end
	end
	local n = et.nego
	if n and n.dernier and n.dernier.quoi == "otage" and n.dernier.oui and not dites["otage_" .. tostring(n.dernier.a)] then
		dites["otage_" .. tostring(n.dernier.a)] = true
		E.Cerveau("otage", false, true)
	end
end

hook.Add("Think", "KvnEtoile_CerveauChronos", function()
	local et = E.Etat
	if et.phase ~= "casse" or not braqueur() then return end
	if et.assautA and not et.assautDonne then
		local reste = et.assautA - CurTime()
		if reste <= 60 and reste > 55 then E.Cerveau("assaut_1min") end
		if reste <= 10 and reste > 7 then E.Cerveau("assaut_10", true) end
	end
	local h = et.helico or {}
	if h.etat == "pose" and h.a then
		local reste = h.a + C.HelicoAttente - CurTime()
		if reste <= 10 and reste > 7 then E.Cerveau("helico_10", true) end
	end
end)


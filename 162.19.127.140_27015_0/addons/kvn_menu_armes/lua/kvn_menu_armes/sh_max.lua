-- oink.industries
-- lua source: addons/kvn_menu_armes/lua/kvn_menu_armes/sh_max.lua
































KVN_MA = KVN_MA or {}
local M = KVN_MA
M.Max = M.Max or {}
local X = M.Max










M.Lignes = {
	{ id = "degats", nom = "Dégâts", sens = 1, max = 60 },
	{ id = "cadence", nom = "Cadence", sens = 1, max = 900 },
	{ id = "portee", nom = "Portée", sens = 1, unite = " m", max = 60 },
	{ id = "recul", nom = "Recul", sens = -1, max = 250 },
	{ id = "visee", nom = "Visée", sens = -1, unite = " ms", max = 400 },
	{ id = "chargeur", nom = "Chargeur", sens = 1, max = 50 },


	{ id = "recharge", nom = "Recharge", sens = -1, unite = " s", decimales = 1, max = 5 },
}


function X.Lire(arme)
	local function v(n)
		local ok, x = pcall(arme.GetProcessedValue, arme, n, true)
		return ok and tonumber(x) or nil
	end
	local s = {}
	s.degats = v("DamageMax")
	s.cadence = v("RPM")
	local plombs = v("Num")
	if plombs and plombs > 1 then s.plombs = math.floor(plombs + 0.5) end

	local rec, up, cote = v("Recoil"), v("RecoilUp"), v("RecoilSide")
	if rec then s.recul = rec * ((up or 1) + (cote or 1)) / 2 * 100 end
	local ads = v("AimDownSightsTime")
	if ads then s.visee = ads * 1000 end
	local portee = v("RangeMin")
	if portee then s.portee = portee * ((ARC9 and ARC9.HUToM) or 0.0254) end
	s.chargeur = v("ClipSize")
	local rt = v("ReloadTime")
	if rt then
		local ok, duree = pcall(arme.GetAnimationTime, arme, "reload")
		if ok and tonumber(duree) and duree > 0 then s.recharge = rt * duree end
	end
	return s
end


local function mieux(d, a, b)
	if a == nil or b == nil then return false end
	local eps = math.max(math.abs(b) * 0.0005, d.decimales and 0.0005 or 0.005)
	if d.sens == 1 then return a > b + eps end
	return a < b - eps
end
X.Mieux = mieux

local function noeudDe(att)
	local n = { Installed = att or nil, ToggleNum = 1, SubAttachments = {} }
	local at = att and ARC9.GetAttTable(att)
	if at and at.Attachments then
		for k = 1, #at.Attachments do n.SubAttachments[k] = { SubAttachments = {} } end
	end
	return n
end


function X.ArbreNu(arme, origines)
	local t = {}
	for i = 1, #(arme.Attachments or {}) do t[i] = noeudDe(origines and origines[i] or nil) end
	return t
end


local function copier(s)
	local n = { Installed = s.Installed or nil, ToggleNum = s.ToggleNum or 1, SubAttachments = {} }
	local at = n.Installed and ARC9.GetAttTable(n.Installed)
	if at and at.Attachments then
		for k = 1, #at.Attachments do
			local sub = istable(s.SubAttachments) and s.SubAttachments[k]
			n.SubAttachments[k] = istable(sub) and copier(sub) or { SubAttachments = {} }
		end
	end
	return n
end
function X.ArbreDe(arme)
	local t = {}
	for i, s in ipairs(arme.Attachments or {}) do t[i] = copier(s) end
	return t
end



function X.Poser(t, c, p, origines)
	if not t[c.i] then return end
	if p.via then
		t[c.i] = noeudDe(p.via)
		if t[c.i].SubAttachments[1] then t[c.i].SubAttachments[1] = noeudDe(p.att) end
	else
		t[c.i] = noeudDe(p.att)
	end
	for _, j in ipairs(c.exclus or {}) do
		if t[j] and t[j].Installed then t[j] = noeudDe(origines and origines[j] or nil) end
	end
end


local function porte(t, c, p)
	local n = t[c.i]
	if not n then return false end
	if p.via then
		local s = n.SubAttachments and n.SubAttachments[1]
		return n.Installed == p.via and s ~= nil and s.Installed == p.att
	end
	return n.Installed == p.att
end
X.Porte = porte


function X.Monter(arme, t)
	arme:DoInvalidateCache()
	arme:BuildSubAttachments(table.Copy(t))
	arme:DoInvalidateCache()
end






function X.Garder(arme)
	local g = {}
	for i, s in ipairs(arme.Attachments or {}) do g[i] = { s.Installed, s.ToggleNum, s.SubAttachments } end
	return g
end

function X.Rendre(arme, g)
	for i, s in ipairs(arme.Attachments or {}) do
		local x = g[i]
		if x then s.Installed, s.ToggleNum, s.SubAttachments = x[1], x[2], x[3] end
	end


	arme:DoInvalidateCache()
	if isfunction(arme.BuildAttachmentAddresses) then arme:BuildAttachmentAddresses() end
	if isfunction(arme.BuildMergeSlots) then arme:BuildMergeSlots(arme.Attachments) end
	arme:DoInvalidateCache()
end






local function elaguer(arme)
	if not isfunction(arme.SlotInvalid) then return false end
	local saute = false
	local function voir(slot)
		if not istable(slot) then return end
		local att = slot.Installed
		if att then
			local retire = ARC9.GetAttTable(att) == nil
			if not retire then
				local ok, r = pcall(arme.SlotInvalid, arme, slot)

				retire = (not ok) or r == true
			end
			if not retire and istable(slot.MergeSlotAddresses) and isfunction(arme.LocateSlotFromAddress) then
				for _, adresse in ipairs(slot.MergeSlotAddresses) do
					local ok, autre = pcall(arme.LocateSlotFromAddress, arme, adresse)
					if ok and istable(autre) and autre.Installed then retire = true end
				end
			end
			if retire then
				slot.Installed = false
				slot.SubAttachments = nil
				saute = true
			end
		end

		if istable(slot.SubAttachments) then
			for _, sous in ipairs(slot.SubAttachments) do voir(sous) end
		end
	end
	for _, slot in ipairs(arme.Attachments or {}) do voir(slot) end
	return saute
end




local function tenir(arme, t, origines)
	for _ = 1, 4 do
		X.Monter(arme, t)
		if not elaguer(arme) then return t end
		local t2 = X.ArbreDe(arme)
		for i, n in ipairs(t2) do
			local o = origines and origines[i]

			if not n.Installed and o and t[i] and t[i].Installed ~= o then t2[i] = noeudDe(o) end
		end
		t = t2
	end
	return nil
end
X.Tenir = tenir




local function acceptee(arme, c, p)
	local slot = arme.Attachments[c.i]
	if not slot then return false end
	local att = p.via or p.att

	arme.DependentCache = nil
	if not p.verrou and isfunction(arme.CanAttach) then
		local ok, peut = pcall(arme.CanAttach, arme, slot.Address, att, slot, true)
		if ok then return peut ~= false end
	end
	local at = ARC9.GetAttTable(att) or {}
	local ok, r = pcall(arme.GetSlotBlocked, arme, slot)
	if ok and r then return false end
	ok, r = pcall(arme.WouldConflict, arme, att, at)
	if ok and r then return false end
	ok, r = pcall(arme.GetAttBlocked, arme, at)
	if ok and r then return false end
	return true
end




local function fournisseurs(arme, cases, c, p, pris)
	local at = p.t or ARC9.GetAttTable(p.att)
	local demande = at and at.RequireElements
	if not (istable(demande) and #demande > 0) then return nil end
	local ok, eles = pcall(arme.GetElements, arme)
	if not ok or not istable(eles) then return nil end
	for _, groupe in ipairs(demande) do
		local l, possible = {}, true
		for _, el in ipairs(istable(groupe) and groupe or { groupe }) do
			if not eles[el] then
				local trouve
				for _, c2 in ipairs(cases) do
					if c2 ~= c and not pris[c2] and not trouve then
						for _, q in ipairs(c2.pieces) do
							local qt = q.t or ARC9.GetAttTable(q.att)
							local active = qt and qt.ActivateElements
							if q.att == el or (istable(active) and table.HasValue(active, el)) then
								trouve = { c = c2, p = q }
								break
							end
						end
					end
				end
				if trouve then l[#l + 1] = trouve else possible = false end
			end
		end
		if possible and #l > 0 then return l end
	end
	return nil
end








function X.Calculer(arme, cases, origines, ceder)
	local n, reprises = 0, 0

	local function compte()
		n = n + 1
		if ceder then ceder() end
	end
	local function evaluer(t)
		X.Monter(arme, t)
		local v = X.Lire(arme)
		compte()
		return v
	end
	local nu = X.ArbreNu(arme, origines)
	local base = evaluer(nu)

	local effets = {}
	for _, c in ipairs(cases) do
		for _, p in ipairs(c.pieces) do
			local t = table.Copy(nu)
			X.Poser(t, c, p, origines)
			effets[p] = evaluer(t)
		end
	end



	local function glouton(d, cand)
		local id = d.id
		local T, cur = nu, base[id]
		local pris, disputees = {}, {}
		for _ = 1, 3 do
			local change = false
			for _, x in ipairs(cand) do
				if not pris[x.c] then
					for _, y in ipairs(x.l) do
						X.Monter(arme, T)
						local essai, avec
						if acceptee(arme, x.c, y.p) then
							essai = table.Copy(T)
							X.Poser(essai, x.c, y.p, origines)
						else

							local f = fournisseurs(arme, cases, x.c, y.p, pris)
							if f then
								local t2, ok = table.Copy(T), true
								for _, z in ipairs(f) do
									X.Monter(arme, t2)
									if not acceptee(arme, z.c, z.p) then
										ok = false
										break
									end
									X.Poser(t2, z.c, z.p, origines)
								end
								if ok then
									X.Monter(arme, t2)
									if acceptee(arme, x.c, y.p) then
										X.Poser(t2, x.c, y.p, origines)
										essai, avec = t2, f
									end
								end
							end
						end
						if not essai then
							disputees[x.c] = true
						else

							local reste = tenir(arme, essai, origines)
							if reste ~= essai then disputees[x.c] = true end
							if reste and porte(reste, x.c, y.p) then
								local v = X.Lire(arme)[id]
								compte()
								if mieux(d, v, cur) then
									T, cur, change = reste, v, true
									pris[x.c] = y.p
									for _, z in ipairs(avec or {}) do pris[z.c] = z.p end

									for c2, p2 in pairs(pris) do
										if not porte(T, c2, p2) then
											pris[c2] = nil
											disputees[c2] = true
										end
									end
									break
								end
							else
								compte()
							end
						end
					end
				end
			end
			if not change then break end
		end
		return T, cur, pris, disputees
	end


	local res = { base = base, max = {}, arbres = {}, pieces = {} }
	for _, d in ipairs(M.Lignes) do
		local id = d.id
		local T, cur, pris = nu, base[id], {}
		if cur ~= nil then


			local cand = {}
			for _, c in ipairs(cases) do
				local l = {}
				for _, p in ipairs(c.pieces) do
					local v = effets[p] and effets[p][id]
					if v ~= nil and mieux(d, v, cur) then l[#l + 1] = { p = p, v = v } end
				end
				if #l > 0 then
					table.sort(l, function(a, b)
						if a.v ~= b.v then
							if d.sens == 1 then return a.v > b.v end
							return a.v < b.v
						end
						return tostring(a.p.att) < tostring(b.p.att)
					end)
					cand[#cand + 1] = { c = c, l = l, gain = math.abs(l[1].v - cur) }
				end
			end
			table.sort(cand, function(a, b)
				if a.gain ~= b.gain then return a.gain > b.gain end
				return (a.c.i or 0) < (b.c.i or 0)
			end)
			local disputees
			T, cur, pris, disputees = glouton(d, cand)


			local faites = 0
			for k, x in ipairs(cand) do
				if k > 1 and disputees[x.c] and faites < 4 then
					faites, reprises = faites + 1, reprises + 1
					local ordre = { x }
					for _, y in ipairs(cand) do
						if y ~= x then ordre[#ordre + 1] = y end
					end
					local T2, cur2, pris2 = glouton(d, ordre)
					if mieux(d, cur2, cur) then T, cur, pris = T2, cur2, pris2 end
				end
			end
		end
		res.max[id], res.arbres[id] = cur, T
		local l = {}
		for c, p in pairs(pris) do l[#l + 1] = tostring(c.id or c.i) .. ":" .. tostring(p.att) end
		table.sort(l)
		res.pieces[id] = l
	end
	res.n, res.reprises = n, reprises
	return res
end


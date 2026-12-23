-- oink.industries
-- lua source: addons/kvn_urssaf/lua/kvn_urssaf/cl_avis.lua







KvnUrssaf = KvnUrssaf or {}
local A = {}
KvnUrssaf.Avis = A

local E = { html = nil, pret = false, file = {}, actif = false, phase = nil, clicker = false, contestable = false, inopine = false }

local function js(code)
	if E.pret and IsValid(E.html) then E.html:RunJavascript(code) else E.file[#E.file + 1] = code end
end
local function versPage(op, t)
	local json = util.TableToJSON(t or {}) or "{}"
	json = string.gsub(json, "\226\128\168", "\\u2028")
	json = string.gsub(json, "\226\128\169", "\\u2029")
	js("kvn.recevoir('" .. op .. "'," .. json .. ")")
end
local function avecReste(t, champ, sortie)
	local c = table.Copy(t or {})
	if isnumber(c[champ]) then c[sortie or "reste"] = math.max(0, c[champ] - CurTime()) end
	return c
end

local function clicker(v)
	if E.clicker == v then return end
	E.clicker = v
	gui.EnableScreenClicker(v)
end


local function majCurseur()
	local besoin = E.actif and (E.phase == "avis" or E.phase == "enveloppe_choix" or (E.phase == "releve" and E.inopine) or (E.phase == "verdict" and E.contestable))
	clicker(besoin and true or false)
end

if IsValid(KvnUrssaf.AvisHTML) then KvnUrssaf.AvisHTML:Remove() end

local ACTIONS = {
	pret = function() end,
	avis = function(d)
		local choix = tostring(d.choix or "")
		if choix ~= "presenter" and choix ~= "refuser" and choix ~= "enveloppe" then return end
		KvnUrssaf.Envoyer(KvnUrssaf.OP.AVIS_CHOIX, { choix = choix, montant = math.floor(tonumber(d.montant) or 0) })
		E.phase = "attente"
		majCurseur()
	end,
	contester = function()
		KvnUrssaf.Envoyer(KvnUrssaf.OP.CONTESTER, {})
		E.contestable = false
		majCurseur()
	end,
	avis_ferme = function() A.Fermer() end,
}

local function page()
	if IsValid(E.html) then return E.html end
	if not KvnUrssaf.PageHTML then return nil end
	E.pret, E.file = false, {}
	local h = vgui.Create("DHTML")
	h:SetPos(0, 0)
	h:SetSize(ScrW(), ScrH())
	h:SetAllowLua(false)
	h:SetMouseInputEnabled(true)
	h:SetKeyboardInputEnabled(false)
	h:AddFunction("gmod", "action", function(nom, json)
		local f = ACTIONS[tostring(nom)]
		if not f then return end
		local d = isstring(json) and util.JSONToTable(json) or {}
		local ok, err = pcall(f, d or {})
		if not ok then ErrorNoHalt("[Kaven URSSAF] avis, action " .. tostring(nom) .. " : " .. tostring(err) .. "\n") end
	end)
	h:AddFunction("gmod", "son", function(nom) if KvnUrssaf.Sons then KvnUrssaf.Sons.Jouer(tostring(nom)) end end)
	h.OnDocumentReady = function(self)
		E.pret = true
		self:RunJavascript("document.documentElement.style.zoom=" .. (ScrH() / 1080) .. ";kvn.mode('avis');")
		local attente = E.file
		E.file = {}
		for _, code in ipairs(attente) do self:RunJavascript(code) end
	end
	h:SetHTML(KvnUrssaf.PageHTML())
	E.html = h
	KvnUrssaf.AvisHTML = h
	return h
end

hook.Add("OnScreenSizeChanged", "KvnUrssaf_Avis", function()
	if IsValid(E.html) then
		E.html:SetSize(ScrW(), ScrH())
		if E.pret then E.html:RunJavascript("document.documentElement.style.zoom=" .. (ScrH() / 1080)) end
	end
end)



local function toucheAvis(bind)
	if not E.actif or not (E.phase == "avis" or E.phase == "enveloppe_choix") then return nil end
	bind = string.Trim(string.lower(input.TranslateAlias(bind) or bind))
	local n = tonumber(string.match(bind, "^slot(%d)$"))
	if n and n >= 1 and n <= 3 then return n end
end




local enveloppes = {}
local function envelopperTouches()
	local t = hook.GetTable().PlayerBindPress or {}
	for nom, f in pairs(t) do
		if nom ~= "KvnUrssaf_Avis" and not enveloppes[nom] and isfunction(f) then
			enveloppes[nom] = f
			hook.Add("PlayerBindPress", nom, function(ply, bind, presse, ...)
				if presse and toucheAvis(bind) then return true end
				return f(ply, bind, presse, ...)
			end)
		end
	end
end
local function rendreTouches()
	local t = hook.GetTable().PlayerBindPress or {}
	for nom, f in pairs(enveloppes) do
		if t[nom] then hook.Add("PlayerBindPress", nom, f) end
	end
	enveloppes = {}
end

hook.Add("PlayerBindPress", "KvnUrssaf_Avis", function(_, bind, presse)
	if not presse then return end
	local n = toucheAvis(bind)
	if n then
		js("kvn.touche(" .. n .. ")")
		if n == 2 and E.phase == "avis" then E.phase = "enveloppe_choix" end
		return true
	end
end)


local function surveillerTouches(v)
	if v then
		timer.Create("KvnUrssaf_ToucheAvis", 0.25, 0, function()
			local besoin = E.actif and (E.phase == "avis" or E.phase == "enveloppe_choix")
			if besoin then envelopperTouches() elseif next(enveloppes) then rendreTouches() end
		end)
	else
		timer.Remove("KvnUrssaf_ToucheAvis")
		if next(enveloppes) then rendreTouches() end
	end
end

function A.Fermer()
	E.actif, E.phase, E.contestable = false, nil, false
	surveillerTouches(false)
	majCurseur()
	if IsValid(E.html) then E.html:Remove() end
	E.html, E.pret, E.file = nil, false, {}
end



local OPS
local function branche()
	local OP = KvnUrssaf.OP
	if not OP then return false end
	OPS = {
		[OP.CONTROLE] = function(t)
			if t.role ~= "cible" then return end
			if not E.actif then page() surveillerTouches(true) end
			E.actif = true
			E.inopine = t.inopine == true
			local c = avecReste(t, "fin")
			local p = LocalPlayer()
			c.solde = IsValid(p) and p.getDarkRPVar and (p:getDarkRPVar("money") or 0) or 0
			if t.phase == "avis" then E.phase = "avis"
			elseif t.phase == "releve" then E.phase = "releve"
			elseif t.phase == "enveloppe" then E.phase = "attente" end
			versPage("controle", c)
			majCurseur()
		end,
		[OP.RELEVE] = function(t)
			if not E.actif or t.lignes then return end
			E.phase = "releve"
			versPage("releve", avecReste(t, "fin"))
			majCurseur()
		end,
		[OP.SURLIGNAGE] = function(t) if E.actif then versPage("surlignage", t) end end,
		[OP.VERDICT] = function(t)
			if not E.actif then return end
			E.phase = "verdict"
			E.contestable = t.contestable == true
			versPage("verdict", avecReste(t, "finContestation", "resteContestation"))
			majCurseur()
		end,
		[OP.CONTESTATION] = function(t)
			if not E.actif then return end
			E.contestable = false
			versPage("contestation", t)
			majCurseur()
		end,
		[OP.FIN] = function(t)
			if not E.actif then return end
			versPage("fin", t)
			if E.phase ~= "verdict" then

				timer.Simple(1, function() if E.phase ~= "verdict" then A.Fermer() end end)
			end
		end,
	}
	return true
end

hook.Add("KvnUrssaf_Recu", "KvnUrssaf_Avis", function(op, t)
	if not OPS and not branche() then return end
	local f = OPS[op]
	if not f then return end
	local ok, err = pcall(f, t)
	if not ok then ErrorNoHalt("[Kaven URSSAF] avis, message " .. tostring(op) .. " : " .. tostring(err) .. "\n") end
end)



hook.Add("OnPauseMenuShow", "KvnUrssaf_Avis", function()
	if E.actif and E.phase == "verdict" and not E.contestable then A.Fermer() end
end)


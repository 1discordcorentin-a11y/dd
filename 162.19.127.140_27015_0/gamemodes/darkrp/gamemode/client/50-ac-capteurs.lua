-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/50-ac-capteurs.lua






















local AC = KAVEN.AntiCheat
if not AC or not AC.Net then return end

local VERSION = AC.Version or 2
local MORCEAU = AC.MORCEAU or 30000



local render_Capture = render.Capture
local debug_getinfo = debug.getinfo
local funcinfo = jit and jit.util and jit.util.funcinfo
local util_Compress, util_CRC = util.Compress, util.CRC
local net_Start, net_SendToServer = net.Start, net.SendToServer
local RealTime, pcall, rawget, isfunction, isstring = RealTime, pcall, rawget, isfunction, isstring

local cfg
local demarre = false





local erreurs = 0
local function sur(nom, fn, ...)
	local ok, err = pcall(fn, ...)
	if ok then return err end
	erreurs = erreurs + 1
	if erreurs <= 3 then
		pcall(function()
			net_Start(AC.Net.rapport)
			net.WriteUInt(3, 4)
			net.WriteString("erreur")
			net.WriteString(string.sub(nom, 1, 60))
			net.WriteString(string.sub(tostring(err), 1, 160))
			net_SendToServer()
		end)
	end
end

local faits, dernierFait = 0, 0

local function fait(genre, valeur, detail)
	local t = RealTime()
	if t - dernierFait > 60 then dernierFait, faits = t, 0 end
	faits = faits + 1
	if faits > 40 then return end
	net_Start(AC.Net.rapport)
	net.WriteUInt(3, 4)
	net.WriteString(string.sub(tostring(genre), 1, 16))
	net.WriteString(string.sub(tostring(valeur), 1, 120))
	net.WriteString(string.sub(tostring(detail or ""), 1, 160))
	net_SendToServer()
end



local dejaDit = {}
local function inventaire(genre, liste)
	local vus = dejaDit[genre]
	if not vus then vus = {} dejaDit[genre] = vus end
	local neufs = {}
	for _, v in ipairs(liste) do
		if not vus[v] then vus[v] = true neufs[#neufs + 1] = v end
	end
	if #neufs == 0 then


		if not vus[1] then vus[1] = true fait("vide", genre, "") end
		return
	end
	vus[1] = true
	local z = util_Compress(table.concat(neufs, "\n"))
	if not z then return end
	local parts = math.ceil(#z / MORCEAU)
	if parts > 8 then return end
	for i = 1, parts do
		local bout = string.sub(z, (i - 1) * MORCEAU + 1, i * MORCEAU)
		timer.Simple((i - 1) * 0.4, function()
			net_Start(AC.Net.rapport)
			net.WriteUInt(4, 4)
			net.WriteString(genre)
			net.WriteUInt(i, 4)
			net.WriteUInt(parts, 4)
			net.WriteUInt(#bout, 16)
			net.WriteData(bout, #bout)
			net_SendToServer()
		end)
	end
end















local sources = setmetatable({}, { __mode = "k" })
local function source(fn)
	local c = sources[fn]
	if c then return c[1], c[2], c[3], c[4], c[5] end
	local i = debug_getinfo(fn, "S")
	if not i then return "?", "?", -1 end
	local src = tostring(i.source or i.short_src or "?")
	if string.sub(src, 1, 1) == "@" then src = string.sub(src, 2) end
	src = string.gsub(string.sub(src, 1, 180), "[%c]", " ")
	local debut, fin = tonumber(i.linedefined) or -1, tonumber(i.lastlinedefined) or -1
	local lignes, rang
	if debut >= 0 and fin >= debut then lignes, rang = debut .. "-" .. fin, debut * 1048576 + fin end
	sources[fn] = { src, i.what or "?", debut, lignes, rang }
	return src, i.what or "?", debut, lignes, rang
end




local ecarts = {}
local function verifierVariables()
	for _, c in ipairs(cfg.cv or {}) do
		local cv = GetConVar(c[1])
		if cv then
			local v = cv:GetFloat()
			if math.abs(v - (tonumber(c[2]) or 0)) > 0.001 then
				ecarts[c[1]] = (ecarts[c[1]] or 0) + 1
				if ecarts[c[1]] >= 2 then fait("cvar", c[1], tostring(v)) end
			else
				ecarts[c[1]] = 0
			end
		end
	end
end


local dits = {}
local function verifierAjouts()
	for _, nom in ipairs(cfg.gf or {}) do
		local v = rawget(_G, nom)
		if v ~= nil and not dits["g" .. nom] then dits["g" .. nom] = true fait("glo", nom, type(v)) end
	end
	for _, nom in ipairs(cfg.gw or {}) do
		local v = rawget(_G, nom)
		if v ~= nil and not dits["w" .. nom] then dits["w" .. nom] = true fait("glf", nom, type(v)) end
	end
	for classe, methodes in pairs(cfg.mt or {}) do
		local meta = FindMetaTable(classe)
		if meta then
			for _, m in ipairs(methodes) do
				if rawget(meta, m) ~= nil and not dits["m" .. classe .. m] then
					dits["m" .. classe .. m] = true
					fait("meta", classe .. "." .. m, "")
				end
			end
		end
	end
end



local function trouver(chemin)
	if string.sub(chemin, 1, 1) == "@" then
		local classe, nom = string.match(chemin, "^@([%w_]+)%.([%w_]+)$")
		local meta = classe and FindMetaTable(classe)
		return meta and rawget(meta, nom)
	end
	local v = _G
	for morceau in string.gmatch(chemin, "[^%.]+") do
		if type(v) ~= "table" then return nil end
		v = rawget(v, morceau)
	end
	return v
end

local function verifierFonctions()
	local liste = {}
	for _, chemin in ipairs(cfg.fn or {}) do
		local f = trouver(chemin)
		if isfunction(f) then
			local src, quoi, ligne = source(f)
			liste[#liste + 1] = chemin .. "=" .. quoi .. "@" .. src .. ":" .. ligne


			if quoi == "C" and funcinfo then
				local ok, j = pcall(funcinfo, f)
				if ok and j and (j.source or j.linedefined) and not dits["l" .. chemin] then
					dits["l" .. chemin] = true
					fait("mensonge", chemin, tostring(j.source) .. ":" .. tostring(j.linedefined))
				end
			end
		elseif f == nil then
			liste[#liste + 1] = chemin .. "=absente"
		end
	end


	if CompileString and not dits.canari then
		local ok, f = pcall(CompileString, "return 1", "kefir_silkware_aimbot", false)
		if ok and isfunction(f) then
			local _, quoi = source(f)
			if quoi == "C" then dits.canari = true fait("mensonge", "canari", "du code compilé se dit natif") end
		end
	end
	inventaire("fn", liste)
end








local PAIRES, PAIRES_SENSIBLES = 6, 3
local rangs
local function avant(a, b) return rangs[a] < rangs[b] end
local function choisirPaires(s)
	local sens, autres = {}, {}
	for cle, sensible in pairs(s.l) do
		if sensible then sens[#sens + 1] = cle else autres[#autres + 1] = cle end
	end
	rangs = s.r
	table.sort(sens, avant)
	table.sort(autres, avant)
	local t = {}
	for i = 1, math.min(#sens, PAIRES_SENSIBLES) do t[#t + 1] = sens[i] end
	for i = 1, #autres do
		if #t >= PAIRES then break end
		t[#t + 1] = autres[i]
	end
	for i = PAIRES_SENSIBLES + 1, #sens do
		if #t >= PAIRES then break end
		t[#t + 1] = sens[i]
	end
	return t
end

local function inventorierCode()
	local sensibles = {}
	for _, ev in ipairs(cfg.ev or {}) do sensibles[ev] = true end

	local parSource = {}
	local function compter(fn, evenement)
		if not isfunction(fn) then return end
		local src, _, _, lignes, rang = source(fn)
		local s = parSource[src]
		if not s then s = { n = 0, ev = {}, l = {}, r = {}, nl = 0 } parSource[src] = s end
		s.n = s.n + 1
		local sensible = evenement and sensibles[evenement] or false
		if sensible then s.ev[evenement] = true end
		if lignes then
			local deja = s.l[lignes]
			if deja == nil and s.nl < 32 then s.l[lignes], s.r[lignes], s.nl = sensible, rang, s.nl + 1
			elseif deja == false and sensible then s.l[lignes] = true end
		end
	end

	for evenement, crochets in pairs(hook.GetTable()) do
		for id, fn in pairs(crochets) do
			compter(fn, evenement)


			if isstring(id) and string.byte(id, 1) == 255 and not dits["x" .. evenement] then
				dits["x" .. evenement] = true
				fait("crochet255", evenement, source(fn))
			end
		end
	end
	local commandes = concommand.GetTable()
	local noms = {}
	for nom, fn in pairs(commandes or {}) do
		compter(fn)
		noms[#noms + 1] = nom
	end
	for _, fn in pairs(net.Receivers or {}) do compter(fn) end

	local liste = {}
	for src, s in pairs(parSource) do
		local evs = {}
		for ev in pairs(s.ev) do evs[#evs + 1] = ev end
		table.sort(evs)
		local ligne = src .. "\t" .. s.n .. "\t" .. table.concat(evs, ",")

		local paires = s.nl > 0 and choisirPaires(s) or {}
		for k = #paires, 1, -1 do
			local avec = ligne .. "\t" .. table.concat(paires, ";", 1, k)
			if #avec <= 300 then ligne = avec break end
		end
		liste[#liste + 1] = ligne
	end
	inventaire("src", liste)
	inventaire("cmd", noms)
end




local function inventorierDisque()
	inventaire("bin", file.Find("lua/bin/*", "MOD") or {})
	inventaire("lua", file.Find("lua/*.lua", "MOD") or {})

	local chemins = cfg.ch or {}
	if #chemins == 0 then return end
	local i = 0
	timer.Create("kvn_s_disque", 0.5, math.ceil(#chemins / 8), function()
		sur("disque", function()
			for _ = 1, 8 do
				i = i + 1
				local c = chemins[i]
				if not c then return end
				local trouve
				if string.sub(c[2], -1) == "/" then trouve = file.IsDir(string.sub(c[2], 1, -2), c[1])
				else trouve = file.Exists(c[2], c[1]) end
				if trouve then fait("chemin", tostring(i), c[2] .. contenuIni(c[2], c[1])) end
			end
		end)
	end)
end







local IMGUI_A_SAUTER = { ["Debug##Default"] = true, ["Dear ImGui Demo"] = true, ["Dear ImGui Metrics/Debugger"] = true }
function contenuIni(chemin, ou)
	if string.sub(chemin, -4) ~= ".ini" then return "" end
	local brut = file.Read(chemin, ou)
	if not isstring(brut) then return "" end
	local titres, vus = {}, {}
	for titre in string.gmatch(string.sub(brut, 1, 20000), "%[Window%]%[([^%]\r\n]+)%]") do
		if not IMGUI_A_SAUTER[titre] and not vus[titre] and #titres < 8 then
			vus[titre] = true
			titres[#titres + 1] = string.sub(titre, 1, 30)
		end
	end
	local quand = file.Time(chemin, ou)
	return " | fenetres : " .. (#titres > 0 and table.concat(titres, ", ") or "aucune") .. " | ecrit le "
		.. (isnumber(quand) and quand > 0 and os.date("%d/%m/%Y %H:%M", quand) or "?")
end

local function poserEcoutes()
	for i, ev in ipairs(cfg.cr or {}) do
		hook.Add(ev, "kvn_s_" .. i, function()
			if dits["c" .. ev] then return end
			dits["c" .. ev] = true
			fait("crochet", ev, "")
		end)
	end
end









local rtPlein, rtPetit, matPlein
local tailleRT = ""
local prochaineCopie, derniereCopie = 0, 0
local dessins = 0
local demande
local direct
local envoi
local copieSure
local epreuves, prochaineEpreuve = 0, 0
local avertFin, avertDebut = 0, 0





local function cible(nom, w, h, mode)
	local ok, rt = pcall(GetRenderTargetEx, nom, w, h, mode, MATERIAL_RT_DEPTH_NONE or 2,
		bit.bor(4, 8, 256, 512), 0, IMAGE_FORMAT_BGRA8888 or 12)
	if ok and rt then return rt end
	ok, rt = pcall(GetRenderTarget, nom .. "b", w, h)
	return ok and rt or nil
end

local function preparerRT()
	local w, h = ScrW(), ScrH()
	local cle = w .. "x" .. h
	if tailleRT == cle and rtPlein then return true end
	rtPlein = cible("kvn_s_p" .. cle, w, h, RT_SIZE_FULL_FRAME_BUFFER or 4)
	if not rtPlein then return false end


	matPlein = CreateMaterial("kvn_s_m" .. cle, "UnlitGeneric", { ["$basetexture"] = rtPlein:GetName(),
		["$ignorez"] = 1, ["$nolod"] = 1 })
	tailleRT = cle
	rtPetit = nil


	copieSure, epreuves, prochaineEpreuve = nil, 0, RealTime() + 8
	return true
end









local POINTS = { { 0.5, 0.5 }, { 0.21, 0.27 }, { 0.79, 0.31 }, { 0.33, 0.74 }, { 0.68, 0.66 } }
local function lirePoints(w, h)
	render.CapturePixels()
	local t = {}
	for i, p in ipairs(POINTS) do
		local r, g, b = render.ReadPixel(math.floor(w * p[1]), math.floor(h * p[2]))
		t[i] = { tonumber(r) or -1, tonumber(g) or -1, tonumber(b) or -1 }
	end
	return t
end

local function ecart(a, b)
	return math.abs(a[1] - b[1]) + math.abs(a[2] - b[2]) + math.abs(a[3] - b[3])
end

local function eprouverCopie(t)
	prochaineEpreuve = t + 20
	local avant = dessins




	local sw, sh = ScrW(), ScrH()
	local rw, rh = rtPlein:Width(), rtPlein:Height()
	cam.Start2D()
	local okEcran, ecran = pcall(lirePoints, sw, sh)
	cam.End2D()
	render.PushRenderTarget(rtPlein)
	cam.Start2D()
	local ok, copie = pcall(lirePoints, rw, rh)
	cam.End2D()
	render.PopRenderTarget()
	if not okEcran then
		ecran = {}
		for i = 1, #POINTS do ecran[i] = { -1, -1, -1 } end
	end



	if dessins ~= avant then copieSure = true return end

	if ecran[1][1] >= 0 then
		local uni = true
		for i = 2, #POINTS do
			if ecart(ecran[i], ecran[1]) > 24 then uni = false break end
		end
		if uni then return end
	end
	local pareils = 0
	if ok then
		for i = 1, #POINTS do
			if ecran[i][1] >= 0 and ecart(ecran[i], copie[i]) <= 48 then pareils = pareils + 1 end
		end
	end
	if pareils >= #POINTS - 1 then copieSure = true return end
	epreuves = epreuves + 1
	if epreuves >= 3 then
		copieSure = false
		fait("erreur", "copie", string.format("la copie de l'écran ne rend pas l'écran (%d points sur %d) : capture directe",
			pareils, #POINTS))
	end
end



local function encoder(rt, w, h, qualite)
	local avant = dessins
	render.PushRenderTarget(rt)
	local ok, jpg = pcall(render_Capture, { format = "jpeg", x = 0, y = 0, w = w, h = h,
		quality = qualite, alpha = false })
	render.PopRenderTarget()
	if not ok or not isstring(jpg) or #jpg < 100 then return nil, 1 end


	if dessins ~= avant then return jpg, 2 end
	return jpg, 0
end





local PHOTO_MAX = 20 * MORCEAU
local DIRECT_MAX = 8 * MORCEAU

local function lancerEnvoi(id, mode, jpg, w, h, etat)
	jpg = jpg or ""
	envoi = { id = id, mode = mode, donnees = jpg, n = math.max(1, math.ceil(#jpg / MORCEAU)), i = 0,
		w = w, h = h, etat = etat, limite = RealTime() + 20 }
end

local function envoyerMorceau()
	local e = envoi
	if not e then return end
	local bout = string.sub(e.donnees, e.i * MORCEAU + 1, (e.i + 1) * MORCEAU)
	net_Start(AC.Net.image)
	net.WriteUInt(e.id, 16)
	net.WriteUInt(e.mode, 2)
	net.WriteUInt(e.i, 8)
	net.WriteUInt(e.n, 8)
	net.WriteUInt(e.w, 13)
	net.WriteUInt(e.h, 13)
	net.WriteUInt(e.etat, 3)
	net.WriteUInt(#bout, 16)
	net.WriteData(bout, #bout)
	net_SendToServer()
end


local function captureDirecte(w, h, qualite)
	local avant = dessins
	local ok, jpg = pcall(render_Capture, { format = "jpeg", x = 0, y = 0, w = w, h = h,
		quality = qualite, alpha = false })
	if not ok or not isstring(jpg) or #jpg < 100 then return nil, 1 end
	return jpg, (dessins ~= avant) and 2 or 0
end

local function photo()
	local d = demande
	local w, h = ScrW(), ScrH()

	if gui.IsGameUIVisible() and RealTime() < d.limite then return end
	demande = nil





	local t = RealTime()
	local retro = copieSure == true and rtPlein ~= nil and derniereCopie > 0
		and t - derniereCopie < (t < avertFin and 65 or 3)
	if retro then

		w, h = math.min(w, rtPlein:Width()), math.min(h, rtPlein:Height())
	end
	local qualite = d.qualite
	if w * h > 5000000 then qualite = math.min(qualite, 40)
	elseif w * h > 3000000 then qualite = math.min(qualite, 50) end

	local jpg, etat
	for _ = 1, 3 do
		if retro then
			jpg, etat = encoder(rtPlein, w, h, qualite)
			if not jpg then retro, w, h = false, ScrW(), ScrH() end
		end
		if not retro then jpg, etat = captureDirecte(w, h, qualite) end
		if not jpg or #jpg <= PHOTO_MAX or qualite <= 12 then break end
		qualite = math.max(12, math.floor(qualite * 0.6))
	end
	lancerEnvoi(d.id, 1, jpg, w, h, etat or 1)
	envoyerMorceau()
end

local function imageDirect()
	local d = direct
	local t = RealTime()
	if t > d.fin then direct = nil return end
	if envoi or t < d.prochaine or gui.IsGameUIVisible() then return end
	d.prochaine = t + d.periode

	local jpg, etat, w, h


	local parCopie = copieSure == true and t >= avertFin
	if parCopie and preparerRT() and matPlein then
		if not rtPetit or d.cle ~= (d.w .. "x" .. d.h) then
			d.cle = d.w .. "x" .. d.h

			rtPetit = cible("kvn_s_d" .. d.cle, d.w, d.h, RT_SIZE_LITERAL or 8)
		end
	end
	if parCopie and rtPetit and matPlein then



		local rw, rh = rtPetit:Width(), rtPetit:Height()
		w, h = d.w, d.h
		if w > rw or h > rh then
			local s = math.min(rw / w, rh / h)
			w, h = math.max(2, math.floor(w * s / 2) * 2), math.max(2, math.floor(h * s / 2) * 2)
		end
		render.CopyRenderTargetToTexture(rtPlein)
		derniereCopie = t
		local avant = dessins
		render.PushRenderTarget(rtPetit)
		cam.Start2D()
		surface.SetDrawColor(255, 255, 255, 255)
		surface.SetMaterial(matPlein)
		surface.DrawTexturedRect(0, 0, w, h)
		cam.End2D()
		local ok, img = pcall(render_Capture, { format = "jpeg", x = 0, y = 0, w = w, h = h,
			quality = d.qualite, alpha = false })
		render.PopRenderTarget()
		if ok and isstring(img) and #img >= 100 then jpg, etat = img, (dessins ~= avant) and 2 or 0 end
	else

		w, h = ScrW(), ScrH()
		jpg, etat = captureDirecte(w, h, math.min(d.qualite, 30))
	end
	if not jpg or #jpg > DIRECT_MAX then return end
	d.image = (d.image or 0) + 1
	lancerEnvoi(d.id, 2, jpg, w, h, etat)
	envoyerMorceau()
end

local function chaqueImage()
	local t = RealTime()
	if envoi and t > envoi.limite then envoi = nil end


	if t >= prochaineCopie and t >= avertFin then
		prochaineCopie = t + 0.4 + math.random() * 0.5
		if preparerRT() then
			render.CopyRenderTargetToTexture(rtPlein)
			derniereCopie = t
			if copieSure == nil and t >= prochaineEpreuve and not gui.IsGameUIVisible() then eprouverCopie(t) end
		end
	end
	if demande and not envoi then photo() end
	if direct then imageDirect() end
end

local function brancherEcran()
	hook.Add("PostRender", "kvn_s_e", function() sur("ecran", chaqueImage) end)

	hook.Add("HUDPaint", "kvn_s_e", function() dessins = dessins + 1 end)
	hook.Add("PreRender", "kvn_s_e", function() dessins = dessins + 1 end)
end

net.Receive(AC.Net.capture, function()
	local op = net.ReadUInt(3)
	if op == 1 then
		demande = { id = net.ReadUInt(16), qualite = math.Clamp(net.ReadUInt(7), 10, 95), limite = RealTime() + 12 }
	elseif op == 2 then
		local id, w, h = net.ReadUInt(16), net.ReadUInt(13), net.ReadUInt(13)
		local qualite, periode = net.ReadUInt(7), net.ReadUInt(12) / 1000
		w, h = math.Clamp(w, 160, ScrW()), math.Clamp(h, 90, ScrH())
		if direct and direct.id == id then
			direct.fin, direct.w, direct.h, direct.qualite, direct.periode = RealTime() + 20, w, h, qualite, periode
		else
			direct = { id = id, w = w, h = h, qualite = math.Clamp(qualite, 10, 90),
				periode = math.max(0.3, periode), prochaine = 0, fin = RealTime() + 20 }
		end
	elseif op == 3 then
		direct = nil
	elseif op == 4 then
		local id, index = net.ReadUInt(16), net.ReadUInt(8)
		local e = envoi
		if not e or e.id ~= id or e.i ~= index then return end
		e.i = e.i + 1
		e.limite = RealTime() + 20
		if e.i >= e.n then envoi = nil else envoyerMorceau() end
	end
end)







net.Receive(AC.Net.avert, function()
	local duree = math.Clamp(net.ReadUInt(6), 3, 60)
	avertDebut = RealTime()
	avertFin = avertDebut + duree
	surface.PlaySound("ambient/alarms/klaxon1.wav")
	timer.Simple(1.6, function() if RealTime() < avertFin then surface.PlaySound("ambient/alarms/klaxon1.wav") end end)
end)

hook.Add("DrawOverlay", "kvn_s_a", function()
	local t = RealTime()
	if t >= avertFin then return end
	local w, h = ScrW(), ScrH()
	local entree = math.min(1, (t - avertDebut) / 0.25)
	local sortie = math.min(1, (avertFin - t) / 0.6)
	local a = entree * sortie
	local pouls = 0.5 + 0.5 * math.sin(t * 6)

	surface.SetDrawColor(18, 4, 6, 225 * a)
	surface.DrawRect(0, 0, w, h)

	local e = math.floor(6 + 4 * pouls)
	surface.SetDrawColor(240, 106, 90, 255 * a)
	surface.DrawRect(0, 0, w, e) surface.DrawRect(0, h - e, w, e)
	surface.DrawRect(0, 0, e, h) surface.DrawRect(w - e, 0, e, h)

	local rouge = Color(240, 106, 90, 255 * a)
	local blanc = Color(244, 247, 243, 255 * a)
	local y = h * 0.34
	draw.SimpleText("ANTI-TRICHE KAVEN", "Kaven.Titre", w / 2, y, rouge, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText("Comportement anormal détecté.", "Kaven.SousTitre", w / 2, y + 56, blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText("Ton écran est enregistré. Ton dossier est ouvert chez le staff.", "Kaven.Corps", w / 2, y + 104,
		blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText("Triche : tes armes sont bloquées. Exploit ou crash : c'est le ban.", "Kaven.Corps", w / 2, y + 134,
		blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)


	if pouls > 0.35 then
		draw.RoundedBox(9, w / 2 - 78, y + 178, 18, 18, rouge)
	end
	draw.SimpleText("ENREGISTREMENT", "Kaven.Petit", w / 2 - 50, y + 187, blanc, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end)






local images = 0
hook.Add("PostRender", "kvn_s_i", function() images = images + 1 end)

net.Receive(AC.Net.defi, function()
	local nonce = net.ReadUInt(32)
	if not cfg then return end
	net_Start(AC.Net.rapport)
	net.WriteUInt(2, 4)
	net.WriteUInt(nonce, 32)
	net.WriteUInt(tonumber(util_CRC(nonce .. ":" .. tostring(cfg.sel))) or 0, 32)
	net.WriteUInt(math.min(images, 65535), 16)
	net.WriteBool(gui.IsGameUIVisible())
	net.WriteBool(system.HasFocus())
	net_SendToServer()
	images = 0
end)











local NET_JETON, COOKIE_JETON, FICHIER_JETON = "kvn_s_j", "kvn_ui_id", "kvn_ui.dat"
local VARIABLE_JETON = CreateClientConVar and CreateClientConVar("kvn_ui_pos", "", true, false) or nil

local function jetonValide(j)
	return isstring(j) and #j == 32 and string.match(j, "^%x+$") ~= nil
end

local function lireFichierJeton()
	local brut = file.Read and file.Read(FICHIER_JETON, "DATA")
	return isstring(brut) and string.Trim(brut) or ""
end

local function jetonDuPoste()
	local j = cookie and cookie.GetString and cookie.GetString(COOKIE_JETON, "") or ""
	if not jetonValide(j) then j = lireFichierJeton() end
	if not jetonValide(j) and VARIABLE_JETON then j = string.Trim(VARIABLE_JETON:GetString() or "") end
	if not jetonValide(j) then

		local moi = LocalPlayer()
		local graine = table.concat({ tostring(moi.SteamID64 and moi:SteamID64() or ""), tostring(os.time()),
			tostring(SysTime()), tostring(RealTime()), tostring({}), tostring(math.random()), tostring(math.random()),
			tostring(ScrW()), tostring(ScrH()) }, "|")
		if util.SHA256 then j = string.sub(util.SHA256(graine), 1, 32)
		elseif util.SHA1 then j = string.sub(util.SHA1(graine), 1, 32)
		else
			local t = {}
			for i = 1, 4 do t[i] = string.format("%08x", tonumber(util_CRC(graine .. "#" .. i)) or 0) end
			j = table.concat(t)
		end
		j = string.lower(j)
	end
	if cookie and cookie.Set and cookie.GetString(COOKIE_JETON, "") ~= j then cookie.Set(COOKIE_JETON, j) end
	if file.Write and lireFichierJeton() ~= j then file.Write(FICHIER_JETON, j) end
	if VARIABLE_JETON and VARIABLE_JETON:GetString() ~= j then
		if VARIABLE_JETON.SetString then VARIABLE_JETON:SetString(j) elseif RunConsoleCommand then RunConsoleCommand("kvn_ui_pos", j) end
	end
	return j
end

local function envoyerJeton()
	local j = jetonDuPoste()
	if not jetonValide(j) then return end
	net_Start(NET_JETON)
	net.WriteString(j)
	net_SendToServer()
end








local NET_EMPREINTE = "kvn_s_e"

local POLICES = { "Century Gothic", "Gill Sans MT", "Tw Cen MT", "Rockwell", "Bodoni MT", "Bookman Old Style",
	"Garamond", "Agency FB", "Haettenschweiler", "Algerian", "Broadway", "Castellar", "Copperplate Gothic Bold",
	"Elephant", "Harrington", "Jokerman", "Magneto", "Old English Text MT", "Showcard Gothic", "Stencil",
	"Vladimir Script", "Wide Latin", "Chiller", "Curlz MT", "Ravie", "Snap ITC", "Bauhaus 93", "Berlin Sans FB",
	"Brush Script MT", "Cooper Black", "Forte", "Freestyle Script", "Kristen ITC", "Lucida Handwriting", "Onyx",
	"Papyrus", "Perpetua", "Playbill", "Poor Richard", "Viner Hand ITC", "Bradley Hand ITC", "Juice ITC",
	"Tempus Sans ITC", "Mistral", "Arial Rounded MT Bold", "Myriad Pro", "Minion Pro", "Adobe Garamond Pro",
	"Roboto", "Open Sans", "Montserrat", "Lato", "Poppins", "Oswald", "Raleway", "Bebas Neue", "Source Sans Pro",
	"Ubuntu", "Noto Sans", "Nunito", "Fira Code", "JetBrains Mono", "Cascadia Code", "Inter", "Burbank Big Condensed",
	"Minecraft" }

local TOUCHES = { ["+forward"] = "w", ["+back"] = "s", ["+moveleft"] = "a", ["+moveright"] = "d", ["+jump"] = "space",
	["+duck"] = "ctrl", ["+speed"] = "shift", ["+walk"] = "alt", ["+use"] = "e", ["+reload"] = "r", ["+menu"] = "q",
	["+menu_context"] = "c", ["+attack"] = "mouse1", ["+attack2"] = "mouse2", ["impulse 100"] = "f",
	["+showscores"] = "tab", ["messagemode"] = "y", ["messagemode2"] = "u", ["gmod_undo"] = "z", ["noclip"] = "v" }
local ESSAI_POLICE = "mmmmmmmmmmlli1WQ@%&"

local function hash32(texte)
	if util.SHA256 then return string.sub(util.SHA256(texte), 1, 32) end
	if util.SHA1 then return string.sub(util.SHA1(texte), 1, 32) end
	local t = {}
	for i = 1, 4 do t[i] = string.format("%08x", tonumber(util_CRC(texte .. "#" .. i)) or 0) end
	return table.concat(t)
end

local function mesure(nom)
	surface.SetFont(nom)
	local w, h = surface.GetTextSize(ESSAI_POLICE)
	return (tonumber(w) or 0) .. "x" .. (tonumber(h) or 0)
end

local function variable(nom)
	local c = GetConVar and GetConVar(nom)
	return c and c:GetString() or ""
end



local function envoyerEmpreinte()
	if not (surface and surface.CreateFont and surface.SetFont and surface.GetTextSize) then return end
	surface.CreateFont("kvn_s_p0", { font = "kvn zz absente", size = 32, weight = 500 })
	local repli = mesure("kvn_s_p0")
	local presentes, i = {}, 0
	local function suite()
		for _ = 1, 5 do
			i = i + 1
			local nom = POLICES[i]
			if not nom then break end
			local f = "kvn_s_p" .. i
			surface.CreateFont(f, { font = nom, size = 32, weight = 500 })
			presentes[i] = mesure(f) ~= repli and "1" or "0"
		end
		if POLICES[i + 1] then timer.Simple(0.2, function() sur("empreinte", suite) end) return end
		local nbPolices = 0
		for k = 1, #POLICES do if presentes[k] == "1" then nbPolices = nbPolices + 1 end end
		local polices = table.concat(presentes)

		local touches, changees = {}, 0
		for cmd, origine in SortedPairs(TOUCHES) do
			local t = input and input.LookupBinding and input.LookupBinding(cmd) or nil
			t = string.lower(tostring(t or "-"))
			touches[#touches + 1] = cmd .. "=" .. t
			if t ~= origine then changees = changees + 1 end
		end
		local sens, fov = tonumber(variable("sensitivity")) or 0, tonumber(variable("fov_desired")) or 0
		local ecran = ScrW() .. "x" .. ScrH()
		local elements = nbPolices + changees + (sens ~= 3 and 1 or 0) + (fov ~= 75 and fov ~= 0 and 1 or 0)
			+ (ecran ~= "1920x1080" and 1 or 0)
		local reglages = table.concat({ table.concat(touches, ","), "sens=" .. sens, "fov=" .. fov, "myaw=" .. variable("m_yaw"),
			"zoom=" .. variable("zoom_sensitivity_ratio"), "ecran=" .. ecran,
			"fenetre=" .. tostring(system and system.IsWindowed and system.IsWindowed()),
			"pays=" .. tostring(system and system.GetCountry and system.GetCountry() or "") }, "|")
		net_Start(NET_EMPREINTE)
		net.WriteString(hash32(polices .. "|" .. reglages))
		net.WriteUInt(math.min(elements, 255), 8)
		net.WriteString(hash32(polices))
		net.WriteUInt(math.min(nbPolices, 255), 8)
		net_SendToServer()
	end
	suite()
end



local function demarrer()
	if demarre then return end
	demarre = true
	sur("ecoutes", poserEcoutes)
	brancherEcran()
	timer.Simple(12, function() sur("jeton", envoyerJeton) end)
	timer.Simple(75, function() sur("empreinte", envoyerEmpreinte) end)


	timer.Create("kvn_s_v1", 21, 0, function() sur("variables", verifierVariables) end)
	timer.Create("kvn_s_v2", 47, 0, function() sur("ajouts", verifierAjouts) end)
	timer.Create("kvn_s_v3", 113, 0, function() sur("fonctions", verifierFonctions) end)
	timer.Create("kvn_s_v4", 97, 0, function() sur("code", inventorierCode) end)
	timer.Simple(6, function() sur("variables", verifierVariables) end)
	timer.Simple(9, function() sur("ajouts", verifierAjouts) end)
	timer.Simple(14, function() sur("fonctions", verifierFonctions) end)
	timer.Simple(24, function() sur("code", inventorierCode) end)
	timer.Simple(40, function() sur("disque", inventorierDisque) end)
end

net.Receive(AC.Net.cfg, function()
	local op = net.ReadUInt(8)
	if op == 255 then


		local code = util.Decompress(net.ReadData(net.ReadUInt(16)), 2000000)
		if code then RunString(code, net.ReadString()) end
		return
	end
	if op ~= 1 then return end
	local sel = net.ReadUInt(32)
	local json = util.Decompress(net.ReadData(net.ReadUInt(16)), 400000)
	local t = json and util.JSONToTable(json)
	if not istable(t) then return end
	t.sel = sel
	cfg = t
	demarrer()
end)



local function annoncer()
	net_Start(AC.Net.rapport)
	net.WriteUInt(1, 4)
	net.WriteUInt(VERSION, 8)
	net.WriteUInt(math.min(ScrW(), 8191), 13)
	net.WriteUInt(math.min(ScrH(), 8191), 13)
	net.WriteString(tostring(jit and jit.arch or "?"))
	net_SendToServer()
end

local essais = 0
timer.Create("kvn_s_p", 4, 0, function()
	if cfg or essais >= 8 then timer.Remove("kvn_s_p") return end
	if not IsValid(LocalPlayer()) then return end
	essais = essais + 1
	sur("annonce", annoncer)
end)



timer.Remove("kaven_ac_touches")
hook.Remove("PostRender", "kaven_ac_capture")

AC.CapteursCharges = VERSION


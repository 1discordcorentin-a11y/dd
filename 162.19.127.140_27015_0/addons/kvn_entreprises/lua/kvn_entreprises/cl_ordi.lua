-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/cl_ordi.lua


























KvnEntreprises = KvnEntreprises or {}
local E = KvnEntreprises
E.Ordi = E.Ordi or {}
local API = E.Ordi
local NET = "kvn_ent_ordi"
local function cfg() return E.Config or {} end


API.PhotosChemin = "materials/kaven/entreprises/lieux/"
API.PhotosURL = "https://kavenrp.fr/entreprises/lieux/"


API.PhotosARefaire = {}




API.VitrineChemin = "materials/kaven/entreprises/vitrine/"
API.EmblemesChemin = "materials/kaven/entreprises/emblemes/"



local pageCache
function API.PageHTML()
	local W = E.OrdiWeb
	local n = W and tonumber(W.n)
	if not n or n < 1 then return nil end
	if pageCache and pageCache.e == W.empreinte then return pageCache.html end
	for i = 1, n do if not isstring(W[i]) then return nil end end
	pageCache = { e = W.empreinte, html = table.concat(W, "", 1, n) }
	return pageCache.html
end



local session = nil
local chambre = {}
local photos = {}
local clics = {}
local nClics = 0

local function versPage(type_, donnees)
	if session and session.source == "chambre" then
		if IsValid(chambre.html) and chambre.pret then
			chambre.html:RunJavascript("if(window.KO)KO.recevoir(" .. string.format("%q", type_) .. "," .. util.TableToJSON({ donnees }) .. "[0])")
		end
		return
	end
	if isfunction(API.VersPage) then API.VersPage(type_, donnees) end
end
API.VersPageActive = versPage

local function son(nom)
	local p = LocalPlayer()
	local s = ({ ok = { "garrysmod/ui_return.wav", 0.35 }, erreur = { "common/wpn_denyselect.wav", 0.4 }, clic = { "garrysmod/ui_click.wav", 0.4 },
		achat = { "garrysmod/save_load4.wav", 0.55 } })[nom]
	if s and IsValid(p) then p:EmitSound(s[1], 60, 100, s[2], CHAN_STATIC) end
end

local function entier(v, a, b)
	v = math.floor(tonumber(v) or -1)
	if v < a or v > b then return nil end
	return v
end
local function oui(v) return (v == true or v == 1 or v == "1" or v == "true") and 1 or 0 end

local function ordre(nom, op, a, b, s)
	if not (E.Ordre and op) then return end
	local c = E.Ordre(op, a or 0, b or 0, s or "")
	clics[c] = nom
	nClics = nClics + 1
	if nClics > 64 then clics, nClics = { [c] = nom }, 1 end
end




local function etat(t)
	local out = {}
	for k, v in pairs(t or {}) do out[k] = v end
	local p = LocalPlayer()
	if IsValid(p) then
		out.pseudo = p:Nick()
		out.portefeuille = p.getDarkRPVar and p:getDarkRPVar("money") or nil
		local pos = p:GetPos()
		out.pos = { math.floor(pos.x), math.floor(pos.y) }
	end
	local K = KAVEN and KAVEN.Credits and KAVEN.Credits.Etat
	out.kristaux = K and tonumber(K.solde) or nil
	return out
end

local function demanderExtra(d)
	d = d or {}
	local crit = ({ ca_semaine = 1, niveau = 2, prestige = 3 })[d.critere] or 1
	net.Start(NET)
	net.WriteUInt(1, 3)
	net.WriteUInt(crit, 4)
	net.WriteUInt(d.portee == "general" and 1 or 0, 4)
	net.SendToServer()
end

local function pousserLogo(id)
	local KL = E.Logo
	local ref = KL and KL.ParEntreprise and KL.ParEntreprise[tonumber(id) or -1]
	if not ref then return end
	for _, ext in ipairs({ "png", "jpg" }) do
		local f = "kvn_ent/logos/" .. ref .. "." .. ext
		if file.Exists(f, "DATA") then
			local o = file.Read(f, "DATA")
			if o and #o > 0 then
				versPage("logo", { id = id, src = "data:image/" .. (ext == "png" and "png" or "jpeg") .. ";base64," .. util.Base64Encode(o, true) })
			end
			return
		end
	end
	if KL.Materiau then KL.Materiau(ref) end
end

local function demarrer(source)
	session = { source = source, photos = 0, logos = {} }
	local t = E.Moi

	versPage("mode", source == "ordi" and isfunction(API.TabletteOuverte) and API.TabletteOuverte() and "tablette" or source)
	if source == "ordi" then
		if t and not t.aucune and t.domaine and API.Statique then
			session.domaine = t.domaine
			versPage("statique", API.Statique(t.domaine))
		end
		if t then versPage("etat", etat(t)) end
		if t and t.id then session.logos[t.id] = true pousserLogo(t.id) end
		if E.Ordre then E.Ordre(E.Ops.DEMANDE, 0, 1) end
		demanderExtra()
	end
end



local O = E.Ops or {}
local LIGNES = { A = 1, B = 2, C = 3 }
local A = {}

A.encaisser = function() ordre("encaisser", O.ENCAISSER) end
A.niveau = function(d) ordre("niveau", O.NIVEAU, 0, oui(d.confirme)) end
A.prestige = function(d) ordre("prestige", O.PRESTIGE, 0, oui(d.confirme)) end
A.materiel = function(d) local l = LIGNES[d.ligne] if l then ordre("materiel", O.MATERIEL, l, oui(d.confirme)) end end
A.sauter = function(d) ordre("sauter", O.SAUTER, d.quoi == "formation" and 2 or 1) end
A.embaucher = function(d) local p = entier(d.poste, 2, 6) if p then ordre("embaucher", O.EMBAUCHER, p, oui(d.confirme)) end end
A.former = function(d) local p = entier(d.poste, 2, 6) if p then ordre("former", O.FORMER, p, oui(d.confirme)) end end
A.renvoyer = function(d) local p = entier(d.poste, 2, 6) if p then ordre("renvoyer", O.RENVOYER, p) end end
A.stock = function(d) local u = entier(d.unites, 1, 65535) if u then ordre("stock", O.STOCK, u, oui(d.confirme)) end end
A.auto_stock = function(d) ordre("auto_stock", O.AUTO_STOCK, oui(d.on)) end
A.relancer = function(d) local i = entier(d.index, 1, 9) if i then ordre("relancer", O.RELANCER, i, 1) end end
A.revendre = function(d) ordre("revendre", O.REVENDRE, 0, 0, E.Couper(tostring(d.nom or ""), 64)) end
A.acheter = function(d)
	for i, id in ipairs(cfg().Ordre or {}) do
		if id == d.domaine then ordre("acheter", O.ACHETER, i) return end
	end
end
A.demande = function() if E.Ordre then E.Ordre(O.DEMANDE, 0, 1) end end
A.extra = function(d) demanderExtra(d) end




local ORDRES_COMMANDE = { pause = 1, reprendre = 2, choisir = 3, abandonner = 4 }
A.commande = function(d)
	local op = ORDRES_COMMANDE[tostring(d.ordre or "")]
	if not op then return end
	local i = 0
	if op == 3 then
		i = entier(d.i, 1, 15)
		if not i or type(d.i) ~= "number" then return end
	end
	net.Start(NET)
	net.WriteUInt(7, 3)
	net.WriteUInt(op, 4)
	net.WriteUInt(i, 4)
	net.SendToServer()
end


A.contrat = function(d)
	local quoi = ({ proposer = 1, accepter = 2, refuser = 3, annuler = 4 })[tostring(d.quoi or "")]
	local id = entier(d.id, 1, 4294967295)
	if not (quoi and id) then return end
	net.Start(NET)
	net.WriteUInt(6, 3)
	net.WriteUInt(quoi, 4)
	net.WriteUInt(0, 4)
	net.WriteUInt(id, 32)
	net.SendToServer()
end


A.soiree = function(d)
	local quel = entier(d.ordre, 0, 3)
	if not quel then return end
	local theme = entier(d.theme, 0, 7) or 0
	local minutes = entier(d.minutes, 0, 31) or 0
	net.Start("kvn_ent_boite_ordre")
	net.WriteUInt(quel, 2)
	net.WriteUInt(theme, 3)
	net.WriteUInt(minutes, 5)
	net.SendToServer()
end
A.nom = function(d)
	local nom = E.Couper(tostring(d.nom or ""), 40)
	if #nom < 3 then return end
	net.Start("kvn_ent_nom")
	net.WriteString(nom)
	net.SendToServer()
	timer.Simple(1.5, function() if session then demanderExtra() end end)
end
A.logo = function(d)
	local lien = string.sub(tostring(d.lien or ""), 1, 400)
	if not string.match(lien, "^https://[%w%.%-]+/") then return end
	net.Start("kvn_ent_logo_deposer")
	net.WriteString(lien)
	net.SendToServer()
	timer.Simple(3, function() if session then demanderExtra() end end)
end
A.photos = function(d)
	if type(d.ids) ~= "table" then return end
	for i = 1, math.min(#d.ids, 12) do
		local id = d.ids[i]
		if isstring(id) and #id <= 40 and string.match(id, "^[%w_]+$") and session and session.photos < 160 then
			session.photos = session.photos + 1
			local src = photos[id]
			local vitrine, embleme = string.match(id, "^vitrine_([%w_]+)$"), string.match(id, "^embleme_(%w+)$")
			if API.PhotosARefaire[id] then
				src = false
			elseif src == nil and (vitrine or embleme) then

				local jpg = vitrine ~= nil and string.sub(vitrine, 1, 5) == "fond_"
				local chemin = vitrine and (API.VitrineChemin .. vitrine .. (jpg and ".jpg" or ".png")) or (API.EmblemesChemin .. embleme .. ".png")
				local o = file.Exists(chemin, "GAME") and file.Read(chemin, "GAME")
				if o and #o > 0 then
					src = (jpg and "data:image/jpeg;base64," or "data:image/png;base64,") .. util.Base64Encode(o, true)
					photos[id] = src
				else
					src = false
				end
			elseif src == nil then
				local chemin = API.PhotosChemin .. id .. ".jpg"
				local o = file.Exists(chemin, "GAME") and file.Read(chemin, "GAME")


				if o and #o > 0 then
					src = "data:image/jpeg;base64," .. util.Base64Encode(o, true)
					photos[id] = src
				else
					src = API.PhotosURL .. id .. ".jpg"
				end
			end
			versPage("photo", { id = id, src = src })
		end
	end
end
A.y_aller = function(d)
	local x, y, z = tonumber(d.x), tonumber(d.y), tonumber(d.z)
	local id = tostring(d.lieu or "")
	if id == "chambre_commerce" then
		local e = ents.FindByClass("kvn_ent_chambre")[1]
		if IsValid(e) then local p = e:GetPos() x, y, z = p.x, p.y, p.z end
	end
	if not (x and y) or math.abs(x) > 32768 or math.abs(y) > 32768 then return end
	API.Repere(Vector(x, y, (z or 0) + 40), E.Couper(tostring(d.nom or "Destination"), 48), "y_aller")
	if isfunction(API.TabletteOuverte) and API.TabletteOuverte() then API.Tablette.Fermer()
	elseif isfunction(API.Fermer) then API.Fermer() end
end
A.clavier = function()
	local h = session and session.source == "chambre" and chambre.html
	if IsValid(h) then h:RequestFocus() end
end
A.rendu = function(d) API.Rendre(d) end
A.pret = function() end

local function action(nom, json, source)
	nom = tostring(nom or "")
	if string.sub(nom, 1, 6) == "tenue_" or string.sub(nom, 1, 9) == "vehicule_" then return end
	local f = A[nom]
	if not f then return end
	local d = isstring(json) and #json <= 4000 and util.JSONToTable(json) or nil
	f(istable(d) and d or {}, source)
end

hook.Add("KvnEnt_OrdiAction", "KvnEnt_OrdiPage", function(nom, json)
	if not session then demarrer("ordi") end
	local ok, err = pcall(action, nom, json, "ordi")
	if not ok then ErrorNoHalt("[Entreprises] ordi, geste " .. tostring(nom) .. " : " .. tostring(err) .. "\n") end
end)



hook.Add("KvnEnt_OrdiOuvert", "KvnEnt_OrdiPage", function() demarrer("ordi") end)
hook.Add("KvnEnt_OrdiFerme", "KvnEnt_OrdiPage", function()
	if session and session.source == "ordi" then
		session = nil
		if E.Ordre then E.Ordre(E.Ops.DEMANDE, 0, 2) end
	end
end)

hook.Add("KvnEnt_Etat", "KvnEnt_OrdiPage", function(t)
	if not session then return end
	if session.source == "ordi" and t and t.domaine and t.domaine ~= session.domaine and API.Statique then
		session.domaine = t.domaine
		versPage("statique", API.Statique(t.domaine))
	end
	versPage("etat", etat(t))
end)

hook.Add("KvnEnt_Reponse", "KvnEnt_OrdiPage", function(clic, code, montant, texte)
	local nom = clics[clic]
	if not nom or not session then return end
	if code == "en_cours" then return end
	clics[clic] = nil
	versPage("reponse", { action = nom, code = code, montant = montant, texte = texte })

	local achat = nom == "acheter" and (code == "ok" or code == "licence") and session.source == "chambre"
	son(achat and "achat" or code == "ok" and "ok" or code == "confirmer" and "clic" or "erreur")
	if achat then
		timer.Simple(3.6, function() if session and session.source == "chambre" then API.FermerChambre() end end)
	end
end)



hook.Add("KvnEnt_BoiteProgramme", "KvnEnt_OrdiPage", function(ok, texte, genre, theme, debut)
	if not (session and session.source == "ordi") then return end
	local dans = (tonumber(debut) or 0) > 0 and math.max(0, math.floor(debut - CurTime())) or nil
	versPage("soiree", { ok = ok == true, texte = tostring(texte or ""), action = tonumber(genre) or 0, theme = tonumber(theme) or 0, dans = dans })
	if texte and texte ~= "" then son(ok and "ok" or "erreur") end
end)

hook.Add("KvnEnt_LogoArrive", "KvnEnt_OrdiPage", function()
	if not session then return end
	for id in pairs(session.logos or {}) do pousserLogo(id) end
end)

net.Receive(NET, function()
	local op = net.ReadUInt(3)
	local n = net.ReadUInt(16)
	if n < 1 or n > 60000 then return end
	local brut = net.ReadData(n)
	local json = brut and util.Decompress(brut, 262144)
	local t = json and util.JSONToTable(json)
	if not istable(t) then return end
	if op == 1 and session and session.source == "ordi" then
		versPage("extra", t)

		if istable(t.ordre) then son(t.ordre.ok and "ok" or "erreur") end
		local cl = t.classement and t.classement.top or {}
		for i = 1, math.min(#cl, 12) do
			local id = tonumber(cl[i].entreprise)
			if id and not session.logos[id] then session.logos[id] = true pousserLogo(id) end
		end
	elseif op == 2 then
		API.OuvrirChambre(t)
	elseif op == 3 then

		local x, y, z = tonumber(t.x), tonumber(t.y), tonumber(t.z)
		if x and y and math.abs(x) <= 32768 and math.abs(y) <= 32768 then
			API.Repere(Vector(x, y, (z or 0) + 40), E.Couper(tostring(t.nom or "Destination"), 48), t.quoi == "y_aller" and "y_aller" or "guidage")
		end
	end
end)



function API.FermerChambre(serveurSait)
	if IsValid(chambre.fond) then chambre.fond:Remove() end
	chambre = {}
	timer.Remove("KvnEnt_Chambre")
	if session and session.source == "chambre" then session = nil end
	if not serveurSait then
		net.Start(NET)
		net.WriteUInt(3, 3)
		net.WriteUInt(0, 4)
		net.WriteUInt(0, 4)
		net.SendToServer()
	end
end

function API.ChambreOuverte() return IsValid(chambre.fond) end

function API.OuvrirChambre(donnees)
	local page = API.PageHTML()
	if not page then return end
	if session and session.source == "ordi" then return end
	API.FermerChambre(true)
	local Me = isfunction(API.Inscrire) and API.Inscrire()
	if Me and Me.FermerAutres then Me.FermerAutres("entreprise_chambre") end
	local fond = vgui.Create("EditablePanel")
	fond:SetPos(0, 0)
	fond:SetSize(ScrW(), ScrH())
	fond.Paint = function() end
	local html = vgui.Create("DHTML", fond)
	html:Dock(FILL)
	html:SetAllowLua(false)
	local dernier = {}
	html.OnDocumentReady = function(self)
		if chambre.html ~= self then return end
		self:AddFunction("gmod", "action", function(nom, json)
			nom = tostring(nom or "")
			if nom == "fermer" then API.FermerChambre() return end
			local t = RealTime()
			for i = #dernier, 1, -1 do if t - dernier[i] > 1 then table.remove(dernier, i) end end
			if #dernier >= 5 or #nom > 40 then return end
			dernier[#dernier + 1] = t
			local ok, err = pcall(action, nom, json, "chambre")
			if not ok then ErrorNoHalt("[Entreprises] chambre, geste " .. tostring(nom) .. " : " .. tostring(err) .. "\n") end
		end)
		chambre.pret = true


		versPage("mode", "chambre")
		local z = math.min(ScrW() / 1920, ScrH() / 1080)
		self:RunJavascript(string.format("if(window.KO)KO.taille(%.2f,%.2f,%.5f)", ScrW() / z, ScrH() / z, z))

		local p = LocalPlayer()
		if istable(donnees) and IsValid(p) then
			donnees.portefeuille = p.getDarkRPVar and tonumber(p:getDarkRPVar("money")) or nil
			local K = KAVEN and KAVEN.Credits and KAVEN.Credits.Etat
			donnees.kristaux = K and tonumber(K.solde) or nil
		end
		versPage("chambre", donnees)
	end
	html:SetHTML(page)
	fond:MakePopup()
	fond:SetKeyboardInputEnabled(true)
	chambre = { fond = fond, html = html, pret = false }
	session = { source = "chambre", photos = 0, logos = {} }


	local bourse = {}
	timer.Create("KvnEnt_Chambre", 0.5, 0, function()
		local p, pnj = LocalPlayer(), ents.FindByClass("kvn_ent_chambre")[1]
		if not IsValid(p) or not p:Alive() or gui.IsGameUIVisible() or (IsValid(pnj) and p:GetPos():DistToSqr(pnj:GetPos()) > 400 * 400) then
			API.FermerChambre()
			return
		end
		if not chambre.pret then return end
		local K = KAVEN and KAVEN.Credits and KAVEN.Credits.Etat
		local m = p.getDarkRPVar and tonumber(p:getDarkRPVar("money")) or nil
		local k = K and tonumber(K.solde) or nil

		if not bourse.lu then bourse.lu, bourse.m, bourse.k = true, m, k return end
		if m ~= bourse.m or k ~= bourse.k then
			bourse.m, bourse.k = m, k
			versPage("bourse", { portefeuille = m, kristaux = k })
		end
	end)
end






hook.Remove("HUDPaint", "KvnEnt_OrdiRepere")


function API.Repere(pos, nom, quoi)
	local CM = E.Commandes
	if CM and isfunction(CM.RepereExterne) then CM.RepereExterne(pos, nom, quoi) end
end






local rendus = {}
local file_ = {}
local atelier, rt
local TAILLES = { vehicule = { 512, 256 }, tenue = { 256, 512 } }

local function modeleDe(d)
	local dom = E.Moi and E.Moi.domaine
	if d.quoi == "tenue" then
		local liste = cfg().TenuesEntreprise and cfg().TenuesEntreprise[dom]
		local def = liste and liste[entier(d.palier, 1, 5) or 1]
		for _, m in ipairs(def and def.modeles or {}) do
			if isstring(m.modele) and file.Exists(m.modele, "GAME") then return m.modele, m end
		end
	elseif d.quoi == "vehicule" then
		local V = cfg().Vehicules
		local id = tostring(d.modele or "")
		local m = V and V.Modeles and V.Modeles[id]
		if m and isstring(m.modele) and file.Exists(m.modele, "GAME") then
			local carro = entier(d.carrosserie, 1, 8) or 1
			local c = V.Couleurs and V.Couleurs[carro]

			local VC = E.VehiculesCl
			local pal = VC and VC.Etat and VC.Etat.paliers and VC.Etat.paliers[entier(d.palier, 1, 5) or 1]
			return m.modele, { couleur = c and c.c, dom = dom, id = id, carrosserie = carro, bande = pal and tonumber(pal.bande) or 3 }
		end
	end
end






function API.DistanceCadrage(mn, mx, lacet, fov, w, h, elev, marge)
	local th = math.tan(math.rad(fov / 2))
	local tv = th * math.min(0.75, h / w)
	local tl = math.min(th * 0.75 * w / h, th)
	local cx, cy, cz = (mn.x + mx.x) / 2, (mn.y + mx.y) / 2, (mn.z + mx.z) / 2
	local cl, sl = math.cos(math.rad(lacet)), math.sin(math.rad(lacet))
	local ce, se = math.cos(math.rad(elev)), math.sin(math.rad(elev))
	local dist = 0
	for i = 0, 7 do
		local x = (i % 2 == 0 and mn.x or mx.x) - cx
		local y = (math.floor(i / 2) % 2 == 0 and mn.y or mx.y) - cy
		local z = (i >= 4 and mx.z or mn.z) - cz
		local rx, ry = x * cl - y * sl, x * sl + y * cl
		local prof = -(rx * ce + z * se)
		local lat = ry
		local haut = -rx * se + z * ce
		dist = math.max(dist, math.abs(lat) / tl - prof, math.abs(haut) / tv - prof)
	end
	return dist * (marge or 1.08)
end

local CADRAGE = { lacet = 35, fov = 22, elev = 13 }


local function cadrer(p, w, h)
	local ent = p:GetEntity()
	if not IsValid(ent) then return end
	local mn, mx = ent:GetRenderBounds()
	if not (mn and mx) then return end
	local dist = API.DistanceCadrage(mn, mx, CADRAGE.lacet, CADRAGE.fov, w, h, CADRAGE.elev)
	local centre = LocalToWorld((mn + mx) / 2, angle_zero, vector_origin, Angle(0, CADRAGE.lacet, 0))
	local e = math.rad(CADRAGE.elev)
	p:SetFOV(CADRAGE.fov)
	p:SetCamPos(centre + Vector(math.cos(e), 0, math.sin(e)) * dist)
	p:SetLookAt(centre)
end

local function poser(p, quoi, modele, opts)
	p:SetModel(modele)
	local ent = p:GetEntity()
	if not IsValid(ent) then return false end
	if quoi == "tenue" then
		local seq = ent:LookupSequence("idle_all_01")
		if seq and seq > 0 then ent:ResetSequence(seq) ent:SetCycle(0.2) end
		if istable(opts) then
			if opts.skin then ent:SetSkin(opts.skin) end
			if isstring(opts.bodygroups) then ent:SetBodyGroups(opts.bodygroups) end
		end
		ent:SetAngles(Angle(0, 12, 0))
		p:SetFOV(24)
		p:SetCamPos(Vector(180, 0, 38))
		p:SetLookAt(Vector(0, 0, 36))
	else
		ent:SetAngles(Angle(0, CADRAGE.lacet, 0))
		local w, h = p:GetSize()
		cadrer(p, w, h)
		local c = istable(opts) and opts.couleur

		local VC = E.VehiculesCl
		local livree = istable(opts) and VC and VC.HabillerApercu and VC.HabillerApercu(ent, opts.dom, opts.id, opts.carrosserie, opts.bande)
		p:SetColor(not livree and c and c.r and (c.r + c.g + c.b < 700) and Color(c.r, c.g, c.b) or Color(255, 255, 255))



		p.PostDrawModel = livree and VC.DessinerApercu and function(_, e) VC.DessinerApercu(e) end or function() end
	end
	p:SetDirectionalLight(BOX_TOP, Color(255, 248, 235))
	p:SetDirectionalLight(BOX_FRONT, Color(170, 170, 170))
	p:SetAmbientLight(Color(70, 80, 85))
	return true
end

local function capturer(w, h, fond, photo, verifier)
	rt = rt or GetRenderTargetEx("kvn_ent_ordi_apercu_v1", 512, 512, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE, 256, 0, IMAGE_FORMAT_BGRA8888)
	render.PushRenderTarget(rt)
	render.Clear(fond, fond, fond, 255, true, true)
	cam.Start2D()
	local ok, err = pcall(atelier.PaintManual, atelier)
	cam.End2D()
	local vide = false
	if ok and verifier then
		vide = true
		render.CapturePixels()
		for x = 8, w - 8, 24 do
			for y = 8, h - 8, 24 do
				local r, g, b = render.ReadPixel(x, y)
				if r and g and b and r + g + b > 6 then vide = false break end
			end
			if not vide then break end
		end
	end
	local png = ok and photo and not vide and render.Capture({ format = "png", x = 0, y = 0, w = w, h = h, alpha = false }) or nil
	render.PopRenderTarget()
	if not ok then MsgN("[Entreprises] aperçu : " .. tostring(err)) end
	return png, vide
end

local function finirRendus()
	hook.Remove("PostRenderVGUI", "KvnEnt_OrdiApercu")
	if IsValid(atelier) then atelier:Remove() end
	atelier = nil
end

local function traiter()
	local d = file_[1]
	if not d or not session then file_ = {} finirRendus() return end
	if gui.IsGameUIVisible() then return end
	local taille = TAILLES[d.quoi]
	if not IsValid(atelier) then
		atelier = vgui.Create("DModelPanel")
		atelier:SetPaintedManually(true)
		atelier:SetMouseInputEnabled(false)
		atelier:SetKeyboardInputEnabled(false)
		atelier.LayoutEntity = function() end
	end
	if d.pose ~= true then
		atelier:SetSize(taille[1], taille[2])
		if not poser(atelier, d.quoi, d.modele, d.opts) then rendus[d.cle] = false table.remove(file_, 1) versPage("rendu", { quoi = d.quoi, palier = d.palier }) return end
		d.pose, d.n = true, 0
	end
	d.n = d.n + 1
	if d.quoi == "vehicule" then cadrer(atelier, taille[1], taille[2]) end
	if d.n <= 3 then capturer(taille[1], taille[2], 0) return end
	local n, vide = capturer(taille[1], taille[2], 0, true, true)
	if vide and d.n < 9 then return end
	local b = n and not vide and capturer(taille[1], taille[2], 255, true)
	table.remove(file_, 1)
	local r = (n and b) and { noir = util.Base64Encode(n, true), blanc = util.Base64Encode(b, true) } or false
	rendus[d.cle] = r
	versPage("rendu", { quoi = d.quoi, palier = d.palier, noir = r and "data:image/png;base64," .. r.noir or nil,
		blanc = r and "data:image/png;base64," .. r.blanc or nil })
	if #file_ == 0 then finirRendus() end
end



function API.Rendre(d)
	if not (session and TAILLES[d.quoi]) or #file_ >= 4 then return end
	local modele, opts = modeleDe(d)
	if not modele then versPage("rendu", { quoi = d.quoi, palier = d.palier }) return end
	local cle = d.quoi .. ":" .. modele .. ":" .. tostring(opts and opts.couleur and opts.couleur.r or "") .. ":" .. tostring(opts and opts.bodygroups or "")
		.. ":" .. tostring(opts and opts.dom or "") .. ":" .. tostring(opts and opts.bande or "")
	local r = rendus[cle]
	if r ~= nil then
		versPage("rendu", { quoi = d.quoi, palier = d.palier, noir = r and "data:image/png;base64," .. r.noir or nil, blanc = r and "data:image/png;base64," .. r.blanc or nil })
		return
	end
	file_[#file_ + 1] = { cle = cle, quoi = d.quoi, palier = entier(d.palier, 1, 5), modele = modele, opts = opts }
	hook.Add("PostRenderVGUI", "KvnEnt_OrdiApercu", traiter)
end


-- oink.industries
-- lua source: addons/kvn_casier/lua/kvn_casier/cl_casier.lua








KvnCasier = KvnCasier or {}
local KC = KvnCasier
KC.Ui = KC.Ui or {}
local U = KC.Ui


if IsValid(U.Hote) then U.Hote:Remove() end
U.Hote, U.Page, U.Pret, U.Ouvert, U.File, U.Clavier = nil, nil, false, false, {}, false
hook.Remove("Think", "kvn_casier_echap")
hook.Remove("PlayerBindPress", "kvn_casier_voix")

local OP = { OUVRIR = 1, CHERCHER = 2, DOSSIER = 3, APERCU = 4, SANCTION = 5, ANNULER = 6 }




local function config()
	local warns, bans, paliers = {}, {}, {}
	for _, r in ipairs(KC.RaisonsWarn) do warns[#warns + 1] = { id = r.id, nom = r.nom, gravite = r.gravite, serveur = r.serveur, aide = r.aide } end
	for _, r in ipairs(KC.RaisonsBan) do bans[#bans + 1] = { id = r.id, nom = r.nom, echelle = r.echelle, aide = r.aide } end
	for _, p in ipairs(KC.Paliers) do paliers[#paliers + 1] = { points = p.points, minutes = p.minutes } end
	return { warns = warns, bans = bans, paliers = paliers, pas = KC.PalierPas, fautesMax = KC.FautesMax,
		detailMin = KC.DetailMin, detailMax = KC.DetailMax, motifMin = KC.MotifMin }
end


local function pourJS(json)
	json = string.gsub(json, "\226\128\168", "\\u2028")
	return (string.gsub(json, "\226\128\169", "\\u2029"))
end

local function js(code)
	if IsValid(U.Page) then U.Page:QueueJavascript(code) end
end


local function zoneVerre()
	local s = math.min(ScrW() / 1920, ScrH() / 1080)
	local ox, oy = (ScrW() - 1920 * s) / 2, (ScrH() - 1080 * s) / 2
	local x, w = 360, 1200
	if not U.Staff then x, w = 460, 1000 end
	return { x = ox + x * s, y = oy + 140 * s, w = w * s, h = 800 * s, r = 24 * s }, s, ox, oy
end

local function placer()
	if not IsValid(U.Hote) then return end
	local _, s, ox, oy = zoneVerre()
	U.Hote:SetPos(0, 0)
	U.Hote:SetSize(ScrW(), ScrH())

	U.Page:SetPos(math.floor(ox), math.floor(oy))
	U.Page:SetSize(math.ceil(1920 * s), math.ceil(1080 * s))
	U.Echelle, U.Rond = s, nil
	U.Taille = ScrW() .. "x" .. ScrH()
	if U.Pret then js("Casier.echelle(" .. s .. ")") end
end



local flou = Material("pp/blurscreen")
local function flouter(force, passes)
	surface.SetMaterial(flou)
	surface.SetDrawColor(255, 255, 255, 255)
	for i = 1, passes do
		flou:SetFloat("$blur", force * i / passes)
		flou:Recompute()
		render.UpdateScreenEffectTexture()
		surface.DrawTexturedRect(0, 0, ScrW(), ScrH())
	end
end

local function rond(b)
	local p, n = {}, 8
	local coins = { { b.x + b.w - b.r, b.y + b.r, -90 }, { b.x + b.w - b.r, b.y + b.h - b.r, 0 }, { b.x + b.r, b.y + b.h - b.r, 90 }, { b.x + b.r, b.y + b.r, 180 } }
	for _, c in ipairs(coins) do
		for i = 0, n do
			local a = math.rad(c[3] + 90 * i / n)
			p[#p + 1] = { x = c[1] + math.cos(a) * b.r, y = c[2] + math.sin(a) * b.r }
		end
	end
	return p
end

local function peindreFond(w, h)
	flouter(7, 4)
	draw.NoTexture()
	surface.SetDrawColor(10, 26, 30, 200)
	surface.DrawRect(0, 0, w, h)
	U.Rond = U.Rond or rond(zoneVerre())
	render.ClearStencil()
	render.SetStencilEnable(true)
	render.SetStencilWriteMask(255) render.SetStencilTestMask(255) render.SetStencilReferenceValue(1)
	render.SetStencilCompareFunction(STENCIL_ALWAYS) render.SetStencilPassOperation(STENCIL_REPLACE)
	render.SetStencilFailOperation(STENCIL_KEEP) render.SetStencilZFailOperation(STENCIL_KEEP)
	render.OverrideColorWriteEnable(true, false)
	draw.NoTexture() surface.SetDrawColor(255, 255, 255, 255) surface.DrawPoly(U.Rond)
	render.OverrideColorWriteEnable(false, false)
	render.SetStencilCompareFunction(STENCIL_EQUAL) render.SetStencilPassOperation(STENCIL_KEEP)
	flouter(14, 4)
	render.SetStencilEnable(false)
end



local function envoyerNet(op, f)
	net.Start("kvn_casier")
	net.WriteUInt(op, 4)
	if f then f() end
	net.SendToServer()
end

local function ecrireIds(ids)
	local n = math.min(istable(ids) and #ids or 0, KC.FautesMax)
	net.WriteUInt(n, 3)
	for i = 1, n do net.WriteString(string.sub(tostring(ids[i]), 1, 32)) end
end

local ACTIONS = {}
function ACTIONS.pret(m)
	if m.version ~= KC.WebVersion then return end
	U.Pret = true
	placer()
	for _, f in ipairs(U.File) do f() end
	U.File = {}
end
function ACTIONS.fermer() KC.Fermer() end








local function appliquerClavier()
	if not (U.Ouvert and IsValid(U.Hote)) then return end
	U.Hote:SetKeyboardInputEnabled(U.Clavier == true)
	if U.Clavier and IsValid(U.Page) then U.Page:RequestFocus() end
end

function ACTIONS.clavier(m)
	U.Clavier = m.oui == true
	appliquerClavier()
end
function ACTIONS.dossier(m)
	envoyerNet(OP.DOSSIER, function() net.WriteString(string.sub(tostring(m.sid or ""), 1, 20)) end)
end
function ACTIONS.chercher(m)
	envoyerNet(OP.CHERCHER, function() net.WriteString(string.sub(tostring(m.texte or ""), 1, 64)) end)
end
function ACTIONS.apercu(m)
	envoyerNet(OP.APERCU, function()
		net.WriteUInt(m.genre == "ban" and 1 or 0, 1)
		net.WriteString(string.sub(tostring(m.cible or ""), 1, 20))
		ecrireIds(m.ids)
		net.WriteUInt(math.Clamp(math.floor(tonumber(m.req) or 0), 0, 65535), 16)
	end)
end
function ACTIONS.sanction(m)
	envoyerNet(OP.SANCTION, function()
		net.WriteUInt(m.genre == "ban" and 1 or 0, 1)
		net.WriteString(string.sub(tostring(m.cible or ""), 1, 20))
		ecrireIds(m.ids)
		net.WriteUInt(math.Clamp(math.floor(tonumber(m.req) or 0), 0, 65535), 16)
		net.WriteString(string.sub(tostring(m.detail or ""), 1, KC.DetailMax * 4))
		net.WriteString(string.sub(tostring(m.preuve or ""), 1, KC.PreuveMax * 4))
	end)
end
function ACTIONS.annuler(m)
	envoyerNet(OP.ANNULER, function()
		net.WriteUInt(m.genre == "ban" and 1 or 0, 1)
		net.WriteUInt(math.Clamp(math.floor(tonumber(m.id) or 0), 0, 4294967295), 32)
		net.WriteString(string.sub(tostring(m.motif or ""), 1, KC.MotifMax * 4))
	end)
end
function ACTIONS.lien(m)
	local u = tostring(m.url or "")
	if string.match(u, "^https?://[%w%.%-]+") and #u <= 300 then gui.OpenURL(u) end
end

local function depuisPage(json)
	local m = isstring(json) and util.JSONToTable(json)
	if not istable(m) or not isstring(m.op) then return end
	local f = ACTIONS[m.op]
	if f then
		local ok, err = pcall(f, m)
		if not ok then MsgN("[KAVEN] casier : " .. tostring(err)) end
	end
end



local function creer()
	if IsValid(U.Hote) then return true end
	if not KC.Web or #KC.Web == 0 or #KC.Web ~= (KC.WebMorceaux or -1) then
		MsgN("[KAVEN] casier : la page n'est pas arrivee (" .. tostring(KC.Web and #KC.Web) .. " morceaux).")
		return false
	end
	local hote = vgui.Create("EditablePanel")
	hote:SetVisible(false)
	hote.Paint = function(_, w, h) if U.Ouvert then peindreFond(w, h) end end
	hote.Think = function()
		if U.Taille ~= ScrW() .. "x" .. ScrH() then placer() end
	end
	local page = vgui.Create("DHTML", hote)
	page:SetAllowLua(false)
	page:SetMouseInputEnabled(true)
	page:SetKeyboardInputEnabled(true)
	function page:OnDocumentReady()
		self:AddFunction("casier", "envoyer", depuisPage)
		self:RunJavascript("window.Casier && Casier.pret();") timer.Create("kvn_casier_pret", 1, 20, function() if U.Pret or not IsValid(self) then timer.Remove("kvn_casier_pret") return end self:RunJavascript("window.Casier && Casier.pret();") end)
	end
	function page:ConsoleMessage(msg)


		msg = tostring(msg)
		if string.find(msg, "Error", 1, true) then MsgN("[KAVEN] casier, page : " .. msg) end
	end
	U.Hote, U.Page = hote, page
	placer()
	local html = table.concat(KC.Web)
	html = string.Replace(html, "/*DONNEES*/", "window.CASIER_CFG=" .. pourJS(util.TableToJSON(config()) or "{}") .. ";")
	page:SetHTML(html)
	return true
end

function KC.Fermer()
	if not U.Ouvert then return end
	U.Ouvert = false
	hook.Remove("Think", "kvn_casier_echap")
	hook.Remove("PlayerBindPress", "kvn_casier_voix")
	if IsValid(U.Hote) then
		U.Hote:SetVisible(false)
		U.Hote:SetMouseInputEnabled(false)
		U.Hote:SetKeyboardInputEnabled(false)
	end
end

local function montrer()
	if not IsValid(U.Hote) then return end
	local M = KAVEN and KAVEN.Menus
	if M and isfunction(M.FermerAutres) then M.FermerAutres("casier") end
	U.Ouvert = true
	U.Rond = nil
	U.Hote:SetVisible(true)
	U.Hote:MakePopup()
	U.Page:RequestFocus()
	appliquerClavier()


	hook.Add("PlayerBindPress", "kvn_casier_voix", function(_, bind, presse)
		if not presse then return end
		local b = string.lower(bind or "")
		if string.find(b, "voicerecord", 1, true) or string.find(b, "toggleconsole", 1, true) then return end
		return true
	end)

	local avant = false
	hook.Add("Think", "kvn_casier_echap", function()
		local bas = input.IsKeyDown(KEY_ESCAPE)
		if bas and not avant then
			if gui.IsGameUIVisible() then gui.HideGameUI() end
			js("Casier.echap()")
		elseif bas and gui.IsGameUIVisible() then
			gui.HideGameUI()
		end
		avant = bas
	end)
end


local function versPage(json, t)
	local function faire()
		if t == "ouvrir" then
			local m = util.JSONToTable(json)
			U.Staff = istable(m) and istable(m.droits) and m.droits.lire == true
			U.Rond = nil
		end
		js("Casier.recevoir(" .. pourJS(json) .. ")")
		if t == "ouvrir" then montrer() end
	end
	if U.Pret then faire() else U.File[#U.File + 1] = faire end
end

net.Receive("kvn_casier_rep", function()
	local n = net.ReadUInt(16)
	local json = util.Decompress(net.ReadData(n)) or ""
	local t = string.match(json, '^{"t":"(%w+)"') or string.match(json, '"t":"(%w+)"')
	if not t then return end
	if t == "ouvrir" and not creer() then return end
	if not IsValid(U.Page) then return end

	if t ~= "ouvrir" and not U.Ouvert then return end
	versPage(json, t)
end)


function KC.PeutSanctionnerLocal()
	local p = LocalPlayer()
	if not IsValid(p) then return false end
	local S = sam and sam.ranks
	local g = p:GetUserGroup() or "user"

	if (KC.GradesWarnEnPlus or {})[g] then return true end
	return S ~= nil and isfunction(S.inherits_from) and S.inherits_from(g, KC.GradeSanction) == true
end


function KC.Ouvrir(mode, sid64)
	envoyerNet(OP.OUVRIR, function()
		net.WriteUInt(mode == "warn" and 1 or mode == "ban" and 2 or 0, 2)
		net.WriteString(sid64 or "")
	end)
end

local function enregistrer()
	local M = KAVEN and KAVEN.Menus
	if M and isfunction(M.Enregistrer) then M.Enregistrer("casier", function() return U.Ouvert end, KC.Fermer) end
end
enregistrer()
hook.Add("InitPostEntity", "kvn_casier_menus", function() enregistrer() end)


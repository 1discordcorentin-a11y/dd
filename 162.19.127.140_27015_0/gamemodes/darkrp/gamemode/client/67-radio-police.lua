-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/67-radio-police.lua

















local CONVAR = "kvn_police_radio"


local INTERDITES = {
	"+forward", "+back", "+moveleft", "+moveright", "+jump", "+duck", "+speed", "+walk", "+use",
	"+attack", "+attack2", "+reload", "+showscores", "messagemode", "messagemode2", "toggleconsole",
	"cancelselect", "gm_showhelp", "gm_showteam", "gm_showspare1", "gm_showspare2", "+menu",
	"+menu_context", "invnext", "invprev", "lastinv",
}

local function reservee(code)
	return code == KEY_ESCAPE or code == KEY_F2 or code == KEY_F3 or code == KEY_ENTER or code == KEY_PAD_ENTER
		or code == KEY_BACKQUOTE or code == MOUSE_LEFT or code == MOUSE_RIGHT
		or code == MOUSE_WHEEL_UP or code == MOUSE_WHEEL_DOWN
end


local function bindDeJeu(code)
	local b = input.LookupKeyBinding(code)
	if not isstring(b) then return nil end
	b = string.lower(string.Trim(b))
	if b == "" then return nil end
	local premier = string.match(b, "^[^%s;]+") or b
	for _, x in ipairs(INTERDITES) do
		if premier == x then return b end
	end
	if string.match(premier, "^slot%d") then return b end
	return nil
end

local function nomTouche(code)
	local P = KvnPolice and KvnPolice.Pages
	if P and P.NomTouche then return P.NomTouche(code) end
	return string.upper(input.GetKeyName(code) or "?")
end


local function enfoncees()
	local t = {}
	for code = 1, MOUSE_5 do
		if input.IsButtonDown(code) then t[code] = true end
	end
	return t
end


local function poser(code)
	if not code or reservee(code) then
		return { ok = false, message = "Cette touche est réservée. Prends-en une autre." }
	end
	local b = bindDeJeu(code)
	if b then
		return { ok = false, message = "Cette touche sert à jouer (" .. b .. "). Prends-en une autre." }
	end
	local cc = GetConVar("kvn_police_radio_couper")
	local j = cc and cc:GetInt() or 0
	if code == (j > 0 and j or KEY_J) then
		return { ok = false, message = "Cette touche coupe la radio. Prends-en une autre." }
	end
	local cv = GetConVar(CONVAR)
	if cv then cv:SetInt(code) else RunConsoleCommand(CONVAR, tostring(code)) end
	local t = { code = code, nom = nomTouche(code) }
	return { ok = true, message = "Radio : touche " .. t.nom .. ". Maintiens-la pour parler à toute la police.", touche = t }
end



local capture

local function finir(s, r)
	capture = nil
	local P = KvnPolice and KvnPolice.Pages
	if not (P and s) then return end
	if r and r.touche then P.VersPage(s, "donnees", { touche = r.touche }) end
	if r then P.VersPage(s, "retour", { ok = r.ok, message = r.message }) end

	if IsValid(s.html) then s.html:RunJavascript("if(typeof rendreRadio==='function'){capture=false;rendreRadio();}") end
end

local function nouvelle()
	if not capture then return nil end
	local maintenant = enfoncees()
	local choix
	for code in pairs(maintenant) do
		if not capture.deja[code] then

			local modif = code == KEY_LSHIFT or code == KEY_RSHIFT or code == KEY_LCONTROL or code == KEY_RCONTROL
				or code == KEY_LALT or code == KEY_RALT
			if not choix or (choix.modif and not modif) then choix = { code = code, modif = modif } end
		end
	end

	for code in pairs(capture.deja) do
		if not maintenant[code] then capture.deja[code] = nil end
	end
	return choix and choix.code
end

hook.Add("Think", "kaven_radio_police_touche", function()
	if not capture then return end
	local s = capture.session
	local P = KvnPolice and KvnPolice.Pages
	if not (P and P.Session and P.Session() == s) or RealTime() > capture.fin then
		capture = nil
		return
	end
	local code = nouvelle()
	if not code then return end
	if code == KEY_ESCAPE then finir(s, nil) return end
	if code == MOUSE_LEFT or code == MOUSE_RIGHT then return end
	finir(s, poser(code))
end)

local function envelopper()
	local P = KvnPolice and KvnPolice.Pages
	local def = P and P.Defs and P.Defs.menu
	if not (def and isfunction(def.action)) then return false end
	if def.action == def.KavenAction then return true end
	local origine = def.action
	def.action = function(s, nom, d)
		if nom == "capture" then
			if istable(d) and d.actif == true then
				capture = { session = s, deja = enfoncees(), fin = RealTime() + 15 }
			else
				capture = nil
			end
			return origine(s, nom, d)
		end
		if nom == "touche" then


			if capture and capture.session == s then
				local code = nouvelle()
				if code and code ~= MOUSE_LEFT and code ~= MOUSE_RIGHT then
					if code == KEY_ESCAPE then finir(s, nil) else finir(s, poser(code)) end
				end
				return
			end
		end
		return origine(s, nom, d)
	end
	def.KavenAction = def.action
	return true
end








local CONVAR_COUPER = "kvn_police_radio_couper"
local cvCouper = CreateClientConVar(CONVAR_COUPER, tostring(KEY_J), true, false,
	"Touche qui coupe ou rallume la radio de police (J par defaut)")
local coupee = false

local function toucheCouper()
	local v = cvCouper:GetInt()
	return (v and v > 0) and v or KEY_J
end

local function couper(etat)
	coupee = etat == true
	net.Start("kvn_radio_coupee")
	net.WriteBool(coupee)
	net.SendToServer()
	local K = KvnPolice
	if coupee and K and K.Radio and K.Radio.parleurs then
		for e, p in pairs(K.Radio.parleurs) do
			if not p.moi then K.Radio.parleurs[e] = nil end
		end
	end
	local p = LocalPlayer()
	if IsValid(p) then
		p:EmitSound(coupee and "npc/metropolice/vo/off1.wav" or "npc/metropolice/vo/on1.wav", 0, 100, 0.5, CHAN_AUTO)
	end
	local H = K and K.Hud
	if H and H.Indice then
		local t = nomTouche(toucheCouper())
		H.Indice(coupee and ("Radio coupée · [" .. t .. "] La rallumer") or ("Radio rallumée · [" .. t .. "] La couper"), 3)
	end
end

hook.Add("PlayerButtonDown", "kaven_radio_couper", function(ply, code)
	if code ~= toucheCouper() or ply ~= LocalPlayer() or not IsFirstTimePredicted() then return end
	if capture then return end
	local H = KvnPolice and KvnPolice.Hud
	if not (H and H.EnService and H.EnService()) or H.Demo then return end
	if gui.IsGameUIVisible() or gui.IsConsoleVisible() or IsValid(vgui.GetKeyboardFocus()) then return end
	if H.MenuOuvert and H.MenuOuvert() then return end
	couper(not coupee)
end)


local function envelopperSons()
	local K = KvnPolice
	local H = K and K.Hud
	local op = H and H.OP and H.OP("RADIO_PARLE")
	if not (H and isfunction(H.SonRadio) and isfunction(H.SonRadioAutre) and op and K.Recevoir
		and isfunction(K.Recevoir[op])) then return false end
	if H.KavenRadioCoupee then return true end
	H.KavenRadioCoupee = true
	local sien, autre, parle = H.SonRadio, H.SonRadioAutre, K.Recevoir[op]
	H.SonRadio = function(...) if coupee then return end return sien(...) end
	H.SonRadioAutre = function(...) if coupee then return end return autre(...) end
	K.Recevoir[op] = function(t, ply)
		if coupee and istable(t) and t.actif then return end
		return parle(t, ply)
	end
	return true
end














local LARGEUR_PILULE = 404

local function placeRadio(h)
	local H = KvnPolice.Hud
	local k = (H.k and H.k > 0) and H.k or 1
	local x, y = 40, math.max(470, (H.BasColonne or 300) + 14)
	local cx, cy = chat.GetChatBoxPos()
	local cw, ch = chat.GetChatBoxSize()
	if not (cx and cy and cw and ch) then return x, y end
	cx, cy, cw, ch = cx / k, cy / k, cw / k, ch / k
	if x < cx + cw and x + LARGEUR_PILULE > cx and y < cy + ch + 8 and y + h > cy - 8 then
		if cy - h - 12 >= 120 then y = cy - h - 12 else y = cy + ch + 12 end

		local bas = H.BasColonne or 300
		if bas > 300 and y < bas + 14 and y + h > 300 then x = 40 + LARGEUR_PILULE + 14 end
	end
	return x, y
end


local function envelopperPoser()
	local H = KvnPolice and KvnPolice.Hud
	if not (H and isfunction(H.Poser)) then return false end
	if H.KavenPoserRadio then return true end
	H.KavenPoserRadio = true
	local poser = H.Poser
	H.Poser = function(sp, x, y, ...)
		if istable(sp) and sp.nom == "radio" and not H.Apercu then
			local px, py = placeRadio(sp.lh or 52)
			return poser(sp, px * H.k, py * H.k, ...)
		end
		return poser(sp, x, y, ...)
	end
	return true
end

local STYLE_RAPPEL = { r = 20, contour = 3, ombre = 5, douceY = 12, douceFlou = 26, douceA = 0.35 }
local rappel = { version = 0, w = 220, cle = nil, morceaux = {} }

local function dessinerRappel(ox, oy, u, d)
	local H = KvnPolice.Hud
	H.FondCarte(ox, oy, d.w * u, 40 * u, u, STYLE_RAPPEL)
	local x, base = 8, oy + H.LigneDeBase("fort", 14.5, 40) * u
	for _, m in ipairs(d.morceaux) do
		if m.touche then
			x = x + H.DessinerTouche(m.touche, ox + x * u, oy + 6 * u, u) + 9
		end
		H.Texte(m.texte, "fort", 14.5, ox + x * u, base, m.couleur or H.C.craie, 0, u)
		x = x + H.Largeur(m.texte, "fort", 14.5) + 16
	end
end

local function brancherRappel()
	local K = KvnPolice
	local H = K and K.Hud
	if not (H and H.Couche and H.Sprite and H.Poser and H.FondCarte and H.DessinerTouche and H.EnService
		and H.NomTouche and H.ToucheRadio and H.Largeur and H.LargeurTouche and H.LigneDeBase) then return false end
	H.Couche("kaven_radio_touche", 29, function()
		if not H.EnService() or H.Demo then return end
		if H.RadioOuverte and H.RadioOuverte() then return end
		if not coupee and K.Radio and next(K.Radio.parleurs or {}) ~= nil then return end
		local parler, couperNom = H.NomTouche(H.ToucheRadio()), H.NomTouche(toucheCouper())
		local cle = (coupee and "c" or "o") .. "|" .. parler .. "|" .. couperNom
		if cle ~= rappel.cle then
			rappel.cle = cle
			rappel.version = rappel.version + 1
			rappel.morceaux = coupee
				and { { texte = "Radio coupée", couleur = H.C.corailClair }, { touche = couperNom, texte = "la rallumer" } }
				or { { touche = parler, texte = "maintenu : la radio" }, { touche = couperNom, texte = "la couper" } }
			local w = 8
			for _, m in ipairs(rappel.morceaux) do
				if m.touche then w = w + H.LargeurTouche(m.touche) + 9 end
				w = w + H.Largeur(m.texte, "fort", 14.5) + 16
			end
			rappel.w = math.ceil(w - 16 + 14)
		end
		local x, y = placeRadio(40)
		local sp = H.Sprite("kaven_radio_touche", rappel.version, 0, rappel.w, 40, { 16, 4, 16, 30 }, dessinerRappel, rappel)
		H.Poser(sp, x * H.k, y * H.k, 1)
	end)
	return true
end

if not envelopper() then
	hook.Add("InitPostEntity", "kaven_radio_police_touche", function()
		timer.Simple(2, envelopper)
	end)
end
if not brancherRappel() then
	hook.Add("InitPostEntity", "kaven_radio_police_rappel", function()
		timer.Simple(2, brancherRappel)
	end)
end
if not envelopperPoser() then
	hook.Add("InitPostEntity", "kaven_radio_police_place", function()
		timer.Simple(2, envelopperPoser)
	end)
end
if not envelopperSons() then
	hook.Add("InitPostEntity", "kaven_radio_police_sons", function()
		timer.Simple(2, envelopperSons)
	end)
end



concommand.Add("kvn_police_radio_touche", function(_, _, args)
	local nom = string.lower(string.Trim(args[1] or ""))
	local code = nom ~= "" and input.GetKeyCode(nom) or 0
	if not code or code <= 0 then
		print("Touche inconnue. Exemple : kvn_police_radio_touche b  (ou mouse4, mouse5, kp_ins...)")
		return
	end
	print(poser(code).message)
end, nil, "Choisit la touche de la radio de police (maintenue pour parler). Exemple : kvn_police_radio_touche b")

concommand.Add("kvn_police_radio_couper_touche", function(_, _, args)
	local nom = string.lower(string.Trim(args[1] or ""))
	local code = nom ~= "" and input.GetKeyCode(nom) or 0
	if not code or code <= 0 then
		print("Touche inconnue. Exemple : kvn_police_radio_couper_touche j")
		return
	end
	if reservee(code) or bindDeJeu(code) then
		print("Cette touche sert à jouer. Prends-en une autre.")
		return
	end
	local H = KvnPolice and KvnPolice.Hud
	if H and H.ToucheRadio and H.ToucheRadio() == code then
		print("C'est déjà la touche pour parler à la radio. Prends-en une autre.")
		return
	end
	cvCouper:SetInt(code)
	print("Radio : " .. nomTouche(code) .. " la coupe ou la rallume.")
end, nil, "Choisit la touche qui coupe ou rallume la radio de police. Exemple : kvn_police_radio_couper_touche j")


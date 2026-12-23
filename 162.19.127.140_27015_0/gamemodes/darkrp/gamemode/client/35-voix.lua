-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/35-voix.lua























local C = KAVEN.Charte
local D = KAVEN.Dessin
local I = KAVEN.Interface

local LOGO = "kaven/logo.png"
local TAILLE = 84
local MARGE = 32
local ONDES = 3
local VIE_ONDE = 1.2

local visible = 0
local debut = 0
local parlait = false
local drawhud = GetConVar("cl_drawhud")



local onde = Color(C.Turquoise.r, C.Turquoise.g, C.Turquoise.b)
local teinte = Color(255, 255, 255)
local repli = Color(C.Turquoise.r, C.Turquoise.g, C.Turquoise.b)
local lettre = Color(C.Craie.r, C.Craie.g, C.Craie.b)

local function sortie(t) return 1 - (1 - t) ^ 3 end


KAVEN.VoixMoi = KAVEN.VoixMoi or {}
local VM = KAVEN.VoixMoi
VM.Anticipe = VM.Anticipe or function() return false end

function VM.Parle()
	local ply = LocalPlayer()
	return IsValid(ply) and (ply.DRPIsTalking == true or VM.Anticipe())
end

hook.Add("HUDPaint", "kaven_voix", function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	local parle = VM.Parle()
	if parle and not parlait then debut = RealTime() end
	parlait = parle

	visible = math.Approach(visible, parle and 1 or 0, RealFrameTime() / C.Transition)
	if visible <= 0 then return end

	if drawhud and not drawhud:GetBool() then return end
	if hook.Run("HUDShouldDraw", "KavenVoix") == false then return end
	local arme = ply:GetActiveWeapon()
	if IsValid(arme) and arme:GetClass() == "gmod_camera" then return end

	local k = sortie(visible)
	local t = RealTime() - debut
	local r = I.Ef(TAILLE) / 2
	local cx = ScrW() - I.Ef(MARGE) - r
	local cy = ScrH() / 2



	if parle then
		for i = 0, ONDES - 1 do
			local p = ((t + i * VIE_ONDE / ONDES) % VIE_ONDE) / VIE_ONDE
			local rr = r * (1 + 0.75 * p)
			onde.a = (1 - p) * 150 * k
			D.Anneau(cx - rr, cy - rr, rr * 2, rr * 2, rr, math.max(1, I.Ef(2)), onde)
		end
	end

	D.Halo(cx, cy, r * 1.45, C.Turquoise, 0.35 * k, 1)



	local respire = 1 + 0.045 * math.sin(t * 9.5) + 0.03 * math.sin(t * 15.7)
	local rl = r * (0.6 + 0.4 * k) * respire
	D.Tourner(cx, cy, 4 * math.sin(t * 3.1))
	teinte.a = 255 * k
	if not D.PoserImage(LOGO, cx - rl, cy - rl, rl * 2, rl * 2, teinte) then


		repli.a, lettre.a = 255 * k, 255 * k
		draw.RoundedBox(rl, cx - rl, cy - rl, rl * 2, rl * 2, repli)
		draw.SimpleText("K", "Kaven.Logo", cx, cy, lettre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	D.FinTourner()
end)








































local COUPER = 0.4
local RESYNC = 1.0
local RELIRE = 10
local DERNIER_CODE = BUTTON_CODE_LAST or 171

local vox = GetConVar("voice_vox")
local tenir = {}
local bascule = false
local lu = -math.huge
local douteuses = {}
local focus = true

local suivie = false
local fauteDepuis
local lachee = false
local fermes = 0


local journal, nJournal = {}, 0
local function noter(texte)
	nJournal = nJournal + 1
	journal[(nJournal - 1) % 8 + 1] = string.format("%8.1f s  %s", RealTime(), texte)
	local J = KAVEN.VoixJournal
	if J and J.Actif then J.Ecrire("micro", texte) end
end


local function parleCache(texte, profondeur)
	if string.find(texte, "voicerecord", 1, true) then return true end
	if profondeur <= 0 or not isfunction(input.TranslateAlias) then return false end
	for mot in string.gmatch(texte, "[^%s;]+") do
		local a = input.TranslateAlias(mot)
		if isstring(a) and parleCache(string.lower(a), profondeur - 1) then return true end
	end
	return false
end

local function lireTouches()
	lu = RealTime()
	for i = #tenir, 1, -1 do tenir[i] = nil end
	bascule = false
	for code = 1, DERNIER_CODE do
		local b = input.LookupKeyBinding(code)
		if isstring(b) and b ~= "" then
			b = string.lower(b)
			if string.match(b, "^%s*([^%s;]+)") == "+voicerecord" then
				tenir[#tenir + 1] = code
			elseif parleCache(b, 2) then
				bascule = true
			end
		end
	end
end

local function toucheRadio()
	local H = KvnPolice and KvnPolice.Hud
	local code = H and isfunction(H.ToucheRadio) and H.ToucheRadio()
	return isnumber(code) and code > 0 and code or nil
end


local function radioTenue()
	local H = KvnPolice and KvnPolice.Hud
	if not (H and isfunction(H.RadioOuverte) and H.RadioOuverte() == true) then return false end
	local code = toucheRadio()
	return not (code and douteuses[code])
end



local function toucheTenue()
	local tenue = false
	for i = 1, #tenir do
		local code = tenir[i]
		if input.IsButtonDown(code) then
			if not douteuses[code] then tenue = true end
		else
			douteuses[code] = nil
		end
	end
	return tenue
end

local function nomsDesTouches(codes)
	local noms = {}
	for _, code in ipairs(codes) do noms[#noms + 1] = string.upper(input.GetKeyName(code) or tostring(code)) end
	return #noms > 0 and table.concat(noms, ", ") or "aucune"
end

local function etatMicro()
	local ply = LocalPlayer()
	return IsValid(ply) and ply.DRPIsTalking == true and "micro ouvert" or "micro ferme"
end



hook.Add("PlayerStartVoice", "kaven_voix_verite", function(ply)
	if ply ~= LocalPlayer() then return end
	if RealTime() - lu > RELIRE then lireTouches() end
	fauteDepuis, lachee = nil, false
	suivie = #tenir > 0 and not bascule and not gui.IsConsoleVisible() and not (vox and vox:GetBool())
	noter("micro ouvert" .. (suivie and "" or " (non surveille : console, activation vocale, parole a bascule ou aucune touche)"))
end)

hook.Add("PlayerEndVoice", "kaven_voix_verite", function(ply)
	if ply ~= LocalPlayer() then return end
	suivie, fauteDepuis, lachee = false, nil, false
	noter("micro ferme")
end)








local ANTICIPE = 1.0
local appuiDepuis
local function anticiper()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	if ply.DRPIsTalking == true then appuiDepuis = nil return end
	if RealTime() - lu > 30 then lireTouches() end
	local tenue = false
	if focus and not bascule and not gui.IsGameUIVisible() and not gui.IsConsoleVisible()
		and not IsValid(vgui.GetKeyboardFocus()) then
		for i = 1, #tenir do
			local code = tenir[i]
			if input.IsButtonDown(code) and not douteuses[code] then tenue = true break end
		end
	end
	if tenue then
		if not appuiDepuis then
			appuiDepuis = RealTime()
			local J = KAVEN.VoixJournal
			if J and J.Actif then J.Ecrire("touche", "enfoncee (moteur pas encore)") end
		end
	elseif appuiDepuis then
		local J = KAVEN.VoixJournal
		if J and J.Actif then J.Ecrire("touche", string.format("relachee apres %.2f s sans que le moteur ouvre le micro", RealTime() - appuiDepuis)) end
		appuiDepuis = nil
	end
end
function VM.Anticipe() return appuiDepuis ~= nil and RealTime() - appuiDepuis < ANTICIPE end

function VM.AppuiDepuis() return appuiDepuis end
function VM.Touches() return tenir, bascule end

hook.Add("Think", "kaven_voix_verite", function()
	local f = system.HasFocus()
	if f ~= focus then
		focus = f
		if f then

			if RealTime() - lu > RELIRE then lireTouches() end
			for i = 1, #tenir do
				if input.IsButtonDown(tenir[i]) then douteuses[tenir[i]] = true end
			end
			local radio = toucheRadio()
			if radio and input.IsButtonDown(radio) then douteuses[radio] = true end
			noter("retour dans le jeu (" .. etatMicro() .. ", touches qui paraissent enfoncees : "
				.. nomsDesTouches(table.GetKeys(douteuses)) .. ")")
		else
			noter("jeu quitte (" .. etatMicro() .. ")")
		end
	end


	if next(douteuses) ~= nil then
		for code in pairs(douteuses) do
			if not input.IsButtonDown(code) then douteuses[code] = nil end
		end
	end
	anticiper()
	if not suivie then return end

	local ply = LocalPlayer()
	if not IsValid(ply) or ply.DRPIsTalking ~= true then
		suivie, fauteDepuis, lachee = false, nil, false
		return
	end
	if radioTenue() or (focus and toucheTenue()) then
		fauteDepuis, lachee = nil, false
		return
	end

	local t = RealTime()
	if not fauteDepuis then fauteDepuis = t return end
	if not lachee then
		if t - fauteDepuis >= COUPER then
			lachee = true
			fermes = fermes + 1
			RunConsoleCommand("-voicerecord")
			local pourquoi = focus and "aucune touche pour parler n'est tenue" or "le jeu n'est plus au premier plan"
			noter("KAVEN ferme le micro : " .. pourquoi)
			MsgN("[KAVEN] micro ferme : " .. pourquoi .. " (resté ouvert après un Alt-Tab ?)")
		end
	elseif t - fauteDepuis >= RESYNC then
		suivie, fauteDepuis, lachee = false, nil, false
		noter("KAVEN remet l'affichage d'accord (le jeu n'avait pas signale la fin)")
		hook.Run("PlayerEndVoice", ply, ply:EntIndex())
	end
end)

















local REPARE_TOUCHE, REPARE_REPOS = 1.5, 60
local dejaMarche = false
local derniereRep = -math.huge
local repDite = false

local function reparer(pourquoi)
	local t = RealTime()
	if t - derniereRep < REPARE_REPOS then return end
	derniereRep = t
	RunConsoleCommand("stopsound")
	noter("KAVEN relance le son (stopsound) : " .. pourquoi)
	MsgN("[KAVEN] son relance (stopsound automatique) : " .. pourquoi)
	if not repDite then
		repDite = true
		chat.AddText(Color(255, 209, 102), "Son · ", Color(235, 235, 235), "ta voix grésillait : le son du jeu a été relancé tout seul.")
	end
end


hook.Add("PlayerStartVoice", "kaven_voix_reparer", function(ply)
	if ply ~= LocalPlayer() or dejaMarche then return end
	if RealTime() - lu > RELIRE then lireTouches() end
	for i = 1, #tenir do
		if input.IsButtonDown(tenir[i]) then dejaMarche = true return end
	end
end)

timer.Create("kaven_voix_reparer", 0.25, 0, function()
	if not dejaMarche or not appuiDepuis then return end
	local ply = LocalPlayer()
	if not IsValid(ply) or ply.DRPIsTalking == true then return end
	if RealTime() - appuiDepuis >= REPARE_TOUCHE then
		reparer(string.format("touche pour parler tenue %.1f s sans que le moteur ouvre le micro", RealTime() - appuiDepuis))
		appuiDepuis = nil
	end
end)

concommand.Add("kaven_voix_etat", function()
	lireTouches()
	local radio = toucheRadio()
	print(string.format("[KAVEN] voix : %s · jeu au premier plan : %s · touches pour parler : %s%s · touche radio police : %s · surveillee : %s · micros fermes par KAVEN depuis la connexion : %d",
		etatMicro(), focus and "oui" or "non", nomsDesTouches(tenir),
		bascule and " (+ une parole a bascule : rien n'est surveille)" or "",
		radio and nomsDesTouches({ radio }) or "aucune",
		suivie and "oui" or "non", fermes))
	for i = math.max(1, nJournal - 7), nJournal do
		print("        " .. journal[(i - 1) % 8 + 1])
	end
end, nil, "Etat du micro vu par KAVEN (touches pour parler, surveillance apres un Alt-Tab, derniers evenements)")


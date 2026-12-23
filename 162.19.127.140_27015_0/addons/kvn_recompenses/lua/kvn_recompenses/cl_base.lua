-- oink.industries
-- lua source: addons/kvn_recompenses/lua/kvn_recompenses/cl_base.lua






local P = {
	encre = Color(15, 42, 51),
	encreF = Color(10, 31, 38),
	encreN = Color(6, 24, 30),
	creme = Color(244, 247, 243),
	sarcelle = Color(34, 201, 190),
	logo = Color(29, 211, 192),
	jaune = Color(255, 209, 102),
	jauneF = Color(227, 169, 60),
	vert = Color(155, 225, 93),
	corail = Color(240, 106, 90),
	violet = Color(180, 139, 232),
	piste = Color(27, 61, 72),
}
KvnRec.P = P




local s = math.min(ScrW() / 1920, ScrH() / 1080)
function KvnRec.S(v) return v * s end
function KvnRec.R(v) return math.Round(v * s) end
function KvnRec.Echelle() return s end



local FAMILLE = {
	titre = { "Kaven Titre", 1.145 },
	texte = { "Kaven Texte", 1.251 },
	moyen = { "Kaven Texte Moyen", 1.251 },
	fort = { "Kaven Texte Fort", 1.251 },
	gras = { "Kaven Texte Gras", 1.251 },
}
local polices = {}
function KvnRec.Police(nom, famille, css)
	polices[nom] = { famille, css }
	local f = FAMILLE[famille]
	surface.CreateFont(nom, { font = f[1], size = math.max(8, math.Round(css * f[2] * s)), weight = 400, antialias = true, extended = true })
end
hook.Add("OnScreenSizeChanged", "KvnRec_Polices", function()
	s = math.min(ScrW() / 1920, ScrH() / 1080)
	for nom, p in pairs(polices) do KvnRec.Police(nom, p[1], p[2]) end
	hook.Run("KvnRec_Echelle")
end)



local couleurTemp = Color(0, 0, 0)
function KvnRec.Teinte(c, a)
	couleurTemp.r, couleurTemp.g, couleurTemp.b, couleurTemp.a = c.r, c.g, c.b, a or c.a or 255
	return couleurTemp
end
local T = KvnRec.Teinte



function KvnRec.Autocollant(x, y, w, h, rayon, fond, bord, ombre, couleurBord, couleurOmbre)
	local b = math.max(1, math.Round(KvnRec.S(bord or 3)))
	local o = math.Round(KvnRec.S(ombre or 7))
	rayon = math.min(rayon, h / 2, w / 2)
	if o > 0 then draw.RoundedBox(rayon, x, y + o, w, h, couleurOmbre or couleurBord or P.encreN) end
	draw.RoundedBox(rayon, x, y, w, h, couleurBord or P.encreN)
	draw.RoundedBox(math.max(0, rayon - b), x + b, y + b, w - b * 2, h - b * 2, fond)
end




local METRIQUE = {
	titre = { 0.970, 0.175, 0.970 },
	texte = { 0.974, 0.236, 0.999 }, moyen = { 0.974, 0.236, 0.999 }, fort = { 0.974, 0.236, 0.999 }, gras = { 0.974, 0.236, 0.999 },
}

function KvnRec.Base(y, lh, css, famille)
	local m = METRIQUE[famille] or METRIQUE.texte
	return y + (lh - (m[1] + m[2]) * css) / 2 + m[1] * css
end




local espaces = {}
function KvnRec.Espace(texte, police, x, y, couleur, espacement, ax, alpha)
	local cle = texte .. "\1" .. police .. "\1" .. (espacement or 0) .. "\1" .. s
	local m = espaces[cle]
	if not m then
		surface.SetFont(police)
		local car, xs, total = {}, {}, 0
		local e = KvnRec.S(espacement or 0)
		for _, c in utf8.codes(texte) do car[#car + 1] = utf8.char(c) end
		for i, c in ipairs(car) do xs[i] = total total = total + surface.GetTextSize(c) + (i < #car and e or 0) end
		m = { car = car, xs = xs, total = total }
		espaces[cle] = m
	end
	local cx = ax == TEXT_ALIGN_CENTER and x - m.total / 2 or (ax == TEXT_ALIGN_RIGHT and x - m.total or x)
	surface.SetFont(police)
	surface.SetTextColor(couleur.r, couleur.g, couleur.b, alpha or couleur.a or 255)
	for i, c in ipairs(m.car) do
		surface.SetTextPos(cx + m.xs[i], y)
		surface.DrawText(c)
	end
	return m.total
end


function KvnRec.SortieCube(t) t = 1 - math.Clamp(t, 0, 1) return 1 - t * t * t end
function KvnRec.SortieDos(t, k) t = math.Clamp(t, 0, 1) - 1 k = k or 1.70158 return 1 + (k + 1) * t * t * t + k * t * t end
function KvnRec.EntreeCube(t) t = math.Clamp(t, 0, 1) return t * t * t end





local MAT = KvnRec.Mat or {}
KvnRec.Mat = MAT
function KvnRec.ChargerImages(images)
	if not images then return end
	file.CreateDir("kvn_recompenses")
	for nom, b64 in pairs(images) do
		local chemin = "kvn_recompenses/" .. nom .. ".png"
		local octets = util.Base64Decode(b64)
		if octets and file.Size(chemin, "DATA") ~= #octets then file.Write(chemin, octets) end
		MAT[nom] = Material("data/" .. chemin, "smooth mips")
	end
end
KvnRec.ChargerImages(KVN_REC_IMAGES)
KVN_REC_IMAGES = nil



function KvnRec.Medaille(cx, cy, d, couleur)
	surface.SetMaterial(MAT.medaille)
	surface.SetDrawColor(couleur.r, couleur.g, couleur.b, 255)
	surface.DrawTexturedRect(cx - d / 2, cy - d / 2, d, d)
	surface.SetMaterial(MAT.reflet)
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawTexturedRect(cx - d / 2, cy - d / 2, d, d)
end


function KvnRec.Icone(nom, cx, cy, d, couleur, rotation, alpha)
	local ico = MAT["i_" .. nom]
	if not ico then return end
	surface.SetMaterial(ico)
	surface.SetDrawColor(couleur.r, couleur.g, couleur.b, alpha or couleur.a or 255)
	if rotation then surface.DrawTexturedRectRotated(cx, cy, d, d, rotation)
	else surface.DrawTexturedRect(cx - d / 2, cy - d / 2, d, d) end
end










local aChauffer = {}
function KvnRec.Chauffer(police, texte)
	local t = aChauffer[police]
	if not t then t = {} aChauffer[police] = t end
	t[#t + 1] = texte
end
timer.Simple(8, function()
	local liste = {}
	for police, textes in pairs(aChauffer) do liste[#liste + 1] = { police, table.concat(textes, " ") } end
	local i = 0
	hook.Add("PostRenderVGUI", "KvnRec_Chauffe", function()
		i = i + 1
		local e = liste[i]
		if e then
			surface.SetFont(e[1])
			surface.SetTextColor(255, 255, 255, 1)
			surface.SetTextPos(0, 0)
			surface.DrawText(e[2])
			return
		end
		if i == #liste + 1 then
			for _, mat in pairs(MAT) do
				surface.SetMaterial(mat)
				surface.SetDrawColor(255, 255, 255, 1)
				surface.DrawTexturedRect(0, 0, 4, 4)
			end
			return
		end
		if KvnRec.ChaufferSon(i - #liste - 1) then return end
		hook.Remove("PostRenderVGUI", "KvnRec_Chauffe")
		aChauffer = {}
	end)
end)







local plans = {
	hud = { hook = "PostDrawHUD", calques = {}, arrets = {}, n = 0 },
}
local function visible()
	if gui.IsGameUIVisible() then return false end
	local drawhud = GetConVar("cl_drawhud")
	if drawhud and not drawhud:GetBool() then return false end
	local p = LocalPlayer()
	if not IsValid(p) then return false end
	local arme = p:GetActiveWeapon()
	if IsValid(arme) and arme:GetClass() == "gmod_camera" then return false end
	return true
end
for nomPlan, plan in pairs(plans) do
	plan.peindre = function()
		if not visible() then return end
		local maintenant = RealTime()
		for nom, f in pairs(plan.calques) do

			local ok, suite = pcall(f, maintenant)
			if not ok then
				surface.SetAlphaMultiplier(1)
				render.SetScissorRect(0, 0, 0, 0, false)
				ErrorNoHalt("[kvn_recompenses] « " .. nom .. " » arrêté : " .. tostring(suite) .. "\n")
				local arret = plan.arrets[nom]
				KvnRec.Retirer(nom, nomPlan)
				if arret then pcall(arret) end
			elseif suite == false then
				KvnRec.Retirer(nom, nomPlan)
			end
		end
	end
end



function KvnRec.Calque(nom, f, nomPlan, arret)
	local plan = plans[nomPlan or "hud"]
	if not plan.calques[nom] then plan.n = plan.n + 1 end
	plan.calques[nom] = f
	plan.arrets[nom] = arret
	if plan.n == 1 then hook.Add(plan.hook, "KvnRec_Dessin", plan.peindre) end
end
function KvnRec.Retirer(nom, nomPlan)
	local plan = plans[nomPlan or "hud"]
	if not plan.calques[nom] then return end
	plan.calques[nom] = nil
	plan.arrets[nom] = nil
	plan.n = plan.n - 1
	if plan.n <= 0 then plan.n = 0 hook.Remove(plan.hook, "KvnRec_Dessin") end
end
function KvnRec.Calques()
	local t = {}
	for nomPlan, plan in pairs(plans) do for k in pairs(plan.calques) do t[#t + 1] = nomPlan .. ":" .. k end end
	return t
end



hook.Remove("PostRenderVGUI", "KvnRec_Dessin")
hook.Remove("PlayerBindPress", "KvnRec_Vote")
timer.Remove("KvnRec_VoteAttente")
concommand.Remove("kvn_vote_demo")
KvnRec.Vote = nil







local cvSon = CreateClientConVar("kvn_rec_son", "1", true, false, "Sons des récompenses Kaven")
local SONS = { "ambient/levels/labs/coinslot1.wav", "plats/elevbell1.wav", "garrysmod/content_downloaded.wav", "buttons/bell1.wav",
	"garrysmod/ui_click.wav" }
local existe = {}
for _, chemin in ipairs(SONS) do
	existe[chemin] = file.Exists("sound/" .. chemin, "GAME")
	if existe[chemin] then util.PrecacheSound(chemin) end
end
function KvnRec.Son(chemin, volume, hauteur)
	if not cvSon:GetBool() or not chemin or not existe[chemin] then return end
	local p = LocalPlayer()
	if IsValid(p) then p:EmitSound(chemin, 0, hauteur or 100, volume or 0.5, CHAN_AUTO) end
end

function KvnRec.ChaufferSon(i)
	local chemin = SONS[i]
	if not chemin then return false end
	local p = LocalPlayer()
	if cvSon:GetBool() and existe[chemin] and IsValid(p) then p:EmitSound(chemin, 0, 100, 0.01, CHAN_AUTO) end
	return true
end






local MENTHE_CHAT = Color(127, 232, 220)





local function largeurChatSCB()
	local cb = scb and scb.chatbox
	local sp = IsValid(cb) and cb.scroll_panel
	local canevas = IsValid(sp) and sp:GetCanvas()
	local w = IsValid(canevas) and canevas:GetWide() or 0
	if w < 100 or not isstring(SCB_18) then return end
	return w * 0.88
end

local function couperMots(morceaux, debut, largeur)
	surface.SetFont(SCB_18)
	local espace = surface.GetTextSize(" ")
	local x = debut
	local sortie = {}
	for _, m in ipairs(morceaux) do
		local t = {}

		local blanc0, bloc = string.match(m[1], "^(%s*)(.-)%s*$")
		if m[2] and bloc ~= "" then
			local w = surface.GetTextSize(bloc)
			local e = blanc0 ~= "" and espace or 0
			if x > 0 and x + e + w > largeur then
				t[1] = "\n" .. bloc
				x = w
			else
				t[1] = blanc0 .. bloc
				x = x + e + w
			end
		else
			for blanc, mot in string.gmatch(m[1], "(%s*)(%S+)") do
				local w = surface.GetTextSize(mot)
				if x > 0 and x + (blanc ~= "" and espace or 0) + w > largeur then
					t[#t + 1] = "\n" .. mot
					x = w
				else
					t[#t + 1] = blanc .. mot
					x = x + (blanc ~= "" and espace or 0) + w
				end
			end
		end
		local texte = table.concat(t)
		if string.find(m[1], "%s$") then texte = texte .. " " x = x + espace end
		sortie[#sortie + 1] = { texte, m[2] }
	end
	return sortie
end

function KvnRec.LigneChat(etiquette, morceaux)


	if KvnChat and KvnChat.Ligne then
		local m = {}
		if KvnChat.EmojiExiste("kaven") then
			m[#m + 1] = { emoji = "kaven" }
			m[#m + 1] = { t = " ", c = P.creme }
		end
		m[#m + 1] = { t = "[" .. etiquette .. "] ", c = MENTHE_CHAT }
		for _, x in ipairs(morceaux) do m[#m + 1] = { t = x[1], c = x[2] or P.creme } end
		KvnChat.Ligne(m)
		return
	end
	local args = {}
	local badge = scb and istable(scb.emojis) and scb.emojis.kaven
	if badge then
		args[#args + 1] = P.creme
		args[#args + 1] = ":kaven: "
	end
	local tete = "[" .. etiquette .. "] "
	local largeur = largeurChatSCB()
	if largeur then
		surface.SetFont(SCB_18)
		local debut = surface.GetTextSize(tete) + (badge and (26 + surface.GetTextSize(" ")) or 0)
		morceaux = couperMots(morceaux, debut, largeur)
	end
	args[#args + 1] = MENTHE_CHAT
	args[#args + 1] = tete
	for _, m in ipairs(morceaux) do
		args[#args + 1] = m[2] or P.creme
		args[#args + 1] = m[1]
	end
	chat.AddText(unpack(args))
end



local recepteurs = {}
KvnRec.Recepteurs = recepteurs
net.Receive("kvn_rec", function()
	local op = net.ReadUInt(4)
	local f = recepteurs[op]
	if f then f() end
end)

function KvnRec.Demander(op)
	net.Start("kvn_rec")
	net.WriteUInt(op, 4)
	net.SendToServer()
end


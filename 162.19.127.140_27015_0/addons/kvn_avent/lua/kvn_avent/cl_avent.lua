-- oink.industries
-- lua source: addons/kvn_avent/lua/kvn_avent/cl_avent.lua













KvnAvent = KvnAvent or {}
local A = KvnAvent
local C = A.C
local OP = A.OP


if IsValid(A.Page) then A.Page:Remove() end
if IsValid(A.Fond) then A.Fond:Remove() end
A.Page, A.Fond = nil, nil
hook.Remove("Think", "kvn_avent_echap")
timer.Remove("kvn_avent_attente")



local SONS = {
	survol = { "garrysmod/ui_hover.wav", 0.30, 100 },
	clic = { "garrysmod/ui_click.wav", 0.50, 100 },
	porte = { "physics/wood/wood_box_impact_soft3.wav", 0.35, 115 },
	cadeau = { "plats/elevbell1.wav", 0.45, 112 },


	secousse = { "physics/cardboard/cardboard_box_impact_soft2.wav", 0.28, 108 },
	pose = { "physics/cardboard/cardboard_box_impact_soft5.wav", 0.24, 82 },
	["or"] = { "garrysmod/content_downloaded.wav", 0.40, 100 },
	noel = { "ambient/levels/canals/windchime2.wav", 0.40, 100 },
	guirlande = { "ambient/levels/canals/windchime5.wav", 0.16, 125 },
}

local function son(nom)
	local s = SONS[tostring(nom)]
	if s then surface.PlaySound(s[1]) end
end

local function sonJoueur(nom)
	local s = SONS[tostring(nom)]
	local ply = LocalPlayer()
	if not s then return end
	if IsValid(ply) then ply:EmitSound(s[1], 75, s[3], s[2], CHAN_STATIC) else surface.PlaySound(s[1]) end
end

local function envoyer(op, ecrire)
	net.Start("kvn_avent")
	net.WriteUInt(op, 3)
	if ecrire then ecrire() end
	net.SendToServer()
end

local function js(code)
	if IsValid(A.Page) then A.Page:QueueJavascript(code) end
end



local FLOU = Material("pp/blurscreen")
local FLOCON = Material("sprites/light_glow02_add")

local function flouJeu(w, h, t)
	surface.SetMaterial(FLOU)
	surface.SetDrawColor(255, 255, 255, 255 * t)
	for i = 1, 3 do
		FLOU:SetFloat("$blur", i * 2.0 * t)
		FLOU:Recompute()
		render.UpdateScreenEffectTexture()
		surface.DrawTexturedRect(0, 0, w, h)
	end
end



local flocons = {}
local function tirerFlocons(w, h, k)
	flocons = {}
	for i = 1, 140 do
		local prof = math.random()
		local taille = (5 + prof * prof * 17) * k
		flocons[i] = {
			x = math.random() * w, y = math.random() * (h + 40), t = taille,
			v = (22 + prof * 70) * k, a = 110 + prof * 145,
			amp = (8 + math.random() * 22) * k, f = 0.25 + math.random() * 0.5, ph = math.random() * 6.28,
		}
	end
end

local function dessinerNeige(w, h, t, temps)
	surface.SetMaterial(FLOCON)
	for i = 1, #flocons do
		local f = flocons[i]
		local y = (f.y + f.v * temps) % (h + 40) - 20
		local x = f.x + math.sin(temps * f.f + f.ph) * f.amp
		surface.SetDrawColor(235, 248, 255, f.a * t)
		surface.DrawTexturedRect(x - f.t, y - f.t, f.t * 2, f.t * 2)
	end
end



local ouvertA, fermeA = 0, nil

local function estOuverte() return IsValid(A.Page) end
A.EstOuverte = estOuverte

local function detruire()
	if IsValid(A.Page) then A.Page:Remove() end
	if IsValid(A.Fond) then A.Fond:Remove() end
	A.Page, A.Fond = nil, nil
	hook.Remove("Think", "kvn_avent_echap")
	envoyer(OP.NOTIF, function() net.WriteBool(false) end)
end
A.Detruire = detruire


function A.Fermer()
	if not IsValid(A.Page) then return end
	if fermeA then return end
	fermeA = RealTime()
	js("Avent.fermerTout&&Avent.fermerTout()")
	timer.Simple(0.5, function() if fermeA then detruire() end end)
end

local function html()
	local P = KAVEN and KAVEN.PolicesWeb
	local page = (P and isfunction(P.Page)) and P.Page(A.Web) or table.concat(A.Web)
	return (string.gsub(page, "@@AVENT_IMG_([%w_]+)@@", function(id) return A.Images[id] or "" end))
end

local function creer(etatJson)
	if IsValid(A.Page) or not A.Web or #A.Web == 0 then return end
	local Menus = KAVEN and KAVEN.Menus
	if Menus and Menus.FermerAutres then Menus.FermerAutres("avent") end
	local w, h = ScrW(), ScrH()
	local k = math.min(w / 1920, h / 1080)
	ouvertA, fermeA = RealTime(), nil
	tirerFlocons(w, h, k)

	local fond = vgui.Create("DPanel")
	fond:SetPos(0, 0)
	fond:SetSize(w, h)
	fond:SetMouseInputEnabled(false)
	fond:SetKeyboardInputEnabled(false)
	function fond:Paint(pw, ph)
		local maintenant = RealTime()
		local t = math.Clamp((maintenant - ouvertA) / 0.3, 0, 1)
		if fermeA then t = math.min(t, 1 - math.Clamp((maintenant - fermeA) / 0.22, 0, 1)) end
		t = 1 - (1 - t) * (1 - t)
		if Menus and Menus.Fond then Menus.Fond(pw, ph, t, flouJeu, estOuverte) else flouJeu(pw, ph, t) end
		dessinerNeige(pw, ph, t, maintenant - ouvertA)
	end
	A.Fond = fond


	local p = vgui.Create("DHTML")
	p:SetPos(0, 0)
	p:SetSize(w, h)
	p:SetAllowLua(false)
	p:AddFunction("kaven", "ouvrir", function(j)
		j = math.floor(tonumber(j) or 0)
		if j < 1 or j > C.Dernier then return end
		envoyer(OP.OUVRIR, function() net.WriteUInt(j, 5) end)
	end)
	p:AddFunction("kaven", "fermer", function() detruire() end)
	p:AddFunction("kaven", "debutFermeture", function() fermeA = fermeA or RealTime() end)


	p:AddFunction("kaven", "son", function(nom)
		if nom == "survol" or nom == "clic" then son(nom) else sonJoueur(nom) end
	end)
	function p:OnDocumentReady()
		self:QueueJavascript("Avent.etat(" .. etatJson .. ")")
	end
	p:SetHTML(html())
	p:MakePopup()
	A.Page = p
	envoyer(OP.NOTIF, function() net.WriteBool(true) end)


	local avant = input.IsKeyDown(KEY_ESCAPE)
	hook.Add("Think", "kvn_avent_echap", function()
		if not IsValid(A.Page) then hook.Remove("Think", "kvn_avent_echap") return end
		local bas = input.IsKeyDown(KEY_ESCAPE)
		if bas and not avant then
			if gui.IsGameUIVisible() then gui.HideGameUI() end
			js("Avent.echap&&Avent.echap()")
		elseif bas and gui.IsGameUIVisible() then
			gui.HideGameUI()
		end
		avant = bas

		local ply = LocalPlayer()
		if (IsValid(ply) and not ply:Alive()) or ScrW() ~= w or ScrH() ~= h then detruire() end
	end)
end



local function libre()
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() then return false end
	if vgui.CursorVisible() or gui.IsGameUIVisible() then return false end
	local Menus = KAVEN and KAVEN.Menus
	if Menus and Menus.Ouverts and next(Menus.Ouverts("avent")) ~= nil then return false end
	if KvnRec and KvnRec.Serie and KvnRec.Serie.Carte then return false end
	if timer.Exists("kaven_decouverte_attente") then return false end
	if KvnWildfire and KvnWildfire.Combat and KvnWildfire.Combat() then return false end
	return true
end
A.Libre = libre



net.Receive("kvn_avent", function()
	local op = net.ReadUInt(3)
	local auto = net.ReadBool()
	local n = net.ReadUInt(16)
	local json = util.Decompress(net.ReadData(n), 65536)
	if not json or json == "" then return end
	if op == OP.ETAT then
		if IsValid(A.Page) then
			js("Avent.etat(" .. json .. ",true)")
		elseif auto then

			local fin = RealTime() + C.AutoAttenteMax
			timer.Create("kvn_avent_attente", 1, 0, function()
				if IsValid(A.Page) or RealTime() > fin then timer.Remove("kvn_avent_attente") return end
				if libre() then
					timer.Remove("kvn_avent_attente")
					creer(json)
				end
			end)
		else
			local ply = LocalPlayer()
			if IsValid(ply) and ply:Alive() then creer(json) end
		end
	elseif op == OP.RESULTAT then
		js("Avent.resultat(" .. json .. ")")
	end
end)

concommand.Add("kvn_avent", function() envoyer(OP.DEMANDE) end)


local function inscrire()
	local Menus = KAVEN and KAVEN.Menus
	if Menus and Menus.Enregistrer then Menus.Enregistrer("avent", estOuverte, function() A.Fermer() end) end
end
inscrire()
hook.Add("InitPostEntity", "kvn_avent_menus", inscrire)


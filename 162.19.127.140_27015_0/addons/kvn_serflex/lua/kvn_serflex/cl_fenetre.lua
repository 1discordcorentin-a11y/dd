-- oink.industries
-- lua source: addons/kvn_serflex/lua/kvn_serflex/cl_fenetre.lua













local S = KvnSerflex
local C, A = S.C, S.A
local F = S.Fenetre or {}
S.Fenetre = F

local L, H = 420, 470
local BORD = 36

local function echelle() return math.Clamp(ScrH() / 1080, 0.7, 2) end

local function otage() return F.id and Player(F.id) or NULL end

local function js(code)
	if IsValid(F.page) and F.prete then F.page:QueueJavascript(code) end
end


local function place(k)
	F.place = F.place or {}
	local x, y = S.ACote(otage(), (L - 2 * BORD) * k, F.place)
	x, y = x or ScrW() / 2 + 132 * k, y or ScrH() / 2
	return math.Clamp(x - BORD * k, -BORD * k + 12 * k, ScrW() - (L - BORD) * k - 12 * k), math.Clamp(y - H * k / 2, 8 * k, ScrH() - H * k - 8 * k)
end

local function taille()
	if not IsValid(F.page) then return end
	local k = echelle()
	F.page:SetSize(math.Round(L * k), math.Round(H * k))
	js("Fen.echelle(" .. k .. ")")
end

function S.PreparerFenetre()
	if IsValid(F.page) then return end
	if not S.FenetreWeb then return end
	F.prete = false
	local p = vgui.Create("DHTML")
	F.page = p
	p:SetAlpha(0)
	p:SetAllowLua(false)
	p:SetKeyboardInputEnabled(false)
	p:SetMouseInputEnabled(false)
	p.ConsoleMessage = function(_, m)
		if string.find(tostring(m), "Error", 1, true) then ErrorNoHalt("[Kaven Serflex] fenêtre : " .. tostring(m) .. "\n") end
	end
	local function prete()
		if F.prete or F.page ~= p or not IsValid(p) then return end
		F.prete = true
		taille()
		p:SetVisible(false)
		p:SetAlpha(255)
		if F.attente then
			local d = F.attente
			F.attente = nil
			S.OuvrirFenetre(d)
		end
	end
	p.OnDocumentReady = function(self)
		self:AddFunction("kvnserflex", "pret", prete)
		timer.Simple(1.5, prete)
		self:AddFunction("kvnserflex", "acte", function(nom) S.ActeFenetre(nom) end)
		self:AddFunction("kvnserflex", "son", function(nom)
			if S.Son[nom] and isstring(S.Son[nom]) then S.JouerUI(S.Son[nom]) end
		end)
		self:QueueJavascript("Fen.demarrer()")
	end
	taille()
	p:SetPos(ScrW() - 8, ScrH() - 8)
	local W = KAVEN and KAVEN.PolicesWeb
	local html = istable(S.FenetreWeb) and table.concat(S.FenetreWeb) or S.FenetreWeb
	p:SetHTML(W and isfunction(W.Page) and W.Page(html) or html)
end

function S.FenetreOuverte() return F.ouverte == true end

function S.OuvrirFenetre(d)
	S.PreparerFenetre()
	if not IsValid(F.page) then return end
	if d.maj then
		if F.ouverte and F.id == d.u then js("Fen.liste(" .. util.TableToJSON(d) .. ")") end
		return
	end
	F.id = d.u
	if not F.prete then
		F.attente = d
		return
	end
	if not S.De(otage()) then return end
	if S.FermerMenu then S.FermerMenu(true) end
	local M = KAVEN and KAVEN.Menus
	if M and isfunction(M.FermerAutres) then M.FermerAutres("serflex") end
	taille()
	F.ouverte, F.neuve, F.vol, F.place = true, true, nil, {}
	F.page:SetAlpha(255)
	F.page:SetVisible(true)
	F.page:SetMouseInputEnabled(true)
	F.page:MakePopup()
	F.page:SetKeyboardInputEnabled(false)
	F.page:MoveToFront()
	js("Fen.ouvrir(" .. util.TableToJSON(d) .. ")")
	S.JouerUI(S.Son.ouvre)
end

function S.FermerFenetre(muet)
	F.attente = nil
	if not F.ouverte then return end
	F.ouverte = false
	if not muet then S.JouerUI(S.Son.ferme) end
	if not IsValid(F.page) then return end
	js("Fen.fermer()")
	F.page:SetMouseInputEnabled(false)
	F.page:SetKeyboardInputEnabled(false)
	gui.EnableScreenClicker(false)
	timer.Create("KvnSerflex_Fenetre", 0.2, 1, function()
		if IsValid(F.page) and not F.ouverte then F.page:SetVisible(false) end
	end)
end


function S.ActeFenetre(nom)
	if nom == "fermer" then return S.FermerFenetre() end
	local o = otage()
	if not IsValid(o) or not S.De(o) then return S.FermerFenetre() end
	local classe = string.match(tostring(nom), "^voler:([%w_]+)$")
	if not classe then return js("Fen.libre()") end
	S.JouerUI(S.Son.clic)
	F.vol = { c = classe, t = RealTime() }
end

function S.FenetreChange(id, e)
	if id == F.id and F.ouverte and not e then S.FermerFenetre(true) end
end


hook.Add("Think", "KvnSerflex_Fenetre", function()
	if not F.ouverte then return end
	local p, o = LocalPlayer(), otage()
	if not (IsValid(p) and p:Alive() and IsValid(o) and S.De(o)) or p:InVehicle() or S.De(p)
		or p:GetPos():DistToSqr(o:GetPos()) > (C.PorteeActe + 60) ^ 2 then return S.FermerFenetre() end
	if F.vol then
		if RealTime() - F.vol.t > 2.5 then F.vol = nil js("Fen.libre()")
		elseif not S.Occupe(p, o) then
			S.Moi.vole = F.vol.c
			S.DemanderVol(o, F.vol.c)
			js("Fen.prend()")
			F.vol = nil
		end
	end
end)



hook.Add("HUDPaint", "KvnSerflex_Fenetre", function()
	if not F.ouverte or not IsValid(F.page) then return end
	local p, k = LocalPlayer(), echelle()
	if F.neuve then
		F.neuve = nil
		F.x, F.y = place(k)
		F.page:SetPos(math.Round(F.x), math.Round(F.y))
		input.SetCursorPos(math.Round(F.x + L / 2 * k), math.Round(F.y + H / 2 * k))
	elseif (S.Moi.cadre or 0) < 0.02 and not S.GesteDe(p) then

		F.place.garde = p:GetVelocity():Length2D() < 20
		local x, y = place(k)
		local e = math.max(math.abs(x - F.x), math.abs(y - F.y))
		if e > 14 * k then F.glisse = true elseif e < 1 then F.glisse = nil end
		if not F.glisse then return end
		local v = math.min(FrameTime() * 10, 1)
		F.x, F.y = Lerp(v, F.x, x), Lerp(v, F.y, y)
		F.page:SetPos(math.Round(F.x), math.Round(F.y))
	end
end)
hook.Add("PlayerBindPress", "KvnSerflex_Fenetre", function(_, bind, presse)
	if not presse or not F.ouverte then return end
	bind = string.lower(bind)
	if string.find(bind, "+reload", 1, true) then S.FermerFenetre() return true end
	if string.find(bind, "+use", 1, true) then
		local o = otage()
		S.FermerFenetre(true)
		if IsValid(o) and S.De(o) then S.OuvrirMenu(o) end
		return true
	end
end)
hook.Add("OnScreenSizeChanged", "KvnSerflex_Fenetre", function() taille() F.neuve = F.ouverte or nil end)


hook.Add("Think", "KvnSerflex_Preparer", function()
	if next(S.Lies) == nil or IsValid(F.page) then return end
	local p = LocalPlayer()
	if not IsValid(p) then return end
	for id in pairs(S.Lies) do
		local o = Player(id)
		if IsValid(o) and S.Gere(p, o) then S.PreparerFenetre() return end
	end
end)

hook.Add("InitPostEntity", "KvnSerflex_Menus", function()
	local M = KAVEN and KAVEN.Menus
	if M and isfunction(M.Enregistrer) then M.Enregistrer("serflex", S.FenetreOuverte, function() S.FermerFenetre(true) end) end
end)


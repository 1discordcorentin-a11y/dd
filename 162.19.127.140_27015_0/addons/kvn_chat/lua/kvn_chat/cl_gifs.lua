-- oink.industries
-- lua source: addons/kvn_chat/lua/kvn_chat/cl_gifs.lua










local K = KvnChat
local D, C = K.D, K.C
K.Gifs = K.Gifs or {}
local G = K.Gifs

local NB, CASE = 8, 256
local cases = {}
local parCode = {}
local erreurs = {}
local panneau, pret = nil, false
local jetons = 0
local derniereImage = -10
local dernierUsage = 0

for i = 1, NB do cases[i] = {} end


local function url(code)
	return K.Gif.Url(code, D.M.gifH > 110) or ""
end

local function js(i, adresse, jeton)
	if not (IsValid(panneau) and pret) then return end
	panneau:RunJavascript("poser(" .. (i - 1) .. ",'" .. (adresse or "") .. "'," .. (jeton or 0) .. ")")
end

local function creer()
	if IsValid(panneau) then return end
	pret = false
	panneau = vgui.Create("DHTML")
	panneau:SetSize(1024, 512)
	panneau:SetPos(0, 0)
	panneau:SetPaintedManually(true)
	panneau:SetMouseInputEnabled(false)
	panneau:SetKeyboardInputEnabled(false)
	panneau:SetAllowLua(false)
	panneau.ConsoleMessage = function() end
	panneau.OnDocumentReady = function(self)
		if pret then return end
		pret = true
		self:AddFunction("kvnchat", "pret", function(i, jeton, w, h)
			local c = cases[(tonumber(i) or -1) + 1]
			if not c or c.jeton ~= tonumber(jeton) then return end
			c.etat, c.w, c.h = "pret", tonumber(w) or CASE, tonumber(h) or CASE
		end)
		self:AddFunction("kvnchat", "erreur", function(i, jeton)
			local c = cases[(tonumber(i) or -1) + 1]
			if not c or c.jeton ~= tonumber(jeton) then return end
			c.etat = "erreur"
			erreurs[c.code] = true
		end)

		for i, c in ipairs(cases) do
			if c.code and c.etat == "charge" then js(i, url(c.code), c.jeton) end
		end
	end
	panneau:SetHTML(K.Pages.atlas)
end

local function liberer(i)
	local c = cases[i]
	if c.code then parCode[c.code] = nil end
	cases[i] = {}
	js(i, "", 0)
end


local function caseDe(code)
	local i = parCode[code]
	if i then return i, cases[i] end
	local maintenant = RealTime()
	local choix, plusVieux = nil, math.huge
	for j, c in ipairs(cases) do
		if not c.code then choix = j break end
		if c.vu < plusVieux and maintenant - c.vu > 0.1 then choix, plusVieux = j, c.vu end
	end
	if not choix then return nil end
	if cases[choix].code then liberer(choix) end
	creer()
	jetons = jetons + 1
	local c = { code = code, jeton = jetons, etat = "charge", vu = maintenant }
	cases[choix], parCode[code] = c, choix
	js(choix, url(code), jetons)
	return choix, c
end

local function attente(el, x, y, a, texte)
	D.Boite(x, y, el.w, el.h, math.Round(10 * D.k), C.Nuit, 0.55 * a)
	D.Boite(x, y, el.w, el.h, math.Round(10 * D.k), C.LagonClair, 0.05 * a)
	local police = D.Police("bouton")
	local w = D.Largeur(texte, police)
	D.Texte(texte, police, x + math.floor((el.w - w) / 2), y + math.floor((el.h - D.M.petitCellule) / 2), C.CraieFaible, a, false)
end


function G.Dessiner(el, x, y, a, survol)
	local mode = K.Reglages.gifs:GetInt()
	if erreurs[el.code] then return attente(el, x, y, a, "GIF indisponible") end
	if mode == 0 then return attente(el, x, y, a, "GIF masqué") end
	if mode == 1 and not survol then return attente(el, x, y, a, "GIF") end
	local i, c = caseDe(el.code)
	if not c then return attente(el, x, y, a, "GIF") end
	c.vu = RealTime()
	derniereImage, dernierUsage = FrameNumber(), RealTime()
	local mat = c.etat == "pret" and IsValid(panneau) and panneau:GetHTMLMaterial()
	if not mat then return attente(el, x, y, a, c.etat == "erreur" and "GIF indisponible" or "GIF") end
	local tw, th = mat:Width(), mat:Height()
	if tw <= 0 or th <= 0 then tw, th = 1024, 512 end
	local cx, cy = ((i - 1) % 4) * CASE, math.floor((i - 1) / 4) * CASE
	surface.SetMaterial(mat)
	surface.SetDrawColor(255, 255, 255, 255 * a)
	surface.DrawTexturedRectUV(x, y, el.w, el.h, cx / tw, cy / th, (cx + c.w) / tw, (cy + c.h) / th)

	surface.SetDrawColor(C.LagonClair.r, C.LagonClair.g, C.LagonClair.b, 22 * a)
	surface.DrawOutlinedRect(x, y, el.w, el.h, 1)
end



hook.Add("PreRender", "kvn_chat_gifs", function()
	if IsValid(panneau) and pret and FrameNumber() - derniereImage <= 2 then panneau:UpdateHTMLTexture() end
end)

timer.Create("kvn_chat_gifs", 1, 0, function()
	if not IsValid(panneau) then return end
	local maintenant = RealTime()
	for i, c in ipairs(cases) do
		if c.code and maintenant - c.vu > 3 then liberer(i) end
	end
	if maintenant - dernierUsage > 120 then
		panneau:Remove()
		panneau, pret = nil, false
		for i = 1, NB do cases[i] = {} end
		parCode = {}
	end
end)


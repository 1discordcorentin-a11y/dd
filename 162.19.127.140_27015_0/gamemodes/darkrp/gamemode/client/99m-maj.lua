-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/99m-maj.lua







local M = KAVEN.Maj
local N = KAVEN.Net
local B = {}
M.Bandeau = B

local LARGEUR, HAUTEUR = 1200, 300
local CARTE_W, CARTE_H = 1100, 230
local TAILLE = 0.8
local RANG = 6
local DUREES = { annonce = 20, bientot = 14, la = 20 }

local page, pret, attente, yPage = nil, false, {}, nil
local visible = false

local function echelle() return math.Clamp(ScrH() / 1080, 0.7, 1.5) * TAILLE end

local function js(code)
	if IsValid(page) and pret then page:QueueJavascript(code) else attente[#attente + 1] = code end
end

local function hautVoulu()
	local s = echelle()
	local y = math.floor(10 * s)
	local Z = KAVEN.Zones
	if Z and Z.Sous then
		local w = math.floor(CARTE_W * s)
		y = Z.Sous("maj", math.floor((ScrW() - w) / 2), y, w, math.floor(CARTE_H * s), RANG, math.floor(8 * s))
	end
	return y
end

local function placer()
	if not IsValid(page) then return end
	local s = echelle()
	local w, h = math.floor(LARGEUR * s), math.floor(HAUTEUR * s)
	yPage = hautVoulu()
	page:SetSize(w, h)
	page:SetPos(math.floor((ScrW() - w) / 2), yPage)
	if pret then page:QueueJavascript(string.format("document.body.style.zoom = '%.3f';", s)) end
end

local function creer()
	if IsValid(page) then return end
	pret, attente = false, attente or {}
	page = vgui.Create("DHTML")
	page:SetPaintedManually(false)
	page:SetMouseInputEnabled(false)
	page:SetKeyboardInputEnabled(false)
	page:SetAllowLua(false)
	page.OnDocumentReady = function()
		pret = true
		placer()
		for _, code in ipairs(attente) do page:QueueJavascript(code) end
		attente = {}
	end
	local P = KAVEN.PolicesWeb
	local html = table.concat(KAVEN.MajWeb or {})
	page:SetHTML(P and P.Page and P.Page(html) or html)
	page:SetVisible(false)
	placer()
end

local function fermer()
	if not visible then return end
	visible = false
	js("window.kavenMaj && kavenMaj.fermer();")
	timer.Create("kaven_maj_cacher", 0.8, 1, function()
		if IsValid(page) and not visible then page:SetVisible(false) end
		if KAVEN.Zones and KAVEN.Zones.Retirer then KAVEN.Zones.Retirer("maj") end
	end)
end


function B.Montrer(v, secondes)
	if not KAVEN.MajWeb or #KAVEN.MajWeb == 0 then return end
	creer()
	timer.Remove("kaven_maj_cacher")
	visible = true
	page:SetVisible(true)
	placer()
	js(string.format("window.kavenMaj && kavenMaj.montrer(%s);", util.TableToJSON({ variante = v, secondes = secondes or 0 })))
	surface.PlaySound("garrysmod/save_load4.wav")
	timer.Create("kaven_maj_fin", DUREES[v] or 20, 1, fermer)
end

N.Recevoir("kvn.maj.annonce", function(d)
	local v = M.Variantes[d.variante]
	if v then B.Montrer(v, d.secondes or 0) end
end)


hook.Add("HUDPaint", "kaven_maj", function()
	if not (visible and IsValid(page) and page:IsVisible()) then return end
	local Z = KAVEN.Zones
	if not (Z and Z.Poser) then return end
	local s = echelle()
	local w = math.floor(CARTE_W * s)
	local y = hautVoulu()
	if y ~= yPage then placer() end
	Z.Poser("maj", math.floor((ScrW() - w) / 2), yPage + math.floor(8 * s), w, math.floor(CARTE_H * s), RANG)
end)

hook.Add("OnScreenSizeChanged", "kaven_maj", function() placer() end)


local hud = GetConVar("cl_drawhud")
timer.Create("kaven_maj_hud", 0.5, 0, function()
	if not IsValid(page) or not visible then return end
	local montre = not hud or hud:GetBool()
	if page:IsVisible() ~= montre then page:SetVisible(montre) end
end)


concommand.Add("kvn_maj_demo", function(_, _, args)
	local v = args[1] or "annonce"
	if not M.VarianteNum[v] then return end
	local s = tonumber(args[2]) or (v == "la" and 0 or math.max(0, M.Heure - os.time()))
	B.Montrer(v, s)
end)


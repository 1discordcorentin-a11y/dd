-- oink.industries
-- lua source: addons/kvn_gn_tablette/lua/kvn_gn_tablette/cl_decompte.lua












KvnGnTab = KvnGnTab or {}
KvnGnTab.Decompte = KvnGnTab.Decompte or {}
local D = KvnGnTab.Decompte

hook.Remove("HUDPaint", "KvnGnTab_Decompte")
timer.Remove("KvnGnTab_Decompte_Branchement")

local TENUE = 2.6
local SON_SECONDE = "buttons/blip1.wav"
local SON_TOP = "buttons/button17.wav"

local top = nil
local dernierEtat = nil
local derniereSeconde = -1
local topSonne = false

local function corrigee(r, g, b)
	local S = KvnGnTab.Scene
	if S and S.Corrigee then return S.Corrigee(r, g, b, 255) end
	return Color(r, g, b, 255)
end
local BLANC, AMBRE, ROUGE, NOIR
local function couleurs()
	if BLANC then return end
	BLANC, AMBRE, ROUGE, NOIR = corrigee(255, 255, 255), corrigee(255, 196, 92), corrigee(255, 96, 84), Color(0, 0, 0, 255)
end


local POLICES = {}
local function police(tablette, px)
	px = math.max(8, math.floor(px + 0.5))
	local cle = tablette and "tablette" or "jeu"
	local t = POLICES[cle]
	if not t then t = {} POLICES[cle] = t end
	local nom = t[px]
	if nom then return nom end
	nom = "KvnGnTabDecompte_" .. cle .. "_" .. px
	local f, graisse, cellule = "Kaven Texte Gras", 400, 1.251
	local Pk = KAVEN and KAVEN.Polices
	if Pk and istable(Pk.Absentes) then
		for _, a in ipairs(Pk.Absentes) do
			if a == f then tablette = true end
		end
	end
	if tablette then

		local S = KvnGnTab.Scene
		if S and S.FamillePolice then f, graisse, cellule = S.FamillePolice("gras") else f, graisse, cellule = "Segoe UI Bold", 400, 1.33 end
	end
	surface.CreateFont(nom, { font = f, size = math.floor(px * cellule + 0.5), weight = graisse, antialias = true, extended = true })
	t[px] = nom
	return nom
end

local function son(nom)
	if IsValid(LocalPlayer()) then surface.PlaySound(nom) end
end


local function centre(t, nomPolice, cx, y, c, alpha, ombre)
	surface.SetFont(nomPolice)
	local w = surface.GetTextSize(t)
	local x = math.floor(cx - w / 2)
	y = math.floor(y)
	surface.SetTextColor(0, 0, 0, alpha * 0.85)
	surface.SetTextPos(x + ombre, y + ombre)
	surface.DrawText(t)
	surface.SetTextColor(c.r, c.g, c.b, alpha)
	surface.SetTextPos(x, y)
	surface.DrawText(t)
end

local function desarmer()
	top = nil
	derniereSeconde, topSonne = -1, false
	hook.Remove("HUDPaint", "KvnGnTab_Decompte")
end


local function phase()
	if not top then return nil, 0 end
	local C = KvnGnTab.SceneCalcul
	if not C then return nil, 0 end
	local ph, s = C.Decompte(top, CurTime(), TENUE)
	if not ph then desarmer() return nil, 0 end
	if ph == "compte" then
		if s ~= derniereSeconde then
			derniereSeconde = s
			if s <= 5 then son(SON_SECONDE) end
		end
	elseif not topSonne then
		topSonne = true
		son(SON_TOP)
	end
	return ph, s
end


local function dessiner(ph, s, cx, y, u, tablette)
	couleurs()
	local C = KvnGnTab.SceneCalcul
	local ombre = math.max(1, math.floor(u / 28))
	if ph == "compte" then
		local c = (s <= 3) and ROUGE or ((s <= 5) and AMBRE or BLANC)
		centre("ASSAUT DANS", police(tablette, u * 0.42), cx, y, BLANC, 235, ombre)
		centre(C.TexteSecondes(s), police(tablette, u * 2.2), cx, y + u * 0.42, c, 255, ombre + 1)
	else

		local depuis = CurTime() - top
		local alpha = 255 * math.Clamp((TENUE - depuis) / 0.5, 0, 1)
		centre("ASSAUT", police(tablette, u * 1.7), cx, y + u * 0.3, ROUGE, alpha, ombre + 1)
	end
end

local function hud()
	local T = KvnGnTab.Tablette
	local ph, s = phase()
	if not ph then return end
	if T and T.Ouverte and T.Ouverte() then return end
	local h = ScrH()
	dessiner(ph, s, ScrW() / 2, h * 0.115, h * 0.05, false)
end

local function armer(t)
	top = t
	derniereSeconde, topSonne = -1, false
	hook.Add("HUDPaint", "KvnGnTab_Decompte", function() hud() end)
end


function D.DessinerTablette()
	if not top then return end
	local T = KvnGnTab.Tablette
	if not T or not T.Rect then return end
	local ph, s = phase()
	if not ph then return end
	local rx, ry, rw = T.Rect()
	if not rx or not rw then return end
	local S = KvnGnTab.Scene
	local E = S and S.E
	local cx, y = rx + rw / 2, ry + rw * 0.075
	if E and E.actif then cx, y = E.zx + E.zw / 2, E.zy + E.zh * 0.11 end
	dessiner(ph, s, cx, y, rw * 0.03, true)
end


function D.SurEtat(inter)
	local etat = istable(inter) and inter.etat or nil
	local t = istable(inter) and tonumber(inter.top) or nil
	local avant = dernierEtat
	dernierEtat = etat
	local maintenant = CurTime()
	if etat == "decompte" and t then
		if t > maintenant - 0.25 and t ~= top then armer(t) end
	elseif etat == "assaut" then
		if top and maintenant < top - 0.25 then
			top = maintenant
		elseif not top and (avant == "preparation" or avant == "decompte") then
			armer(maintenant)
		end
	else

		if top and maintenant < top then desarmer() end
	end
end


function D.Actif() return top ~= nil end


timer.Create("KvnGnTab_Decompte_Branchement", 0, 1, function()
	if KvnGnTab.Ecouter then
		KvnGnTab.Ecouter("inter", "decompte", function(d) D.SurEtat(d) end)
	end
	if KvnGnTab.Inter then D.SurEtat(KvnGnTab.Inter) end
end)


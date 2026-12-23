-- oink.industries
-- lua source: addons/kvn_interface/lua/autorun/client/kaven_menus.lua






















KAVEN = KAVEN or {}
local M = KAVEN.Menus or {}
KAVEN.Menus = M
M.Liste = M.Liste or {}

function M.Enregistrer(nom, ouvert, fermer)
	if not isstring(nom) or not isfunction(ouvert) or not isfunction(fermer) then return end
	for _, m in ipairs(M.Liste) do
		if m.nom == nom then
			m.ouvert, m.fermer = ouvert, fermer
			return
		end
	end
	M.Liste[#M.Liste + 1] = { nom = nom, ouvert = ouvert, fermer = fermer }
end


local function signaler(m, quoi, err)
	if m.signale then return end
	m.signale = true
	ErrorNoHalt("[Kaven Menus] " .. m.nom .. ", " .. quoi .. " : " .. tostring(err) .. "\n")
end

local function estOuvert(m)
	local ok, v = pcall(m.ouvert)
	if not ok then signaler(m, "lecture", v) return false end
	return v == true
end

function M.FermerAutres(sauf)
	for _, m in ipairs(M.Liste) do
		if m.nom ~= sauf and estOuvert(m) then
			local ok, err = pcall(m.fermer)
			if not ok then signaler(m, "fermeture", err) end
		end
	end
end

function M.Ouverts(sauf)
	local t = {}
	for _, m in ipairs(M.Liste) do
		if m.nom ~= sauf and estOuvert(m) then t[m.nom] = true end
	end
	return t
end


function M.Nouveau(sauf, avant)
	for _, m in ipairs(M.Liste) do
		if m.nom ~= sauf and not (avant and avant[m.nom]) and estOuvert(m) then return m.nom end
	end
	return nil
end



M.Enregistrer("f4",
	function()
		local F4 = KAVEN.F4
		return F4 ~= nil and (IsValid(F4.Panel) or F4.OpenRequested == true)
	end,
	function() KAVEN.F4.Fermer() end)

M.Enregistrer("menuc",
	function() return KAVEN.MenuC ~= nil and KAVEN.MenuC.Visible == true end,
	function() KAVEN.MenuC.Close() end)

M.Enregistrer("tab",
	function() return KAVEN.Tab ~= nil and KAVEN.Tab.Visible == true end,
	function() KAVEN.Tab.Close() end)


M.Enregistrer("police",
	function() return KvnPolice ~= nil and isfunction(KvnPolice.PageOuverte) and KvnPolice.PageOuverte() == true end,
	function() KvnPolice.FermerPage() end)

M.Enregistrer("mairie",
	function()
		local O = KvnMairie and KvnMairie.Ordinateur
		return O ~= nil and isfunction(O.EstOuvert) and O.EstOuvert() == true
	end,
	function() KvnMairie.Ordinateur.Fermer() end)


M.Enregistrer("telephone",
	function() return KvnTel ~= nil and KvnTel.Etat ~= nil and KvnTel.Etat.leve == true end,
	function() KvnTel.Lever(false) end)











local FOND = CreateClientConVar("kaven_menus_fond", "1", true, false, "Menus F2 : le jeu derrière est figé (plus de monde à dessiner)")
local fond = { image = -1, monde = -1 }

local function copieFond()
	local w, h = ScrW(), ScrH()
	if fond.w ~= w or fond.h ~= h then
		fond.w, fond.h, fond.pret = w, h, false
		local nom = "kvn_menu_fond_" .. w .. "x" .. h
		fond.tex = GetRenderTarget(nom, w, h)
		fond.mat = CreateMaterial(nom .. "_mat", "UnlitGeneric", { ["$basetexture"] = fond.tex:GetName() })
	end
	return fond.tex, fond.mat
end

function M.Fond(w, h, t, flou, ouvert)
	local image = FrameNumber()
	fond.image, fond.ouvert = image, ouvert
	if t < 1 or not FOND:GetBool() then fond.pret = false end
	if fond.pret and (fond.w ~= ScrW() or fond.h ~= ScrH()) then fond.pret = false end
	if fond.pret then
		local _, mat = copieFond()
		surface.SetMaterial(mat)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(0, 0, w, h)
		return
	end
	flou(w, h, t)

	if t >= 1 and FOND:GetBool() and fond.monde == image then
		render.CopyRenderTargetToTexture((copieFond()))
		fond.pret = true
	end
end



hook.Add("RenderScene", "KavenMenus.Fond", function()
	if fond.pret and fond.image >= FrameNumber() - 1 and fond.ouvert then
		local ok, oui = pcall(fond.ouvert)
		if ok and oui == true then return true end
		fond.pret = false
	end
	fond.monde = FrameNumber()
end)


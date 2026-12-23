-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/49b-tenue-libre.lua



local PACK = "models/player/suits/"
local TENUES = { "closed_coat_tie", "closed_tie", "open", "open_tie", "open_waistcoat", "shirt", "shirt_tie" }

local function liste()
	local t = {}
	for _, r in ipairs({ "open", "shirt", "shirt_2", "tie", "tuckedtie" }) do t[#t + 1] = "robber_" .. r end
	for v = 1, 9 do
		for _, tenue in ipairs(TENUES) do
			local nom = string.format("male_%02d_%s", v, tenue)

			if util.IsValidModel(PACK .. nom .. ".mdl") then t[#t + 1] = nom end
		end
	end
	return t
end

local menu
local function ouvrir()
	if IsValid(menu) then menu:Remove() end
	menu = vgui.Create("DFrame")
	menu:SetSize(math.min(760, ScrW() - 40), math.min(560, ScrH() - 40))
	menu:Center()
	menu:SetTitle("Tenue libre — Suits & Robbers")
	menu:MakePopup()

	local bas = vgui.Create("DButton", menu)
	bas:Dock(BOTTOM)
	bas:SetTall(30)
	bas:SetText("Reprendre le skin de mon métier")
	bas.DoClick = function()
		net.Start("kvn_tenue_libre") net.WriteString("off") net.SendToServer()
		menu:Remove()
	end

	local defile = vgui.Create("DScrollPanel", menu)
	defile:Dock(FILL)
	local grille = vgui.Create("DIconLayout", defile)
	grille:Dock(FILL)
	grille:SetSpaceX(4)
	grille:SetSpaceY(4)
	for _, nom in ipairs(liste()) do
		local icone = grille:Add("SpawnIcon")
		icone:SetSize(80, 80)
		icone:SetModel(PACK .. nom .. ".mdl")
		icone:SetTooltip(nom)
		icone.DoClick = function()
			net.Start("kvn_tenue_libre") net.WriteString(nom) net.SendToServer()
			surface.PlaySound("ui/buttonclick.wav")
		end
	end
end

net.Receive("kvn_tenue_libre", ouvrir)


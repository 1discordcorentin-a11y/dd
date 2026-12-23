-- oink.industries
-- lua source: addons/kvn_etoile/lua/kvn_etoile/cl_equipe.lua






local E = KvnEtoile
local C = E.Config
local T = E.T
local D = E.D

local cadre = nil

local function fermer()
	if IsValid(cadre) then cadre:Remove() end
	cadre = nil
end

local function bouton(parent, texte, couleur, quand)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b.Paint = function(s, w, h)
		local actif = s:IsEnabled()
		local c = actif and couleur or D.Gris
		if s:IsHovered() and actif then c = Color(math.min(255, c.r + 20), math.min(255, c.g + 20), math.min(255, c.b + 20)) end
		draw.RoundedBox(D.S(10), D.S(4), D.S(4), w - D.S(4), h - D.S(4), D.Encre)
		draw.RoundedBox(D.S(10), 0, 0, w - D.S(4), h - D.S(4), c)
		draw.SimpleText(texte, D.Police("titre", 22), (w - D.S(4)) / 2, (h - D.S(4)) / 2, D.Encre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	b.DoClick = function() surface.PlaySound("buttons/button14.wav") quand() end
	return b
end

local function ouvrir()
	fermer()
	if E.PageOuvrirCerveau and E.PageOuvrirCerveau() then return end
	local w, h = D.S(1080), D.S(600)
	cadre = vgui.Create("DFrame")
	cadre:SetSize(w, h)
	cadre:Center()
	cadre:SetTitle("")
	cadre:ShowCloseButton(false)
	cadre:SetDraggable(false)
	cadre:MakePopup()
	cadre:SetKeyboardInputEnabled(false)
	cadre.Paint = function(s, pw, ph)
		D.Panneau(D.S(6), D.S(6), pw - D.S(18), ph - D.S(18), D.Or)
		local et = E.Etat

		local x = D.S(40)
		D.Texte("LE CERVEAU", D.Police("titre", 34), x, D.S(42), D.Or, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("« Le coffre de L'Étoile est plein.", D.Police("fort", 20), x, D.S(100), D.Blanc)
		draw.SimpleText("Il me faut une équipe. Vous entrez, je", D.Police("fort", 20), x, D.S(126), D.Blanc)
		draw.SimpleText("m'occupe du reste. »", D.Police("fort", 20), x, D.S(152), D.Blanc)
		draw.SimpleText("DANS LE COFFRE", D.Police("titre", 18), x, D.S(220), D.Gris)
		D.Texte(E.Argent(et.coffre or 0), D.Police("titre", 46), x, D.S(246), D.Or, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(string.format("%d à %d braqueurs · le chef lance", C.EquipeMin, C.EquipeMax), D.Police("texte", 18), x, D.S(318), D.Gris)
		local reste = math.max(0, (et.finPhase or 0) - CurTime())
		draw.SimpleText("Le Cerveau attend encore " .. E.Chrono(reste), D.Police("fort", 18), x, D.S(344), D.Blanc)

		surface.SetDrawColor(7, 17, 27, 180)
		surface.DrawRect(D.S(410), D.S(40), D.S(3), ph - D.S(160))
		D.Texte("TON ÉQUIPE", D.Police("titre", 26), D.S(450), D.S(42), D.Blanc, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
	cadre.OnKeyCodePressed = function(_, touche) if touche == KEY_ESCAPE or touche == KEY_E then fermer() end end


	local grille = vgui.Create("DPanel", cadre)
	grille:SetPos(D.S(450), D.S(96))
	grille:SetSize(D.S(590), D.S(330))
	grille.Paint = nil
	local cw, ch = D.S(186), D.S(156)
	for i, m in ipairs(C.Masques) do
		local carte = vgui.Create("DButton", grille)
		carte:SetText("")
		carte:SetSize(cw, ch)
		carte:SetPos(((i - 1) % 3) * (cw + D.S(16)), math.floor((i - 1) / 3) * (ch + D.S(16)))
		carte.Paint = function(s, pw, ph)
			local qui, moi = nil, false
			for _, x in ipairs(E.Etat.equipe or {}) do
				if x.masque == i then qui = x if x.e == LocalPlayer():EntIndex() then moi = true end end
			end
			local c = m.couleur
			draw.RoundedBox(D.S(12), D.S(5), D.S(5), pw - D.S(5), ph - D.S(5), D.Encre)
			draw.RoundedBox(D.S(12), 0, 0, pw - D.S(5), ph - D.S(5), qui and c or Color(c.r * 0.35, c.g * 0.35, c.b * 0.35))
			if moi then
				surface.SetDrawColor(D.Or)
				for k = 0, D.S(3) do surface.DrawOutlinedRect(k, k, pw - D.S(5) - 2 * k, ph - D.S(5) - 2 * k) end
			end
			draw.SimpleText(string.upper(m.nom), D.Police("titre", 19), (pw - D.S(5)) / 2, D.S(18), D.Blanc, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
			local nom = qui and qui.nom or "Libre"
			D.Texte(nom, D.Police("fort", 20), (pw - D.S(5)) / 2, ph - D.S(30), qui and D.Blanc or Color(220, 220, 220, 140),
				TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, qui and D.S(2) or 0)
			if qui and qui.chef then
				draw.SimpleText("CHEF", D.Police("titre", 15), (pw - D.S(5)) / 2, ph - D.S(26), D.Or, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
			end
		end
		carte.DoClick = function()
			surface.PlaySound("buttons/button15.wav")
			E.Action("masque", { n = i })
		end
	end

	local lancer = bouton(cadre, "ON Y VA", D.Or, function() E.Action("lancer") end)
	lancer:SetPos(w - D.S(380), h - D.S(110))
	lancer:SetSize(D.S(330), D.S(66))
	lancer.Think = function(s)
		local m = E.Equipier(LocalPlayer())
		s:SetVisible(m ~= nil and m.chef == true)
		s:SetEnabled(#(E.Etat.equipe or {}) >= C.EquipeMin)
	end
	local quitter = bouton(cadre, "QUITTER", D.Rouge, function() E.Action("quitter") fermer() end)
	quitter:SetPos(D.S(40), h - D.S(110))
	quitter:SetSize(D.S(220), D.S(66))
	local fermerB = bouton(cadre, "FERMER", D.Lagon, fermer)
	fermerB:SetPos(D.S(280), h - D.S(110))
	fermerB:SetSize(D.S(200), D.S(66))
end

E.SurMoment.menu_equipe = function() ouvrir() end

E.SurEtat.equipe = function(et)
	if IsValid(cadre) and (et.phase ~= "equipe" or not E.Equipier(LocalPlayer())) then fermer() end
end


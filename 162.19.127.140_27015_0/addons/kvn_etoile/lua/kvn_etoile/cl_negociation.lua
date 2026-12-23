-- oink.industries
-- lua source: addons/kvn_etoile/lua/kvn_etoile/cl_negociation.lua








local E = KvnEtoile
local C = E.Config
local D = E.D

local TOUCHE = KEY_N
local panneau = nil
local avant = false

local function moi() return LocalPlayer() end
local function nego() return E.Etat.nego end
local function suisNegociateur() local n = nego() return n and n.flic == moi():EntIndex() end

local function fermer()
	if IsValid(panneau) then panneau:Remove() end
	panneau = nil
	gui.EnableScreenClicker(false)
end

local function bouton(parent, texte, couleur, y, quand)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b:SetPos(D.S(16), y)
	b:SetSize(parent:GetWide() - D.S(32), D.S(44))
	b.Paint = function(s, w, h)
		local c = s:IsHovered() and Color(math.min(255, couleur.r + 25), math.min(255, couleur.g + 25), math.min(255, couleur.b + 25)) or couleur
		draw.RoundedBox(D.S(8), D.S(3), D.S(3), w - D.S(3), h - D.S(3), D.Encre)
		draw.RoundedBox(D.S(8), 0, 0, w - D.S(3), h - D.S(3), c)
		draw.SimpleText(texte, D.Police("fort", 18), (w - D.S(3)) / 2, (h - D.S(3)) / 2, D.Encre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	b.DoClick = function() surface.PlaySound("buttons/button14.wav") quand() end
	return b
end

local function construire()
	fermer()
	local n = nego()
	if not n or n.etat ~= "ligne" then return end
	local police = suisNegociateur()
	local w, h = D.S(360), D.S(320)
	panneau = vgui.Create("DPanel")
	panneau:SetSize(w, h)
	panneau:SetPos(ScrW() - w - D.S(24), ScrH() - h - D.S(160))
	gui.EnableScreenClicker(true)
	panneau.Paint = function(s, pw, ph)
		D.Panneau(0, 0, pw - D.S(6), ph - D.S(6), police and D.Bleu or D.Rouge)
		D.Texte("NÉGOCIATION", D.Police("titre", 22), D.S(16), D.S(16), D.Blanc, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, D.S(2))
		draw.SimpleText("Parle au micro : ils t'entendent.", D.Police("texte", 15), D.S(16), D.S(48), D.Gris)
		local x = nego()
		if x and x.prop then
			local de = x.prop.par == "police" and "La police propose" or "Les braqueurs proposent"
			local quoi = x.prop.quoi == "otage" and "un otage contre une minute" or "de vous rendre"
			draw.SimpleText(de .. " :", D.Police("fort", 16), D.S(16), D.S(74), D.Or)
			draw.SimpleText(quoi, D.Police("fort", 16), D.S(16), D.S(94), D.Blanc)
		elseif x and x.dernier and CurTime() - (x.dernier.a or 0) < 8 then
			draw.SimpleText((x.dernier.quoi == "otage" and "Échange d'otage" or "Reddition") .. (x.dernier.oui and " : accepté." or " : refusé."),
				D.Police("fort", 16), D.S(16), D.S(80), x.dernier.oui and D.Vert or D.Rouge)
		end
	end
	local y = D.S(124)
	local x = nego()
	local cote = police and "police" or "braqueurs"
	if x.prop and x.prop.par ~= cote then
		bouton(panneau, "ACCEPTER", D.Vert, y, function() E.Action("nego_repondre", { oui = true }) end)
		bouton(panneau, "REFUSER", D.Rouge, y + D.S(52), function() E.Action("nego_repondre", { oui = false }) end)
	else
		bouton(panneau, "UN OTAGE CONTRE UNE MINUTE", D.Or, y, function() E.Action("nego_proposer", { quoi = "otage" }) end)
		if police then
			bouton(panneau, "RENDEZ-VOUS", D.Bleu, y + D.S(52), function() E.Action("nego_proposer", { quoi = "reddition" }) end)
		end
	end
	bouton(panneau, "RACCROCHER", D.Gris, h - D.S(70), function() E.Action("nego_raccrocher") fermer() end)
end


local signature = ""
E.SurEtat.negociation = function(et)
	if (E.PageActive and E.PageActive()) then
		if IsValid(panneau) then fermer() end
		return
	end
	local n = et.nego
	if not n or n.etat ~= "ligne" or (not suisNegociateur() and E.MonRole() ~= "braqueur") then
		if IsValid(panneau) then fermer() end
		return
	end
	local s = tostring(n.prop and (n.prop.quoi .. n.prop.par) or "") .. tostring(n.dernier and n.dernier.a or "")
	if IsValid(panneau) and s ~= signature then construire() end
	signature = s
end



local prochaineSonnerie = 0
hook.Add("Think", "KvnEtoile_Negociation", function()
	local et = E.Etat
	if et.phase ~= "casse" then
		if IsValid(panneau) then fermer() end
		return
	end
	local role = E.MonRole()
	local n = et.nego

	if role == "braqueur" and n and n.etat == "sonne" and CurTime() >= prochaineSonnerie then
		prochaineSonnerie = CurTime() + 2.2
		E.Son("telephone")
	end
	if (E.PageActive and E.PageActive()) then return end
	local appui = input.IsKeyDown(TOUCHE) and not vgui.GetKeyboardFocus() and not gui.IsGameUIVisible()
		and not (IsValid(vgui.GetHoveredPanel()) and vgui.GetHoveredPanel():GetClassName() == "TextEntry")
	if appui and not avant then
		if role == "police" then
			if not n or not suisNegociateur() then
				E.Action("nego_appeler")
			elseif n.etat == "ligne" then
				if IsValid(panneau) then fermer() else construire() end
			end
		elseif role == "braqueur" and n then
			if n.etat == "sonne" then
				E.Action("nego_decrocher")
			elseif n.etat == "ligne" then
				if IsValid(panneau) then fermer() else construire() end
			end
		end
	end
	avant = appui
end)


hook.Add("HUDPaint", "KvnEtoile_NegoIndice", function()
	local et = E.Etat
	if et.phase ~= "casse" or E.HUDCache or (E.PageActive and E.PageActive()) then return end
	local role = E.MonRole()
	local n = et.nego
	local texte
	if role == "police" then

		if n and suisNegociateur() then texte = n.etat == "sonne" and "Ça sonne…" or "Négociation ouverte" end
	elseif role == "braqueur" and n then
		texte = n.etat == "sonne" and "Le négociateur appelle : décroche" or "Négociation ouverte"
	end
	if not texte then return end
	local x, y = ScrW() - D.S(24), ScrH() - D.S(118)
	local f = D.Police("fort", 18)
	surface.SetFont(f)
	local tw = surface.GetTextSize(texte)
	local s = D.S(30)
	local largeur = tw + s + D.S(30)
	draw.RoundedBox(D.S(9), x - largeur + D.S(3), y + D.S(3), largeur, s + D.S(12), D.Encre)
	draw.RoundedBox(D.S(9), x - largeur, y, largeur, s + D.S(12), (n and n.etat == "sonne" and role == "braqueur") and D.Pulse(D.RougeSombre, D.Rouge, 8) or D.Fond2)
	D.Touche("N", x - largeur + D.S(8), y + D.S(6), s)
	draw.SimpleText(texte, f, x - largeur + s + D.S(18), y + D.S(6) + s / 2, D.Blanc, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if role == "braqueur" and et.redditionJusque and CurTime() < et.redditionJusque then
		D.Texte("La police propose de vous rendre : maintiens E (" .. math.ceil(et.redditionJusque - CurTime()) .. " s)",
			D.Police("fort", 20), ScrW() / 2, ScrH() * 0.72, D.Bleu, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, D.S(2))
	end
end)

E.SurMoment.nego_sonne = function(t)
	chat.AddText(D.Bleu, "[Police] ", D.Blanc, (t.flic or "Le négociateur") .. " appelle. Appuie sur N pour décrocher.")
end

E.SurMoment.reddition = function()
	chat.AddText(D.Bleu, "[Police] ", D.Blanc, "Vous pouvez vous rendre : maintiens E pendant 2 secondes.")
end


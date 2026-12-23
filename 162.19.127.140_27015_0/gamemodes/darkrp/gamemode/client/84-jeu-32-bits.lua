-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/84-jeu-32-bits.lua




















KAVEN.Jeu32 = KAVEN.Jeu32 or {}
local J = KAVEN.Jeu32
local CH = KAVEN.Charte

J.Actif = jit ~= nil and jit.arch == "x86"

local page



local function bloquer()
	if not J.Actif or not GetGlobalBool("kaven_jeu32", true) then return false end
	local ST, R, moi = KAVEN.Staff, KAVEN.Roles, LocalPlayer()
	if ST and isfunction(ST.EstStaff) then return not ST.EstStaff(moi) end
	return not (R and isfunction(R.EstStaff) and R.EstStaff(moi))
end

local function partir()
	if not bloquer() then
		if IsValid(page) then page:Remove() end
		return
	end
	net.Start(J.Net)
	net.SendToServer()

	timer.Simple(8, function() if bloquer() then RunConsoleCommand("disconnect") end end)
end


local coupe, coupeLargeur
local function couper(texte, police, largeur)
	if coupe and coupeLargeur == largeur then return coupe end
	surface.SetFont(police)
	local lignes, ligne = {}, ""
	for mot in string.gmatch(texte, "%S+") do
		local essai = ligne == "" and mot or (ligne .. " " .. mot)
		if surface.GetTextSize(essai) > largeur and ligne ~= "" then
			lignes[#lignes + 1] = ligne
			ligne = mot
		else
			ligne = essai
		end
	end
	if ligne ~= "" then lignes[#lignes + 1] = ligne end
	coupe, coupeLargeur = lignes, largeur
	return lignes
end


function J.Montrer(apercu)
	if IsValid(page) then page:Remove() end
	local I = KAVEN.Interface
	local fin = RealTime() + J.Page
	local envoye = false

	page = vgui.Create("DPanel")
	page:SetSize(ScrW(), ScrH())
	page:SetPos(0, 0)
	page:SetDrawOnTop(true)
	page:MakePopup()
	page:SetKeyboardInputEnabled(false)

	local bouton = vgui.Create("DButton", page)
	bouton:SetText("")
	bouton:SetCursor("hand")

	function page:PerformLayout(w, h)
		local bl, bh = I.E(380), I.E(54)
		bouton:SetSize(bl, bh)
		bouton:SetPos(math.floor((w - bl) / 2), math.floor(h / 2 + I.E(250)))
	end

	function page:Paint(w, h)
		surface.SetDrawColor(CH.EncreProfond.r, CH.EncreProfond.g, CH.EncreProfond.b, 250)
		surface.DrawRect(0, 0, w, h)

		local l, hp = math.min(w - I.E(80), I.E(920)), I.E(470)
		local x, y = math.floor((w - l) / 2), math.floor(h / 2 - hp / 2 - I.E(20))
		I.Verre(x, y, l, hp, I.E(18), 235)

		draw.RoundedBox(I.E(2), x + I.E(14), y + I.E(28), I.E(4), hp - I.E(56), CH.Etincelle)

		local tx, ty = x + I.E(44), y + I.E(30)
		draw.SimpleText(J.Titre, "Kaven.Titre", tx, ty, CH.Etincelle)
		ty = ty + I.E(54)
		for _, ligne in ipairs(couper(J.Intro, "Kaven.Corps", l - I.E(88))) do
			draw.SimpleText(ligne, "Kaven.Corps", tx, ty, CH.Craie)
			ty = ty + I.E(28)
		end
		ty = ty + I.E(18)
		for i, etape in ipairs(J.Etapes) do
			draw.RoundedBox(I.E(14), tx, ty - I.E(2), I.E(28), I.E(28), CH.Turquoise)
			draw.SimpleText(tostring(i), "Kaven.Fort", tx + I.E(14), ty + I.E(12), CH.EncreProfond, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(etape, "Kaven.Fort", tx + I.E(42), ty, CH.TurquoiseClair)
			ty = ty + I.E(42)
		end
		ty = ty + I.E(10)
		draw.SimpleText(J.Pied, "Kaven.Moyen", tx, ty, CH.CraieFaible)

		local reste = math.max(0, math.ceil(fin - RealTime()))
		local bas = apercu and "Aperçu : clique pour fermer." or ("Déconnexion dans " .. reste .. " s")
		draw.SimpleText(bas, "Kaven.Petit", w / 2, h / 2 + I.E(320), CH.CraieTresFaible, TEXT_ALIGN_CENTER)
		if not apercu and reste <= 0 and not envoye then
			envoye = true
			partir()
		end
	end

	function bouton:Paint(w, h)
		draw.RoundedBox(h / 2, 0, 0, w, h, self:IsHovered() and CH.TurquoiseClair or CH.Turquoise)
		draw.SimpleText(apercu and "Fermer" or "J'ai compris, je passe en 64 bits", "Kaven.Fort", w / 2, h / 2,
			CH.EncreProfond, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	function bouton:DoClick()
		if apercu then page:Remove() return end
		if envoye then return end
		envoye = true
		partir()
	end
end

hook.Add("InitPostEntity", "kaven_jeu_32", function()
	if not J.Actif then return end
	MsgN("[KAVEN] jeu en 32 bits : page pour passer en 64 bits" .. (bloquer() and ", puis deconnexion" or " (apercu)")
		.. " ; prechauffage des modeles coupe.")
	timer.Simple(1, function() J.Montrer(not bloquer()) end)
end)

concommand.Add("kaven_64bits", function()
	MsgN(J.Actif and "[KAVEN] ton jeu tourne en 32 bits." or "[KAVEN] ton jeu tourne deja en 64 bits (apercu de la page).")
	J.Montrer(not bloquer())
end)


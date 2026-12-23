-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/44-racket.lua

















local C = KAVEN.Charte
local I = KAVEN.Interface
local N = KAVEN.Net
local R = KAVEN.Racket

KAVEN.RacketClient = KAVEN.RacketClient or {}
local K = KAVEN.RacketClient

local ENCRE_FOND = C.Alpha(C.Encre, 238)
local PISTE = Color(244, 247, 243, 24)

local function argent(n) return I.Montant(n) .. " $" end




function K.Viser(ply)
	if not R.Racketteur(ply) then return end
	local tr = ply:GetEyeTrace()
	local cible = tr.Entity
	if not (IsValid(cible) and cible:IsPlayer()) then return end
	if tr.StartPos:DistToSqr(tr.HitPos) > R.Portee ^ 2 then return end
	if not R.Cible(ply, cible) then return end
	return cible
end


local function attente(ply, cible)
	local maintenant = CurTime()
	local pret = ply:GetNW2Float(R.VarPret, 0)
	if pret > maintenant then return "Prochain racket dans " .. R.Duree(pret - maintenant) end
	local tranquille = cible:GetNW2Float(R.VarTranquille, 0)
	if tranquille > maintenant then
		return string.format("%s est tranquille encore %s", cible:Nick(), R.Duree(tranquille - maintenant))
	end
end



local function bouton(parent, texte, couleur, rappel)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b.Texte = texte
	b.Paint = function(self, w, h)
		local survol = self:IsHovered() and self:IsEnabled()
		local r = math.floor(h / 2)
		if couleur then

			draw.RoundedBox(r, 0, 0, w, h, C.Encre)
			local c = survol and Color(math.min(couleur.r + 20, 255), math.min(couleur.g + 20, 255), math.min(couleur.b + 20, 255)) or couleur
			draw.RoundedBox(r - 3, 3, 3, w - 6, h - 6, self:IsEnabled() and c or C.Alpha(couleur, 90))
			draw.SimpleText(self.Texte, "Kaven.Gras", w / 2, h / 2, C.Encre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		else
			draw.RoundedBox(r, 0, 0, w, h, Color(244, 247, 243, survol and 44 or 22))
			draw.SimpleText(self.Texte, "Kaven.Fort", w / 2, h / 2, C.Craie, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
	b.DoClick = function() surface.PlaySound("garrysmod/ui_click.wav") rappel() end
	return b
end


local function curseur(parent, valeur, rappel)
	local p = vgui.Create("DPanel", parent)
	p.Valeur = valeur
	p:SetCursor("hand")
	p.Paint = function(self, w, h)
		local part = (self.Valeur - R.Min) / (R.Max - R.Min)
		local hb = I.E(8)
		local y = math.floor((h - hb) / 2)
		draw.RoundedBox(hb / 2, 0, y, w, hb, PISTE)
		draw.RoundedBox(hb / 2, 0, y, math.max(hb, w * part), hb, C.Alerte)
		local r = I.E(11)
		local x = math.Clamp(math.floor(w * part), r, w - r)
		draw.RoundedBox(r, x - r, math.floor(h / 2) - r, r * 2, r * 2, C.Encre)
		draw.RoundedBox(r - 3, x - r + 3, math.floor(h / 2) - r + 3, r * 2 - 6, r * 2 - 6, C.Craie)
	end
	p.Regler = function(self, v)
		v = R.Arrondir(v)
		if v ~= self.Valeur then
			self.Valeur = v
			rappel(v)
		end
	end
	p.Placer = function(self)
		local x = self:CursorPos()
		self:Regler(R.Min + math.Clamp(x / self:GetWide(), 0, 1) * (R.Max - R.Min))
	end
	p.OnMousePressed = function(self, code)
		if code ~= MOUSE_LEFT then return end
		self.Tire = true
		self:MouseCapture(true)
		self:Placer()
	end
	p.OnMouseReleased = function(self)
		self.Tire = false
		self:MouseCapture(false)
	end
	p.Think = function(self)
		if not self.Tire then return end
		if input.IsMouseDown(MOUSE_LEFT) then self:Placer()
		else self:OnMouseReleased() end
	end
	p.OnMouseWheeled = function(self, delta)
		self:Regler(self.Valeur + delta * R.Pas * 2)
		return true
	end
	return p
end



K.Somme = K.Somme or R.Defaut

function K.Ouvrir(cible)
	if IsValid(K.Fenetre) then K.Fenetre:Remove() end

	local W, H = I.E(460), I.E(318)
	local f = vgui.Create("EditablePanel")
	K.Fenetre = f
	f:SetSize(W, H)
	f:Center()
	f:MakePopup()
	f.Cible = cible
	f.Somme = K.Somme
	f.Nom = cible:Nick()
	surface.PlaySound("buttons/lightswitch2.wav")

	f.Paint = function(self, w, h)
		draw.RoundedBox(I.E(16), 0, 0, w, h, ENCRE_FOND)
		draw.RoundedBoxEx(I.E(16), 0, 0, w, I.E(6), C.Alerte, true, true, false, false)
		surface.SetDrawColor(127, 232, 220, 46)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
		local m = I.E(26)
		draw.SimpleText("RACKET", "Kaven.SousTitre", m, I.E(22), C.Alerte)
		draw.SimpleText(I.Tronquer(self.Nom, "Kaven.Fort", w - I.E(170)), "Kaven.Fort", w - m, I.E(26), C.Craie, TEXT_ALIGN_RIGHT)
		draw.SimpleText("Combien tu exiges ?", "Kaven.Corps", w / 2, I.E(66), C.CraieFaible, TEXT_ALIGN_CENTER)
		draw.SimpleText(argent(self.Somme), "Kaven.GrosChiffres", w / 2, I.E(92), C.Etincelle, TEXT_ALIGN_CENTER)
		draw.SimpleText(argent(R.Min), "Kaven.Minuscule", m, I.E(176), C.CraieTresFaible)
		draw.SimpleText(argent(R.Max), "Kaven.Minuscule", w - m, I.E(176), C.CraieTresFaible, TEXT_ALIGN_RIGHT)
	end

	local m = I.E(26)
	local barre = curseur(f, f.Somme, function(v) f.Somme = v end)
	barre:SetPos(m, I.E(146))
	barre:SetSize(W - m * 2, I.E(28))


	local n = #R.Propositions
	local ecart = I.E(8)
	local lp = math.floor((W - m * 2 - ecart * (n - 1)) / n)
	for i, v in ipairs(R.Propositions) do
		local p = vgui.Create("DButton", f)
		p:SetText("")
		p:SetPos(m + (i - 1) * (lp + ecart), I.E(200))
		p:SetSize(lp, I.E(32))
		p.Paint = function(self, w, h)
			local choisi = f.Somme == v
			local fond = choisi and C.Alpha(C.Etincelle, 60) or Color(244, 247, 243, self:IsHovered() and 36 or 16)
			draw.RoundedBox(math.floor(h / 2), 0, 0, w, h, fond)
			draw.SimpleText(I.Montant(v), "Kaven.Fort", w / 2, h / 2, choisi and C.Etincelle or C.Craie, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		p.DoClick = function()
			surface.PlaySound("garrysmod/ui_click.wav")
			f.Somme = v
			barre.Valeur = v
		end
	end

	local lb, hb = math.floor((W - m * 2 - I.E(12)) / 2), I.E(46)
	local annuler = bouton(f, "Annuler", nil, function() f:Remove() end)
	annuler:SetPos(m, H - hb - I.E(22))
	annuler:SetSize(lb, hb)

	f.Exiger = function()
		if not IsValid(f.Cible) then return f:Remove() end
		K.Somme = f.Somme
		N.Envoyer("kvn.racket.exiger", { cible = f.Cible, montant = f.Somme })
		f:Remove()
	end
	local exiger = bouton(f, "Exiger", C.Alerte, f.Exiger)
	exiger:SetPos(m + lb + I.E(12), H - hb - I.E(22))
	exiger:SetSize(lb, hb)

	f.OnKeyCodePressed = function(self, touche)
		if touche == KEY_ENTER or touche == KEY_PAD_ENTER then self.Exiger()
		elseif touche == KEY_ESCAPE or touche == R.Touche then self:Remove() end
	end



	f.Think = function(self)
		local ply = LocalPlayer()
		if not (IsValid(self.Cible) and self.Cible:Alive() and R.Racketteur(ply))
			or ply:GetPos():DistToSqr(self.Cible:GetPos()) > (R.Portee + 120) ^ 2 then
			self:Remove()
		end
	end
end



function K.Demande(racketteur, montant, delai)
	if IsValid(K.Popup) then K.Popup:Remove() end
	if not IsValid(racketteur) then return end

	local W, H = I.E(500), I.E(262)
	local p = vgui.Create("EditablePanel")
	K.Popup = p
	p:SetSize(W, H)
	p:SetPos(math.floor((ScrW() - W) / 2), math.floor(ScrH() * 0.60))
	p:MakePopup()


	p:SetKeyboardInputEnabled(false)

	p.Nom = racketteur:Nick()
	p.Metier = team.GetName(racketteur:Team()) or ""
	p.Montant = montant
	p.Debut, p.Fin = CurTime(), CurTime() + delai
	local sur = math.floor(LocalPlayer():getDarkRPVar("money") or 0)
	p.Donne = math.min(montant, sur)
	surface.PlaySound("buttons/blip1.wav")

	p.Paint = function(self, w, h)
		draw.RoundedBox(I.E(16), 0, 0, w, h, ENCRE_FOND)
		draw.RoundedBoxEx(I.E(16), 0, 0, w, I.E(6), C.Alerte, true, true, false, false)
		surface.SetDrawColor(127, 232, 220, 46)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
		local m = I.E(26)
		local reste = math.max(0, self.Fin - CurTime())
		draw.SimpleText("RACKET", "Kaven.SousTitre", m, I.E(22), C.Alerte)
		draw.SimpleText(math.ceil(reste) .. " s", "Kaven.Chiffres", w - m, I.E(22), C.Craie, TEXT_ALIGN_RIGHT)
		local qui = I.Tronquer(self.Nom, "Kaven.Fort", w - m * 2 - I.E(150))
		draw.SimpleText(qui .. (self.Metier ~= "" and (" · " .. self.Metier) or ""), "Kaven.Fort", w / 2, I.E(62), C.Craie, TEXT_ALIGN_CENTER)
		draw.SimpleText("te menace et exige", "Kaven.Corps", w / 2, I.E(86), C.CraieFaible, TEXT_ALIGN_CENTER)
		draw.SimpleText(argent(self.Montant), "Kaven.GrosChiffres", w / 2, I.E(110), C.Etincelle, TEXT_ALIGN_CENTER)
		local t = "Tu ne peux pas refuser : sans réponse, tu paies à la fin du temps."
		if self.Donne < self.Montant then
			t = self.Donne > 0 and ("Tu n'as que " .. argent(self.Donne) .. " sur toi : tu donnes tout.")
				or "Tu n'as pas un dollar sur toi."
		end
		draw.SimpleText(t, "Kaven.Petit", w / 2, I.E(152), C.CraieFaible, TEXT_ALIGN_CENTER)
		I.Barre(m, I.E(178), w - m * 2, I.E(6), reste / math.max(self.Fin - self.Debut, 1), C.Alerte)
	end

	local m = I.E(26)
	local lb, hb = math.floor((W - m * 2 - I.E(12)) / 2), I.E(46)
	local function repondre(payer)
		if p.Repondu then return end
		p.Repondu = true
		N.Envoyer("kvn.racket.repondre", { payer = payer })
		p:Remove()
	end

	local payer = bouton(p, p.Donne > 0 and ("Payer " .. argent(p.Donne)) or "Payer", C.Etincelle, function() repondre(true) end)
	payer:SetPos(m, H - hb - I.E(20))
	payer:SetSize(W - m * 2, hb)


	p.Think = function(self)
		if CurTime() > self.Fin + 2 then self:Remove() end
	end
end





local function invite(ply)
	if IsValid(K.Fenetre) or IsValid(K.Popup) or K.Attente then return end
	local cible = K.Viser(ply)
	if not cible then return end

	local raison = attente(ply, cible)
	local texte = raison or ("Racketter " .. cible:Nick())
	surface.SetFont("Kaven.Fort")
	local lt, ht = surface.GetTextSize(texte)
	local tk = I.E(30)
	local pad = I.E(8)
	local l = tk + pad * 3 + lt
	local h = tk + pad * 2
	local x = math.floor((ScrW() - l) / 2)
	local y = math.floor(ScrH() / 2 + I.E(70))

	draw.RoundedBox(math.floor(h / 2), x, y, l, h, C.Alpha(C.Encre, 215))
	local cle = raison and C.CraieTresFaible or C.Craie
	draw.RoundedBox(I.E(8), x + pad, y + pad, tk, tk, cle)
	draw.SimpleText("G", "Kaven.Gras", x + pad + tk / 2, y + pad + tk / 2, C.Encre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(texte, "Kaven.Fort", x + pad * 2 + tk, y + math.floor((h - ht) / 2), raison and C.CraieFaible or C.Craie)
end


local function bandeau()
	local a = K.Attente
	if not a then return end
	local maintenant = CurTime()
	if maintenant > a.Fin + 2 or not IsValid(a.Victime) then K.Attente = nil return end

	local reste = math.max(0, a.Fin - maintenant)
	local titre = "RACKET EN COURS"
	local detail = string.format("%s réfléchit… %s exigés, %d s", a.Nom, argent(a.Montant), math.ceil(reste))
	surface.SetFont("Kaven.Corps")
	local ld = surface.GetTextSize(detail)
	local l = math.max(ld + I.E(60), I.E(340))
	local h = I.E(78)
	local x = math.floor((ScrW() - l) / 2)
	local y = math.floor(ScrH() * 0.16)
	draw.RoundedBox(I.E(12), x, y, l, h, C.Alpha(C.Encre, 230))
	draw.RoundedBoxEx(I.E(12), x, y, I.E(8), h, C.Alerte, true, false, true, false)
	draw.SimpleText(titre, "Kaven.SousTitre", x + I.E(30), y + I.E(8), C.Alerte)
	draw.SimpleText(detail, "Kaven.Corps", x + I.E(30), y + I.E(36), C.Craie)
	I.Barre(x + I.E(30), y + h - I.E(12), l - I.E(52), I.E(5), reste / R.Delai, C.Alerte)
end

hook.Add("HUDPaint", "kaven_racket", function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	invite(ply)
	bandeau()
end)



hook.Add("PlayerButtonDown", "kaven_racket", function(ply, touche)
	if touche ~= R.Touche or ply ~= LocalPlayer() then return end
	if not IsFirstTimePredicted() then return end
	if IsValid(K.Fenetre) or IsValid(K.Popup) or K.Attente then return end
	if gui.IsGameUIVisible() or IsValid(vgui.GetKeyboardFocus()) then return end
	local cible = K.Viser(ply)
	if not cible then return end
	local raison = attente(ply, cible)
	if raison then
		notification.AddLegacy(raison .. ".", NOTIFY_ERROR, 3)
		return
	end
	K.Ouvrir(cible)
end)



hook.Add("OnPauseMenuShow", "kaven_racket", function()
	if IsValid(K.Fenetre) then
		K.Fenetre:Remove()
		return false
	end
end)



N.Recevoir("kvn.racket.demande", function(d)
	K.Demande(d.racketteur, d.montant, d.delai)
end)

N.Recevoir("kvn.racket.attente", function(d)
	if not IsValid(d.victime) then return end
	K.Attente = { Victime = d.victime, Nom = d.victime:Nick(), Montant = d.montant, Fin = CurTime() + d.delai }
end)

N.Recevoir("kvn.racket.fin", function()
	if IsValid(K.Popup) then K.Popup:Remove() end
	K.Attente = nil
end)


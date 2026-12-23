-- oink.industries
-- lua source: addons/kaven_tickets/lua/kaven_tickets/cl_notes.lua










local T = KavenTickets


local function couleurs()
	local ch = KAVEN and KAVEN.Charte or {}
	return {
		fond = ch.EncreProfond or Color(10, 31, 38), panneau = ch.Encre or Color(15, 42, 51),
		turq = ch.Turquoise or Color(34, 201, 190), turqc = ch.TurquoiseClair or Color(127, 232, 220),
		or_ = ch.Etincelle or Color(255, 209, 102), blanc = ch.Craie or Color(244, 247, 243),
		faible = ch.CraieFaible or Color(244, 247, 243, 158), tfaible = ch.CraieTresFaible or Color(244, 247, 243, 102),
		rouge = ch.Alerte or Color(240, 106, 90),
	}
end


local echellePolices
local function polices(s)
	if echellePolices == s then return end
	echellePolices = s
	surface.CreateFont("KavenNote.Titre", { font = "Kaven Titre", size = math.floor(24 * s), weight = 400, antialias = true, extended = true })
	surface.CreateFont("KavenNote.Texte", { font = "Kaven Texte Moyen", size = math.floor(16 * s), weight = 400, antialias = true, extended = true })
	surface.CreateFont("KavenNote.Fort", { font = "Kaven Texte Gras", size = math.floor(17 * s), weight = 400, antialias = true, extended = true })
	surface.CreateFont("KavenNote.Petit", { font = "Kaven Texte Moyen", size = math.floor(13 * s), weight = 400, antialias = true, extended = true })
end




local formes = {}
function T.FormeEtoile(r)
	local f = formes[r]
	if f then return f end
	f = { { x = 0, y = 0 } }
	for i = 0, 10 do
		local a = -math.pi / 2 + i * math.pi / 5
		local rr = (i % 2 == 0) and r or r * 0.45
		f[#f + 1] = { x = math.cos(a) * rr, y = math.sin(a) * rr }
	end
	formes[r] = f
	return f
end

function T.DessinerEtoile(cx, cy, r, couleur)
	local f = T.FormeEtoile(r)
	for i = 1, #f do f[i].x, f[i].y = f[i].x + cx, f[i].y + cy end
	draw.NoTexture()
	surface.SetDrawColor(couleur.r, couleur.g, couleur.b, couleur.a or 255)
	surface.DrawPoly(f)
	for i = 1, #f do f[i].x, f[i].y = f[i].x - cx, f[i].y - cy end
end


local CONTOUR, ETEINTE, BORD = Color(6, 20, 25), Color(255, 255, 255, 34), Color(6, 20, 25, 235)
local VOILE, VOILE_SURVOL, CHAMP, CHAMP_ACTIF = Color(255, 255, 255, 12), Color(255, 255, 255, 26), Color(255, 255, 255, 12), Color(255, 255, 255, 22)
local CROIX_SURVOL, CROIX = Color(240, 106, 90, 60), Color(255, 255, 255, 14)
local SECRET_FOND = Color(255, 209, 102, 34)

local MOTS = { "Pas du tout aidé", "Bof", "Correct", "Bien aidé", "Parfait !" }

local attente = {}
local ouverte

local function fermer()
	if IsValid(ouverte) then ouverte:Remove() end
	ouverte = nil
	timer.Remove("KavenTickets.NoteFin")
	local suivant = table.remove(attente, 1)
	if suivant then timer.Simple(0.4, function() T.OuvrirNote(suivant) end) end
end

local function delai(s)
	timer.Create("KavenTickets.NoteFin", s, 1, function() if IsValid(ouverte) then fermer() end end)
end

function T.OuvrirNote(t)
	if IsValid(ouverte) then
		if #attente < 3 then attente[#attente + 1] = t end
		return
	end
	local C = couleurs()
	local s = math.Clamp(ScrH() / 1080, 0.82, 1.15)
	polices(s)



	local w, h = math.floor(430 * s), math.floor(296 * s)
	local choix, survol = 0, 0
	local sousTitre = "Comment " .. t.staff .. " t'a aidé ? (ticket #" .. t.id .. ")"

	local p = vgui.Create("EditablePanel")
	ouverte = p
	p:SetSize(w, h)
	p:SetPos((ScrW() - w) / 2, math.floor(ScrH() * 0.56 - h / 2))
	p:MakePopup()
	p:SetKeyboardInputEnabled(false)
	p.Paint = function(_, pw, ph)
		draw.RoundedBox(math.floor(16 * s), 0, 0, pw, ph, BORD)
		draw.RoundedBox(math.floor(14 * s), 2, 2, pw - 4, ph - 4, C.fond)
		draw.RoundedBoxEx(math.floor(14 * s), 2, 2, pw - 4, math.floor(5 * s), C.turq, true, true, false, false)
		draw.SimpleText("TON TICKET EST RÉGLÉ", "KavenNote.Titre", 20 * s, 18 * s, C.blanc)
		draw.SimpleText(sousTitre, "KavenNote.Texte", 20 * s, 50 * s, C.faible)
		draw.RoundedBox(math.floor(8 * s), 20 * s, 76 * s, pw - 40 * s, 28 * s, SECRET_FOND)
		surface.SetFont("KavenNote.Fort")
		local secret = "Note secrète : " .. t.staff .. " ne la voit pas"
		if surface.GetTextSize(secret) > pw - 56 * s then secret = "Note secrète : le staff ne la voit pas" end
		draw.SimpleText(secret, "KavenNote.Fort", pw / 2, 90 * s, C.or_, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		local mot = MOTS[survol > 0 and survol or choix]
		draw.SimpleText(mot or "Choisis tes étoiles", "KavenNote.Fort", pw / 2, 172 * s, mot and C.or_ or C.tfaible, TEXT_ALIGN_CENTER)
	end

	local x = p:Add("DButton")
	x:SetText("") x:SetSize(28 * s, 28 * s) x:SetPos(w - 38 * s, 12 * s)
	x.Paint = function(b, bw, bh)
		draw.RoundedBox(6, 0, 0, bw, bh, b:IsHovered() and CROIX_SURVOL or CROIX)
		draw.SimpleText("×", "KavenNote.Texte", bw / 2, bh / 2, b:IsHovered() and C.rouge or C.faible, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	x.DoClick = fermer


	local r = math.floor(17 * s)
	local pas = math.floor(48 * s)
	local x0 = math.floor(w / 2 - 2 * pas)
	for i = 1, 5 do
		local b = p:Add("DButton")
		b:SetText("") b:SetSize(pas, pas) b:SetPos(x0 + (i - 1) * pas - pas / 2, 112 * s)
		b.Paint = function(_, bw, bh)
			local n = survol > 0 and survol or choix
			local allumee = i <= n
			T.DessinerEtoile(bw / 2, bh / 2, r + 2, CONTOUR)
			T.DessinerEtoile(bw / 2, bh / 2, r, allumee and C.or_ or ETEINTE)
		end
		b.OnCursorEntered = function() survol = i end
		b.OnCursorExited = function() if survol == i then survol = 0 end end
		b.DoClick = function()
			choix = i
			surface.PlaySound("buttons/button15.wav")
			delai(120)
		end
	end


	local champ = p:Add("DTextEntry")
	champ:SetPos(20 * s, 200 * s) champ:SetSize(w - 40 * s, 32 * s)
	champ:SetFont("KavenNote.Texte")
	champ:SetPlaceholderText("Un mot ? Seule la direction le lit (facultatif)")
	champ:SetUpdateOnType(false)
	champ.AllowInput = function(e, c) return #e:GetValue() >= 200 end
	champ.Paint = function(e, ew, eh)
		draw.RoundedBox(8, 0, 0, ew, eh, e:HasFocus() and CHAMP_ACTIF or CHAMP)
		e:DrawTextEntryText(C.blanc, C.turq, C.blanc)
		if e:GetValue() == "" and not e:HasFocus() then
			draw.SimpleText(e:GetPlaceholderText(), "KavenNote.Texte", 8 * s, eh / 2, C.tfaible, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end
	champ.OnGetFocus = function() if IsValid(p) then p:SetKeyboardInputEnabled(true) delai(120) end end
	champ.OnLoseFocus = function() if IsValid(p) then p:SetKeyboardInputEnabled(false) end end

	local function envoyer()
		if choix < 1 then return end
		net.Start("kaven_tickets_avis")
		net.WriteUInt(t.id, 32)
		net.WriteUInt(choix, 3)
		net.WriteString(string.sub(champ:GetValue() or "", 1, 400))
		net.SendToServer()
		fermer()
	end
	champ.OnEnter = envoyer

	local bas = 246 * s
	local env = p:Add("DButton")
	env:SetText("") env:SetPos(w - 20 * s - 150 * s, bas) env:SetSize(150 * s, 34 * s)
	env.Paint = function(b, bw, bh)
		local actif = choix > 0
		draw.RoundedBox(8, 0, 0, bw, bh, actif and (b:IsHovered() and C.turqc or C.turq) or VOILE)
		draw.SimpleText("Envoyer", "KavenNote.Fort", bw / 2, bh / 2, actif and C.panneau or C.tfaible, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	env.DoClick = envoyer

	local tard = p:Add("DButton")
	tard:SetText("") tard:SetPos(20 * s, bas) tard:SetSize(120 * s, 34 * s)
	tard.Paint = function(b, bw, bh)
		draw.RoundedBox(8, 0, 0, bw, bh, b:IsHovered() and VOILE_SURVOL or VOILE)
		draw.SimpleText("Plus tard", "KavenNote.Texte", bw / 2, bh / 2, C.faible, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	tard.DoClick = fermer

	delai(30)
	surface.PlaySound("buttons/button17.wav")
end

net.Receive("kaven_tickets_noter", function()
	local id = net.ReadUInt(32)
	local staff = net.ReadString()
	local message = net.ReadString()
	T.OuvrirNote({ id = id, staff = staff ~= "" and staff or "le staff", message = message })
end)


hook.Add("OnScreenSizeChanged", "KavenTickets.Note", function() if IsValid(ouverte) then ouverte:Remove() ouverte = nil end end)


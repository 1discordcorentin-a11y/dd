-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/51-ac-menu.lua

















local AC = KAVEN.AntiCheat
if not AC or not AC.Net then return end

local A  = AC.Actions
local ch = KAVEN.Charte or {}

local BLANC   = ch.Craie or Color(244, 247, 243)
local FAIBLE  = ch.CraieFaible or Color(244, 247, 243, 158)
local TFAIBLE = ch.CraieTresFaible or Color(244, 247, 243, 102)
local FOND    = ch.EncreProfond or Color(10, 31, 38)
local PANNEAU = ch.Encre or Color(15, 42, 51)
local TURQ    = ch.Turquoise or Color(34, 201, 190)
local TURQC   = ch.TurquoiseClair or Color(127, 232, 220)
local OR      = ch.Etincelle or Color(255, 209, 102)
local ROUGE   = ch.Alerte or Color(240, 106, 90)
local ORANGE  = Color(240, 160, 90)
local VERT    = Color(88, 205, 130)
local GRIS    = Color(120, 136, 142)

local TITRE, GRAS, CORPS, PETIT, MINI = "Kaven.Titre", "Kaven.Fort", "Kaven.Corps", "Kaven.Petit", "Kaven.Minuscule"

local COULEUR_STATUT = { propre = VERT, surveille = OR, suspect = ORANGE, flagrant = ROUGE }
local COULEUR_TIER = { A = ROUGE, B = ORANGE, C = GRIS, ["-"] = TURQ }
local NOM_TIER = { A = "CERTAIN", B = "FORT", C = "SOUTIEN", ["-"] = "NOTE" }
local NOM_SANCTION = {
	avert = "Avertissement", renvoi = "Renvoi d'office", renvoi_staff = "Renvoi", renvoi_ext = "Renvoi",
	ban = "Ban d'office", ban_staff = "Ban", blanchi = "Dossier remis à zéro", props = "Outils retirés",
	blocage = "Blocage", blocage_lie = "Blocage (compte lié)", deblocage = "Blocage levé",
}

local function alpha(c, a) return Color(c.r, c.g, c.b, a) end
local function rbox(r, x, y, w, h, col) draw.RoundedBox(r, x, y, w, h, col) end
local function heure(ts) return KAVEN.Temps and KAVEN.Temps.Lisible(ts, "%H:%M:%S") or os.date("%H:%M:%S", ts) end
local function jour(ts) return KAVEN.Temps and KAVEN.Temps.Lisible(ts, "%d/%m/%Y %H:%M") or os.date("%d/%m/%Y %H:%M", ts) end
local function nomStatut(s) return AC.Statuts[s] and AC.Statuts[s].nom or "?" end



local frame, colonne, corps, entete, barreActions, zone, piedInfo
local onglet, sousOnglet = "joueurs", "signaux"
local niveau = 0
local joueurs, etat = {}, {}
local selection
local dossier
local pageSignaux = 0
local recherche = ""
local info, infoFin, infoBon = "", 0, false

local function demander(action, a1, a2, n1, n2)
	net.Start(AC.Net.menu)
	net.WriteUInt(action, 8)
	net.WriteString(a1 or "")
	net.WriteString(a2 or "")
	net.WriteInt(n1 or 0, 32)
	net.WriteInt(n2 or 0, 32)
	net.SendToServer()
end

local function vider(panneau)
	if not IsValid(panneau) then return end
	local c = panneau.GetCanvas and panneau:GetCanvas()
	if IsValid(c) then c:Clear() else panneau:Clear() end
end

local function barreFine(sc)
	local sb = sc:GetVBar()
	if not IsValid(sb) then return end
	sb:SetWide(8)
	sb.Paint = function() end
	sb.btnUp.Paint = function() end
	sb.btnDown.Paint = function() end
	sb.btnGrip.Paint = function(_, w, h) rbox(4, 1, 0, w - 2, h, Color(255, 255, 255, 40)) end
end


local function couper(texte, police, largeur)
	surface.SetFont(police)
	local lignes, courante = {}, ""
	for mot in string.gmatch(tostring(texte), "%S+") do
		local essai = courante == "" and mot or (courante .. " " .. mot)
		if surface.GetTextSize(essai) > largeur and courante ~= "" then
			lignes[#lignes + 1] = courante
			courante = mot
		else
			courante = essai
		end
	end
	if courante ~= "" then lignes[#lignes + 1] = courante end
	return lignes
end

local function bouton(parent, texte, couleur, actif, fn)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b.texte, b.actif = texte, actif ~= false
	b.Paint = function(s, w, h)
		local c = s.actif and couleur or GRIS
		rbox(7, 0, 0, w, h, alpha(c, s.actif and (s:IsHovered() and 235 or 180) or 50))
		draw.SimpleText(s.texte, PETIT, w / 2, h / 2, s.actif and FOND or TFAIBLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	b.DoClick = function(s)
		if not s.actif then
			surface.PlaySound("buttons/button10.wav")
			return
		end
		surface.PlaySound("buttons/button14.wav")
		fn(s)
	end
	return b
end

local function resumeFamilles(cats)
	local parts = {}
	for _, cat in ipairs(AC.OrdreCategories) do
		local n = cats and tonumber(cats[cat]) or 0
		if n > 0 then parts[#parts + 1] = AC.Categories[cat] .. " " .. n end
	end
	return table.concat(parts, "  ·  ")
end



local PAGE_IMAGE = [[<html><head><meta charset="utf-8"><style>
html,body{margin:0;padding:0;background:#0A1F26;overflow:hidden;width:100%;height:100%;font-family:Arial}
#m{position:absolute;left:0;right:0;top:45%;text-align:center;color:#8FA3AA;font-size:18px}
#i{position:absolute;left:0;top:0;display:none}
</style></head><body><div id="m">En attente de l'image…</div><img id="i">
<script>
var im=document.getElementById('i'),m=document.getElementById('m'),plein=false;
function ajuster(){var W=window.innerWidth,H=window.innerHeight,w=im.naturalWidth||1,h=im.naturalHeight||1;
 if(plein){im.style.width=w+'px';im.style.height=h+'px';im.style.left='0px';im.style.top='0px';document.body.style.overflow='auto';return;}
 var s=Math.min(W/w,H/h);document.body.style.overflow='hidden';
 im.style.width=Math.floor(w*s)+'px';im.style.height=Math.floor(h*s)+'px';
 im.style.left=Math.floor((W-w*s)/2)+'px';im.style.top=Math.floor((H-h*s)/2)+'px';}
im.onload=function(){m.style.display='none';im.style.display='block';ajuster();};
im.onclick=function(){plein=!plein;ajuster();};
window.onresize=ajuster;
function montrer(b){im.src='data:image/jpeg;base64,'+b;}
function dire(t){m.innerHTML=t;m.style.display='block';}
</script></body></html>]]

local vue

local function fermerVue()
	if not vue then return end
	if vue.direct and vue.sid then demander(A.directStop, vue.sid) end
	local f = vue.fen
	vue = nil
	if IsValid(f) then f:Remove() end
end

local function ouvrirVue(sid, pseudo, direct)
	fermerVue()
	local fen = vgui.Create("DFrame")
	fen:SetSize(math.min(1180, ScrW() - 60), math.min(760, ScrH() - 60))
	fen:Center()
	fen:SetTitle("")
	fen:ShowCloseButton(false)
	fen:MakePopup()
	vue = { fen = fen, sid = sid, direct = direct, legende = "", images = 0, depuis = RealTime(), qualite = 2 }
	local v = vue

	fen.Paint = function(_, w, h)
		rbox(12, 0, 0, w, h, FOND)
		surface.SetDrawColor(direct and ROUGE or TURQ)
		surface.DrawRect(0, 0, w, 4)
		draw.SimpleText(direct and "DIRECT" or "CAPTURE", GRAS, 20, 24, direct and ROUGE or TURQ, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(pseudo or sid, GRAS, 110, 24, BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		local droite = v.legende
		if direct then
			droite = v.images > 0 and string.format("%d images reçues  ·  %d s", v.images, RealTime() - v.depuis)
				or "le jeu du joueur prépare la première image…"
		end
		draw.SimpleText(droite, MINI, w - 60, 24, FAIBLE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
	fen.OnRemove = function() if vue == v then fermerVue() end end

	local x = vgui.Create("DButton", fen)
	x:SetText("")
	x:SetSize(34, 28)
	x.Paint = function(s, w, h) draw.SimpleText("X", PETIT, w / 2, h / 2, s:IsHovered() and ROUGE or FAIBLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
	x.PerformLayout = function(s) s:SetPos(s:GetParent():GetWide() - 42, 10) end
	x.DoClick = fermerVue

	local bas = vgui.Create("DPanel", fen)
	bas:Dock(BOTTOM)
	bas:SetTall(44)
	bas:DockMargin(14, 6, 14, 10)






	bas.Paint = function(_, w, h)
		draw.SimpleText("L'image montre le JEU du joueur (menus, ESP, tout ce qui y est dessiné). Clic sur l'image : taille réelle.",
			MINI, w - 4, h / 2 - 9, TFAIBLE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		draw.SimpleText("Elle ne montre PAS les autres logiciels ni ce qu'ils posent par-dessus le jeu (viseur, filtre d'écran) : pour ça, partage d'écran Discord.",
			MINI, w - 4, h / 2 + 9, OR, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
	if direct then
		local noms = { "Léger", "Normal", "Net" }
		for q = 1, 3 do
			local b = bouton(bas, noms[q], TURQ, true, function()
				v.qualite = q
				demander(A.direct, sid, "", q)
			end)
			b:SetPos((q - 1) * 86, 6)
			b:SetSize(80, 32)

			b.Paint = function(s, w, h)
				local choisie = v.qualite == q
				rbox(7, 0, 0, w, h, choisie and TURQ or Color(255, 255, 255, s:IsHovered() and 30 or 14))
				draw.SimpleText(s.texte, PETIT, w / 2, h / 2, choisie and FOND or BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end
		local garder = bouton(bas, "Garder cette image", OR, true, function() demander(A.garder, sid) end)
		garder:SetPos(270, 6)
		garder:SetSize(170, 32)
	end

	local html = vgui.Create("DHTML", fen)
	html:Dock(FILL)
	html:DockMargin(14, 44, 14, 0)
	html:SetHTML(PAGE_IMAGE)
	v.html = html
	return v
end



net.Receive(AC.Net.voir, function()
	local genre, sid = net.ReadUInt(2), net.ReadString()
	net.ReadUInt(16)
	local w, h = net.ReadUInt(13), net.ReadUInt(13)
	local legende = net.ReadString()
	local direct = genre == 2

	local function regarde()
		if direct then return vue ~= nil and vue.direct == true and vue.sid == sid end
		return true
	end


	if not regarde() then demander(A.directStop, sid) return end

	net.ReadStream(nil, function(data)
		if not isstring(data) or #data < 100 or not regarde() then return end
		if not direct and (not vue or vue.direct or vue.sid ~= sid) then ouvrirVue(sid, nil, false) end
		if not vue or not IsValid(vue.html) then return end

		local b64 = util.Base64Encode(data, true)
		if not b64 then return end
		b64 = string.gsub(b64, "[\r\n]", "")
		vue.html:QueueJavascript("montrer('" .. b64 .. "')")
		vue.images = vue.images + 1
		if legende ~= "" then vue.legende = legende .. string.format("  ·  %d x %d", w, h) end

		if direct then demander(A.vu, sid) end
	end)
end)



local construireDossier, construireZone, construireCorps

local function ligneJoueur(parent, l)
	local row = parent:Add("DButton")
	row:Dock(TOP)
	row:DockMargin(0, 0, 6, 4)
	row:SetTall(52)
	row:SetText("")
	row.sid = l.sid
	local familles = resumeFamilles(l.session or l.cats)
	row.Paint = function(s, w, h)
		local choisi = selection == l.sid
		local col = COULEUR_STATUT[l.statut] or GRIS
		rbox(8, 0, 0, w, h, choisi and alpha(TURQ, 46) or (s:IsHovered() and Color(255, 255, 255, 18) or Color(0, 0, 0, 50)))
		rbox(3, 0, 6, 4, h - 12, col)
		draw.SimpleText(l.pseudo or "?", GRAS, 14, 17, l.enligne and BLANC or FAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)


		local quoi = familles ~= "" and familles or (l.metier or "")
		local sous = l.enligne and (l.staff and ("staff" .. (quoi ~= "" and (" · " .. quoi) or "")) or quoi) or "parti"
		draw.SimpleText(sous, MINI, 14, 37, TFAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(tostring(l.score or 0), GRAS, w - 12, 17, (l.score or 0) > 0 and col or TFAIBLE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		draw.SimpleText("fond " .. tostring(l.fond or 0), MINI, w - 12, 37, (l.fond or 0) > 0 and FAIBLE or TFAIBLE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
	row.DoClick = function()
		selection, dossier, pageSignaux = l.sid, nil, 0
		demander(A.dossier, l.sid)
		demander(sousOnglet == "captures" and A.captures or A.signaux, l.sid, "", 0)
		construireCorps()
	end
	return row
end

local function remplirColonne()
	if not IsValid(colonne) then return end
	vider(colonne)
	if onglet == "joueurs" then
		for _, l in ipairs(joueurs) do ligneJoueur(colonne, l) end
		if #joueurs == 0 then
			local v = colonne:Add("DPanel") v:Dock(TOP) v:SetTall(60)
			v.Paint = function(_, w, h) draw.SimpleText("Personne en ligne.", PETIT, w / 2, h / 2, FAIBLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
		end
	end
end



local signauxRecus, captures, plusDeSignaux = {}, {}, false

local function puce(x, y, texte, couleur)
	surface.SetFont(MINI)
	local w = surface.GetTextSize(texte) + 16
	rbox(9, x, y - 9, w, 18, alpha(couleur, 60))
	draw.SimpleText(texte, MINI, x + 8, y, couleur, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	return x + w + 6
end

local function construireEntete()
	if not IsValid(entete) then return end
	entete.Paint = function(_, w, h)
		rbox(10, 0, 0, w, h, Color(0, 0, 0, 60))
		local d = dossier
		if not d then
			draw.SimpleText(selection and "Lecture du dossier…" or "Choisis un joueur à gauche.", CORPS, 18, h / 2, FAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			return
		end

		local nComptes, nBannis = 0, 0
		for _, c in ipairs(istable(d.comptes) and d.comptes or {}) do
			nComptes = nComptes + 1
			if c.banni then nBannis = nBannis + 1 end
		end
		if d.vide then
			draw.SimpleText("Aucun dossier pour " .. tostring(d.sid) .. " : rien à lui reprocher.", CORPS, 18, h / 2, FAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			if nComptes > 0 then
				surface.SetFont(CORPS)
				local x = 18 + surface.GetTextSize("Aucun dossier pour " .. tostring(d.sid) .. " : rien à lui reprocher.") + 14
				x = puce(x, h / 2, nComptes .. " COMPTE(S) LIÉ(S)", nBannis > 0 and ROUGE or TURQC)
			end
			return
		end
		local col = COULEUR_STATUT[d.statut] or GRIS
		draw.SimpleText(d.pseudo or "?", TITRE, 18, 24, BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		surface.SetFont(TITRE)
		local x = 18 + surface.GetTextSize(d.pseudo or "?") + 14
		x = puce(x, 26, string.upper(nomStatut(d.statut)), col)
		if not d.enligne then x = puce(x, 26, "HORS LIGNE", GRIS) end
		if d.enligne and d.capteurs == false then x = puce(x, 26, "SANS CAPTEURS", ORANGE) end
		if d.sansOutils then x = puce(x, 26, "OUTILS RETIRÉS", ORANGE) end
		if istable(d.bloque) then
			local m = math.max(1, math.ceil((tonumber(d.bloque.reste) or 0) / 60))
			x = puce(x, 26, "BLOQUÉ · ENCORE " .. (m >= 60 and string.format("%d H %02d", math.floor(m / 60), m % 60) or (m .. " MIN")), ROUGE)
		end
		if d.cobaye then x = puce(x, 26, d.cobaye == 1 and "COBAYE À BLANC" or "COBAYE", TURQC) end
		if d.proprio then x = puce(x, 26, "JEU PRÊTÉ PAR " .. tostring(d.proprio), OR) end
		if nBannis > 0 then x = puce(x, 26, "LIÉ À " .. nBannis .. " BANNI(S)", ROUGE)
		elseif nComptes > 0 then x = puce(x, 26, nComptes .. " COMPTE(S) LIÉ(S)", TURQC) end

		draw.SimpleText(string.format("score en direct %d   ·   score de fond %d   ·   %d signaux   ·   %d renvoi(s)   ·   %d ban(s)   ·   %d avertissement(s)",
			d.score or 0, d.fond or 0, d.flags or 0, d.renvois or 0, d.bans or 0, d.averts or 0), PETIT, 18, 58, FAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		local bas = "SteamID64 " .. tostring(d.sid)
		if d.metier then bas = bas .. "   ·   " .. d.metier end
		if d.ping then bas = bas .. "   ·   ping " .. d.ping end
		local familles = resumeFamilles(d.cats)
		if familles ~= "" then bas = bas .. "   ·   " .. familles end
		draw.SimpleText(bas, MINI, 18, 82, TFAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

local function demanderRaison(titre, sousTitre, defaut, fn)
	Derma_StringRequest(titre, sousTitre, defaut or "", function(texte) fn(string.Trim(texte or "")) end, nil, "Valider", "Annuler")
end

local function construireActions()
	if not IsValid(barreActions) then return end
	barreActions:Clear()
	local d = dossier
	if not d then return end
	local comptes = istable(d.comptes) and d.comptes or {}
	if d.vide and #comptes == 0 then return end
	local sid, la = d.sid, d.enligne == true

	local boutons = {}
	barreActions.PerformLayout = function(s, w)
		local x, y = 0, 0
		for _, b in ipairs(boutons) do
			if IsValid(b) then
				if x > 0 and x + b.largeur > w then x, y = 0, y + 40 end
				b:SetPos(x, y)
				b:SetSize(b.largeur, 34)
				x = x + b.largeur + 6
			end
		end
		if s:GetTall() ~= y + 34 then s:SetTall(y + 34) end
	end
	local function ajouter(texte, couleur, requis, besoinEnLigne, fn, largeur)
		local b = bouton(barreActions, texte, couleur, niveau >= requis and (la or not besoinEnLigne), fn)
		b.largeur = largeur or 104
		boutons[#boutons + 1] = b
		return b
	end



	if #comptes > 0 then
		local bannis = 0
		for _, c in ipairs(comptes) do if c.banni then bannis = bannis + 1 end end
		ajouter("Comptes liés (" .. #comptes .. ")", bannis > 0 and ROUGE or TURQC, 1, false, function()
			local m = DermaMenu()
			for _, c in ipairs(comptes) do
				local texte = string.format("%s — %s%s", tostring(c.pseudo or c.sid or "?"), tostring(c.lien or ""),
					c.banni and ("  ·  BANNI : " .. tostring(c.banni.r or "")) or "")
				m:AddOption(string.sub(texte, 1, 160), function()
					onglet, selection, dossier, pageSignaux = "joueurs", c.sid, nil, 0
					demander(A.dossier, c.sid)
					demander(sousOnglet == "captures" and A.captures or A.signaux, c.sid, "", 0)
					construireCorps()
				end)
			end
			m:Open()
		end, 156)
	end
	if d.vide then return end

	ajouter("Photo", TURQ, 2, true, function() ouvrirVue(sid, d.pseudo, false) demander(A.capturer, sid) end, 84)
	ajouter("Direct", ROUGE, 2, true, function() ouvrirVue(sid, d.pseudo, true) demander(A.direct, sid, "", 2) end, 84)
	ajouter("Avertir", OR, 2, true, function()
		Derma_Query("Afficher l'avertissement plein écran (écran rouge, sirène) à " .. (d.pseudo or "?") .. " ?", "Anti-triche",
			"Avertir", function() demander(A.avertir, sid) end, "Annuler")
	end, 92)
	ajouter(d.sansOutils and "Rendre outils" or "Retirer outils", ORANGE, 2, true, function()
		if d.sansOutils then return demander(A.outils, sid, "", -1) end
		local m = DermaMenu()
		for _, c in ipairs({ { "10 minutes", 10 }, { "1 heure", 60 }, { "24 heures", 1440 }, { "Jusqu'à nouvel ordre", 0 } }) do
			m:AddOption(c[1], function() demander(A.outils, sid, "", c[2]) end)
		end
		m:Open()
	end, 128)
	ajouter("Renvoyer", ORANGE, 2, true, function()
		demanderRaison("Renvoyer " .. (d.pseudo or "?"), "La raison (elle est écrite au dossier) :", "", function(raison)
			demander(A.renvoyer, sid, raison)
		end)
	end, 100)
	ajouter("Bannir", ROUGE, 3, false, function()
		local m = DermaMenu()
		for _, c in ipairs({ { "1 heure", 60 }, { "24 heures", 1440 }, { "7 jours", 10080 }, { "30 jours", 43200 }, { "Définitif", 0 } }) do
			m:AddOption(c[1], function()
				demanderRaison("Bannir " .. (d.pseudo or "?") .. " — " .. c[1], "La raison (le joueur la lit, elle est écrite au dossier) :",
					"triche", function(raison) demander(A.bannir, sid, raison, c[2]) end)
			end)
		end
		m:Open()
	end, 88)
	ajouter("Note", TURQC, 3, false, function()
		demanderRaison("Note sur " .. (d.pseudo or "?"), "Ce que tu as vu (reste au dossier) :", "", function(texte)
			if texte ~= "" then demander(A.noter, sid, texte) end
		end)
	end, 72)


	ajouter("Leurre", TURQ, 3, false, function()
		local m = DermaMenu()
		if d.enligne then
			m:AddOption("Maintenant, 3 minutes", function()
				Derma_Query("Lancer le leurre sur " .. (d.pseudo or "?") .. " pendant 3 minutes ?\n\nUn joueur invisible apparaît dans son jeu, "
					.. "et dans son jeu seulement. Un aimbot ou un ESP le prend pour une vraie cible ; un humain ne voit rien. "
					.. "Le résultat arrive dans les alertes et son dossier.", "Anti-triche",
					"Lancer", function() demander(A.leurre, sid, "", 1) end, "Annuler")
			end)
		end
		m:AddOption("À surveiller 48 h (à chacun de ses combats)", function() demander(A.leurre, sid, "", 2) end)
		m:AddOption("Ne plus le surveiller", function() demander(A.leurre, sid, "", 3) end)
		m:Open()
	end, 84)

	if istable(d.bloque) then
		ajouter("Débloquer", ROUGE, 3, false, function()
			Derma_Query("Lever le blocage de " .. (d.pseudo or "?") .. " ?\n\nSes armes remarchent tout de suite, et ce blocage "
				.. "ne compte plus dans sa récidive (une erreur de l'anti-triche).", "Anti-triche",
				"Débloquer", function() demander(A.debloquer, sid) end, "Annuler")
		end, 100)
	end
	ajouter("Remettre à zéro", GRIS, 3, false, function()
		Derma_Query("Remettre les scores de " .. (d.pseudo or "?") .. " à zéro ? L'historique reste.", "Anti-triche",
			"Remettre à zéro", function() demander(A.blanchir, sid) end, "Annuler")
	end, 138)
	ajouter("Copier l'ID", GRIS, 1, false, function() SetClipboardText(sid) end, 106)
	if KAVEN.Journal and KAVEN.Journal.OuvrirSur then
		ajouter("Journal", GRIS, 1, false, function() KAVEN.Journal.OuvrirSur(sid) end, 84)
	end
	if niveau >= 4 and d.enligne then
		ajouter(d.cobaye and "Plus cobaye" or "Cobaye", GRIS, 4, true, function()
			if d.cobaye then return demander(A.cobaye, sid, "", 0) end
			local m = DermaMenu()
			m:AddOption("Sanctions à blanc (annoncées, pas appliquées)", function() demander(A.cobaye, sid, "", 1) end)
			m:AddOption("Sanctions réelles", function() demander(A.cobaye, sid, "", 2) end)
			m:Open()
		end, 104)
	end
end

local function ligneTexte(parent, hauteur, peindre, clic)
	local p = parent:Add(clic and "DButton" or "DPanel")
	p:Dock(TOP)
	p:DockMargin(0, 0, 8, 3)
	p:SetTall(hauteur)
	if clic then p:SetText("") p.DoClick = clic end
	p.Paint = peindre
	return p
end

local function titreSection(parent, texte)
	ligneTexte(parent, 24, function(_, w, h) draw.SimpleText(texte, MINI, 2, h / 2 + 2, TURQC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end)
end

local function messageVide(parent, texte, sous)
	ligneTexte(parent, 90, function(_, w, h)
		draw.SimpleText(texte, CORPS, w / 2, h / 2 - 10, FAIBLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		if sous then draw.SimpleText(sous, PETIT, w / 2, h / 2 + 14, TFAIBLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
	end)
end


local function ligneSignal(parent, r, i)
	local col = COULEUR_TIER[r.r] or GRIS
	local nom = r.n or (r.y == "note" and "Note" or r.y or "?")
	local detail = r.d or ""
	local lignes
	local p = ligneTexte(parent, 46, function(s, w, h)
		if not lignes then
			lignes = couper(detail, PETIT, w - 190)
			s:SetTall(math.max(46, 30 + #lignes * 17))
		end
		rbox(6, 0, 0, w, h, s:IsHovered() and Color(20, 54, 62, 235) or ((i % 2 == 0) and Color(255, 255, 255, 8) or Color(0, 0, 0, 0)))
		surface.SetDrawColor(col.r, col.g, col.b, 220)
		surface.DrawRect(0, 0, 3, h)
		draw.SimpleText(heure(r.t), MINI, 12, 14, TFAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(KAVEN.Temps and KAVEN.Temps.Lisible(r.t, "%d/%m") or "", MINI, 12, 30, TFAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		rbox(8, 76, 6, 64, 16, alpha(col, 70))
		draw.SimpleText(NOM_TIER[r.r] or "?", MINI, 108, 14, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(nom, GRAS, 150, 14, BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		if (r.p or 0) > 0 then
			draw.SimpleText("+" .. math.floor(r.p) .. "  →  " .. math.floor(r.s or 0), PETIT, w - 12, 14, col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		elseif r.r ~= "-" then
			draw.SimpleText("noté, sans poids", MINI, w - 12, 14, TFAIBLE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
		for k, l in ipairs(lignes) do draw.SimpleText(l, PETIT, 150, 16 + k * 17, FAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
	end, function()
		SetClipboardText(string.format("%s  %s  %s", jour(r.t), nom, detail))
		info, infoFin, infoBon = "Signal copié.", RealTime() + 2, true
	end)
	return p
end

local function remplirSignaux()
	if #signauxRecus == 0 then
		return messageVide(zone, "Aucun signal en base pour ce joueur.", "Rien ne lui est reproché.")
	end
	for i, r in ipairs(signauxRecus) do ligneSignal(zone, r, i) end
	if plusDeSignaux or pageSignaux > 0 then
		local bas = ligneTexte(zone, 38, function() end)
		if pageSignaux > 0 then
			local b = bouton(bas, "Plus récent", TURQ, true, function() pageSignaux = pageSignaux - 1 demander(A.signaux, selection, "", pageSignaux) end)
			b:SetPos(0, 4) b:SetSize(130, 30)
		end
		if plusDeSignaux then
			local b = bouton(bas, "Plus ancien", TURQ, true, function() pageSignaux = pageSignaux + 1 demander(A.signaux, selection, "", pageSignaux) end)
			b:SetPos(138, 4) b:SetSize(130, 30)
		end
	end
end

local function remplirCaptures()
	if #captures == 0 then
		return messageVide(zone, "Aucune capture pour ce joueur.", "Le bouton Photo en prend une ; l'anti-triche en prend d'office quand il devient suspect.")
	end
	for i, c in ipairs(captures) do
		ligneTexte(zone, 40, function(s, w, h)
			rbox(6, 0, 0, w, h, s:IsHovered() and Color(20, 54, 62, 235) or ((i % 2 == 0) and Color(255, 255, 255, 8) or Color(0, 0, 0, 0)))
			surface.SetDrawColor(c.truquee and ROUGE or TURQ)
			surface.DrawRect(0, 0, 3, h)
			draw.SimpleText(jour(c.t), PETIT, 12, h / 2, BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(c.r or "photo", PETIT, 170, h / 2, c.truquee and ROUGE or FAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(string.format("%s   ·   %s x %s   ·   %d Ko", c.par or "?", tostring(c.w or "?"), tostring(c.h or "?"), c.ko or 0),
				MINI, w - 12, h / 2, TFAIBLE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end, function()
			ouvrirVue(selection, dossier and dossier.pseudo, false)
			demander(A.voirCapture, "", "", c.id)
		end)
	end
end

local function remplirSanctions()
	local d = dossier or {}
	titreSection(zone, "SANCTIONS ET DÉCISIONS DU STAFF")
	local s = d.sanctions or {}
	if #s == 0 then messageVide(zone, "Aucune sanction.") end
	for i = #s, 1, -1 do
		local e = s[i]
		local col = (e.q == "ban" or e.q == "ban_staff" or e.q == "blocage" or e.q == "blocage_lie") and ROUGE or ((e.q == "avert" or e.q == "blanchi") and TURQ or ORANGE)
		local lignes
		ligneTexte(zone, 44, function(self, w, h)
			if not lignes then
				lignes = couper(e.r or "", PETIT, w - 200)
				self:SetTall(math.max(44, 28 + #lignes * 17))
			end
			rbox(6, 0, 0, w, h, (i % 2 == 0) and Color(255, 255, 255, 8) or Color(0, 0, 0, 0))
			surface.SetDrawColor(col)
			surface.DrawRect(0, 0, 3, h)
			draw.SimpleText(jour(e.t or 0), MINI, 12, 14, TFAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(NOM_SANCTION[e.q] or tostring(e.q), GRAS, 150, 14, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText("par " .. tostring(e.par or "?"), MINI, w - 12, 14, FAIBLE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			for k, l in ipairs(lignes) do draw.SimpleText(l, PETIT, 150, 16 + k * 17, FAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
		end)
	end
	titreSection(zone, "NOTES DU STAFF")
	if not d.notes or d.notes == "" then
		messageVide(zone, "Aucune note.", "Le bouton Note en ajoute une (admins).")
	else
		for ligne in string.gmatch(d.notes, "[^\n]+") do
			local lignes
			ligneTexte(zone, 26, function(self, w, h)
				if not lignes then
					lignes = couper(ligne, PETIT, w - 24)
					self:SetTall(8 + #lignes * 17)
				end
				for k, l in ipairs(lignes) do draw.SimpleText(l, PETIT, 12, -4 + k * 17, BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
			end)
		end
	end
end

local function remplirJeu()
	local d = dossier or {}
	local function fait(lib, val, col)
		ligneTexte(zone, 24, function(_, w, h)
			draw.SimpleText(lib, MINI, 12, h / 2, TFAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(tostring(val), PETIT, 230, h / 2, col or BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end)
	end
	titreSection(zone, "SON JEU")
	local c = d.client
	if c then
		fait("Capteurs", d.enligne and (d.capteurs and "ils tournent et répondent" or "ils ne tournent pas") or "vus à sa dernière session",
			(d.capteurs or not d.enligne) and VERT or ORANGE)
		fait("Écran", string.format("%s x %s", tostring(c.w or "?"), tostring(c.h or "?")))
		fait("Jeu", tostring(c.arch or "?") == "x64" and "64 bits" or "32 bits")
	else
		fait("Capteurs", "jamais démarrés chez ce joueur", ORANGE)
	end

	local function liste(titre, t, couleur, vide)
		titreSection(zone, titre)
		if not t or #t == 0 then
			ligneTexte(zone, 24, function(_, w, h) draw.SimpleText(vide, PETIT, 12, h / 2, TFAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end)
			return
		end
		for _, texte in ipairs(t) do
			local lignes
			ligneTexte(zone, 26, function(self, w, h)
				if not lignes then
					lignes = couper(texte, PETIT, w - 30)
					self:SetTall(8 + #lignes * 17)
				end
				surface.SetDrawColor(couleur)
				surface.DrawRect(0, 2, 3, h - 4)
				for k, l in ipairs(lignes) do draw.SimpleText(l, PETIT, 12, -4 + k * 17, BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
			end)
		end
	end
	liste("CE QUI DURE DANS SON JEU (redit toutes les 25 s tant qu'il est là)", d.constats, ROUGE, "Rien.")
	liste("EN ATTENTE DU VERDICT DE LA FOULE (pas encore assez de joueurs pour comparer)", d.attente, OR, "Rien.")

	titreSection(zone, "SIGNAUX DE CETTE SESSION, PAR TYPE")
	local types = {}
	for cle, n in pairs(d.types or {}) do types[#types + 1] = { cle = cle, n = n } end
	table.sort(types, function(a, b) return a.n > b.n end)
	if #types == 0 then
		ligneTexte(zone, 24, function(_, w, h) draw.SimpleText("Aucun.", PETIT, 12, h / 2, TFAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end)
	end
	for _, t in ipairs(types) do fait(t.cle, "x " .. t.n) end
end







local leurreRecu, leurreDemande, courbes, courbeOuverte = nil, nil, {}, nil
local NOM_NIVEAU = { preuve = "PREUVE", indice = "INDICE", rien = "RIEN D'ANORMAL" }
local COULEUR_NIVEAU = { preuve = ROUGE, indice = ORANGE, rien = VERT }
local ECHELLE = 15

local function dureeTexte(s)
	s = math.floor(tonumber(s) or 0)
	if s < 60 then return s .. " s" end
	if s < 3600 then return math.floor(s / 60) .. " min " .. string.format("%02d", s % 60) end
	return math.floor(s / 3600) .. " h " .. string.format("%02d", math.floor(s % 3600 / 60))
end


local function peindreCourbe(c, w, h)
	local tr = c.trace or {}
	local l, t, ev = tr.l or {}, tr.t or {}, tr.e or {}
	local n = math.max(#l, 1)
	local gx, gy, gw, gh = 44, 12, w - 56, h - 58
	rbox(6, 0, 0, w, h, Color(0, 0, 0, 90))

	local function yDe(v) return gy + gh - math.min(v, ECHELLE) / ECHELLE * gh end
	surface.SetDrawColor(ROUGE.r, ROUGE.g, ROUGE.b, 28)
	surface.DrawRect(gx, yDe(1.2), gw, gy + gh - yDe(1.2))
	for _, v in ipairs({ 0, 5, 10, 15 }) do
		local y = yDe(v)
		surface.SetDrawColor(255, 255, 255, 14)
		surface.DrawRect(gx, y, gw, 1)
		draw.SimpleText(v .. "°", MINI, gx - 6, y, TFAIBLE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
	local pas = tonumber(c.pas) or 0.03
	local total = n * pas
	local marque = total > 60 and 10 or 5
	for s = 0, total, marque do
		local x = gx + s / total * gw
		draw.SimpleText(math.floor(s) .. " s", MINI, x, gy + gh + 10, TFAIBLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	local function serie(vals, col, a)
		surface.SetDrawColor(col.r, col.g, col.b, a)
		for x = 0, gw - 1 do
			local i1 = math.floor(x * n / gw) + 1
			local i2 = math.max(i1, math.floor((x + 1) * n / gw))
			local lo, hi
			for i = i1, math.min(i2, #vals) do
				local v = tonumber(vals[i]) or ECHELLE
				lo = lo and math.min(lo, v) or v
				hi = hi and math.max(hi, v) or v
			end
			if lo then
				local y1, y2 = yDe(hi), yDe(lo)
				surface.DrawRect(gx + x, y1, 1, math.max(2, y2 - y1 + 1))
			end
		end
	end
	serie(t, GRIS, 200)
	serie(l, ROUGE, 255)

	for _, e in ipairs(ev) do
		local i, quoi = tonumber(e[1]) or 0, tostring(e[2] or "?")
		local x = gx + math.Clamp(i / n, 0, 1) * gw
		local col = string.upper(quoi) == quoi and ROUGE or GRIS
		surface.SetDrawColor(col.r, col.g, col.b, 150)
		surface.DrawRect(x, gy, 1, gh)
		draw.SimpleText(quoi, MINI, x + 3, gy + 6, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	draw.SimpleText("Rouge : l'écart entre son viseur et le joueur invisible. Gris : entre son viseur et le point vide. "
		.. "En bas, le viseur est dessus.", MINI, gx, h - 24, FAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText("V verrou, S saut, T tir, A attirance, R retournement (minuscules : sur le point vide). Un humain ne voit ni l'un ni l'autre.",
		MINI, gx, h - 9, TFAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function remplirLeurre()
	if not leurreRecu or leurreRecu.sid ~= selection then
		if leurreDemande ~= selection then
			leurreDemande = selection
			demander(A.leurrePreuve, selection)
		end
		return messageVide(zone, "Chargement du leurre…")
	end
	local d = leurreRecu.d or {}
	local v = d.verdict or {}
	local sessions = d.sessions or {}
	titreSection(zone, "LE LEURRE : UN JOUEUR INVISIBLE DANS SON JEU SEUL, ET UN POINT VIDE EN MIROIR")
	if (tonumber(v.sessions) or 0) == 0 then
		return messageVide(zone, "Aucune session de leurre pour ce joueur.",
			"Il en a d'office pendant ses combats s'il est suspect ; le bouton Leurre en lance une.")
	end
	local niveau = v.niveau or "rien"
	local col = COULEUR_NIVEAU[niveau] or GRIS
	local VL, VT = v.L or {}, v.T or {}
	local ctrl = v.controle or {}
	ligneTexte(zone, 242, function(_, w, h)
		rbox(8, 0, 0, w, h, Color(255, 255, 255, 8))
		surface.SetDrawColor(col)
		surface.DrawRect(0, 0, 4, h)
		draw.SimpleText(NOM_NIVEAU[niveau] or "?", TITRE, 18, 24, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(string.format("%d session(s), %s mesurées, du %s au %s", v.sessions or 0, dureeTexte(v.secondes),
			jour(v.premier or 0), jour(v.dernier or 0)), PETIT, 18, 50, FAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local x1, x2, x3 = 18, 300, 440
		draw.SimpleText("Joueur invisible", MINI, x2, 76, ROUGE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText("Point vide", MINI, x3, 76, GRIS, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		local lignes = { { "Verrous (demi-tour au même tick que lui)", "verrous" }, { "Sauts de la vue dessus", "sauts" },
			{ "Tirs dessus, personne dans l'axe", "tirs" }, { "Emplacements regardés plus longtemps", "fenetres" },
			{ "Attirances (le viseur part vers lui dès qu'il apparaît)", "attirances" },
			{ "Retournements (il surgit dans son dos : il se retourne vers lui)", "retours" } }
		for k, li in ipairs(lignes) do
			local y = 76 + k * 20
			draw.SimpleText(li[1], PETIT, x1, y, BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			local a, b = tonumber(VL[li[2]]) or 0, tonumber(VT[li[2]]) or 0
			draw.SimpleText(tostring(a), GRAS, x2, y, a > b and ROUGE or BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(tostring(b), GRAS, x3, y, FAIBLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		draw.SimpleText("Hasard", MINI, w - 20, 76, TFAIBLE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		draw.SimpleText(tostring(v.hasard or "?"), GRAS, w - 20, 100, col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		draw.SimpleText("Preuve : moins de 1 chance sur 1 000.", MINI, w - 20, 124, TFAIBLE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		draw.SimpleText("Signaux en rodage : rien ne sanctionne seul.", MINI, w - 20, 142, TFAIBLE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

		local nc = tonumber(ctrl.sessions) or 0
		draw.SimpleText(nc > 0 and string.format("Contrôle : sur %d session(s) de joueurs pris au hasard, %d %% des mesures côté joueur invisible, %d %% côté point vide (50/50 attendu).",
			nc, tonumber(ctrl.partL) or 50, 100 - (tonumber(ctrl.partL) or 50)) or "Contrôle : pas encore de session au hasard.",
			MINI, 18, h - 14, FAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end)
	if v.texte then
		titreSection(zone, "À LUI MONTRER (un clic copie le texte)")
		local lignes
		ligneTexte(zone, 40, function(s, w, h)
			if not lignes then
				lignes = couper(v.texte, PETIT, w - 30)
				s:SetTall(14 + #lignes * 17)
			end
			rbox(6, 0, 0, w, h, s:IsHovered() and Color(20, 54, 62, 235) or Color(255, 255, 255, 8))
			surface.SetDrawColor(col)
			surface.DrawRect(0, 0, 3, h)
			for k, l in ipairs(lignes) do draw.SimpleText(l, PETIT, 14, -2 + k * 17, BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
		end, function()
			SetClipboardText(v.texte)
			info, infoFin, infoBon = "Texte copié.", RealTime() + 2, true
		end)
	end
	titreSection(zone, "SES SESSIONS (un clic : la courbe de sa visée, quand il s'est passé quelque chose)")
	for i, s in ipairs(sessions) do
		local SL, ST = s.L or {}, s.T or {}
		local accL = (SL[1] or 0) + (SL[2] or 0) + (SL[3] or 0)
		local accT = (ST[1] or 0) + (ST[2] or 0) + (ST[3] or 0)
		local c = (accL > accT or (SL[4] or 0) > (ST[4] or 0) + 2 or (SL[5] or 0) > (ST[5] or 0) + 2 or (SL[6] or 0) > (ST[6] or 0) + 1) and ROUGE or GRIS
		ligneTexte(zone, 34, function(p, w, h)
			rbox(6, 0, 0, w, h, (s.courbe and p:IsHovered()) and Color(20, 54, 62, 235) or ((i % 2 == 0) and Color(255, 255, 255, 8) or Color(0, 0, 0, 0)))
			surface.SetDrawColor(c)
			surface.DrawRect(0, 0, 3, h)
			draw.SimpleText(jour(s.t or 0), PETIT, 12, h / 2, BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			local MOTIFS = { hasard = "au hasard", suspect = "suspect", main = "à la main" }
			draw.SimpleText(string.format("%s · %s · %d %% à découvert · %d %% hors zone", MOTIFS[s.motif] or (s.auto and "auto" or "à la main"),
				dureeTexte(s.sec), s.dec or 0, s.hz or 0), MINI, 150, h / 2, TFAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(string.format("invisible %d V  %d S  %d T  %d E  %d A  %d R", SL[1] or 0, SL[2] or 0, SL[3] or 0, SL[4] or 0,
				SL[5] or 0, SL[6] or 0), PETIT, w - 270, h / 2, c, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			draw.SimpleText(string.format("vide %d  %d  %d  %d  %d  %d", ST[1] or 0, ST[2] or 0, ST[3] or 0, ST[4] or 0, ST[5] or 0, ST[6] or 0),
				PETIT, w - 90, h / 2, FAIBLE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			draw.SimpleText(s.courbe and (courbeOuverte == s.id and "fermer" or "courbe") or "", MINI, w - 12, h / 2, TURQC,
				TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end, s.courbe and function()
			courbeOuverte = courbeOuverte ~= s.id and s.id or nil
			if courbeOuverte and not courbes[s.id] then demander(A.leurrePreuve, selection, "", s.id) end
			construireZone()
		end or nil)
		if courbeOuverte == s.id then
			local cdata = courbes[s.id]
			if cdata then
				ligneTexte(zone, 250, function(_, w, h) peindreCourbe(cdata, w, h) end)
			else
				ligneTexte(zone, 40, function(_, w, h) draw.SimpleText("Chargement de la courbe…", PETIT, 12, h / 2, TFAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end)
			end
		end
	end
end

construireZone = function()
	if not IsValid(zone) then return end
	vider(zone)
	if not dossier or dossier.vide then return end
	if sousOnglet == "signaux" then remplirSignaux()
	elseif sousOnglet == "captures" then remplirCaptures()
	elseif sousOnglet == "sanctions" then remplirSanctions()
	elseif sousOnglet == "leurre" then remplirLeurre()
	else remplirJeu() end
end

construireDossier = function()
	construireEntete()
	construireActions()
	construireZone()
end



local lignesAlertes, lignesRecherche, reglages = {}, {}, nil
local tireurs, leurreEtat = nil, nil

local function remplirAlertes(parent)
	if #lignesAlertes == 0 then return messageVide(parent, "Aucune alerte depuis le démarrage du serveur.") end
	local couleurs = { info = TURQ, suspect = ORANGE, flagrant = ROUGE, sanction = ROUGE }
	for i = #lignesAlertes, 1, -1 do
		local a = lignesAlertes[i]
		local col = couleurs[a.n] or TURQ
		local lignes
		ligneTexte(parent, 40, function(self, w, h)
			if not lignes then
				lignes = couper(a.x or "", PETIT, w - 110)
				self:SetTall(math.max(30, 12 + #lignes * 17))
			end
			rbox(6, 0, 0, w, h, self:IsHovered() and Color(20, 54, 62, 235) or ((i % 2 == 0) and Color(255, 255, 255, 8) or Color(0, 0, 0, 0)))
			surface.SetDrawColor(col)
			surface.DrawRect(0, 0, 3, h)
			draw.SimpleText(heure(a.t or 0), MINI, 12, 15, TFAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			for k, l in ipairs(lignes) do draw.SimpleText(l, PETIT, 86, -2 + k * 17, BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
		end, (a.s and a.s ~= "") and function()
			onglet, selection, dossier, pageSignaux = "joueurs", a.s, nil, 0
			demander(A.liste)
			demander(A.dossier, a.s)
			demander(A.signaux, a.s, "", 0)
			construireCorps()
		end or nil)
	end
end



local function pct(v) return string.format("%d %%", math.floor(100 * v + 0.5)) end
local CHIFFRES_T = {
	{ "reaction", "Réaction", function(v) return string.format("%d ms", math.floor(v + 0.5)) end, true },
	{ "rapides", "< 130 ms", pct, true },
	{ "dessus", "Déjà dessus", pct, true },
	{ "cache", "Sur caché", pct, true },
	{ "precision", "Précision", pct },
	{ "tetes", "Têtes", pct },
	{ "loin", "De loin", pct },
	{ "kd", "Tués / morts", function(v) return string.format("%.1f", v) end },
}

local function remplirTireurs(parent)
	if not tireurs then return messageVide(parent, "Lecture du classement…") end
	local liste = tireurs.liste or {}
	local etatLeurre = ""
	if leurreEtat then
		local enCours = {}
		for _, a in ipairs(leurreEtat.actives or {}) do
			enCours[#enCours + 1] = string.format("%s (%s, encore %d s)", tostring(a.nom), a.auto and "auto" or "lancé à la main", tonumber(a.reste) or 0)
		end
		etatLeurre = (#enCours > 0 and ("Leurre en cours sur " .. table.concat(enCours, ", ") .. ".") or "Aucun leurre en cours.")
			.. (leurreEtat.auto and string.format(" Automatique sur les suspects et les %d désignés pendant leurs combats, et au hasard pour tous.",
					tonumber(leurreEtat.designes) or 0) or
				(leurreEtat.complet and " Automatique coupé." or " Le leurre s'allume au prochain redémarrage."))
			.. ((leurreEtat.controle and (tonumber(leurreEtat.controle.sessions) or 0) > 0)
				and string.format(" Contrôle au hasard : %d session(s), %d %% côté leurre (50 attendu).", leurreEtat.controle.sessions,
					tonumber(leurreEtat.controle.partL) or 50) or "")
	end
	local lignes
	ligneTexte(parent, 60, function(self, w, h)
		if not lignes then
			lignes = couper(string.format("%d joueurs classés sur la durée, comparés entre eux. En rouge : dans le 1 %% du haut, "
				.. "en orange : dans les 5 %%. Deux des quatre premiers chiffres en rouge = à regarder de près (Leurre ou Direct, "
				.. "dans son dossier). Les quatre derniers font les bons joueurs : ils n'accusent pas.%s", tonumber(tireurs.nombre) or 0,
				etatLeurre ~= "" and ("  " .. etatLeurre) or ""), PETIT, w - 24)
			self:SetTall(math.max(40, 14 + #lignes * 17))
		end
		rbox(6, 0, 0, w, h, Color(0, 0, 0, 60))
		for k, l in ipairs(lignes) do draw.SimpleText(l, PETIT, 12, -2 + k * 17, FAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
	end)
	local med = tireurs.medianes or {}
	ligneTexte(parent, 34, function(_, w, h)
		draw.SimpleText("Médiane du serveur", MINI, 12, h / 2, TFAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		local col = (w - 330) / #CHIFFRES_T
		for k, c in ipairs(CHIFFRES_T) do
			local x = 330 + (k - 0.5) * col
			draw.SimpleText(c[2], MINI, x, 9, c[4] and TURQC or TFAIBLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(med[c[1]] and c[3](med[c[1]]) or "—", MINI, x, 25, TFAIBLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end)

	for _, r in ipairs(leurreEtat and leurreEtat.resultats or {}) do
		local lignesR
		ligneTexte(parent, 34, function(self, w, h)
			if not lignesR then
				lignesR = couper(string.format("Leurre %s sur %s : %s", r.auto and "automatique" or "à la main", tostring(r.nom),
					tostring(r.resume)), PETIT, w - 110)
				self:SetTall(math.max(30, 12 + #lignesR * 17))
			end
			rbox(6, 0, 0, w, h, self:IsHovered() and Color(20, 54, 62, 235) or Color(0, 0, 0, 30))
			surface.SetDrawColor(r.grave and ROUGE or TURQ)
			surface.DrawRect(0, 0, 3, h)
			draw.SimpleText(heure(r.t or 0), MINI, 12, 15, TFAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			for k, l in ipairs(lignesR) do draw.SimpleText(l, PETIT, 86, -2 + k * 17, r.grave and ROUGE or BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
		end, function()
			onglet, selection, dossier, pageSignaux = "joueurs", r.sid, nil, 0
			demander(A.liste)
			demander(A.dossier, r.sid)
			demander(A.signaux, r.sid, "", 0)
			construireCorps()
		end)
	end
	if #liste == 0 then
		return messageVide(parent, "Pas encore assez de combats mesurés.", "Les chiffres s'ajoutent à chaque combat : reviens après une soirée.")
	end
	for i, j in ipairs(liste) do
		ligneTexte(parent, 40, function(s, w, h)
			rbox(6, 0, 0, w, h, s:IsHovered() and Color(20, 54, 62, 235) or ((i % 2 == 0) and Color(255, 255, 255, 8) or Color(0, 0, 0, 0)))
			local hauts = tonumber(j.hauts) or 0
			surface.SetDrawColor(hauts >= 2 and ROUGE or (hauts == 1 and ORANGE or GRIS))
			surface.DrawRect(0, 0, 3, h)
			draw.SimpleText(tostring(j.pseudo or j.sid), GRAS, 12, 13, BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(string.format("%d tirs · %d réapparitions · %d chiffre(s) de triche en haut", tonumber(j.tirs) or 0,
				tonumber(j.app) or 0, hauts), MINI, 12, 29, hauts >= 2 and ROUGE or TFAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			local col = (w - 330) / #CHIFFRES_T
			for k, c in ipairs(CHIFFRES_T) do
				local v, cent = j.v and j.v[c[1]], j.c and j.c[c[1]]
				local couleur = not v and TFAIBLE or (cent and cent >= 0.99 and ROUGE) or (cent and cent >= 0.95 and ORANGE) or BLANC
				draw.SimpleText(v and c[3](v) or "—", PETIT, 330 + (k - 0.5) * col, h / 2, couleur, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end, function()
			onglet, selection, dossier, pageSignaux = "joueurs", j.sid, nil, 0
			demander(A.liste)
			demander(A.dossier, j.sid)
			demander(A.signaux, j.sid, "", 0)
			construireCorps()
		end)
	end
end

local function remplirRecherche(parent)
	if #lignesRecherche == 0 then
		return messageVide(parent, "Aucun dossier ne correspond.", "Un joueur sans aucun signal n'a pas de dossier.")
	end
	for i, l in ipairs(lignesRecherche) do
		local col = COULEUR_STATUT[l.statut] or GRIS
		ligneTexte(parent, 40, function(s, w, h)
			rbox(6, 0, 0, w, h, s:IsHovered() and Color(20, 54, 62, 235) or ((i % 2 == 0) and Color(255, 255, 255, 8) or Color(0, 0, 0, 0)))
			surface.SetDrawColor(col)
			surface.DrawRect(0, 0, 3, h)
			draw.SimpleText(l.pseudo or "?", GRAS, 12, h / 2, BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(l.sid, MINI, 250, h / 2, TFAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(string.format("fond %d   ·   %d signaux   ·   %d renvoi(s)   ·   %d ban(s)   ·   pire : %s%s", l.fond or 0, l.flags or 0,
				l.renvois or 0, l.bans or 0, nomStatut(l.pire), l.enligne and "   ·   EN LIGNE" or ""), PETIT, w - 12, h / 2,
				l.enligne and VERT or FAIBLE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end, function()
			onglet, selection, dossier, pageSignaux = "joueurs", l.sid, nil, 0
			demander(A.liste)
			demander(A.dossier, l.sid)
			demander(A.signaux, l.sid, "", 0)
			construireCorps()
		end)
	end
end

local function remplirReglages(parent)
	if not reglages then return messageVide(parent, "Lecture des réglages…") end
	titreSection(parent, "L'ANTI-TRICHE")
	for _, r in ipairs(reglages.lignes or {}) do
		local p = ligneTexte(parent, 34, function(_, w, h)
			rbox(6, 0, 0, w, h, Color(0, 0, 0, 40))
			draw.SimpleText(r.nom, PETIT, 12, h / 2, BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(r.cle, MINI, w - 190, h / 2, TFAIBLE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end)
		if r.genre == "bool" then
			local b = bouton(p, r.v and "OUI" or "NON", r.v and VERT or ROUGE, true, function() demander(A.regler, r.cle, r.v and "false" or "true") end)
			b.cle = r.cle
			b.PerformLayout = function(s) s:SetPos(s:GetParent():GetWide() - 178, 4) s:SetSize(80, 26) end
		else
			local b = bouton(p, tostring(r.v), TURQ, true, function()
				demanderRaison(r.nom, string.format("Nouvelle valeur (de %s à %s) :", tostring(r.mini), tostring(r.maxi)), tostring(r.v),
					function(v) if tonumber(v) then demander(A.regler, r.cle, v) end end)
			end)
			b.cle = r.cle
			b.PerformLayout = function(s) s:SetPos(s:GetParent():GetWide() - 178, 4) s:SetSize(170, 26) end
		end
	end

	local actions = ligneTexte(parent, 42, function() end)
	local b1 = bouton(actions, "Relâcher le frein", OR, true, function() demander(A.frein) end)
	b1:SetPos(0, 6) b1:SetSize(170, 30)
	local b2 = bouton(actions, "Armer les pièges maintenant", OR, true, function() demander(A.armer) end)
	b2:SetPos(178, 6) b2:SetSize(230, 30)

	titreSection(parent, "LES SIGNAUX : LEUR POIDS (0 = noté sans peser) ET LEUR RODAGE (noté, jamais compté)")
	local derniereCat
	for _, t in ipairs(reglages.types or {}) do
		if t.cat ~= derniereCat then
			derniereCat = t.cat
			titreSection(parent, string.upper(AC.Categories[t.cat] or t.cat))
		end
		local col = COULEUR_TIER[t.tier] or GRIS
		local p = ligneTexte(parent, 30, function(_, w, h)
			surface.SetDrawColor(col)
			surface.DrawRect(0, 3, 3, h - 6)
			draw.SimpleText(t.nom .. (t.ban and "   (ban d'office)" or ""), PETIT, 12, h / 2, t.rodage and TFAIBLE or BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end)
		local bp = bouton(p, tostring(t.poids), t.poids == t.base and GRIS or OR, true, function()
			demanderRaison(t.nom, string.format("Poids (0 à 300, d'origine %d) :", t.base), tostring(t.poids),
				function(v) if tonumber(v) then demander(A.regler, "ac.poids." .. t.cle, v) end end)
		end)
		bp.PerformLayout = function(s) s:SetPos(s:GetParent():GetWide() - 178, 3) s:SetSize(64, 24) end
		local br = bouton(p, t.rodage and "en rodage" or "compte", t.rodage and GRIS or VERT, true, function()
			demander(A.regler, "ac.rodage." .. t.cle, t.rodage and "false" or "true")
		end)
		br.PerformLayout = function(s) s:SetPos(s:GetParent():GetWide() - 108, 3) s:SetSize(100, 24) end
	end
end



local function sousOngletBtn(parent, cle, texte, x)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b:SetPos(x, 0)
	b:SetSize(128, 30)
	b.texte = texte
	b.Paint = function(s, w, h)
		local a = sousOnglet == cle
		rbox(7, 0, 0, w, h, a and alpha(TURQ, 220) or Color(255, 255, 255, s:IsHovered() and 22 or 10))
		draw.SimpleText(texte, PETIT, w / 2, h / 2, a and FOND or BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	b.DoClick = function()
		sousOnglet = cle
		if selection then
			if cle == "captures" then demander(A.captures, selection)
			elseif cle == "signaux" then demander(A.signaux, selection, "", pageSignaux)
			elseif cle == "leurre" then leurreDemande = selection demander(A.leurrePreuve, selection)
			else demander(A.dossier, selection) end
		end
		construireZone()
	end
end


construireCorps = function()
	if not IsValid(corps) then return end
	corps:Clear()
	entete, barreActions, zone = nil, nil, nil
	if IsValid(colonne) then colonne:GetParent():SetVisible(onglet == "joueurs") end
	corps:InvalidateParent(true)

	if onglet == "joueurs" then
		entete = vgui.Create("DPanel", corps)
		entete:Dock(TOP)
		entete:SetTall(100)
		barreActions = vgui.Create("DPanel", corps)
		barreActions:Dock(TOP)
		barreActions:SetTall(34)
		barreActions:DockMargin(0, 8, 0, 0)
		barreActions.Paint = function() end
		local sous = vgui.Create("DPanel", corps)
		sous:Dock(TOP)
		sous:SetTall(30)
		sous:DockMargin(0, 10, 0, 6)
		sous.Paint = function() end
		sousOngletBtn(sous, "signaux", "Signaux", 0)
		sousOngletBtn(sous, "captures", "Captures", 134)
		sousOngletBtn(sous, "sanctions", "Sanctions & notes", 268)
		sousOngletBtn(sous, "jeu", "Son jeu", 402)
		sousOngletBtn(sous, "leurre", "Leurre", 536)
		zone = vgui.Create("DScrollPanel", corps)
		zone:Dock(FILL)
		barreFine(zone)
		remplirColonne()
		construireDossier()
		return
	end

	if onglet == "dossiers" then
		local champ = vgui.Create("DTextEntry", corps)
		champ:Dock(TOP)
		champ:SetTall(34)
		champ:DockMargin(0, 0, 0, 8)
		champ:SetText(recherche)
		champ:SetFont(PETIT)
		champ.Paint = function(s, w, h)
			rbox(6, 0, 0, w, h, Color(0, 0, 0, 100))
			s:DrawTextEntryText(BLANC, TURQ, BLANC)
			if s:GetText() == "" and not s:HasFocus() then
				draw.SimpleText("Pseudo ou SteamID64, puis Entrée (vide : les dossiers les plus chargés)", PETIT, 8, h / 2, TFAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		end
		champ.OnEnter = function(s) recherche = s:GetText() demander(A.chercher, recherche) end
	end

	local sc = vgui.Create("DScrollPanel", corps)
	sc:Dock(FILL)
	barreFine(sc)
	if onglet == "dossiers" then remplirRecherche(sc)
	elseif onglet == "alertes" then remplirAlertes(sc)
	elseif onglet == "tireurs" then remplirTireurs(sc)
	else remplirReglages(sc) end
end

local function ongletBtn(parent, cle, texte, x, largeur, requis)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b:SetPos(x, 0)
	b:SetSize(largeur, 34)
	b.texte = texte
	b.Paint = function(s, w, h)
		local a = onglet == cle
		local permis = niveau >= requis
		rbox(7, 0, 0, w, h, a and alpha(TURQ, 220) or Color(255, 255, 255, (s:IsHovered() and permis) and 22 or 10))
		draw.SimpleText(texte, PETIT, w / 2, h / 2, a and FOND or (permis and BLANC or TFAIBLE), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	b.DoClick = function()
		if niveau < requis or onglet == cle then return end
		onglet = cle
		if cle == "joueurs" then demander(A.liste)
		elseif cle == "dossiers" then demander(A.chercher, recherche)
		elseif cle == "alertes" then demander(A.alertes)
		elseif cle == "tireurs" then tireurs = nil demander(A.tireurs)
		else reglages = nil demander(A.reglages) end
		construireCorps()
	end
end

local function ouvrir()
	if IsValid(frame) then frame:Remove() end
	local R = KAVEN.Roles
	if not (R and R.EstStaff and R.EstStaff(LocalPlayer())) then
		chat.AddText(ROUGE, "[ANTI-TRICHE] ", BLANC, "Ce menu est réservé au staff.")
		return
	end

	frame = vgui.Create("DFrame")
	frame:SetSize(math.min(1380, ScrW() - 40), math.min(860, ScrH() - 40))
	frame:Center()
	frame:SetTitle("")
	frame:ShowCloseButton(false)
	frame:MakePopup()
	frame.Paint = function(_, w, h)
		rbox(12, 0, 0, w, h, FOND)
		surface.SetDrawColor(TURQ)
		surface.DrawRect(0, 0, w, 4)
		draw.SimpleText("ANTI-TRICHE", TITRE, 20, 30, BLANC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	frame.OnRemove = function() timer.Remove("kvn_s_menu_auto") end

	local x = vgui.Create("DButton", frame)
	x:SetText("")
	x:SetSize(34, 28)
	x.Paint = function(s, w, h) draw.SimpleText("X", PETIT, w / 2, h / 2, s:IsHovered() and ROUGE or FAIBLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
	x.PerformLayout = function(s) s:SetPos(s:GetParent():GetWide() - 42, 12) end
	x.DoClick = function() frame:Remove() end

	local barre = vgui.Create("DPanel", frame)
	barre:SetPos(230, 14)
	barre:SetSize(690, 34)
	barre.Paint = function() end
	ongletBtn(barre, "joueurs", "Joueurs", 0, 120, 1)
	ongletBtn(barre, "dossiers", "Dossiers", 126, 120, 1)
	ongletBtn(barre, "alertes", "Alertes", 252, 120, 1)
	ongletBtn(barre, "tireurs", "Tireurs", 378, 120, 1)
	ongletBtn(barre, "reglages", "Réglages", 504, 120, 4)


	piedInfo = vgui.Create("DPanel", frame)
	piedInfo:Dock(BOTTOM)
	piedInfo:SetTall(26)
	piedInfo:DockMargin(14, 0, 14, 8)
	piedInfo.Paint = function(_, w, h)
		local x0 = 0
		local function etiquette(texte, couleur)
			draw.SimpleText(texte, MINI, x0, h / 2, couleur, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			surface.SetFont(MINI)
			x0 = x0 + surface.GetTextSize(texte) + 22
		end
		if etat.actif == false then etiquette("ANTI-TRICHE COUPÉ", ROUGE)
		else
			etiquette(etat.sanctions and "sanctions d'office : oui" or "sanctions d'office : NON (alertes seulement)", etat.sanctions and VERT or OR)
			etiquette(etat.ban and "bans d'office : oui" or "bans d'office : non", etat.ban and VERT or OR)
		end
		if etat.frein then etiquette("FREIN SERRÉ (trop de sanctions en 10 min)", ROUGE) end
		if etat.essai then etiquette("pièges à l'essai (pas de ban)", OR) end
		for _, s in ipairs(etat.sourdines or {}) do etiquette("en sourdine : " .. s, OR) end
		if RealTime() < infoFin then
			draw.SimpleText(info, PETIT, w, h / 2, infoBon and VERT or ORANGE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
	end

	local gauche = vgui.Create("DPanel", frame)
	gauche:Dock(LEFT)
	gauche:SetWide(330)
	gauche:DockMargin(14, 58, 8, 8)
	gauche.Paint = function(_, w, h) rbox(10, 0, 0, w, h, Color(0, 0, 0, 60)) end
	colonne = vgui.Create("DScrollPanel", gauche)
	colonne:Dock(FILL)
	colonne:DockMargin(8, 8, 2, 8)
	barreFine(colonne)

	corps = vgui.Create("DPanel", frame)
	corps:Dock(FILL)
	corps:DockMargin(0, 58, 14, 8)
	corps.Paint = function() end

	onglet = "joueurs"
	construireCorps()
	demander(A.liste)
	if selection then
		demander(A.dossier, selection)
		demander(A.signaux, selection, "", pageSignaux)
	end


	timer.Create("kvn_s_menu_auto", 4, 0, function()
		if not IsValid(frame) then timer.Remove("kvn_s_menu_auto") return end
		if onglet ~= "joueurs" then return end
		demander(A.liste)
		if selection then demander(A.dossier, selection) end
	end)
end

concommand.Add("kaven_ac", ouvrir)


function AC.OuvrirSur(sid)
	selection, dossier, pageSignaux = tostring(sid or ""), nil, 0
	ouvrir()
end



net.Receive(AC.Net.data, function()
	net.ReadStream(nil, function(data)
		if not data then return end
		local t = util.JSONToTable(data)
		if not t then return end

		if t.action == "info" then
			info, infoFin, infoBon = tostring(t.texte or ""), RealTime() + 5, t.bon == true
			if not IsValid(frame) then chat.AddText(TURQ, "[ANTI-TRICHE] ", BLANC, info) end
			if vue and IsValid(vue.html) and not t.bon and vue.images == 0 then
				vue.html:QueueJavascript("dire(" .. util.TableToJSON({ info }):sub(2, -2) .. ")")
			end
			return
		end
		if t.action == "liste" then
			niveau, joueurs, etat = tonumber(t.niveau) or 0, t.joueurs or {}, t.etat or {}
			if onglet == "joueurs" then remplirColonne() end
			return
		end
		if t.action == "dossier" then
			if not t.d or t.d.sid ~= selection then return end
			local avant = dossier
			dossier = t.d
			construireEntete()

			if not avant or avant.enligne ~= dossier.enligne or avant.sansOutils ~= dossier.sansOutils
				or avant.cobaye ~= dossier.cobaye or (sousOnglet ~= "signaux" and sousOnglet ~= "captures") then
				construireActions()
				if sousOnglet ~= "signaux" and sousOnglet ~= "captures" then construireZone() end
			end
			return
		end
		if t.action == "signaux" then
			if t.sid ~= selection then return end
			signauxRecus, plusDeSignaux, pageSignaux = t.rows or {}, t.more == true, tonumber(t.page) or 0
			if sousOnglet == "signaux" then construireZone() end
			return
		end

		if t.action == "leurre" then
			if t.sid ~= selection then return end
			leurreRecu = t
			if sousOnglet == "leurre" then construireZone() end
			return
		end
		if t.action == "leurreCourbe" then
			if not t.c or t.sid ~= selection then return end
			courbes[tonumber(t.c.id) or 0] = t.c
			if sousOnglet == "leurre" then construireZone() end
			return
		end
		if t.action == "captures" then
			if t.sid ~= selection then return end
			captures = t.rows or {}
			if sousOnglet == "captures" then construireZone() end
			return
		end
		if t.action == "recherche" then
			lignesRecherche = t.rows or {}
			if onglet == "dossiers" then construireCorps() end
			return
		end
		if t.action == "alertes" then
			lignesAlertes = t.rows or {}
			if onglet == "alertes" then construireCorps() end
			return
		end
		if t.action == "tireurs" then
			tireurs, leurreEtat = t.t or { liste = {}, medianes = {}, nombre = 0 }, t.leurre
			if onglet == "tireurs" then construireCorps() end
			return
		end
		if t.action == "reglages" then
			reglages, etat = t, t.etat or etat
			if onglet == "reglages" then construireCorps() end
		end
	end)
end)





local pastilles = {}
local COULEUR_ALERTE = { info = TURQ, suspect = ORANGE, flagrant = ROUGE, sanction = ROUGE }
local TITRE_ALERTE = { info = "ANTI-TRICHE", suspect = "JOUEUR SUSPECT", flagrant = "À REGARDER", sanction = "SANCTION" }

net.Receive(AC.Net.alerte, function()
	local niveauAlerte, texte, sid = net.ReadString(), net.ReadString(), net.ReadString()
	local col = COULEUR_ALERTE[niveauAlerte] or TURQ
	chat.AddText(col, "[ANTI-TRICHE] ", BLANC, texte)
	if niveauAlerte ~= "info" then surface.PlaySound("buttons/blip1.wav") end
	pastilles[#pastilles + 1] = { n = niveauAlerte, x = texte, s = sid, fin = RealTime() + (niveauAlerte == "info" and 7 or 12) }
	while #pastilles > 4 do table.remove(pastilles, 1) end
	lignesAlertes[#lignesAlertes + 1] = { t = os.time(), n = niveauAlerte, x = texte, s = sid }
	if IsValid(frame) and onglet == "alertes" then construireCorps() end
end)

hook.Add("HUDPaint", "kvn_s_menu_alertes", function()
	if #pastilles == 0 then return end
	local t = RealTime()
	local w, y = 430, 120
	local x = ScrW() - w - 24
	for i = #pastilles, 1, -1 do
		local p = pastilles[i]
		if t >= p.fin then
			table.remove(pastilles, i)
		else
			if not p.lignes then p.lignes = couper(p.x, PETIT, w - 28) end
			local h = 34 + #p.lignes * 17
			local col = COULEUR_ALERTE[p.n] or TURQ
			local a = math.min(1, (p.fin - t) / 0.5)
			rbox(10, x, y, w, h, Color(10, 31, 38, 235 * a))
			surface.SetDrawColor(col.r, col.g, col.b, 255 * a)
			surface.DrawRect(x, y + 6, 4, h - 12)
			draw.SimpleText(TITRE_ALERTE[p.n] or "ANTI-TRICHE", MINI, x + 14, y + 14, alpha(col, 255 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText("kaven_ac", MINI, x + w - 12, y + 14, Color(244, 247, 243, 102 * a), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			for k, l in ipairs(p.lignes) do
				draw.SimpleText(l, PETIT, x + 14, y + 16 + k * 17, Color(244, 247, 243, 255 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
			y = y + h + 8
		end
	end
end)






local voirLeurre = { actif = false, repere = true }
if AC.Net.leurreVoir then
	net.Receive(AC.Net.leurreVoir, function()
		voirLeurre.actif = net.ReadBool()
		if voirLeurre.actif then voirLeurre.L, voirLeurre.T = net.ReadVector(), net.ReadVector() end
	end)
end
concommand.Add("kaven_ac_leurre_repere", function()
	voirLeurre.repere = not voirLeurre.repere
	chat.AddText(TURQ, "[LEURRE] ", BLANC, voirLeurre.repere and "Repère affiché."
		or "Repère caché : regarde l'endroit où il était, tu ne dois rien voir.")
end)
hook.Add("HUDPaint", "kvn_s_leurre_voir", function()
	if not voirLeurre.actif or not voirLeurre.repere or not voirLeurre.L then return end
	for _, x in ipairs({ { voirLeurre.L, ROUGE, "joueur invisible" }, { voirLeurre.T, GRIS, "point vide" } }) do
		local tete, pied = (x[1] + Vector(0, 0, 70)):ToScreen(), x[1]:ToScreen()
		if tete.visible and pied.visible then
			local haut = math.max(10, pied.y - tete.y)
			local large = haut * 0.45
			surface.SetDrawColor(x[2].r, x[2].g, x[2].b, 230)
			surface.DrawOutlinedRect(tete.x - large / 2, tete.y, large, haut, 2)
			draw.SimpleText(x[3], MINI, tete.x, tete.y - 10, x[2], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
end)

AC.MenuCharge = AC.Version or 2


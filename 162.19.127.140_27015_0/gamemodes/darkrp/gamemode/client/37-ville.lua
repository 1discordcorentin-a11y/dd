-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/37-ville.lua




















local C = KAVEN.Charte

KAVEN.Ville = KAVEN.Ville or {}
local V = KAVEN.Ville

local function cache(element)
	return hook.Run("HUDShouldDraw", element) == false
end




local teintes = {}
local function alpha(c, a)
	a = math.floor(a)
	local t = teintes[c]
	if not t then t = {} teintes[c] = t end
	local r = t[a]
	if not r then r = Color(c.r, c.g, c.b, a) t[a] = r end
	return r
end






local function relayer(nom, lire, recevoir)
	local ancien = usermessage.GetTable()[nom]
	usermessage.Hook(nom, function(msg)
		local valeur = lire(msg)
		recevoir(valeur)
		if ancien and ancien.Function then
			ancien.Function({ ReadFloat = function() return valeur end, ReadString = function() return valeur end })
		end
	end)
end

local function brancher()
	if V.Branche then return end
	V.Branche = true
	relayer("GotArrested", function(msg) return msg:ReadFloat() end, function(duree)
		V.PrisonFin = CurTime() + (tonumber(duree) or 0)
	end)
	relayer("AdminTell", function(msg) return msg:ReadString() end, function(texte)
		V.Annonce, V.AnnonceFin = texte, RealTime() + 10
	end)
end

brancher()









local NOMS_BANDEAUX = { "ville_bandeau_1", "ville_bandeau_2", "ville_bandeau_3", "ville_bandeau_4" }
local rangBandeau = 0
local yLisses = {}

local function bandeau(y, accent, titre, detail, opacite)
	surface.SetFont("Kaven.SousTitre")
	local lt, ht = surface.GetTextSize(titre)
	surface.SetFont("Kaven.Corps")
	local ld = surface.GetTextSize(detail or "")
	local l = math.max(lt, ld) + 56
	local h = detail and detail ~= "" and 64 or 40
	local x = math.floor((ScrW() - l) / 2)
	local Z = KAVEN.Zones
	rangBandeau = rangBandeau + 1
	local nom = NOMS_BANDEAUX[rangBandeau]
	if Z and Z.Sous and nom then
		y = Z.Sous(nom, x, y, l, h, Z.RANG.bandeaux, 8)
		Z.Poser(nom, x, y, l, h, Z.RANG.bandeaux)
	end
	local cible = y
	if nom then
		local yl = yLisses[rangBandeau]
		yl = yl and (yl + (cible - yl) * math.min(1, FrameTime() * 12)) or cible
		yLisses[rangBandeau] = yl
		y = math.floor(yl)
	end
	opacite = opacite or 255

	draw.RoundedBox(12, x, y, l, h, alpha(C.Encre, 230 * opacite / 255))
	draw.RoundedBoxEx(12, x, y, 8, h, alpha(accent, opacite), true, false, true, false)
	draw.SimpleText(titre, "Kaven.SousTitre", x + 30, y + 8, alpha(accent, opacite))
	if detail and detail ~= "" then
		draw.SimpleText(detail, "Kaven.Corps", x + 30, y + 10 + ht, alpha(C.Craie, opacite))
	end
	return cible + h + 8
end

local function duree(secondes)
	secondes = math.max(0, math.ceil(secondes))
	return string.format("%d:%02d", math.floor(secondes / 60), secondes % 60)
end


local function bandeauxAnciens(ply)
	rangBandeau = 0
	local y = math.floor(ScrH() * 0.08)

	if ply:getDarkRPVar("Arrested") then
		local reste = V.PrisonFin and (V.PrisonFin - CurTime()) / game.GetTimeScale()
		y = bandeau(y, C.Alerte, "EN PRISON",
			reste and reste > 0 and ("Libération dans " .. duree(reste)) or "En attente de libération")
	elseif ply:getDarkRPVar("wanted") and hook.Run("KavenCacherRecherche", ply) ~= true then


		local pouls = 170 + 85 * math.abs(math.sin(RealTime() * 2.5))
		local motif = ply:getDarkRPVar("wantedReason")
		y = bandeau(y, C.Alerte, "RECHERCHÉ PAR LA POLICE",
			motif and motif ~= "" and ("Motif : " .. motif) or nil, pouls)
	end

	if GetGlobalBool("DarkRP_LockDown") then
		y = bandeau(y, C.Etincelle, "COUVRE-FEU", "Le maire a décrété un couvre-feu : rentre chez toi.")
	end

	if V.Annonce and RealTime() < V.AnnonceFin then
		local alpha = math.Clamp((V.AnnonceFin - RealTime()) * 255, 0, 255)
		y = bandeau(y, C.Turquoise, DarkRP.getPhrase("listen_up") or "Écoutez bien :", V.Annonce, alpha)
	end
	for i = rangBandeau + 1, #NOMS_BANDEAUX do yLisses[i] = nil end
end




local CARTES = {
	prison = { couleur = C.Alerte, source = "En prison", icone = "grille", fixe = true, nom = "ville_bandeau_1" },
	recherche = { couleur = C.Alerte, source = "Avis de recherche", icone = "cible", direct = true, fixe = true,
		titre = "Tu es recherché par la gendarmerie", nom = "ville_bandeau_2" },
	couvrefeu = { couleur = C.Etincelle, source = "Arrêté du maire", icone = "lune", fixe = true,
		titre = "Couvre-feu en ville", ligne = "Le maire a décrété un couvre-feu : rentre chez toi.", nom = "ville_bandeau_3" },
	staff = { couleur = C.Turquoise, source = "Message du staff", icone = "megaphone", brut = true, nom = "ville_bandeau_4" },
}
local nes = {}
local vus = {}

local function carte(cle, y, duree, vu)
	local spec = CARTES[cle]
	local A = KAVEN.Annonces
	vus[cle] = true
	nes[cle] = nes[cle] or RealTime()
	local mise = spec.annonce and spec.annonce.mise
	local l, h = mise and mise.l or 600, mise and mise.h or A.Verre and A.Verre.hCompacte or 75
	local x = math.floor((ScrW() - l) / 2)
	local Z = KAVEN.Zones
	if Z and Z.Sous then
		y = Z.Sous(spec.nom, x, y, l, h, Z.RANG.bandeaux, 8)
		Z.Poser(spec.nom, x, y, l, h, Z.RANG.bandeaux)
	end
	local cible = y
	local yl = yLisses[cle]
	yl = yl and (yl + (cible - yl) * math.min(1, FrameTime() * 12)) or cible
	yLisses[cle] = yl
	local _, _, _, hh = A.CarteVerre(spec, vu or (RealTime() - nes[cle]), duree, math.floor(yl))
	return cible + hh + 10
end

local function bandeauxVerre(ply)
	for k in pairs(vus) do vus[k] = nil end
	local y = math.floor(ScrH() * 0.08)

	if ply:getDarkRPVar("Arrested") then
		local reste = V.PrisonFin and (V.PrisonFin - CurTime()) / game.GetTimeScale()
		CARTES.prison.titre = reste and reste > 0 and ("Libération dans " .. duree(reste)) or "En attente de libération"
		y = carte("prison", y)
	elseif ply:getDarkRPVar("wanted") and hook.Run("KavenCacherRecherche", ply) ~= true then
		local motif = ply:getDarkRPVar("wantedReason")
		CARTES.recherche.ligne = motif and motif ~= "" and ("Motif : " .. motif) or nil

		CARTES.recherche.brut = true
		y = carte("recherche", y)
	end

	if GetGlobalBool("DarkRP_LockDown") then
		y = carte("couvrefeu", y)
	end

	if V.Annonce and RealTime() < V.AnnonceFin then
		local phrase = DarkRP.getPhrase("listen_up") or "Écoutez bien :"
		CARTES.staff.titre = string.gsub(phrase, "%s*:%s*$", "")
		CARTES.staff.ligne = V.Annonce
		y = carte("staff", y, 10, 10 - (V.AnnonceFin - RealTime()))
	end


	for k in pairs(nes) do
		if not vus[k] then nes[k] = nil yLisses[k] = nil end
	end

	V.Bas, V.BasT = y, RealTime()
end


local function bandeaux(ply)
	local A = KAVEN.Annonces
	if A and A.CarteVerre and A.Verre then return bandeauxVerre(ply) end
	V.Bas = nil
	return bandeauxAnciens(ply)
end



local agenda = { source = nil, lignes = nil }

local function dessinerAgenda(ply)
	local t = ply.getAgendaTable and ply:getAgendaTable()
	if not t then return end
	local texte = (ply:getDarkRPVar("agenda") or ""):gsub("//", "\n"):gsub("\\n", "\n")
	if agenda.source ~= texte then
		agenda.source = texte
		agenda.lignes = DarkRP.textWrap(texte ~= "" and texte or "Rien à l'agenda pour l'instant.", "Kaven.Petit", 330)


		agenda.parLigne = string.Explode(string.char(10), agenda.lignes)
		surface.SetFont("Kaven.Petit")
		agenda.hauteurLigne = select(2, surface.GetTextSize("Ag"))
	end
	surface.SetFont("Kaven.Petit")
	local hl = agenda.hauteurLigne * #agenda.parLigne
	local x, y, l, h = 16, 16, 360, 46 + hl
	draw.RoundedBox(12, x, y, l, h, alpha(C.Encre, 225))
	draw.RoundedBoxEx(12, x, y, l, 6, C.Turquoise, true, true, false, false)
	draw.SimpleText(t.Title or "Agenda", "Kaven.Fort", x + 16, y + 12, C.Turquoise)
	for i, ligne in ipairs(agenda.parLigne) do
		draw.SimpleText(ligne, "Kaven.Petit", x + 16, y + 36 + (i - 1) * agenda.hauteurLigne, C.Craie)
	end
end





local metaJoueur = FindMetaTable("Player")
function metaJoueur:drawWantedInfo() end

local function monde(ply)






	local tr = ply:GetEyeTrace()
	local ent = tr.Entity
	if IsValid(ent) and ent.isKeysOwnable and ent:isKeysOwnable()
		and tr.HitPos:DistToSqr(tr.StartPos) < 40000 then
		ent:drawOwnableInfo()
	end
end

hook.Add("HUDPaint", "kaven_ville", function()
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply.getDarkRPVar then return end
	if cache("DarkRP_EntityDisplay") then monde(ply) end
	if cache("DarkRP_HUD") then
		dessinerAgenda(ply)
		bandeaux(ply)
	end
end)


-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/91c-createurs-textes.lua

















KAVEN.Createurs = KAVEN.Createurs or {}
local CR = KAVEN.Createurs
CR.Textes = CR.Textes or {}
local T = CR.Textes

local E = "\194\160"


function T.Nombre(n)
	local s = tostring(math.floor(math.abs(tonumber(n) or 0)))
	local t = s:reverse():gsub("(%d%d%d)", "%1" .. E:reverse()):reverse()
	if string.sub(t, 1, #E) == E then t = string.sub(t, #E + 1) end
	return t
end



function T.Nom(s, n)
	s = string.gsub(tostring(s or ""), "[%c%[%]%*{}]", "")
	s = string.Trim(s)
	n = n or 16
	local ok, l = pcall(utf8.len, s)
	if ok and l and l > n then
		local fin = utf8.offset(s, n)
		if fin then s = string.sub(s, 1, fin - 1) .. "…" end
	end
	return s
end

local function pluriel(n, un, plusieurs) return n > 1 and plusieurs or un end


function T.Tas(p)
	p = tonumber(p) or 0
	if p >= 250000 then return "tresor" end
	if p >= 100000 then return "malle" end
	if p >= 50000 then return "coffre" end
	if p >= 25000 then return "tas" end
	if p >= 10000 then return "poignee" end
	if p >= 5000 then return "pile" end
	return "piece"
end






local function ligneGain(m)
	if m.videos > 1 then return m.videos .. " vidéos passent un palier." end
	local cap = m.palier > 0 and m.palier or m.vues
	if m.bonus > 0 then
		local verse = math.max(0, m.kristaux - m.bonus)
		return "Ta 1re vidéo à *" .. T.Nombre(math.max(cap, 1000)) .. " vues* : " .. T.Nombre(verse) .. " + " .. T.Nombre(m.bonus) .. " de bonus."
	end
	if m.palier >= 5000 then
		if m.total > 0 then return "*" .. T.Nombre(m.palier) .. " vues* ! Déjà [" .. T.Nombre(m.total) .. "] avec cette vidéo." end
		return "*" .. T.Nombre(m.palier) .. " vues* ! Ta vidéo tourne."
	end
	if m.palier > 0 then return "Ta vidéo passe *" .. T.Nombre(m.palier) .. " vues* !" end
	return "Ta vidéo passe *" .. T.Nombre(cap) .. " vues*."
end

local function gain(m)
	local gros = m.palier >= 10000
	local cap = m.palier > 0 and m.palier or m.vues
	return {
		carte = true, montant = m.kristaux, ligne = ligneGain(m), video = m.videos > 1 and "" or m.texte,
		gros = gros, tas = T.Tas(cap), son = gros and "gros_palier" or "palier",

		duree = gros and 9 or (m.bonus > 0 and 8 or (m.palier > 0 and 7 or 6)),
		chat = "+" .. T.Nombre(m.kristaux) .. " Kristaux : " .. (m.videos > 1 and (m.videos .. " vidéos passent un palier")
			or ("ta vidéo passe " .. T.Nombre(cap) .. " vues")) .. " sur TikTok. F11 pour tout voir.",
	}
end






local PETITES = {}

function PETITES.liaison()
	return "Ton TikTok est lié !\nPoste avec #kavenrp.",
		"Ton TikTok est lié. Mets #kavenrp dans le texte de tes vidéos : elles comptent toutes seules."
end

function PETITES.premiere()
	return "Ta 1re vidéo est trouvée !\nOn compte ses vues."
end

function PETITES.video(m)
	if m.videos > 1 then return m.videos .. " vidéos trouvées !\nOn compte leurs vues." end
	return "Nouvelle vidéo trouvée !\nOn compte ses vues."
end

function PETITES.palier(m)
	return T.Nombre(m.palier) .. " vues sur ta vidéo !\nAppuie sur F11 pour voir."
end

function PETITES.record(m)
	return "Ta vidéo est n°1 du mois !\n" .. T.Nombre(m.vues) .. " vues, la meilleure.",
		"Ta vidéo est la n°1 du mois sur KAVEN (" .. T.Nombre(m.vues) .. " vues)."
end



T.RatioPourcent = 1


local RAISONS = {
	sponsorisee = "C'est une vidéo sponsorisée.",
	mot_absent = "Il manque #kavenrp.",
	privee = "Elle n'est plus publique.",
	plafond_semaine = "Le reste arrive bientôt.",
	plafond_video = "Elle a atteint son maximum.",
}

function PETITES.attente(m)
	if m.raison == "ratio" and m.vues > 0 then
		local il = (m.requis or 0) > 0 and m.requis or math.ceil(m.vues * T.RatioPourcent / 100)
		if m.jaime < il then
			return "Ta vidéo est en attente.\nIl lui manque " .. T.Nombre(il - m.jaime) .. " j'aime.",
				"Une vidéo en attente : il lui faut " .. T.Nombre(il) .. " j'aime, elle en a " .. T.Nombre(m.jaime) .. "."
		end
	end

	local raison = string.gsub(m.texte or "", "^En attente%s*:%s*", "")
	raison = string.gsub(raison, "^%l", string.upper)
	if raison == "" then raison = "Elle sera payée dès que tout est bon." end
	return "Ta vidéo est en attente.\n" .. (RAISONS[m.raison] or raison), "Une vidéo en attente : " .. raison
end



function T.Moment(m)
	if m.genre == "gain" then return gain(m) end
	local f = PETITES[m.genre]
	if not f then return nil end
	local petit, chat = f(m)
	return { petit = petit, chat = chat }
end





function T.Annonce(d)
	local ligne
	if (d.kristaux or 0) > 0 then
		ligne = "[" .. T.Nombre(d.kristaux) .. " Kristaux] gagnés avec un seul TikTok. Appuie sur [F11]."
	elseif (d.kpt or 0) > 0 and (d.vpt or 0) > 0 then
		ligne = T.Nombre(d.vpt) .. " vues = [" .. T.Nombre(d.kpt) .. " Kristaux], tout seul. Appuie sur [F11]."
	else
		ligne = "Ses vidéos TikTok lui rapportent des Kristaux. Appuie sur [F11]."
	end
	return { nom = T.Nom(d.nom, 18), vues = d.vues, avant = d.avant or 0, ligne = ligne, mega = (d.vues or 0) >= 100000 }
end





local VILLE = {}

function VILLE.record(d)
	return "*" .. T.Nom(d.nom) .. "* a la vidéo n°1 du mois",
		"*" .. T.Nombre(d.vues) .. " vues* sur TikTok. Appuie sur [F11] pour le battre.", "poignee"
end

function VILLE.liaison(d)
	return "*" .. T.Nom(d.nom) .. "* rejoint les Créateurs KAVEN", "Appuie sur [F11] pour faire pareil.", nil
end

function VILLE.liaisons(d)
	local n = (d.nombre or 1) + 1
	return "*" .. n .. " joueurs* rejoignent les Créateurs KAVEN",
		"Dont *" .. T.Nom(d.nom) .. "*. Appuie sur [F11] pour faire pareil.", nil
end




local LIKER = "Like-la sur Discord, salon *vidéos*. Toi aussi, appuie sur [F11]."
function VILLE.premiere(d)
	return "*" .. T.Nom(d.nom) .. "* a posté sa 1re vidéo KAVEN", LIKER, nil
end

function VILLE.video(d)
	return "*" .. T.Nom(d.nom) .. "* a posté une nouvelle vidéo", LIKER, nil
end





T.Rappels = {
	function() return "Gagne des [Kristaux] avec TikTok", "Fais des vidéos sur Kaven et poste-les. Appuie sur [F11].", "pile" end,
	function(d) return T.Nombre(d.vpt) .. " vues sur TikTok = [" .. T.Nombre(d.kpt) .. " Kristaux]", "Plus ta vidéo fait de vues, plus tu gagnes. Appuie sur [F11].", "pile" end,
	function() return "Tes vidéos Kaven te rapportent des [Kristaux]", "Poste-les sur TikTok avec #kavenrp. Appuie sur [F11].", "pile" end,
	function(d) return "Ta 1re vidéo à *" .. T.Nombre(d.bv > 0 and d.bv or 1000) .. " vues* : [+" .. T.Nombre(d.bk) .. " Kristaux]", "Le bonus de ta 1re vidéo. Appuie sur [F11].", "pile" end,
	function() return "Fais des TikToks sur Kaven", "Chaque vue te rapporte des Kristaux. Appuie sur [F11].", "pile" end,
	function() return "Programme Créateurs KAVEN", "Tes vidéos TikTok payées en Kristaux. Appuie sur [F11].", "pile" end,
	function() return "Tu fais des TikToks ?", "Gagne des Kristaux avec tes vues. Appuie sur [F11].", "pile" end,
	function() return "Filme tes meilleures scènes", "Poste-les sur TikTok et gagne des Kristaux. Appuie sur [F11].", "pile" end,
	function() return "Simple et automatique", "Lie ton TikTok, poste, tes vues sont payées. Appuie sur [F11].", "pile" end,
	function(d) return "*" .. d.nombre .. " joueurs* payés par TikTok cette semaine", "Toi aussi, appuie sur [F11].", "pile" end,

	function(d) return "Créateur du mois : *" .. T.Nom(d.nom, 14) .. "*, *" .. T.Nombre(d.vues) .. " vues*", "Toi aussi, appuie sur [F11].", nil end,
}

function VILLE.rappel(d)
	local f = T.Rappels[d.variante or 0]
	if not f then return nil end
	return f(d)
end


function T.Ville(d)
	local f = VILLE[d.genre]
	if not f then return nil end
	return f(d)
end


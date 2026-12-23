-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/81e-caisses-evenement.lua













local C = KAVEN.Caisses
local G = KAVEN.Guide
if not C then return end

local CE = KAVEN.CaissesEvenement or {}
KAVEN.CaissesEvenement = CE
CE.ApresEvenement = 45
CE.ApresCles = 90

local arrivee = RealTime()

hook.Add("InitPostEntity", "kaven_caisses_evenement_chat", function() arrivee = RealTime() end)
local faitEvenement, faitCles = false, false
local libreDepuis

local function guidePret()
	if not (G and isfunction(G.Ecrire) and isfunction(G.VoieLibre)) then return false end
	local accueil = not KvnAccueil or KvnAccueil.Lance == true or RealTime() - arrivee > 60
	if not (accueil and G.VoieLibre()) then return false end
	libreDepuis = libreDepuis or RealTime()
	return true
end


local function evenementEnCours()
	for _, c in ipairs(C.Liste or {}) do
		local m = C.MomentDe(c)
		if m == "avant" or m == "pendant" then return c, m end
	end
end

local function ligneEvenement()
	local c, m = evenementEnCours()
	if not c then return end

	if c.id == "noel" then
		if m ~= "pendant" then return end
		local lire = C.EtatJoueur and istable(C.EtatJoueur.restants) and function(id) return C.EtatJoueur.restants[id] end or nil
		local r, tot = C.RestantsSecrets(c, lire)

		local P = KAVEN.Credits and KAVEN.Credits.Promo
		local t = C.Maintenant and C.Maintenant() or os.time()
		local promo = P and (P.r or 0) > 0 and t >= P.debut and t < P.fin
			and (" Et toute la boutique est à [−" .. P.r .. " %] " .. (P.jusqua or "") .. " : [F7].") or ""
		G.Ecrire("caisses", "La caisse *RÉVEILLON* est là [" .. C.Jusque(c) .. "] : l'AWP *Nuit de Noël* et l'AK *Pain d'épices*, faits pour KAVEN. "
			.. (r > 0 and ("Encore [" .. r .. " sur " .. tot .. "] à sortir : [F9].") or "Les autres skins restent à gagner : [F9].") .. promo, "christmas_tree", "Noël", Color(255, 209, 102))
		return
	end
	local s = C.Skins[c.vedette]

	local skin = s and (s.gant and ("les " .. (s.famille or "gants") .. " " .. s.nom) or ("l'" .. s.arme .. " " .. s.nom)) or c.nom
	local total = C.Series[c.vedette] or 0
	if m == "avant" then
		G.Ecrire("caisses", "La caisse *" .. c.nom .. "* arrive [" .. C.QuandRelatif(c.evenement.debut) .. "] : " .. skin
			.. " en Secret, plus rare qu'un Mythique, [" .. total .. "] pour toute la ville.", "fire", "Black Friday", C.Palier.S.couleur)
	else
		local reste = C.EtatJoueur and istable(C.EtatJoueur.restants) and tonumber(C.EtatJoueur.restants[c.vedette]) or total

		local P = KAVEN.Credits and KAVEN.Credits.Promo
		local t = C.Maintenant and C.Maintenant() or os.time()
		local promo = P and (P.r or 0) > 0 and t >= P.debut and t < P.fin
			and (" Toute la boutique est à [−" .. P.r .. " %] " .. (P.jusqua or "") .. " : [F7].") or ""
		G.Ecrire("caisses", "La caisse *" .. c.nom .. "* est ouverte jusqu'à [" .. C.QuandTexte(c.evenement.fin) .. "]. Encore ["
			.. reste .. " " .. (s and s.nom or "") .. "] sur " .. total .. " à sortir : [F9]." .. promo, "fire", "Black Friday", C.Palier.S.couleur)
	end
end

local function clesAOuvrir()
	local e = C.EtatJoueur
	local n = 0
	for _, v in pairs(e and istable(e.cles) and e.cles or {}) do n = n + math.max(0, tonumber(v) or 0) end
	return n
end

timer.Create("kaven_caisses_evenement_chat", 3, 0, function()
	if faitEvenement and faitCles then return timer.Remove("kaven_caisses_evenement_chat") end

	if not C.EtatRecu or not guidePret() then return end
	if not faitEvenement and RealTime() - libreDepuis >= CE.ApresEvenement then
		faitEvenement = true
		ligneEvenement()
		return
	end
	if not faitCles and RealTime() - arrivee >= CE.ApresCles then
		faitCles = true
		local n = clesAOuvrir()
		if n > 0 then G.Ecrire("caisses", "Tu as [" .. n .. " clé" .. (n > 1 and "s" or "") .. "] à ouvrir : [F9].", "key") end
	end
end)


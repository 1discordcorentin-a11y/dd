-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/81b-caisses-chat.lua


















local C = KAVEN.Caisses
local G = KAVEN.Guide
local CH = KAVEN.Charte

local CC = KAVEN.CaissesChat or {}
KAVEN.CaissesChat = CC

CC.LancementJusqua = os.time({ year = 2026, month = 10, day = 18, hour = 6 })
CC.LancementSessions = 2
CC.LancementApres = 25
CC.EcartLegendaire = 90








CC.NouveauJusqua = os.time({ year = 2026, month = 12, day = 23, hour = 6 })
CC.NouveauSessions = 2

local OR = CH.Etincelle
local ORANGE = Color(255, 138, 76)



local charge, libreDepuis = RealTime(), nil
local function guidePret()
	if not (G and isfunction(G.Ecrire) and isfunction(G.VoieLibre)) then return false end
	local accueil = not KvnAccueil or KvnAccueil.Lance == true or RealTime() - charge > 60
	if not (accueil and G.VoieLibre()) then return false end
	libreDepuis = libreDepuis or RealTime()
	return true
end

local function nomCaisse(id)
	local c = C.ParId and C.ParId[id or ""]
	return c and c.nom or nil
end



local dernierLegendaire = -math.huge




function C.ChatGrosLot(d)
	if not (G and isfunction(G.Ecrire)) or not C.Skins[d.ref or ""] then return false end
	local M = d.p == "M" or d.p == "S"
	if not M then
		if RealTime() - dernierLegendaire < CC.EcartLegendaire then return true end
		dernierLegendaire = RealTime()
	end
	local qui = G.Propre(d.qui or "?")



	local skin = (d.st and not C.Portable(d.ref) and "StatTrak " or "") .. C.NomComplet(d.ref)
	local serie = M and (d.num or 0) > 0 and (" (Nº " .. d.num .. " sur " .. (C.Series[d.ref] or "?") .. ")") or ""
	local caisse = nomCaisse(d.caisse)

	local bonus = C.BonusSkin and C.BonusSkin(d.ref) or 0

	local recul = C.ReculGantDe and C.ReculGantDe(d.ref) or 0
	G.Ecrire("caisses", "*" .. qui .. "* vient de sortir [" .. skin .. "]" .. serie .. (caisse and (" de la caisse *" .. caisse .. "*") or "")
		.. (bonus > 0 and (", [+" .. bonus .. " %] de dégâts") or recul > 0 and (", [-" .. recul .. " %] de recul") or "") .. ". Tente ta chance : [F9] ou [!caisses].", "sparkles",
		(C.Palier[d.p] or C.Palier.L).nom, d.p == "S" and C.Palier.S.couleur or M and OR or ORANGE)
	return true
end





hook.Remove("KavenCaissesEtat", "kaven_caisses_chat")



local lancementFait = false
local lancementSuite = nil
local nouveauFait = false

local function lancementDu()
	if lancementFait or os.time() >= CC.LancementJusqua then return false end
	if (cookie.GetNumber("kvn_caisses_lancement", 0) or 0) >= CC.LancementSessions then lancementFait = true return false end
	if not libreDepuis or RealTime() - libreDepuis < CC.LancementApres then return false end
	return true
end

timer.Create("kaven_caisses_chat", 3, 0, function()
	if not guidePret() then return end


	if lancementSuite and RealTime() >= lancementSuite then
		lancementSuite = nil
		G.Ecrire("caisses", "Une clé de caisse t'est offerte chaque jour après [" .. C.Jour.minutes .. " min] de jeu, et " .. C.Jour.jours
			.. " jours d'affilée te donnent une *" .. (nomCaisse(C.Jour.bonus) or "caisse") .. "*. Les skins se posent tout seuls sur tes armes.", "gift")
		return
	end
	if lancementDu() then
		lancementFait = true
		local ctx = G.Contexte()
		cookie.Set("kvn_caisses_lancement", tostring((cookie.GetNumber("kvn_caisses_lancement", 0) or 0) + 1))
		if ctx.nouveau then return end
		G.Ecrire("caisses", "Les caisses CS:GO sont arrivées ! Bloodsport, Printstream, Gold Arabesque... des skins pour tes armes. Touche [F9] ou tape [!caisses].",
			"tada", "Nouveau", OR)
		lancementSuite = RealTime() + 9
		return
	end


	if not nouveauFait and not lancementSuite and (lancementFait or os.time() >= CC.LancementJusqua) and os.time() < CC.NouveauJusqua
		and libreDepuis and RealTime() - libreDepuis >= CC.LancementApres + 20 then
		nouveauFait = true

		local cle = "kvn_caisses_refonte_1512"
		if not G.Contexte().nouveau and C.ParId.neo_noir and (cookie.GetNumber(cle, 0) or 0) < CC.NouveauSessions then
			cookie.Set(cle, tostring((cookie.GetNumber(cle, 0) or 0) + 1))
			G.Ecrire("caisses", "Les caisses sont refaites : *KALASH*, *SANG-FROID*, *BÊTE NOIRE*... Plus un seul Commun dans une caisse payante. Tes anciennes clés marchent toujours. [F9]",
				"tada", "Nouveau", OR)
			return
		end
	end
end)


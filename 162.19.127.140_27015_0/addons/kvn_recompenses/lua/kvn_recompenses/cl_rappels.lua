-- oink.industries
-- lua source: addons/kvn_recompenses/lua/kvn_recompenses/cl_rappels.lua










local C = KvnRec.C
local P = KvnRec.P
local OP = KvnRec.OP

local cvRappels = CreateClientConVar("kvn_rec_rappels", "1", true, false, "Rappels de la boutique Kaven dans le chat (0 = coupés)")

local REGLAGE, MENU, BOUTIQUE, SITE = 0, 1, 2, 3
local DISCORD, PSEUDO = 1, 2


local PHRASES = {
	[DISCORD] = {
		"T'as %m qui dorment : ton Discord n'est pas encore lié.",
		"Un /lier sur le Discord, le code dans F6 : %m pour toi.",
		"%m t'attendent dans F6, il manque juste ton Discord.",
	},
	[PSEUDO] = {
		"%m pour KAVEN RP dans ton pseudo Steam. KAVEN, pas KEVIN.",
		"Ajoute KAVEN RP à ton pseudo Steam : %m tout de suite dans F6.",
		"Ton pseudo Steam n'a pas encore KAVEN RP. %m dans F6 quand c'est fait.",
	},
	[DISCORD + PSEUDO] = {
		"Il te reste %m à encaisser : Discord et pseudo Steam, dans F6.",
		"%m qui dorment dans F6 : ton Discord et ton pseudo Steam.",
		"Discord lié et KAVEN RP dans ton pseudo : %m. Tout est dans F6.",
	},
	boutique = {
		"Les Kristaux, c'est la monnaie de la boutique : cartes, armes, voitures, clés.",
		"Ta première recharge de Kristaux est doublée, une seule fois.",
		"La Carte Gold, c'est 500 000 $ par mois et +25 % sur ta paie.",
		"Une arme prise pour toujours est sur toi à chaque apparition.",
		"En AFK, tu gagnes aussi 15 Kristaux par heure.",
		"Avec une carte, chaque recharge de Kristaux en donne jusqu'à 15 % de plus.",
	},
}


local paquets, dernieres = {}, {}
local function tirer(cle)
	local liste = PHRASES[cle]
	local p = paquets[cle]
	if not p or #p == 0 then
		p = {}
		for i = 1, #liste do p[i] = i end
		for i = #p, 2, -1 do local j = math.random(i) p[i], p[j] = p[j], p[i] end
		if #p > 1 and p[#p] == dernieres[cle] then p[#p], p[1] = p[1], p[#p] end
		paquets[cle] = p
	end
	local i = table.remove(p)
	dernieres[cle] = i
	return liste[i]
end


local function morceaux(phrase, montant)
	local avant, apres = string.match(phrase, "^(.-)%%m(.*)$")
	if not avant then return { { phrase } } end
	return { { avant }, { KvnRec.Argent(montant), P.jaune }, { apres } }
end



local function voieLibre()
	local p = LocalPlayer()
	if not IsValid(p) or not p:Alive() then return false end
	if vgui.CursorVisible() or gui.IsGameUIVisible() then return false end
	if KvnAccueil and KvnAccueil.Ecran and KvnAccueil.Ecran.Actif and KvnAccueil.Ecran.Actif() then return false end
	if KvnPerso and KvnPerso.EcranActif and KvnPerso.EcranActif() then return false end
	return true
end

local enAttente = {}
local function montrer(genre, f)
	if voieLibre() then return f() end
	enAttente[genre] = { f = f, jusqua = RealTime() + 600 }
	if timer.Exists("KvnRec_Rappels") then return end
	timer.Create("KvnRec_Rappels", 5, 0, function()
		local reste = false
		for g, a in pairs(enAttente) do
			if RealTime() > a.jusqua then enAttente[g] = nil
			elseif voieLibre() then enAttente[g] = nil a.f()
			else reste = true end
		end
		if not reste then timer.Remove("KvnRec_Rappels") end
	end)
end



KvnRec.Recepteurs[OP.RAPPEL] = function()
	local genre = net.ReadUInt(2)
	local bits = net.ReadUInt(3)
	if genre == MENU then
		local cle = bits == DISCORD + PSEUDO and bits or (bits == DISCORD and DISCORD or (bits == PSEUDO and PSEUDO or nil))
		if not cle then return end
		local montant = (bit.band(bits, DISCORD) ~= 0 and C.Uniques.discord or 0) + (bit.band(bits, PSEUDO) ~= 0 and C.Uniques.pseudo or 0)
		montrer(MENU, function() KvnRec.LigneChat("F6", morceaux(tirer(cle), montant)) end)
	elseif genre == BOUTIQUE then
		if not cvRappels:GetBool() then return end
		montrer(BOUTIQUE, function()
			KvnRec.LigneChat("Boutique", { { tirer("boutique") .. " " }, { C.Rappels.Site, Color(127, 232, 220) } })
		end)
	elseif genre == SITE then
		gui.OpenURL(C.Rappels.Site)
	elseif genre == REGLAGE then
		local on = bits == 1
		RunConsoleCommand("kvn_rec_rappels", on and "1" or "0")
		KvnRec.LigneChat("Boutique", { { on and "Rappels remis." or "Rappels coupés. !rappels on pour les remettre." } })
	end
end







PHRASES.niveau1 = {
	"%o t'attend dans F6, onglet Niveaux.",
	"Palier %l atteint : %o t'attend dans F6.",
	"%o t'attend depuis le niveau %l. C'est dans F6.",
}
PHRASES.niveaux = {
	"%n récompenses de niveau t'attendent dans F6.",
	"F6, onglet Niveaux : %n paliers à récupérer.",
	"Tes %n paliers atteints t'attendent dans F6.",
}

local function rappelNiveaux()
	local NV = KAVEN and KAVEN.Niveaux
	local p = LocalPlayer()
	if not (NV and NV.ARecuperer and IsValid(p)) then return end
	if #NV.ARecuperer(p) == 0 then return end

	if KvnRec.Menu and KvnRec.Menu.Ouvert and KvnRec.Menu.Ouvert() then return end
	montrer("niveaux", function()


		local moi = LocalPlayer()
		local liste = IsValid(moi) and NV.ARecuperer(moi) or {}
		if #liste == 0 then return end
		if #liste == 1 then
			local pal = NV.Paliers[liste[1]]
			local o = pal.objets[1]
			local phrase = tirer("niveau1")
			local m = {}

			local reste = phrase
			while reste ~= "" do
				local i, j, quoi = string.find(reste, "%%([ol])")
				if not i then m[#m + 1] = { reste } break end
				if i > 1 then m[#m + 1] = { string.sub(reste, 1, i - 1) } end
				if quoi == "o" then m[#m + 1] = { NV.Nom(o), NV.Rarete(o).couleur }
				else m[#m + 1] = { tostring(pal.niveau) } end
				reste = string.sub(reste, j + 1)
			end
			KvnRec.LigneChat("Niveaux", m)
		else
			local avant, apres = string.match(tirer("niveaux"), "^(.-)%%n(.*)$")
			KvnRec.LigneChat("Niveaux", { { avant }, { tostring(#liste), P.jaune }, { apres } })
		end
	end)
end




hook.Remove("InitPostEntity", "KvnRec_RappelNiveaux")
timer.Remove("KvnRec_RappelNiveaux")


concommand.Add("kvn_rec_rappel_demo", function(_, _, args)
	local q = args[1] or "tout"
	if q == "niveaux" then rappelNiveaux() return end
	if q == "boutique" then
		KvnRec.LigneChat("Boutique", { { tirer("boutique") .. " " }, { C.Rappels.Site, Color(127, 232, 220) } })
		return
	end
	local cle = q == "menu" and DISCORD or (q == "pseudo" and PSEUDO or DISCORD + PSEUDO)
	local montant = (bit.band(cle, DISCORD) ~= 0 and C.Uniques.discord or 0) + (bit.band(cle, PSEUDO) ~= 0 and C.Uniques.pseudo or 0)
	KvnRec.LigneChat("F6", morceaux(tirer(cle), montant))
end)


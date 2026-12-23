-- oink.industries
-- lua source: addons/kvn_chasseur/lua/kvn_chasseur/cl_menu.lua





















if SERVER then return end

KvnChasseur = KvnChasseur or {}
local K = KvnChasseur

local NOM = "chasseur"
local DEF




local function chargerMorceaux()
	local W = KvnPolice.Web
	if istable(W) and istable(W[NOM]) and tonumber(W[NOM].n) then return end
	local fichiers = file.Find("kvn_chasseur/cl_web_" .. NOM .. "_*.lua", "LUA") or {}
	table.sort(fichiers)
	for _, f in ipairs(fichiers) do
		if string.match(f, "^cl_web_" .. NOM .. "_%d+%.lua$") then
			local ok, err = pcall(include, "kvn_chasseur/" .. f)
			if not ok then ErrorNoHalt("[Kaven Chasseur] page du menu, " .. f .. " : " .. tostring(err) .. "\n") end
		end
	end
end


local function pages()
	local KP = KvnPolice
	local P = KP and KP.Pages
	if not (P and isfunction(P.Ouvrir) and isfunction(P.Fermer) and isfunction(P.Ouverte) and isfunction(P.VersPage)
		and istable(P.Defs) and isfunction(KP.PageHTML)) then
		return nil
	end
	if P.Defs[NOM] ~= DEF then P.Defs[NOM] = DEF end
	chargerMorceaux()
	return P
end

local function estChasseur(ply)
	if K.EstChasseur then
		local ok, oui = pcall(K.EstChasseur, ply)
		if ok then return oui == true end
	end
	return TEAM_CHASSEUR ~= nil and IsValid(ply) and ply:Team() == TEAM_CHASSEUR
end




local function horloge(a, b)
	local meilleur
	for _, t in ipairs({ a, b }) do
		if istable(t) and tonumber(t.maintenant) and t.recu and (not meilleur or t.recu > meilleur.recu) then meilleur = t end
	end
	if not meilleur then return os.time() end
	return math.floor(meilleur.maintenant + math.max(0, RealTime() - meilleur.recu))
end

local function donnees(s)
	local e = s.demoEtat or K.Moi or {}
	local m = s.demoMenu or K.Menu or {}
	local p = LocalPlayer()

	local src = e
	if m.primes ~= nil and (e.primes == nil or (m.recu or 0) >= (e.recu or 0)) then src = m end
	local st = istable(src.stats) and src.stats or {}
	local moiNom = IsValid(p) and p:Nick() or ""
	local rang
	for i, l in ipairs(istable(m.classement) and m.classement or {}) do
		if istable(l) and l.moi then
			rang = tonumber(l.rang) or (i <= 8 and i or nil)
			break
		end
	end
	local enVille = {}
	for _, c in ipairs(istable(m.enVille) and m.enVille or {}) do
		if istable(c) then
			local nom = tostring(c.nom or "")
			enVille[#enVille + 1] = { nom = nom, grade = tonumber(c.grade) or 1, moi = c.moi == true or (c.moi == nil and nom == moiNom) }
		end
	end
	local grades = {}
	for i, g in ipairs(K.Hud.Grades()) do grades[i] = { id = tonumber(g.id) or i, nom = g.nom, seuil = tonumber(g.seuil) or 0 } end
	return {
		maintenant = horloge(e, m),
		moi = {
			nom = (isstring(m.nom) and m.nom ~= "") and m.nom or moiNom, grade = K.Hud.GradeDe(src),
			primes = tonumber(src.primes) or 0, prochain = tonumber(src.prochain), depuis = tonumber(m.depuis) or 0, rang = rang,
			stats = { vivants = tonumber(st.vivants) or 0, abattus = tonumber(st.abattus) or 0, gains = tonumber(st.gains) or 0,
				meilleure = tonumber(st.meilleure) or 0 },
		},
		grades = grades,
		enVille = enVille,
		part = math.floor((tonumber(K.Config and K.Config.PartAbattu) or 0.5) * 100 + 0.5),
	}
end

local derniere
local function rafraichir(force)

	local P = KvnPolice and KvnPolice.Pages
	if not (P and isfunction(P.Ouverte) and isfunction(P.Session) and P.Ouverte(NOM)) then return end
	local s = P.Session()
	local d = donnees(s)
	local json = util.TableToJSON(d)
	if not force and json == derniere then return end
	derniere = json
	P.VersPage(s, "donnees", d)
end



DEF = {
	titre = "Menu du chasseur de primes",
	voile = { Color(7, 17, 22, 179) },
	toucheMenu = true,

	donnees = function(s)
		local d = donnees(s)
		derniere = util.TableToJSON(d)
		return d
	end,

	ouverte = function(s)
		local p = LocalPlayer()
		local P = KvnPolice.Pages
		if IsValid(p) and isfunction(P.Portrait) then
			local bg = isfunction(P.Bodygroups) and P.Bodygroups(p) or ""
			P.Portrait(s, "moi", s.modeleDemo or p:GetModel(), p:GetSkin(), bg, 128, 128, "buste")
		end
		if not s.demo then K.Demander("MENU_DEMANDER", {}) end
	end,

	maj = function(s)
		rafraichir(true)
	end,

	surveiller = function(s)
		if s.demo then return nil end
		if not K.ChasseurLocal() then return "plus chasseur" end
		return nil
	end,

	fermee = function(s)
		derniere = nil
	end,

	action = function(s, nom, d)

	end,
}




function K.BasculerMenu()
	local P = pages()
	if not P then return false end
	if P.Ouverte(NOM) then
		P.Fermer("f3")
		return true
	end
	if not K.ChasseurLocal() then return false end
	P.Ouvrir(NOM, {}, {})
	return true
end


function K.MenuRecu(t)
	rafraichir(true)
end

function K.MenuEtat(t)
	rafraichir(false)
end


hook.Add("PlayerBindPress", "KvnChasseur_Menu", function(ply, bind, presse)
	if not presse or not isstring(bind) then return end
	if not string.find(string.lower(bind), "gm_showteam", 1, true) then return end
	if not IsValid(ply) or not ply:Alive() or not estChasseur(ply) then return end
	if not pages() then return end
	local KP = KvnPolice
	if KP and isfunction(KP.ToucheMenuPourPorte) and KP.ToucheMenuPourPorte() then return end
	if K.BasculerMenu() then return true end
end)



local function demoMenu(grade, primes)
	local gr = K.Hud.Grades()
	grade = math.Clamp(math.floor(tonumber(grade) or 5), 1, #gr)
	local suivant = gr[grade + 1]
	local seuil = tonumber(gr[grade].seuil) or 0
	local defaut = seuil + math.floor(((suivant and tonumber(suivant.seuil) or (seuil + 25)) - seuil) / 5)
	primes = math.max(math.floor(tonumber(primes) or defaut), seuil)
	local p = LocalPlayer()
	local nom = IsValid(p) and p:Nick() or "Arthur Vasseur"
	local maintenant = os.time()
	local etat = { chasseur = true, grade = grade, primes = primes, prochain = suivant and suivant.seuil or nil,
		stats = { vivants = 17, abattus = 6, gains = 257000, meilleure = 20000 }, maintenant = maintenant, recu = RealTime() }
	local menu = { nom = nom, grade = grade, primes = primes, prochain = etat.prochain, stats = etat.stats,
		depuis = maintenant - 34 * 60, maintenant = maintenant, recu = RealTime(),
		classement = { { rang = 1, nom = "Hugo Garnier", grade = 6, primes = 41 }, { rang = 2, nom = "Inès Haddad", grade = 5, primes = 29 },
			{ rang = 3, nom = nom, grade = grade, primes = primes, moi = true } },
		enVille = { { nom = nom, grade = grade, moi = true }, { nom = "Hugo Garnier", grade = 2 } } }
	return etat, menu
end

concommand.Add("kvn_chasseur_demo_menu", function(_, _, args)
	local P = pages()
	if not P then
		MsgC(Color(240, 106, 90), "[Kaven Chasseur] kvn_police manque : pas de menu.\n")
		return
	end
	local etat, menu = demoMenu(args[1], args[2])
	if P.Ouverte(NOM) then P.Fermer("autre", true) end
	P.Ouvrir(NOM, menu, { demo = true, demoEtat = etat, demoMenu = menu })
end)

concommand.Add("kvn_chasseur_demo_hud", function(_, _, args)
	local HC = K.Hud
	local quoi = args[1] or "prise"
	local grade = math.Clamp(math.floor(tonumber(args[2]) or 5), 1, 8)
	if quoi == "carte" then
		local etat = demoMenu(grade, args[3])
		K.Moi = etat
		HC.Etat(etat)
	elseif quoi == "prise" or quoi == "premiere" then
		HC.MomentPrise({ grade = grade, premiereFois = quoi == "premiere" })
	elseif quoi == "prime" then
		HC.MomentPrime({ nom = "Kevin Durand", montant = 18000, vivant = true, total = 257000, primes = 24, peine = 420 })
	elseif quoi == "abattu" then
		HC.MomentPrime({ nom = "Hugo Lefèvre", montant = 9000, vivant = false, total = 266000, primes = 25 })
	elseif quoi == "promotion" or quoi == "legende" then
		local n = quoi == "legende" and 8 or math.max(2, grade)
		HC.MomentPromotion({ ancien = n - 1, nouveau = n, rang = 2 })
	elseif quoi == "indice" then
		HC.Indice("Pas de prime" .. "\194\160" .. ": il ne t'avait pas tiré dessus.", 3)
	end
end)


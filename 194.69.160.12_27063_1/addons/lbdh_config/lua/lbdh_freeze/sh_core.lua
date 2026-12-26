-- oink.industries
-- lua source: addons/lbdh_config/lua/lbdh_freeze/sh_core.lua
-- Enregistreur de freezes LBDH -- noyau partage (serveur et client).
--
-- Le probleme : des micro-freezes (< 1 s, au hasard) alors que les joueurs sont a
-- 100 fps. A l'oeil on ne distingue pas trois causes tres differentes :
--   * le SERVEUR cale : une frame serveur de 300 ms, tout le monde voit le monde
--     se figer puis sauter, au meme instant ;
--   * le CLIENT cale : chargement d'un modele ou d'une texture, Lua lourd ; seul
--     ce joueur a l'image bloquee ;
--   * le RESEAU : perte de paquets, ping qui grimpe.
--
-- Principe : on mesure la duree REELLE de chaque frame (SysTime entre deux Think)
-- et on note, pendant la frame, tout appel emballe qui a pris plus de ITEM_MIN :
-- hook.Call, timers, messages net, SQL, fichiers, JSON, methodes d'entites,
-- physique (HolyLib). Si la frame depasse le seuil, le realm (sv_ / cl_freeze)
-- ecrit ce qui a tourne pendant cette frame. Sinon la liste est jetee.
--
-- Cout en regime normal : deux SysTime par appel emballe, aucune allocation,
-- aucune ecriture. Interrupteur : `lbdh_freeze 0` (convar serveur repliquee,
-- volontairement NON archivee : un redemarrage remet l'outil en marche).
--
-- Regle absolue dans ce fichier : le chemin rapide des detours ne peut pas lever
-- d'erreur, et tout le reste passe par pcall. Dans hook.Call, une erreur arrete
-- les abonnes suivants du meme evenement pour cette frame : un outil de mesure
-- qui casse le jeu serait pire que les freezes qu'il cherche.

LBDHFreeze = LBDHFreeze or {}
local F = LBDHFreeze

-- Etat conserve entre deux rechargements du fichier (autorefresh) : les detours
-- ne sont poses qu'une fois, un rechargement ne remplace que les fonctions de F
-- (que les detours appellent par F.xxx, donc a jour).
F.S = F.S or {
	on        = true,
	broken    = false,
	threshold = 0.1,
	armAt     = math.huge,
	items     = {},
	marks     = {},
	created   = {},
	createdN  = 0,
	wrapped   = setmetatable({}, { __mode = "k" }),
	installed = {},
}
local S = F.S

F.ITEM_MIN  = 0.004  -- un appel plus court n'est jamais note
F.MAX_ITEMS = 10     -- elements gardes par frame : les plus longs
F.MAX_MARKS = 48     -- evenements recents gardes pour le contexte

local SysTime  = SysTime
local pcall    = pcall
local ITEM_MIN = F.ITEM_MIN

F.cvar = CreateConVar("lbdh_freeze", "1", FCVAR_REPLICATED,
	"Enregistreur de freezes LBDH : 1 = actif, 0 = coupe. Non archive.")

--------------------------------------------------------------------------------
-- Pannes de l'outil lui-meme
--------------------------------------------------------------------------------

-- Au-dela de 20 erreurs, l'outil se coupe seul plutot que de spammer la console.
function F.Fail(where, err)
	S.failures = (S.failures or 0) + 1

	if S.failures <= 3 then
		ErrorNoHalt("[LBDH Freeze] " .. tostring(where) .. " : " .. tostring(err) .. "\n")
	end

	if S.failures >= 20 then
		S.broken = true
		S.on = false
	end
end

-- Chemin lent des detours : une erreur en notant ne remonte jamais dans le code
-- mesure, mais elle est signalee (sinon un bug de l'outil donnerait un journal
-- vide sans aucun indice).
local function safe(fn, ...)
	local ok, err = pcall(fn, ...)
	if not ok then F.Fail("note", err) end
end

--------------------------------------------------------------------------------
-- Frame courante : ce qui a tourne longtemps, et ce qui s'est passe
--------------------------------------------------------------------------------

-- items = { { genre, libelle, duree }, ... } ; on garde les MAX_ITEMS plus longs.
function F.Note(kind, label, dt)
	local list = S.items
	local n = #list

	if n < F.MAX_ITEMS then
		list[n + 1] = { kind, label, dt }
		return
	end

	local minI, minV = 1, list[1][3]
	for i = 2, n do
		local v = list[i][3]
		if v < minV then minI, minV = i, v end
	end

	if dt > minV then list[minI] = { kind, label, dt } end
end

-- Evenement de contexte (connexion, spawn, prop pose...). `what` est une chaine,
-- ou une table { classe = nombre } pour les entites creees pendant une frame.
function F.Mark(what)
	local m = S.marks
	m[#m + 1] = { SysTime(), what }
	if #m > F.MAX_MARKS then table.remove(m, 1) end
end

function F.MarksSince(t0)
	local parts, counts = {}, {}

	for _, m in ipairs(S.marks) do
		if m[1] >= t0 then
			local what = m[2]

			if istable(what) then
				for class, n in pairs(what) do counts[class] = (counts[class] or 0) + n end
			else
				parts[#parts + 1] = what
			end
		end
	end

	local list = {}
	for class, n in pairs(counts) do list[#list + 1] = { class, n } end
	table.sort(list, function(a, b) return a[2] > b[2] end)

	local shown = {}
	for i = 1, math.min(6, #list) do shown[i] = list[i][1] .. " x" .. list[i][2] end
	if #list > 6 then shown[#shown + 1] = "..." end
	if shown[1] then parts[#parts + 1] = "entites : " .. table.concat(shown, ", ") end

	return table.concat(parts, " ; ")
end

function F.SortedItems(items)
	local list = {}
	for i = 1, #items do list[i] = items[i] end
	table.sort(list, function(a, b) return a[3] > b[3] end)
	return list
end

--------------------------------------------------------------------------------
-- Statistiques de frames (bilans periodiques)
--------------------------------------------------------------------------------

function F.ResetStats()
	S.stats = {
		frames = 0, total = 0, max = 0,
		b100 = 0, b250 = 0, b500 = 0, b1000 = 0,
		phys = 0, physMax = 0,
		gc = 0, -- freezes ou le ramasse-miettes a libere plus de 4 Mo dans la frame (audit perf du 29/11)
		since = SysTime(),
	}
end

if not S.stats then F.ResetStats() end

--------------------------------------------------------------------------------
-- Consommation cumulee : ce qui mange le tick (serveur) ou l'image (client)
--------------------------------------------------------------------------------

-- Les freezes ne disent rien du cout de fond : un hook a 0,5 ms qui tourne a chaque
-- tick pese plus qu'un pic isole. Chaque appel deja chronometre ajoute donc sa
-- duree a un total par evenement, abonne, timer, message net et methode
-- d'entite. Cout : une lecture et une ecriture de table par appel. Les totaux
-- sont lus et remis a zero par les bilans (sv_freeze : toutes les 5 min ; client :
-- profil envoye au serveur toutes les 5 min).
function F.ResetAcc()
	S.acc = { hook = {}, sub = {}, timer = {}, net = {}, ent = {}, frames = 0, since = SysTime() }
end

if not S.acc then F.ResetAcc() end

S.timerLabels = S.timerLabels or setmetatable({}, { __mode = "k" })

--------------------------------------------------------------------------------
-- Addon responsable : dossier d'ou vient la fonction mesuree
--------------------------------------------------------------------------------

-- Les bilans nomment des evenements, abonnes, timers... La question utile est
-- souvent « quel ADDON coute ». Chaque libelle mesure est relie, une seule fois
-- (a l'emballage), au dossier de sa fonction : addons/<nom>/... -> <nom>.
-- Cle par genre (sub, ent, timer, net) : un timer et un message net peuvent
-- porter le meme nom.
S.addonOf = S.addonOf or { sub = {}, ent = {}, timer = {}, net = {} }
S.fnAddon = S.fnAddon or setmetatable({}, { __mode = "k" })
-- Fonction d'origine de chaque emballage (abonnes, receveurs net) : sans elle,
-- un outil qui liste les hooks verrait sh_core.lua partout (relais MCP, gmod_hooks).
S.origin  = S.origin or setmetatable({}, { __mode = "k" })

function F.Original(fn)
	return S.origin[fn] or fn
end

-- "addons/lbdh_avions/lua/..." -> "lbdh_avions" ; "gamemodes/darkrp/..." ->
-- "gamemode darkrp" ; un fichier d'un .gma du Workshop n'a pas de dossier d'addon.
function F.AddonFromPath(src)
	if not isstring(src) then return "?" end
	src = string.gsub(src, "\\", "/")

	local addon = string.match(src, "addons/([^/]+)/")
	if addon then return addon end

	local gm = string.match(src, "gamemodes/([^/]+)/")
	if gm then return "gamemode " .. gm end

	if string.sub(src, 1, 4) == "lua/" then return "Workshop/lua" end
	return "?"
end

function F.AddonOfFn(fn)
	if not isfunction(fn) then return "?" end

	local cached = S.fnAddon[fn]
	if cached then return cached end

	local info = debug.getinfo(fn, "S")
	local addon = F.AddonFromPath(info and info.short_src)
	S.fnAddon[fn] = addon

	return addon
end

-- Totaux { addon = secondes } : somme des abonnes, methodes, timers et messages
-- net. Les evenements (acc.hook) ne comptent pas : ils contiennent deja leurs
-- abonnes. Approximation assumee : un abonne qui lance un timer synchrone est
-- compte deux fois, ce qui reste rare.
function F.TopAddons(n, acc)
	acc = acc or S.acc
	local totals = {}

	for kind, map in pairs(S.addonOf) do
		local tbl = acc[kind]
		if istable(tbl) then
			for label, total in pairs(tbl) do
				-- Sans l'outil lui-meme (meme regle que F.TopAcc).
				if not string.find(tostring(label), "lbdh_freeze", 1, true) then
					-- Libelle sans proprietaire connu (emballe avant un rechargement a chaud) :
					-- un timer.Simple porte son chemin dans son libelle.
					local addon = map[label] or F.AddonFromPath(tostring(label))
					totals[addon] = (totals[addon] or 0) + total
				end
			end
		end
	end

	return F.TopAcc(totals, n)
end

-- Libelle stable d'un timer : son identifiant, ou la source d'un timer.Simple.
function F.TimerKey(id, fn)
	if id ~= nil then return isstring(id) and id or tostring(id) end

	local key = S.timerLabels[fn]
	if key then return key end

	local info = debug.getinfo(fn, "S")
	key = "Simple  " .. (info and (tostring(info.short_src) .. ":" .. tostring(info.linedefined)) or "?")
	S.timerLabels[fn] = key

	return key
end

-- Liste { libelle, total } triee, sans les entrees de l'outil lui-meme.
function F.TopAcc(tbl, n, prefix)
	local list = {}

	for label, total in pairs(tbl) do
		local text = tostring(label)
		if not string.find(text, "lbdh_freeze", 1, true) then
			list[#list + 1] = { (prefix or "") .. text, total }
		end
	end

	table.sort(list, function(a, b) return a[2] > b[2] end)
	for i = #list, n + 1, -1 do list[i] = nil end

	return list
end

-- Sources precises (abonnes, methodes d'entites, timers, messages net), fusionnees.
-- `acc` : les totaux a lire (par defaut ceux en cours).
function F.TopSources(n, acc)
	acc = acc or S.acc
	local all = {}

	for _, part in ipairs({
		F.TopAcc(acc.sub, n),
		F.TopAcc(acc.ent, n, "ent "),
		F.TopAcc(acc.timer, n, "timer "),
		F.TopAcc(acc.net, n, "net "),
	}) do
		for _, it in ipairs(part) do all[#all + 1] = it end
	end

	table.sort(all, function(a, b) return a[2] > b[2] end)
	for i = #all, n + 1, -1 do all[i] = nil end

	return all
end

function F.CountFrame(dt)
	local st = S.stats
	st.frames = st.frames + 1
	st.total = st.total + dt
	if dt > st.max then st.max = dt end

	if dt >= 0.1 then
		st.b100 = st.b100 + 1
		if dt >= 0.25 then st.b250 = st.b250 + 1 end
		if dt >= 0.5 then st.b500 = st.b500 + 1 end
		if dt >= 1 then st.b1000 = st.b1000 + 1 end
	end
end

--------------------------------------------------------------------------------
-- Detecteur : duree reelle de chaque frame
--------------------------------------------------------------------------------

-- FrameTime() ne sert a rien ici (cote serveur c'est l'intervalle de tick
-- theorique) : seul le delta de SysTime entre deux Think est la vraie duree.
function F.Frame()
	local now = SysTime()
	local last = S.lastFrame
	S.lastFrame = now

	local acc = S.acc
	acc.frames = acc.frames + 1

	local mem = collectgarbage("count")
	local gc = mem - (S.lastMem or mem)
	S.lastMem = mem

	-- Les entites creees pendant cette frame rejoignent le contexte AVANT
	-- l'eventuel rapport : elles en font partie.
	if S.createdN > 0 then
		F.Mark(S.created)
		S.created, S.createdN = {}, 0
	end

	local dt = last and (now - last)

	-- Un trou de plus de S.maxGap n'est pas un freeze mais une pause : serveur
	-- vide en hibernation (plus aucun Think), fenetre client reduite, chargement.
	if dt and dt > (S.maxGap or 30) then dt = nil end

	if dt and S.on then
		F.CountFrame(dt)

		if dt >= S.threshold and now >= S.armAt and F.OnHitch and (not F.Ready or F.Ready(now)) then
			local ok, err = pcall(F.OnHitch, dt, S.items, gc, now)
			if not ok then F.Fail("OnHitch", err) end
		end
	end

	if S.items[1] then S.items = {} end

	if F.AfterFrame then F.AfterFrame(dt) end
end

hook.Add("Think", "lbdh_freeze.frame", function()
	local ok, err = pcall(F.Frame)
	if not ok then F.Fail("Frame", err) end
end)

local function countCreated(ent)
	local class = ent:GetClass()
	S.created[class] = (S.created[class] or 0) + 1
	S.createdN = S.createdN + 1

	if F.OnCreated then F.OnCreated(ent) end
end

hook.Add("OnEntityCreated", "lbdh_freeze.created", function(ent)
	if not S.on then return end

	local ok, err = pcall(countCreated, ent)
	if not ok then F.Fail("OnEntityCreated", err) end
end)

timer.Create("lbdh_freeze.switch", 2, 0, function()
	S.on = F.cvar:GetBool() and not S.broken
end)

--------------------------------------------------------------------------------
-- Detours. Tous suivent le meme gabarit :
--   local t0 = SysTime() ; return finish(..., t0, orig(...))
-- `finish` recoit les valeurs de retour en vararg et les rend telles quelles
-- (aucune table allouee), et ne note l'appel que s'il a depasse ITEM_MIN.
--------------------------------------------------------------------------------

-- hook.Call ---------------------------------------------------------------------
-- DarkRP le detourne aussi (sv_chat.lua), mais apres nous : le gamemode se
-- charge apres tous les autorun. Il emballe donc notre detour, et hook.Run passe
-- par hook.Call (resolu dynamiquement dans le module) : tout evenement est vu.

function F.NoteHook(name, dt)
	F.Note("hook", tostring(name), dt)
	if F.OnSlowHook then F.OnSlowHook(name, dt) end
end

if not S.installed.hookCall then
	S.installed.hookCall = true

	local orig = hook.Call

	local function finish(name, t0, ...)
		local dt = SysTime() - t0

		if name ~= nil then
			local acc = S.acc.hook
			acc[name] = (acc[name] or 0) + dt
		end

		if dt > ITEM_MIN then safe(F.NoteHook, name, dt) end
		return ...
	end

	hook.Call = function(name, gm, ...)
		if not S.on then return orig(name, gm, ...) end

		local t0 = SysTime()
		return finish(name, t0, orig(name, gm, ...))
	end
end

-- Abonnes d'un evenement (detail a la demande, cote serveur) -------------------

local function finishListener(label, t0, ...)
	local dt = SysTime() - t0

	local acc = S.acc.sub
	acc[label] = (acc[label] or 0) + dt

	if dt > ITEM_MIN then safe(F.Note, "abonne", label, dt) end
	return ...
end

function F.WrapListenerFn(label, fn)
	S.addonOf.sub[label] = F.AddonOfFn(fn)

	local w = function(...)
		if not S.on then return fn(...) end

		local t0 = SysTime()
		return finishListener(label, t0, fn(...))
	end

	S.wrapped[w] = true
	S.origin[w] = fn
	return w
end

-- hook.Call ne dit que le NOM de l'evenement (Think, HUDPaint...). DrillEvent
-- emballe chacun de ses abonnes et la fonction du gamemode : les freezes et les
-- bilans nomment alors l'addon. Cote serveur c'est fait a la demande apres un
-- appel lent (sv_freeze) ; des deux cotes, d'office pour les evenements
-- frequents (F.DrillAlways), rebalayes toutes les 30 s (abonnes tardifs).
S.drilled = S.drilled or {}

-- Avec la bibliotheque de hooks de Srlion (addons/hook-library), hook.GetTable()
-- RECONSTRUIT a chaque appel une copie de tous les abonnes de tous les
-- evenements. En prendre une par evenement (33 d'affilee cote client, toutes les
-- 30 s) coutait 50 ms medians (jusqu'a 389 ms) : 232 gels "timer
-- lbdh_freeze.rescan" releves chez les joueurs. Une copie par balayage suffit :
-- DrillEvent ne touche que l'evenement qu'il traite.
-- Sous pcall comme le reste : si elle echoue, chaque DrillEvent reprend la sienne.
function F.HookTable()
	local ok, all = pcall(hook.GetTable)
	if ok and istable(all) then return all end
end

-- Un abonne dont le code ne vient pas d'un fichier (charge par RunString) n'est
-- pas emballe : l'anticheat Nova Defender pose ainsi ses hooks sous un nom tire
-- au hasard et verifie qu'ils n'ont pas ete remplaces. Emballe, son hook
-- "autoclick" (CreateMove) levait chez chaque joueur l'alerte "Manipulates
-- anticheat : Removed/replaced anticheat hook" (vu sur le test le 10/11). Un tel
-- abonne n'a de toute facon pas d'addon a nommer.
local function fromFile(fn)
	local info = debug.getinfo(fn, "S")
	local src = info and info.short_src

	if not isstring(src) then return true end
	-- "RunString(Ex)" pour RunString / RunStringEx, "[string ...]" pour CompileString.
	if string.find(src, "RunString", 1, true) or string.sub(src, 1, 1) == "[" then return false end
	-- Releve en jeu le 10/11 : le hook de Nova se presente sous le nom de fichier
	-- "lua/autorun/nova_sh_init.lua" (nom donne a son code charge par RunString).
	return not string.find(string.lower(src), "nova_", 1, true)
end

-- `all` (facultatif) : une copie de hook.GetTable() deja prise (F.HookTable).
function F.DrillEvent(event, all)
	local n = 0
	local tbl = (all or hook.GetTable())[event]

	if istable(tbl) then
		for id, fn in pairs(tbl) do
			-- Identifiants objets (panel, entite) : hook.Call leur passe l'objet en
			-- premier argument, on n'y touche pas.
			if isstring(id) and isfunction(fn) and not S.wrapped[fn] and not string.StartWith(id, "lbdh_freeze")
				and fromFile(fn) then
				hook.Add(event, id, F.WrapListenerFn(event .. " [" .. id .. "]", fn))
				n = n + 1
			end
		end
	end

	local gm = gmod.GetGamemode()
	if istable(gm) then
		local fn = gm[event]
		if isfunction(fn) and not S.wrapped[fn] then
			gm[event] = F.WrapListenerFn("GM:" .. event, fn)
			n = n + 1
		end
	end

	return n
end

-- Hors de toute iteration de hook.Call (appele depuis un timer).
function F.DrillAlways(list)
	local n = 0
	local all = F.HookTable()

	for _, event in ipairs(list) do
		S.drilled[event] = true

		local ok, c = pcall(F.DrillEvent, event, all)
		if ok then n = n + c else F.Fail("DrillEvent", c) end
	end

	return n
end

-- Timers ------------------------------------------------------------------------
-- Seuls les timers crees APRES ce fichier sont vus : c'est pour ca qu'il est
-- charge en tete des autorun (0_lbdh_freeze.lua).

function F.NoteTimer(id, fn, dt)
	local info = debug.getinfo(fn, "S")
	local src = info and (tostring(info.short_src) .. ":" .. tostring(info.linedefined)) or "?"
	local label = id == nil and ("Simple  " .. src) or (tostring(id) .. "  (" .. src .. ")")

	F.Note("timer", label, dt)
end

local function accTimer(id, fn, dt)
	local key = F.TimerKey(id, fn)
	local acc = S.acc.timer
	acc[key] = (acc[key] or 0) + dt

	local owners = S.addonOf.timer
	if owners[key] == nil then owners[key] = F.AddonOfFn(fn) end
end

local function finishTimer(id, fn, t0, ...)
	local dt = SysTime() - t0
	safe(accTimer, id, fn, dt)
	if dt > ITEM_MIN then safe(F.NoteTimer, id, fn, dt) end
	return ...
end

local function wrapTimerFn(id, fn)
	return function(...)
		if not S.on then return fn(...) end

		local t0 = SysTime()
		return finishTimer(id, fn, t0, fn(...))
	end
end

if not S.installed.timers then
	S.installed.timers = true

	local oCreate, oSimple = timer.Create, timer.Simple

	timer.Create = function(id, delay, reps, fn, ...)
		if isfunction(fn) then fn = wrapTimerFn(id, fn) end
		return oCreate(id, delay, reps, fn, ...)
	end

	timer.Simple = function(delay, fn, ...)
		if isfunction(fn) then fn = wrapTimerFn(nil, fn) end
		return oSimple(delay, fn, ...)
	end
end

-- Messages net recus --------------------------------------------------------------
-- On emballe les fonctions de net.Receivers (et pas net.Incoming, qui lit l'en-tete
-- lui-meme). Rebalaye regulierement : des addons font net.Receive tardivement.

function F.NoteNet(name, len, ply, dt)
	local who = ""
	if isentity(ply) and IsValid(ply) and ply:IsPlayer() then who = ", de " .. ply:Nick() end

	F.Note("net", string.format("%s (%d o%s)", tostring(name), math.floor((tonumber(len) or 0) / 8), who), dt)
end

local function finishNet(name, len, ply, t0, ...)
	local dt = SysTime() - t0

	if name ~= nil then
		local acc = S.acc.net
		acc[name] = (acc[name] or 0) + dt
		if F.OnNetIn then safe(F.OnNetIn, name, len, ply) end
	end

	if dt > ITEM_MIN then safe(F.NoteNet, name, len, ply, dt) end
	return ...
end

function F.WrapNetReceivers()
	local recv = net.Receivers
	if not istable(recv) then return 0 end

	local n = 0

	-- Remplacer la valeur d'une cle existante pendant un pairs est permis en Lua.
	for name, fn in pairs(recv) do
		if isfunction(fn) and not S.wrapped[fn] then
			S.addonOf.net[name] = F.AddonOfFn(fn)

			local w = function(len, ply, ...)
				if not S.on then return fn(len, ply, ...) end

				local t0 = SysTime()
				return finishNet(name, len, ply, t0, fn(len, ply, ...))
			end

			S.wrapped[w] = true
			S.origin[w] = fn
			recv[name] = w
			n = n + 1
		end
	end

	return n
end

-- Fonctions a un argument significatif (SQL, fichiers, JSON, assets) --------------

local function ioLabel(kind, name, a1)
	if not isstring(a1) then return name end
	if kind == "sql" then return name .. "  " .. string.sub(a1, 1, 140) end
	if #a1 > 140 then return name .. "  (" .. #a1 .. " o)" end
	return name .. "  " .. a1
end

function F.NoteIO(kind, name, a1, dt)
	F.Note(kind, ioLabel(kind, name, a1), dt)
end

local function finishIO(kind, name, a1, t0, ...)
	local dt = SysTime() - t0
	if dt > ITEM_MIN then safe(F.NoteIO, kind, name, a1, dt) end
	return ...
end

-- Deja emballe (rechargement) : S.wrapped reconnait notre propre fonction.
function F.WrapFunction(tbl, key, kind, name)
	if not istable(tbl) then return false end

	local orig = tbl[key]
	if not isfunction(orig) or S.wrapped[orig] then return false end

	local w = function(a1, ...)
		if not S.on then return orig(a1, ...) end

		local t0 = SysTime()
		return finishIO(kind, name, a1, t0, orig(a1, ...))
	end

	S.wrapped[w] = true
	tbl[key] = w

	return true
end

F.WrapFunction(sql,  "Query",       "sql",     "sql.Query")
F.WrapFunction(file, "Write",       "fichier", "file.Write")
F.WrapFunction(file, "Append",      "fichier", "file.Append")
F.WrapFunction(file, "Read",        "fichier", "file.Read")
F.WrapFunction(util, "TableToJSON", "json",    "util.TableToJSON")
F.WrapFunction(util, "JSONToTable", "json",    "util.JSONToTable")
F.WrapFunction(util, "Compress",    "json",    "util.Compress")
F.WrapFunction(util, "Decompress",  "json",    "util.Decompress")

-- Methodes des entites et armes scriptees ----------------------------------------
-- Un ENT:Think ou un SWEP:PrimaryAttack est appele directement par le moteur,
-- sans passer par hook.Call : sans ceci, Gredwitch, simfphys ou ARC9 seraient
-- invisibles. On emballe la table STOCKEE de chaque classe : scripted_ents.Get et
-- weapons.Get la copient a chaque creation, les entites futures heritent donc
-- de la version emballee.

F.ENT_METHODS  = { "Think", "PhysicsCollide", "PhysicsSimulate", "PhysicsUpdate", "StartTouch", "Touch",
	"EndTouch", "OnTakeDamage", "Use", "Initialize", "OnRemove" }
F.SWEP_METHODS = { "Think", "PrimaryAttack", "SecondaryAttack", "Reload", "Deploy", "Holster",
	"Initialize", "OnRemove", "Equip", "OwnerChanged" }

function F.NoteEnt(method, self, dt)
	local class = "?"
	if isentity(self) and IsValid(self) then class = self:GetClass() end

	F.Note("entite", class .. ":" .. method, dt)
end

local function finishEnt(label, method, self, t0, ...)
	local dt = SysTime() - t0

	local acc = S.acc.ent
	acc[label] = (acc[label] or 0) + dt

	if dt > ITEM_MIN then safe(F.NoteEnt, method, self, dt) end
	return ...
end

-- Seules les methodes definies DANS la table sont emballees (rawget) : une
-- methode heritee l'est deja dans la table de sa classe de base.
function F.WrapMethod(t, method, className)
	local fn = rawget(t, method)
	if not isfunction(fn) or S.wrapped[fn] then return false end

	-- Libelle calcule une fois ici : le cumul ne doit pas appeler GetClass a
	-- chaque Think. Classe de base pour une methode heritee, comme la sonde perf.
	local class = className or rawget(t, "ClassName")
	local label = (isstring(class) and class or "?") .. ":" .. method
	S.addonOf.ent[label] = F.AddonOfFn(fn)

	local w = function(self, ...)
		if not S.on then return fn(self, ...) end

		local t0 = SysTime()
		return finishEnt(label, method, self, t0, fn(self, ...))
	end

	S.wrapped[w] = true
	rawset(t, method, w)

	return true
end

function F.WrapEntityClasses()
	local n = 0

	for _, stored in pairs(scripted_ents.GetList()) do
		local t = istable(stored) and stored.t
		if istable(t) then
			for _, m in ipairs(F.ENT_METHODS) do
				if F.WrapMethod(t, m) then n = n + 1 end
			end
		end
	end

	for _, t in ipairs(weapons.GetList()) do
		if istable(t) then
			for _, m in ipairs(F.SWEP_METHODS) do
				if F.WrapMethod(t, m) then n = n + 1 end
			end
		end
	end

	return n
end

-- Les entites deja creees portent une COPIE non emballee des methodes.
function F.WrapEntityInstances()
	local n = 0

	for _, ent in ipairs(ents.GetAll()) do
		if IsValid(ent) and ent:IsScripted() then
			local t = ent:GetTable()

			if istable(t) then
				local methods = ent:IsWeapon() and F.SWEP_METHODS or F.ENT_METHODS
				local class = ent:GetClass()
				for _, m in ipairs(methods) do
					if F.WrapMethod(t, m, class) then n = n + 1 end
				end
			end
		end
	end

	return n
end

